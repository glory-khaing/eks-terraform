output "cluster_name" {
  value = aws_eks_cluster.terraform_eks.name
}

output "cluster_endpoint" {
  value = aws_eks_cluster.terraform_eks.endpoint
}

output "cluster_id" {
  value = aws_eks_cluster.terraform_eks.id
}