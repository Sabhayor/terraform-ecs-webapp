variable "cluster_name" { type = string }
variable "ecr_repository_url" { type = string }
variable "vpc_id" { type = string }
variable "subnet_ids" { type = list(string) }
variable "security_group_id" { type = string }
variable "desired_count" {
  type    = number
  default = 1
}
