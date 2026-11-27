output "cluster_name" {
  value = aws_eks_cluster.lab.name
}

output "region" {
  value = var.region
}
