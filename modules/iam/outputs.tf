output "iam_instance_profile_name" {
  description = "Nome do Instance Profile para associar à EC2 (com tempo de propagação garantido)"
  value       = aws_iam_instance_profile.ec2_profile.name
  depends_on  = [time_sleep.wait_30_seconds]
}

output "iam_role_name" {
  description = "Nome da Role IAM associada à EC2"
  value       = aws_iam_role.ec2_role.name
}

output "iam_role_arn" {
  description = "ARN da Role IAM associada à EC2"
  value       = aws_iam_role.ec2_role.arn
}

