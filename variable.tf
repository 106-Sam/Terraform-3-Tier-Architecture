variable "aws_region" {}
variable "aws_profile" {}
variable "vpc-cidr" {}
variable "s3_bucket" {}
variable "PubSubnet" {
    type = list(string)
}
variable "AZone" {
    type = list(string)
}
variable "webcidr" {
    type = list(string)
}
variable "appcidr"{
    type = list(string)
}
variable "dbcidr"{
    type = list(string)
}
variable "anywhere_cidr" {}
variable "ami_id" {}