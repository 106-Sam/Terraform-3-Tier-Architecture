variable "ami_id" {}
variable "web-sg" {}
variable "pub-sb-ids"{
    type = list(string)
}
variable "web-sb-ids" {
    type = list(string)
}