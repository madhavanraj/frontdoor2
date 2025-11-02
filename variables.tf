# Variables for Ice Cream Portal - Southeast Asia Deployment
# Customized for Madhav with ice cream shopping portal

variable "name_suffix" {
  description = "Suffix to append to resource names for uniqueness and personalization"
  type        = string
  default     = "madhav"
  
  validation {
    condition     = length(var.name_suffix) >= 2 && length(var.name_suffix) <= 10
    error_message = "Name suffix must be between 2 and 10 characters."
  }
}

variable "location" {
  description = "Primary Azure region for the ice cream portal deployment"
  type        = string
  default     = "Southeast Asia"
  
  validation {
    condition = contains([
      "Southeast Asia", "East Asia", "Australia East", "Japan East", 
      "Korea Central", "West Europe", "North Europe", "East US", "West US 2"
    ], var.location)
    error_message = "Location must be a valid Azure region."
  }
}

variable "secondary_location" {
  description = "Secondary Azure region for failover and content CDN"
  type        = string
  default     = "East Asia"
  
  validation {
    condition = contains([
      "Southeast Asia", "East Asia", "Australia East", "Japan East", 
      "Korea Central", "West Europe", "North Europe", "East US", "West US 2"
    ], var.secondary_location)
    error_message = "Secondary location must be a valid Azure region."
  }
}

variable "app_service_sku" {
  description = "SKU for App Service Plans hosting the ice cream portal"
  type        = string
  default     = "B1"
  
  validation {
    condition = contains([
      "F1", "D1", "B1", "B2", "B3", 
      "S1", "S2", "S3", 
      "P1", "P2", "P3", "P1v2", "P2v2", "P3v2"
    ], var.app_service_sku)
    error_message = "App Service SKU must be a valid Azure App Service plan SKU."
  }
}

variable "node_version" {
  description = "Node.js version for the ice cream portal web applications"
  type        = string
  default     = "18-lts"
  
  validation {
    condition = contains([
      "16-lts", "18-lts", "20-lts"
    ], var.node_version)
    error_message = "Node.js version must be a supported LTS version (16-lts, 18-lts, or 20-lts)."
  }
}

variable "traffic_routing_method" {
  description = "Traffic Manager routing method for global load balancing"
  type        = string
  default     = "Priority"
  
  validation {
    condition = contains([
      "Priority", "Weighted", "Performance", "Geographic"
    ], var.traffic_routing_method)
    error_message = "Traffic routing method must be Priority, Weighted, Performance, or Geographic."
  }
}

variable "enable_front_door" {
  description = "Whether to create and configure Azure Front Door for global CDN"
  type        = bool
  default     = true
}

variable "enable_https_only" {
  description = "Force HTTPS redirect for all web applications"
  type        = bool
  default     = true
}

variable "common_tags" {
  description = "Common tags to apply to all resources in the ice cream portal"
  type        = map(string)
  default = {
    Environment   = "Production"
    Project       = "Ice-Cream-Portal"
    Owner         = "Madhav" 
    Application   = "Multi-Region-Shopping-Portal"
    CreatedBy     = "Terraform"
    Region        = "Southeast-Asia"
    Purpose       = "Ice-Cream-Shopping-Experience"
    Architecture  = "Traffic-Manager-FrontDoor-AppService"
    CostCenter    = "Ice-Cream-Business"
    Compliance    = "Food-Safety-Standards"
  }
}

variable "ice_cream_categories" {
  description = "Available ice cream categories for the shopping portal"
  type        = list(string)
  default = [
    "Premium Vanilla",
    "Rich Chocolate", 
    "Fresh Fruit",
    "Cool Mint",
    "Gourmet Specialties",
    "Seasonal Delights"
  ]
}

variable "max_ice_cream_flavors" {
  description = "Maximum number of ice cream flavors to display in the portal"
  type        = number
  default     = 12
  
  validation {
    condition     = var.max_ice_cream_flavors >= 6 && var.max_ice_cream_flavors <= 50
    error_message = "Maximum ice cream flavors must be between 6 and 50."
  }
}

variable "app_service_always_on" {
  description = "Keep the ice cream portal applications always running"
  type        = bool
  default     = true
}

variable "front_door_sku" {
  description = "Azure Front Door SKU for the ice cream portal CDN"
  type        = string  
  default     = "Standard_AzureFrontDoor"
  
  validation {
    condition = contains([
      "Standard_AzureFrontDoor", "Premium_AzureFrontDoor"
    ], var.front_door_sku)
    error_message = "Front Door SKU must be Standard_AzureFrontDoor or Premium_AzureFrontDoor."
  }
}