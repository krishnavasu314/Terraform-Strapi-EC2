output "ec2_public_ip" {
  value = module.ec2_strapi.public_ip
}

output "ssh_command" {
  value = "ssh -i terraform/.secrets/${var.project_name}.pem ubuntu@${module.ec2_strapi.public_ip}"
}

output "strapi_url" {
  value = "http://${module.ec2_strapi.public_ip}:1337/admin"
}
