output "bastion_public_ip" {
  description = "IP publique du Bastion"
  value       = aws_instance.bastion.public_ip
}

output "app_server_private_ip" {
  description = "IP privee du serveur applicatif"
  value       = aws_instance.app_server.private_ip
}
