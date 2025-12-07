# provider "aws" {
#     region = "ap-northeast-2"
# }# 

# module "infra-for-application" {
#   source = "./infra-for-application"
# }
module "infra-server" {
  source = "./infra/server"
}
module "infra-dbms" {
  source = "./infra/dbms"
}
module "infra-mw-container" {
  source = "./infra/mw_container"
}
module "infra-network" {
  source = "./infra/network"
}