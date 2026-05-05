module "network" {
  source = "./network"
  vpc_cidr_block   = "10.200.0.0/16"
  vpc_name = "hmkdev_terraform_vpc"
  subnet_name = "terraform_subnet"
  my_terraform_igw_name = "hmkdev_terraform_igw"
  natgw_name = "terraform_nat_gw"
  publicrt_name = "public-subnet-routetable"
  privatert_name = "private-subnet-routetable"
}

module "eks" {
  source = "./eks"
  vpc_id = module.network.vpcid
  cluster        = "hmkdev-eks-terraform"
  cluster_role   = "eks-cluster-role-terraform"
  nodegroup_name = "eks-nodegroup"
  nodegrouprole  = "eks-nodegrouprole"
  subnet_id = module.network.private_subnet_ids
}
