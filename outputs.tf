output "server_public_ip" {
  description = "Public IP of EC2 server"
  value       = aws_instance.web_server.public_ip
}

output "website_url" {
  description = "Website address"
  value       = "http://${aws_instance.web_server.public_ip}"
}