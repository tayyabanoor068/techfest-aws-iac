output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer"
  value       = aws_lb.techfest_alb.dns_name
}

output "web_1_public_ip" {
  description = "Public IP of EC2 Web Server 1"
  value       = aws_instance.web_1.public_ip
}

output "web_2_public_ip" {
  description = "Public IP of EC2 Web Server 2"
  value       = aws_instance.web_2.public_ip
}
