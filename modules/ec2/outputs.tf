output "instance_id" {
  description = "ID da instância EC2"
  value       = module.ec2_instance.id
}

output "public_ip" {
  description = "IP Público da instância EC2 (EIP fixo se habilitado, ou dinâmico)"
  value       = var.enable_eip ? aws_eip.finance_eip[0].public_ip : module.ec2_instance.public_ip
}

output "private_ip" {
  description = "IP Privado da instância EC2"
  value       = module.ec2_instance.private_ip
}

