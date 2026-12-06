variable "ami_id" {}
variable "aws_region" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "alb-sg" {}
variable "pub-sb-ids" {
  type = list(string)
}
variable "web-sg" {}
variable "web-sb-ids" {
  type = list(string)
}
variable "app-sg" {}
variable "app-sb-ids" {
  type = list(string)
}
variable "db-sg" {}
variable "db-sb-ids" {
  type = list(string)
}