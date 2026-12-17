output "portal_url" {
  description = "URL for the Week 12 status portal."
  value       = "http://localhost:${var.web_port}"
}

output "adminer_url" {
  description = "URL for the Adminer database UI."
  value       = "http://localhost:${var.adminer_port}"
}

output "db_container_name" {
  description = "Use this as the Server field when logging in to Adminer."
  value       = docker_container.db.name
}

output "postgres_volume" {
  description = "Named Docker volume that holds the PostgreSQL data."
  value       = docker_volume.postgres_data.name
}
