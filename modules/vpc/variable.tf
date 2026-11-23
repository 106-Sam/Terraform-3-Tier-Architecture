variable "vpc_cidr" {}
variable "PubSubnet" {
    type = list(string)
}
variable "AZone" {
    type = list(string)
}
variable "webcidr"{
    type = list(string)
}
variable "appcidr"{
    type = list(string)
}
variable "dbcidr"{
    type = list(string)
}
variable "anywhere_cidr" {}