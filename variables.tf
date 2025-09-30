variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "repository_name" {
  type    = string
  default = "ecs-webapp-repo"
}

variable "cluster_name" {
  type    = string
  default = "ecs-webapp-cluster"
}

variable "desired_count" {
  type    = number
  default = 1
}
