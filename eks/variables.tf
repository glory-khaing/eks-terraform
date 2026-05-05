variable "vpc_id" {
  type = string
}

variable "cluster" {
  type = string
}

variable "cluster_role" {
  type = string
}

variable "nodegroup_name" {
  type = string
}

variable "nodegrouprole" {
  type = string
}

variable "image_id" {
  default = "ami-03e23a87450b65136"
}

variable "instance_type" {
  default = "t2.micro"
}

variable "subnet_id" {
  type = list(string)
}
