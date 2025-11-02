# Ice Cream Portal - Multi-Region Azure Architecture
# Based on the architecture diagram: User -> Traffic Manager -> Front Door -> App Services
# Location: Southeast Asia, Suffix: madhav

terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~>3.1"
    }
  }
}

# Configure the Microsoft Azure Provider
provider "azurerm" {
  features {}
}

# Generate random ID for unique resource names
resource "random_id" "unique_id" {
  byte_length = 4
}

# Create Resource Group
resource "azurerm_resource_group" "main" {
  name     = "rg-frontdoor-architecture-${var.name_suffix}"
  location = var.location

  tags = var.common_tags
}

# Create Traffic Manager Profile (Entry point from browser)
resource "azurerm_traffic_manager_profile" "main" {
  name                   = "tm-ice-cream-portal-${var.name_suffix}-${random_id.unique_id.hex}"
  resource_group_name    = azurerm_resource_group.main.name
  traffic_routing_method = "Priority"

  dns_config {
    relative_name = "ice-cream-portal-${var.name_suffix}-${random_id.unique_id.hex}"
    ttl          = 60
  }

  monitor_config {
    protocol                     = "HTTPS"
    port                        = 443
    path                        = "/health"
    interval_in_seconds         = 30
    timeout_in_seconds          = 10
    tolerated_number_of_failures = 3
  }

  tags = var.common_tags
}

# Azure Front Door Profile (Global CDN and acceleration)
resource "azurerm_cdn_frontdoor_profile" "main" {
  name                = "fd-ice-cream-portal-${var.name_suffix}-${random_id.unique_id.hex}"
  resource_group_name = azurerm_resource_group.main.name
  sku_name            = "Standard_AzureFrontDoor"

  tags = var.common_tags
}

# Front Door Endpoint
resource "azurerm_cdn_frontdoor_endpoint" "main" {
  name                     = "ice-cream-endpoint-${var.name_suffix}"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.main.id
  enabled                  = true

  tags = var.common_tags
}

# Front Door Origin Group
resource "azurerm_cdn_frontdoor_origin_group" "main" {
  name                     = "ice-cream-origins"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.main.id
  session_affinity_enabled = false

  load_balancing {
    sample_size                 = 4
    successful_samples_required = 3
    additional_latency_in_milliseconds = 50
  }

  health_probe {
    path                = "/health"
    request_type        = "HEAD"
    protocol            = "Https"
    interval_in_seconds = 100
  }
}

# App Service Plan for Shopping Cart Portal (Southeast Asia)
resource "azurerm_service_plan" "shopping_cart" {
  name                = "asp-shopping-cart-${var.name_suffix}-${random_id.unique_id.hex}"
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  os_type             = "Linux"
  sku_name            = var.app_service_sku

  tags = var.common_tags
}

# App Service Plan for Content CDN Portal (Secondary region for fallback)
resource "azurerm_service_plan" "content_cdn" {
  name                = "asp-content-cdn-${var.name_suffix}-${random_id.unique_id.hex}"
  resource_group_name = azurerm_resource_group.main.name
  location            = var.secondary_location
  os_type             = "Linux"
  sku_name            = var.app_service_sku

  tags = var.common_tags
}

# Linux Web App for Shopping Cart Portal (Primary - Southeast Asia)
resource "azurerm_linux_web_app" "shopping_cart" {
  name                = "app-shopping-cart-${var.name_suffix}-${random_id.unique_id.hex}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_service_plan.shopping_cart.location
  service_plan_id     = azurerm_service_plan.shopping_cart.id

  site_config {
    always_on                         = true
    ftps_state                       = "Disabled"
    http2_enabled                    = true
    minimum_tls_version              = "1.2"
    
    application_stack {
      node_version = var.node_version
    }

    cors {
      allowed_origins = ["*"]
      support_credentials = false
    }
  }

  app_settings = {
    "WEBSITE_NODE_DEFAULT_VERSION" = var.node_version
    "PORT"                         = "8000"
    "WEBSITE_RUN_FROM_PACKAGE"     = "1"
    "WEBSITE_ENABLE_SYNC_UPDATE_SITE" = "true"
    "NODE_ENV"                     = "production"
    "APP_REGION"                   = "Southeast Asia"
    "APP_TYPE"                     = "Shopping Cart"
  }

  https_only = true

  tags = var.common_tags
}

# Linux Web App for Content CDN Portal (Secondary - East Asia for fallback)
resource "azurerm_linux_web_app" "content_cdn" {
  name                = "app-content-cdn-${var.name_suffix}-${random_id.unique_id.hex}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_service_plan.content_cdn.location
  service_plan_id     = azurerm_service_plan.content_cdn.id

  site_config {
    always_on                         = true
    ftps_state                       = "Disabled"
    http2_enabled                    = true
    minimum_tls_version              = "1.2"
    
    application_stack {
      node_version = var.node_version
    }

    cors {
      allowed_origins = ["*"]
      support_credentials = false
    }
  }

  app_settings = {
    "WEBSITE_NODE_DEFAULT_VERSION" = var.node_version
    "PORT"                         = "8000"
    "WEBSITE_RUN_FROM_PACKAGE"     = "1"
    "WEBSITE_ENABLE_SYNC_UPDATE_SITE" = "true"
    "NODE_ENV"                     = "production"
    "APP_REGION"                   = "East Asia"
    "APP_TYPE"                     = "Content CDN"
  }

  https_only = true

  tags = var.common_tags
}

# Front Door Origin for Shopping Cart (Primary path)
resource "azurerm_cdn_frontdoor_origin" "shopping_cart" {
  name                          = "shopping-cart-origin"
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.main.id
  enabled                       = true

  certificate_name_check_enabled = true
  host_name                      = azurerm_linux_web_app.shopping_cart.default_hostname
  http_port                      = 80
  https_port                     = 443
  origin_host_header             = azurerm_linux_web_app.shopping_cart.default_hostname
  priority                       = 1
  weight                         = 1000
}

# Front Door Origin for Content CDN (Fallback path)
resource "azurerm_cdn_frontdoor_origin" "content_cdn" {
  name                          = "content-cdn-origin"
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.main.id
  enabled                       = true

  certificate_name_check_enabled = true
  host_name                      = azurerm_linux_web_app.content_cdn.default_hostname
  http_port                      = 80
  https_port                     = 443
  origin_host_header             = azurerm_linux_web_app.content_cdn.default_hostname  
  priority                       = 2
  weight                         = 500
}

# Front Door Route (Routes traffic from Front Door to origins)
resource "azurerm_cdn_frontdoor_route" "main" {
  name                          = "ice-cream-route"
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.main.id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.main.id
  cdn_frontdoor_origin_ids      = [
    azurerm_cdn_frontdoor_origin.shopping_cart.id,
    azurerm_cdn_frontdoor_origin.content_cdn.id
  ]
  enabled                       = true

  forwarding_protocol    = "HttpsOnly"
  https_redirect_enabled = true
  patterns_to_match      = ["/*"]
  supported_protocols    = ["Http", "Https"]

  cache {
    query_string_caching_behavior = "IgnoreQueryString"
    compression_enabled          = true
  }
}

# Traffic Manager Endpoint for Front Door (Primary routing)
resource "azurerm_traffic_manager_external_endpoint" "frontdoor" {
  name       = "frontdoor-endpoint"
  profile_id = azurerm_traffic_manager_profile.main.id
  target     = azurerm_cdn_frontdoor_endpoint.main.host_name
  priority   = 1
  weight     = 100
}

# Traffic Manager Endpoint for Shopping Cart (Fallback from Traffic Manager)
resource "azurerm_traffic_manager_azure_endpoint" "shopping_cart" {
  name               = "shopping-cart-fallback"
  profile_id         = azurerm_traffic_manager_profile.main.id
  target_resource_id = azurerm_linux_web_app.shopping_cart.id
  priority           = 2
  weight             = 100
}

# Traffic Manager Endpoint for Content CDN (Additional fallback)
resource "azurerm_traffic_manager_azure_endpoint" "content_cdn" {
  name               = "content-cdn-fallback"
  profile_id         = azurerm_traffic_manager_profile.main.id
  target_resource_id = azurerm_linux_web_app.content_cdn.id
  priority           = 3
  weight             = 100
}