output "host" {
  value = local.host
}

output "url" {
  value = "https://${local.host}"
}

output "instance_id" {
  value = aws_instance.host.id
}

output "ecr_registry" {
  value = local.registry
}

output "bucket" {
  value = aws_s3_bucket.files.bucket
}

output "ssm_shell" {
  value = "aws ssm start-session --target ${aws_instance.host.id} --region ${var.region}"
}
