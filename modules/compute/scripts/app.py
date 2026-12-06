import json
import logging
import os

import boto3
import pymysql
from botocore.exceptions import BotoCoreError, ClientError
from flask import Flask, jsonify, redirect, render_template_string, request, url_for
from pymysql.cursors import DictCursor

app = Flask(__name__)
logging.basicConfig(level=logging.INFO)

PAGE = """
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Three-tier demo</title>
    <style>
      body { font: 16px system-ui, sans-serif; max-width: 760px; margin: 3rem auto; padding: 0 1rem; color: #172033; }
      h1 { color: #155e75; }
      form { display: flex; gap: .5rem; margin: 1.5rem 0; }
      input { flex: 1; padding: .7rem; }
      button { padding: .7rem 1rem; background: #0e7490; color: white; border: 0; cursor: pointer; }
      li { padding: .5rem 0; border-bottom: 1px solid #ddd; }
      code { background: #eef2f7; padding: .15rem .3rem; }
    </style>
  </head>
  <body>
    <h1>Three-tier demo</h1>
    <p>Nginx web tier → Flask application tier → MySQL database tier</p>
    <form method="post" action="/notes">
      <input name="message" maxlength="255" placeholder="Add a note" required>
      <button type="submit">Save note</button>
    </form>
    <h2>Notes saved in MySQL</h2>
    <ul>
      {% for note in notes %}
      <li>{{ note.message }} <small>({{ note.created_at }})</small></li>
      {% else %}
      <li>No notes yet. Add one above.</li>
      {% endfor %}
    </ul>
    <p>JSON API: <code>GET /api/notes</code>, <code>POST /api/notes</code></p>
  </body>
</html>
"""


def connect_db():
    region = os.environ["AWS_REGION"]
    secret_arn = os.environ["DB_SECRET_ARN"]
    response = boto3.client("secretsmanager", region_name=region).get_secret_value(
        SecretId=secret_arn
    )
    credentials = json.loads(response["SecretString"])
    return pymysql.connect(
        host=os.environ["DB_HOST"],
        user=credentials["username"],
        password=credentials["password"],
        database=os.environ["DB_NAME"],
        port=3306,
        charset="utf8mb4",
        cursorclass=DictCursor,
        connect_timeout=5,
        read_timeout=5,
        write_timeout=5,
    )


def ensure_notes_table(cursor):
    cursor.execute(
        """
        CREATE TABLE IF NOT EXISTS notes (
            id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
            message VARCHAR(255) NOT NULL,
            created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
        """
    )


def get_notes():
    connection = connect_db()
    try:
        with connection.cursor() as cursor:
            ensure_notes_table(cursor)
            cursor.execute("SELECT message, created_at FROM notes ORDER BY id DESC")
            return cursor.fetchall()
    finally:
        connection.close()


def save_note(message):
    connection = connect_db()
    try:
        with connection.cursor() as cursor:
            ensure_notes_table(cursor)
            cursor.execute("INSERT INTO notes (message) VALUES (%s)", (message,))
        connection.commit()
    finally:
        connection.close()


def database_ready():
    connection = connect_db()
    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT 1")
    finally:
        connection.close()


def database_error(error):
    app.logger.exception("Database request failed: %s", error)
    return jsonify(error="Database temporarily unavailable"), 503


@app.get("/")
def index():
    try:
        return render_template_string(PAGE, notes=get_notes())
    except (BotoCoreError, ClientError, pymysql.MySQLError, KeyError, ValueError) as error:
        return database_error(error)


@app.post("/notes")
def create_note():
    message = request.form.get("message", "").strip()
    if not message or len(message) > 255:
        return "Note must contain 1 to 255 characters.", 400
    try:
        save_note(message)
        return redirect(url_for("index"), code=303)
    except (BotoCoreError, ClientError, pymysql.MySQLError, KeyError, ValueError) as error:
        return database_error(error)


@app.get("/api/notes")
def list_notes():
    try:
        return jsonify(notes=get_notes())
    except (BotoCoreError, ClientError, pymysql.MySQLError, KeyError, ValueError) as error:
        return database_error(error)


@app.post("/api/notes")
def create_api_note():
    payload = request.get_json(silent=True) or {}
    if not isinstance(payload, dict):
        return jsonify(error="JSON request body must be an object"), 400
    message = payload.get("message", "")
    if not isinstance(message, str) or not message.strip() or len(message.strip()) > 255:
        return jsonify(error="message must contain 1 to 255 characters"), 400
    try:
        save_note(message.strip())
        return jsonify(message=message.strip()), 201
    except (BotoCoreError, ClientError, pymysql.MySQLError, KeyError, ValueError) as error:
        return database_error(error)


@app.get("/health")
def health():
    try:
        database_ready()
        return jsonify(status="healthy"), 200
    except (BotoCoreError, ClientError, pymysql.MySQLError, KeyError, ValueError) as error:
        return database_error(error)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
