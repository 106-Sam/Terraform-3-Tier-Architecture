variable "vpc_cidr" {}
variable "PubSubnet" {
  type = list(string)
  validation {
    condition     = length(var.PubSubnet) == 2
    error_message = "Provide exactly two public subnet CIDRs, one per availability zone."
  }
}
variable "AZone" {
  type = list(string)
  validation {
    condition     = length(var.AZone) == 2
    error_message = "Exactly two availability zones are required."
  }
}
variable "webcidr" {
  type = list(string)
  validation {
    condition     = length(var.webcidr) == 2
    error_message = "Provide exactly two web subnet CIDRs, one per availability zone."
  }
}
variable "appcidr" {
  type = list(string)
  validation {
    condition     = length(var.appcidr) == 2
    error_message = "Provide exactly two application subnet CIDRs, one per availability zone."
  }
}
variable "dbcidr" {
  type = list(string)
  validation {
    condition     = length(var.dbcidr) == 2
    error_message = "Provide exactly two database subnet CIDRs, one per availability zone."
  }
}
variable "anywhere_cidr" {}