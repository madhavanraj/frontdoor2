# Outputs for Ice Cream Portal - Multi-Region Azure Architecture
# Provides all necessary URLs and information for accessing the deployed portal

output "resource_group_name" {
  description = "Name of the created resource group"
  value       = azurerm_resource_group.main.name
}

output "resource_group_location" {
  description = "Primary location of the resource group"
  value       = azurerm_resource_group.main.location
}

# Traffic Manager Outputs (Primary entry point)
output "traffic_manager_fqdn" {
  description = "Fully Qualified Domain Name of the Traffic Manager Profile"
  value       = azurerm_traffic_manager_profile.main.fqdn
}

output "traffic_manager_url" {
  description = "Primary URL for the Ice Cream Portal via Traffic Manager"
  value       = "https://${azurerm_traffic_manager_profile.main.fqdn}"
}

# Azure Front Door Outputs
output "front_door_endpoint_hostname" {
  description = "Azure Front Door endpoint hostname for global CDN access"
  value       = azurerm_cdn_frontdoor_endpoint.main.host_name
}

output "front_door_url" {
  description = "Azure Front Door URL for high-performance global access"
  value       = "https://${azurerm_cdn_frontdoor_endpoint.main.host_name}"
}

# Shopping Cart App Outputs (Southeast Asia)
output "shopping_cart_app_name" {
  description = "Name of the Shopping Cart Web App"
  value       = azurerm_linux_web_app.shopping_cart.name
}

output "shopping_cart_app_url" {
  description = "Direct URL to the Ice Cream Shopping Cart Portal"
  value       = "https://${azurerm_linux_web_app.shopping_cart.default_hostname}"
}

output "shopping_cart_app_hostname" {
  description = "Default hostname of the Shopping Cart App"
  value       = azurerm_linux_web_app.shopping_cart.default_hostname
}

output "shopping_cart_location" {
  description = "Geographic location of the Shopping Cart App"
  value       = azurerm_linux_web_app.shopping_cart.location
}

# Content CDN App Outputs (East Asia)  
output "content_cdn_app_name" {
  description = "Name of the Content CDN Web App"
  value       = azurerm_linux_web_app.content_cdn.name
}

output "content_cdn_app_url" {
  description = "Direct URL to the Ice Cream Content CDN Portal"
  value       = "https://${azurerm_linux_web_app.content_cdn.default_hostname}"
}

output "content_cdn_app_hostname" {
  description = "Default hostname of the Content CDN App"
  value       = azurerm_linux_web_app.content_cdn.default_hostname
}

output "content_cdn_location" {
  description = "Geographic location of the Content CDN App"
  value       = azurerm_linux_web_app.content_cdn.location
}

# App Service Plan Outputs
output "shopping_cart_service_plan_name" {
  description = "Name of the Shopping Cart App Service Plan"
  value       = azurerm_service_plan.shopping_cart.name
}

output "content_cdn_service_plan_name" {
  description = "Name of the Content CDN App Service Plan"
  value       = azurerm_service_plan.content_cdn.name
}

# Architecture Summary
output "ice_cream_portal_architecture" {
  description = "Complete architecture information for the Ice Cream Portal"
  value = {
    primary_entry_point    = "https://${azurerm_traffic_manager_profile.main.fqdn}"
    global_cdn_endpoint    = "https://${azurerm_cdn_frontdoor_endpoint.main.host_name}"
    shopping_cart_portal   = "https://${azurerm_linux_web_app.shopping_cart.default_hostname}"
    content_cdn_portal     = "https://${azurerm_linux_web_app.content_cdn.default_hostname}"
    primary_region         = var.location
    secondary_region       = var.secondary_location
    traffic_routing        = "Traffic Manager -> Front Door -> App Services"
    deployment_suffix      = var.name_suffix
    architecture_pattern   = "Multi-Region with Global Load Balancing"
  }
}

# Deployment Information
output "deployment_summary" {
  description = "Summary of all deployed resources and their purposes"
  value = {
    resource_group      = azurerm_resource_group.main.name
    traffic_manager     = azurerm_traffic_manager_profile.main.name
    front_door_profile  = azurerm_cdn_frontdoor_profile.main.name
    shopping_cart_app   = azurerm_linux_web_app.shopping_cart.name
    content_cdn_app     = azurerm_linux_web_app.content_cdn.name
    primary_region      = var.location
    secondary_region    = var.secondary_location
    node_version        = var.node_version
    app_service_sku     = var.app_service_sku
    deployment_name     = "Ice Cream Portal - ${var.name_suffix}"
    total_components    = "6 main components (RG, TM, FD, 2 ASP, 2 Apps)"
  }
}

# Access Information for Users
output "ice_cream_portal_access" {
  description = "How to access the Ice Cream Portal - all available URLs"
  value = {
    recommended_url      = "https://${azurerm_traffic_manager_profile.main.fqdn}"
    fast_global_url      = "https://${azurerm_cdn_frontdoor_endpoint.main.host_name}"
    direct_shopping_url  = "https://${azurerm_linux_web_app.shopping_cart.default_hostname}"
    direct_content_url   = "https://${azurerm_linux_web_app.content_cdn.default_hostname}"
    health_check_urls = {
      shopping_cart = "https://${azurerm_linux_web_app.shopping_cart.default_hostname}/health"
      content_cdn   = "https://${azurerm_linux_web_app.content_cdn.default_hostname}/health"
    }
    api_endpoints = {
      products = "https://${azurerm_linux_web_app.shopping_cart.default_hostname}/api/products"
      gallery  = "https://${azurerm_linux_web_app.content_cdn.default_hostname}/api/gallery"
    }
  }
}

# Technical Details
output "technical_configuration" {
  description = "Technical configuration details for the Ice Cream Portal"
  value = {
    https_only_enabled     = var.enable_https_only
    front_door_enabled     = var.enable_front_door
    node_version           = var.node_version
    app_service_sku        = var.app_service_sku
    traffic_routing_method = var.traffic_routing_method
    regions_deployed       = "${var.location}, ${var.secondary_location}"
    unique_deployment_id   = random_id.unique_id.hex
    name_suffix           = var.name_suffix
  }
}

# Cost and Resource Information
output "resource_information" {
  description = "Information about deployed resources for cost tracking and management"
  value = {
    resource_group_id        = azurerm_resource_group.main.id
    traffic_manager_id       = azurerm_traffic_manager_profile.main.id
    front_door_profile_id    = azurerm_cdn_frontdoor_profile.main.id
    shopping_cart_app_id     = azurerm_linux_web_app.shopping_cart.id
    content_cdn_app_id       = azurerm_linux_web_app.content_cdn.id
    shopping_cart_plan_id    = azurerm_service_plan.shopping_cart.id
    content_cdn_plan_id      = azurerm_service_plan.content_cdn.id
    deployment_tags          = var.common_tags
  }
}