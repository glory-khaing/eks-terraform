####create role for EKS Cluster
data "aws_iam_policy_document" "eksclusterroledoc"{
    statement {
        actions = [ "sts:AssumeRole"]

        principals {
            type        = "Service"
            identifiers = ["eks.amazonaws.com"]
    }
        effect = "Allow"

   }
}
resource "aws_iam_role" "terraformeksclusterole" {
  name               = var.cluster_role
  assume_role_policy = data.aws_iam_policy_document.eksclusterroledoc.json
}

resource "aws_iam_role_policy_attachment" "eksroleattach" {
  role       = aws_iam_role.terraformeksclusterole.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

####Create Log Group for EKS Cluster
resource "aws_cloudwatch_log_group" "Log" {
  name              = "/aws/eks/${var.cluster}/cluster"
  retention_in_days = 7

}


resource "aws_eks_cluster" "terraform_eks" {
  name     = var.cluster
  role_arn = aws_iam_role.terraformeksclusterole.arn

  vpc_config {
    subnet_ids = var.subnet_id
    endpoint_public_access  = true
    endpoint_private_access = true
  }
  enabled_cluster_log_types = ["api", "audit"]
   depends_on = [
    aws_iam_role_policy_attachment.eksroleattach,
    aws_cloudwatch_log_group.Log
  ]
  
}


resource "aws_iam_role" "terraformnodegrouprole" {
  name = var.nodegrouprole

  assume_role_policy = jsonencode({
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
    Version = "2012-10-17"
  })
}

resource "aws_iam_role_policy_attachment" "AmazonEKSWorkerNodePolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.terraformnodegrouprole.name
}

resource "aws_iam_role_policy_attachment" "AmazonEKS_CNI_Policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.terraformnodegrouprole.name
}

resource "aws_iam_role_policy_attachment" "AmazonEC2ContainerRegistryReadOnly" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.terraformnodegrouprole.name
}

resource "aws_security_group" "eks_ng_sg" {
  name        = "eks-nodegroup-sg"
  description = "NodeGroup SG"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  // Ingress rule allowing traffic from the VPC CIDR
  ingress {
    from_port   = 0    # Adjust the source port if needed
    to_port     = 0    # Adjust the destination port if needed
    protocol    = "-1" # Allow all protocols
    cidr_blocks = ["10.200.0.0/16"]
  }
}


resource "aws_eks_node_group" "nodegroup" {
  cluster_name    = aws_eks_cluster.terraform_eks.name
  node_group_name = var.nodegroup_name
  node_role_arn   = aws_iam_role.terraformnodegrouprole.arn
  subnet_ids      = var.subnet_id

  instance_types = ["t2.micro"]
  #ami_type       = "AL2_x86_64"

  scaling_config {
    desired_size = 2
    max_size     = 3
    min_size     = 2
  }

  update_config {
    max_unavailable = 1
  }

  depends_on = [
    aws_iam_role_policy_attachment.AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.AmazonEKS_CNI_Policy,
    aws_iam_role_policy_attachment.AmazonEC2ContainerRegistryReadOnly
  ]
}