variable "anywhere_cidr"{
    type = string
}
variable "vpc_id"{
    type = string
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