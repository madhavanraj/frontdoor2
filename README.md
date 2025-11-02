# 🍦 Madhav's Premium Ice Cream Portal

A multi-region Azure architecture showcasing premium ice cream shopping and content delivery, deployed across Southeast Asia and East Asia regions.

## 🏗️ Architecture Overview

This project implements a multi-region Azure architecture based on the following diagram:

### Architecture Diagram

![alt text](image.png)

Based on the original architecture design:

```
┌──────────────────┐      ┌───────────────────┐      ┌──────────────────┐
│  User access     │ ──►  │ Azure Traffic     │ ──►  │ Azure Front      │
│  from browser    │      │ Manager           │      │ Door             │
└──────────────────┘      └───────────────────┘      └──────────────────┘
                                   │                          │
                                   │                          │
                            Fallback path                Primary path
                            from Azure                  from Azure
                            Traffic                     Front Door
                            Manager                          │
                                   │                          │
                                   ▼                          ▼
                          ┌─────────────────┐      ┌─────────────────┐
                          │ Portal shopping │      │ Portal content  │
                          │ cart            │      │ CDN             │
                          │ (Southeast Asia)│      │ (East Asia)     │
                          └─────────────────┘      └─────────────────┘
```

### Detailed Architecture Flow

```
🌐 Browser Request
         │
         ▼
┌─────────────────────────┐
│   Azure Traffic Manager │  ◄── Global DNS Load Balancer
│   Priority Routing      │      • Health Monitoring (/health)
└───────────┬─────────────┘      • Automatic Failover
           │                     • 30s Health Check Interval
           ▼
┌─────────────────────────┐
│   Azure Front Door      │  ◄── Global CDN & Application Acceleration
│   Standard SKU          │      • HTTPS Redirect Enforcement
└───────────┬─────────────┘      • Compression & Caching
           │                     • Origin Health Probes
           ▼
    ┌──────────────┬──────────────┐
    │              │              │
    ▼              ▼              ▼
┌─────────┐  ┌─────────┐  ┌─────────────┐
│Shopping │  │Content  │  │  Fallback   │
│Cart App │  │CDN App  │  │  Routing    │
│SE Asia  │  │E Asia   │  │  Direct     │
└─────────┘  └─────────┘  └─────────────┘
    │            │              │
    ▼            ▼              ▼
┌─────────┐  ┌─────────┐  ┌─────────────┐
│8 Premium│  │Video    │  │Health Checks│
│Ice Cream│  │Gallery  │  │& Monitoring │
│Products │  │Recipes  │  │             │
│Node.js  │  │Articles │  │Priority:    │
│18-lts   │  │Node.js  │  │1=FrontDoor  │
│B1 Linux │  │18-lts   │  │2=Shopping   │
│         │  │B1 Linux │  │3=Content    │
└─────────┘  └─────────┘  └─────────────┘
```

### Implementation Summary
```
Users → Azure Traffic Manager → Azure Front Door → App Services
                                  (Global CDN)     ├── Shopping Cart (Southeast Asia)
                                                   └── Content CDN (East Asia)
```

## 📋 Project Structure

```
Frontdoor2/
├── 🏗️ Infrastructure (Terraform)
│   ├── main.tf              # Complete Azure infrastructure
│   ├── variables.tf         # Configurable parameters
│   ├── outputs.tf           # Deployment information
│   └── terraform.tfvars     # Southeast Asia configuration
│
├── 🛒 Shopping Cart App (Southeast Asia)
│   ├── package.json         # Node.js dependencies
│   ├── server.js           # Express.js API server
│   └── index.html          # Premium shopping interface
│
├── 🎬 Content CDN App (East Asia)
│   ├── package.json        # Node.js dependencies
│   ├── server.js          # Content delivery server
│   └── index.html         # Multimedia content portal
│
├── 🚀 Deployment Scripts
│   ├── deploy.ps1          # Full deployment (Infrastructure + Apps)
│   └── deploy-apps-only.ps1 # Apps only (existing infrastructure)
│
└── 📚 Documentation
    └── README.md           # This file
```

## 🎯 Features

### Shopping Cart Application (Southeast Asia)
- **8 Premium Ice Cream Flavors** including Madhav's signature varieties
- **Interactive Shopping Cart** with real-time updates
- **Product Categories**: Premium Vanilla, Rich Chocolate, Fresh Fruit, Gourmet Specialties
- **Advanced Features**: Search, filtering, ratings, nutritional info
- **Performance**: Compression, caching, security middleware
- **Health Monitoring**: Azure Traffic Manager integration

### Content CDN Application (East Asia)
- **Multimedia Gallery**: High-resolution ice cream photography
- **Video Content**: Behind-the-scenes production videos
- **Recipe Collection**: DIY ice cream making tutorials
- **Article Library**: Ingredient stories and company history
- **Content Categories**: 6 specialized content types
- **Search & Discovery**: Advanced content search functionality

## 🌐 Azure Services

| Service | Purpose | Region | Configuration |
|---------|---------|---------|--------------|
| **Traffic Manager** | Global load balancing | Global | Priority routing method |
| **Front Door** | CDN & Application acceleration | Global | Standard_AzureFrontDoor SKU |
| **App Service Plan** | Web app hosting | Southeast Asia | Basic B1 Linux |
| **App Service Plan** | Content hosting | East Asia | Basic B1 Linux |
| **Web App** | Shopping cart | Southeast Asia | Node.js 18-lts runtime |
| **Web App** | Content portal | East Asia | Node.js 18-lts runtime |

## 🚀 Quick Start

### Prerequisites
- Azure CLI installed and configured
- Terraform v1.0+ (for infrastructure deployment)
- Node.js 18+ 
- PowerShell (for deployment scripts)

### Option 1: Full Deployment (Infrastructure + Applications)

```powershell
# Clone the repository and navigate to project directory
cd c:\Clone-Azure\Frontdoor2

# Run full deployment (creates infrastructure + deploys apps)
.\deploy.ps1 -Suffix "madhav" -Location "Southeast Asia"

# Or with custom parameters
.\deploy.ps1 -Suffix "yoursuffix" -Location "Southeast Asia" -ResourceGroupName "your-rg"
```

### Option 2: Applications Only (Existing Infrastructure)

```powershell
# If infrastructure already exists, deploy only applications
.\deploy-apps-only.ps1 -ShoppingCartAppName "app-shopping-cart-madhav" -ContentCdnAppName "app-content-cdn-madhav"
```

### Option 3: Manual Terraform Deployment

```bash
# Initialize and apply Terraform
terraform init
terraform plan -var="name_suffix=madhav" -var="location=Southeast Asia"
terraform apply -var="name_suffix=madhav" -var="location=Southeast Asia"

# Get deployment URLs
terraform output traffic_manager_fqdn
terraform output front_door_endpoint
```

## 🛠️ Local Development

### Shopping Cart App
```bash
cd shopping-cart-app
npm install
npm start
# Visit http://localhost:8080
```

### Content CDN App
```bash
cd content-cdn-app
npm install
npm start
# Visit http://localhost:8080
```

## 📊 API Endpoints

### Shopping Cart API (Southeast Asia)
- `GET /api/health` - Health check for Traffic Manager
- `GET /api/products` - List all ice cream products
- `GET /api/products/:id` - Get specific product details
- `GET /api/categories` - List product categories
- `POST /api/cart/add` - Add item to shopping cart
- `GET /api/cart/:sessionId` - Get cart contents
- `GET /api/search?q=term` - Search products

### Content CDN API (East Asia)
- `GET /api/health` - Health check for Traffic Manager
- `GET /api/content/featured` - Featured content
- `GET /api/content/articles` - Article collection
- `GET /api/content/recipes` - Recipe collection
- `GET /api/content/categories` - Content categories
- `GET /api/content/search?q=term` - Search content
- `GET /api/stats` - Content statistics

## 🎨 Product Catalog

| Product | Price | Category | Rating | Special |
|---------|-------|----------|--------|---------|
| **Madhav's Vanilla Bean Supreme** | $8.99 | Premium Vanilla | ⭐ 4.8 | 🏆 Signature |
| **Double Chocolate Fudge Delight** | $9.49 | Rich Chocolate | ⭐ 4.9 | 🍫 Premium |
| **Tropical Mango Passion** | $8.29 | Fresh Fruit | ⭐ 4.7 | 🥭 Seasonal |
| **Pistachio Rose Garden** | $11.49 | Gourmet Specialties | ⭐ 4.8 | 🌹 Artisan |
| **Salted Caramel Brownie** | $10.99 | Rich Chocolate | ⭐ 4.9 | 🧂 Premium |
| **Strawberry Cheesecake Dream** | $9.79 | Fresh Fruit | ⭐ 4.6 | 🍓 Popular |
| **Matcha White Chocolate** | $10.49 | Gourmet Specialties | ⭐ 4.7 | 🍵 Asian |
| **Classic Mint Chocolate Chip** | $7.79 | Premium Vanilla | ⭐ 4.5 | 🌿 Classic |

## 🎬 Content Categories

- **Behind the Scenes** (12 items) - Exclusive production process videos
- **Product Gallery** (8 items) - High-resolution 4K product photography  
- **DIY Recipes** (15 items) - Home ice cream making tutorials
- **Ingredient Stories** (10 items) - Farm-to-freezer journey
- **Customer Showcase** (25 items) - Real customer experiences
- **Nutritional Guides** (6 items) - Health and wellness information

## 🌏 Multi-Region Strategy

### Southeast Asia (Primary)
- **Purpose**: Shopping cart and e-commerce functionality
- **Target**: High-performance shopping experience
- **Features**: Product catalog, cart management, checkout process
- **Optimization**: Fast database queries, secure transactions

### East Asia (Secondary/CDN)
- **Purpose**: Content delivery and multimedia serving
- **Target**: Rich media consumption and educational content
- **Features**: Video streaming, image galleries, article reading
- **Optimization**: Content caching, media compression, global CDN

## 🔧 Configuration

### Environment Variables
```bash
# Shopping Cart App
NODE_ENV=production
PORT=8080
SESSION_SECRET=your-session-secret

# Content CDN App  
NODE_ENV=production
PORT=8080
CONTENT_CDN_REGION=east-asia
```

### Terraform Variables
```hcl
# terraform.tfvars
name_suffix = "madhav"
location = "Southeast Asia"
secondary_location = "East Asia"
environment = "production"

tags = {
  Project = "Madhav Ice Cream Portal"
  Environment = "Production"
  Region = "Southeast Asia"
  Purpose = "Premium ice cream e-commerce"
}
```

## 🏥 Health Monitoring

Both applications include comprehensive health checks:

### Health Check Response
```json
{
  "success": true,
  "status": "healthy",
  "service": "Madhav Ice Cream Portal",
  "region": "Southeast Asia",
  "timestamp": "2024-12-15T10:30:00Z",
  "uptime": 3600,
  "version": "1.0.0"
}
```

### Azure Traffic Manager Integration
- **Monitoring Interval**: 30 seconds
- **Timeout**: 10 seconds
- **Tolerated Failures**: 3
- **Health Check Path**: `/api/health`

## 📈 Performance Features

### Security
- **Helmet.js**: Security headers and XSS protection
- **CORS**: Cross-origin resource sharing configuration
- **Rate Limiting**: API endpoint protection
- **Content Security Policy**: XSS and injection prevention

### Performance
- **Compression**: Gzip compression for all responses
- **Caching**: Static asset caching and CDN integration
- **Image Optimization**: Responsive images and lazy loading
- **Code Splitting**: Optimized JavaScript delivery

### Monitoring
- **Health Checks**: Automated endpoint monitoring
- **Performance Metrics**: Response times and throughput
- **Error Tracking**: Comprehensive error logging
- **Usage Analytics**: Traffic and user behavior insights

## 🚨 Troubleshooting

### Common Issues

**Deployment Fails**
```powershell
# Check Azure CLI login
az account show

# Verify resource group exists
az group show --name "rg-madhav-icecream-southeast-asia"

# Check app service status
az webapp show --name "app-shopping-cart-madhav" --resource-group "rg-madhav-icecream-southeast-asia"
```

**Health Check Fails**
```bash
# Test health endpoint directly
curl https://app-shopping-cart-madhav.azurewebsites.net/api/health

# Check application logs
az webapp log tail --name "app-shopping-cart-madhav" --resource-group "rg-madhav-icecream-southeast-asia"
```

**Performance Issues**
- Check Azure Monitor metrics
- Verify Front Door caching configuration
- Review Traffic Manager routing policies
- Monitor database query performance

## 📝 Deployment Logs

The deployment script provides detailed logging:
- ✅ Prerequisites validation
- 🏗️ Infrastructure provisioning status
- 📦 Application packaging progress
- 🚀 Deployment execution results
- 🏥 Health check validation
- 📊 Final architecture summary

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙋‍♂️ Support

For support and questions:
- **Documentation**: This README and inline code comments
- **Architecture**: Review the Terraform configuration files
- **APIs**: Check the `/api/health` endpoints for service status
- **Logs**: Use Azure CLI to view application logs

## 🎉 Acknowledgments

- **Azure Architecture**: Multi-region design with Traffic Manager and Front Door
- **Southeast Asia**: Primary shopping experience hosting
- **East Asia**: Content delivery and multimedia serving
- **Premium Ice Cream**: 8 signature flavors with detailed product information
- **Global CDN**: Optimized content delivery worldwide

---

**🍦 Built with love in Southeast Asia • Powered by Azure • Delivered globally**

*Last updated: December 2024*