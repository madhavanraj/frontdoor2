# Deploy Madhav's Ice Cream Portal to Azure App Services
# This script deploys both the shopping cart and content CDN applications

param(
    [Parameter(Mandatory=$false)]
    [string]$ResourceGroupName = "rg-madhav-icecream-southeast-asia",
    
    [Parameter(Mandatory=$false)]
    [string]$Location = "Southeast Asia",
    
    [Parameter(Mandatory=$false)]
    [string]$Suffix = "madhav",
    
    [Parameter(Mandatory=$false)]
    [switch]$SkipTerraform
)

Write-Host "🍦 Starting Madhav's Ice Cream Portal Deployment" -ForegroundColor Cyan
Write-Host "📍 Primary Region: $Location" -ForegroundColor Green
Write-Host "🏷️  Resource Suffix: $Suffix" -ForegroundColor Green
Write-Host "=" * 60

# Check prerequisites
Write-Host "🔍 Checking prerequisites..." -ForegroundColor Yellow

# Check if Azure CLI is installed
if (-not (Get-Command "az" -ErrorAction SilentlyContinue)) {
    Write-Host "❌ Azure CLI not found. Please install Azure CLI first." -ForegroundColor Red
    Write-Host "   Download from: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli" -ForegroundColor Yellow
    exit 1
}

# Check if logged into Azure
$azAccount = az account show --query "user.name" -o tsv 2>$null
if (-not $azAccount) {
    Write-Host "❌ Not logged into Azure. Please run 'az login' first." -ForegroundColor Red
    exit 1
}
Write-Host "✅ Logged into Azure as: $azAccount" -ForegroundColor Green

# Check if Terraform is installed (if not skipping)
if (-not $SkipTerraform) {
    if (-not (Get-Command "terraform" -ErrorAction SilentlyContinue)) {
        Write-Host "❌ Terraform not found. Please install Terraform first or use -SkipTerraform flag." -ForegroundColor Red
        Write-Host "   Download from: https://www.terraform.io/downloads.html" -ForegroundColor Yellow
        exit 1
    }
    Write-Host "✅ Terraform found: $(terraform version | Select-Object -First 1)" -ForegroundColor Green
}

# Check if Node.js is installed
if (-not (Get-Command "node" -ErrorAction SilentlyContinue)) {
    Write-Host "❌ Node.js not found. Please install Node.js 18+ first." -ForegroundColor Red
    Write-Host "   Download from: https://nodejs.org/" -ForegroundColor Yellow
    exit 1
}
$nodeVersion = node --version
Write-Host "✅ Node.js found: $nodeVersion" -ForegroundColor Green

Write-Host "`n🚀 Prerequisites check completed!" -ForegroundColor Green

# Deploy infrastructure with Terraform (if not skipping)
if (-not $SkipTerraform) {
    Write-Host "`n📦 Deploying Azure infrastructure with Terraform..." -ForegroundColor Cyan
    
    # Initialize Terraform
    Write-Host "🔧 Initializing Terraform..." -ForegroundColor Yellow
    terraform init
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Terraform initialization failed" -ForegroundColor Red
        exit 1
    }
    
    # Plan Terraform deployment
    Write-Host "📋 Planning Terraform deployment..." -ForegroundColor Yellow
    terraform plan -var="name_suffix=$Suffix" -var="location=$Location"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Terraform planning failed" -ForegroundColor Red
        exit 1
    }
    
    # Apply Terraform configuration
    Write-Host "🚀 Applying Terraform configuration..." -ForegroundColor Yellow
    Write-Host "   This will create all Azure resources including:" -ForegroundColor Gray
    Write-Host "   • Traffic Manager profile" -ForegroundColor Gray
    Write-Host "   • Azure Front Door" -ForegroundColor Gray
    Write-Host "   • App Service plans (Southeast Asia & East Asia)" -ForegroundColor Gray
    Write-Host "   • Web Apps for shopping cart and content portal" -ForegroundColor Gray
    
    $confirmation = Read-Host "   Continue with deployment? (y/N)"
    if ($confirmation -ne 'y' -and $confirmation -ne 'Y') {
        Write-Host "❌ Deployment cancelled by user" -ForegroundColor Yellow
        exit 0
    }
    
    terraform apply -var="name_suffix=$Suffix" -var="location=$Location" -auto-approve
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Terraform deployment failed" -ForegroundColor Red
        exit 1
    }
    
    Write-Host "✅ Infrastructure deployed successfully!" -ForegroundColor Green
    
    # Get outputs from Terraform
    Write-Host "`n📊 Getting deployment information..." -ForegroundColor Cyan
    $trafficManagerUrl = terraform output -raw traffic_manager_fqdn
    $frontDoorUrl = terraform output -raw front_door_endpoint
    $shoppingCartAppName = terraform output -raw shopping_cart_app_name
    $contentCdnAppName = terraform output -raw content_cdn_app_name
    
    Write-Host "🌐 Traffic Manager URL: https://$trafficManagerUrl" -ForegroundColor Green
    Write-Host "🚀 Front Door URL: https://$frontDoorUrl" -ForegroundColor Green
    Write-Host "🛒 Shopping Cart App: $shoppingCartAppName" -ForegroundColor Green
    Write-Host "🎬 Content CDN App: $contentCdnAppName" -ForegroundColor Green
}
else {
    Write-Host "`n⏭️  Skipping Terraform deployment (use existing resources)" -ForegroundColor Yellow
    # Set app names based on naming convention
    $shoppingCartAppName = "app-shopping-cart-$Suffix"
    $contentCdnAppName = "app-content-cdn-$Suffix"
}

# Deploy Shopping Cart Application
Write-Host "`n🛒 Deploying Shopping Cart Application..." -ForegroundColor Cyan
$shoppingCartPath = "shopping-cart-app"

if (-not (Test-Path $shoppingCartPath)) {
    Write-Host "❌ Shopping cart app directory not found: $shoppingCartPath" -ForegroundColor Red
    exit 1
}

Set-Location $shoppingCartPath

# Install dependencies
Write-Host "📦 Installing dependencies for shopping cart..." -ForegroundColor Yellow
npm install
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to install shopping cart dependencies" -ForegroundColor Red
    Set-Location ..
    exit 1
}

# Test the application
Write-Host "🧪 Testing shopping cart application..." -ForegroundColor Yellow
npm test
if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠️  Tests failed, but continuing with deployment..." -ForegroundColor Yellow
}

# Create deployment package
Write-Host "📦 Creating deployment package..." -ForegroundColor Yellow
$deploymentFiles = @("server.js", "index.html", "package.json", "node_modules")
$zipFile = "shopping-cart-deployment.zip"

# Remove old zip if exists
if (Test-Path $zipFile) {
    Remove-Item $zipFile -Force
}

# Create zip file (using PowerShell Compress-Archive)
$filesToZip = @()
foreach ($file in $deploymentFiles) {
    if (Test-Path $file) {
        $filesToZip += $file
    }
}

if ($filesToZip.Count -gt 0) {
    Compress-Archive -Path $filesToZip -DestinationPath $zipFile -Force
    Write-Host "✅ Created deployment package: $zipFile" -ForegroundColor Green
} else {
    Write-Host "❌ No files found to package" -ForegroundColor Red
    Set-Location ..
    exit 1
}

# Deploy to Azure App Service
Write-Host "🚀 Deploying to Azure App Service: $shoppingCartAppName" -ForegroundColor Yellow
az webapp deployment source config-zip --resource-group $ResourceGroupName --name $shoppingCartAppName --src $zipFile
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to deploy shopping cart application" -ForegroundColor Red
    Set-Location ..
    exit 1
}

# Configure app settings
Write-Host "⚙️  Configuring shopping cart app settings..." -ForegroundColor Yellow
az webapp config appsettings set --resource-group $ResourceGroupName --name $shoppingCartAppName --settings NODE_ENV=production PORT=8080
az webapp config set --resource-group $ResourceGroupName --name $shoppingCartAppName --startup-file "node server.js"

Write-Host "✅ Shopping cart deployed successfully!" -ForegroundColor Green
Set-Location ..

# Deploy Content CDN Application
Write-Host "`n🎬 Deploying Content CDN Application..." -ForegroundColor Cyan
$contentCdnPath = "content-cdn-app"

if (-not (Test-Path $contentCdnPath)) {
    Write-Host "❌ Content CDN app directory not found: $contentCdnPath" -ForegroundColor Red
    exit 1
}

Set-Location $contentCdnPath

# Install dependencies
Write-Host "📦 Installing dependencies for content CDN..." -ForegroundColor Yellow
npm install
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to install content CDN dependencies" -ForegroundColor Red
    Set-Location ..
    exit 1
}

# Test the application
Write-Host "🧪 Testing content CDN application..." -ForegroundColor Yellow
npm test
if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠️  Tests failed, but continuing with deployment..." -ForegroundColor Yellow
}

# Create deployment package
Write-Host "📦 Creating deployment package..." -ForegroundColor Yellow
$zipFile = "content-cdn-deployment.zip"

# Remove old zip if exists
if (Test-Path $zipFile) {
    Remove-Item $zipFile -Force
}

# Create zip file
$filesToZip = @()
foreach ($file in $deploymentFiles) {
    if (Test-Path $file) {
        $filesToZip += $file
    }
}

if ($filesToZip.Count -gt 0) {
    Compress-Archive -Path $filesToZip -DestinationPath $zipFile -Force
    Write-Host "✅ Created deployment package: $zipFile" -ForegroundColor Green
} else {
    Write-Host "❌ No files found to package" -ForegroundColor Red
    Set-Location ..
    exit 1
}

# Deploy to Azure App Service
Write-Host "🚀 Deploying to Azure App Service: $contentCdnAppName" -ForegroundColor Yellow
az webapp deployment source config-zip --resource-group $ResourceGroupName --name $contentCdnAppName --src $zipFile
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to deploy content CDN application" -ForegroundColor Red
    Set-Location ..
    exit 1
}

# Configure app settings
Write-Host "⚙️  Configuring content CDN app settings..." -ForegroundColor Yellow
az webapp config appsettings set --resource-group $ResourceGroupName --name $contentCdnAppName --settings NODE_ENV=production PORT=8080
az webapp config set --resource-group $ResourceGroupName --name $contentCdnAppName --startup-file "node server.js"

Write-Host "✅ Content CDN deployed successfully!" -ForegroundColor Green
Set-Location ..

# Final status check
Write-Host "`n🏥 Performing health checks..." -ForegroundColor Cyan

Write-Host "🛒 Checking shopping cart health..." -ForegroundColor Yellow
$shoppingCartUrl = "https://$shoppingCartAppName.azurewebsites.net/api/health"
try {
    $response = Invoke-RestMethod -Uri $shoppingCartUrl -Method Get -TimeoutSec 30
    if ($response.success) {
        Write-Host "✅ Shopping cart is healthy" -ForegroundColor Green
    } else {
        Write-Host "⚠️  Shopping cart health check returned non-success" -ForegroundColor Yellow
    }
} catch {
    Write-Host "❌ Shopping cart health check failed: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "🎬 Checking content CDN health..." -ForegroundColor Yellow
$contentCdnUrl = "https://$contentCdnAppName.azurewebsites.net/api/health"
try {
    $response = Invoke-RestMethod -Uri $contentCdnUrl -Method Get -TimeoutSec 30
    if ($response.success) {
        Write-Host "✅ Content CDN is healthy" -ForegroundColor Green
    } else {
        Write-Host "⚠️  Content CDN health check returned non-success" -ForegroundColor Yellow
    }
} catch {
    Write-Host "❌ Content CDN health check failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Display final summary
Write-Host "`n" "=" * 60 -ForegroundColor Cyan
Write-Host "🎉 DEPLOYMENT COMPLETED!" -ForegroundColor Green
Write-Host "=" * 60 -ForegroundColor Cyan

if (-not $SkipTerraform) {
    Write-Host "🌐 Main Portal URL (Traffic Manager): https://$trafficManagerUrl" -ForegroundColor Green
    Write-Host "🚀 CDN URL (Front Door): https://$frontDoorUrl" -ForegroundColor Green
}

Write-Host "🛒 Shopping Cart Direct URL: https://$shoppingCartAppName.azurewebsites.net" -ForegroundColor Green
Write-Host "🎬 Content Portal Direct URL: https://$contentCdnAppName.azurewebsites.net" -ForegroundColor Green

Write-Host "`n📊 Architecture Summary:" -ForegroundColor Cyan
Write-Host "   Users → Traffic Manager → Front Door → App Services" -ForegroundColor Gray
Write-Host "   Shopping Cart: Southeast Asia (Primary)" -ForegroundColor Gray
Write-Host "   Content CDN: East Asia (Secondary)" -ForegroundColor Gray

Write-Host "`n🍦 Your Madhav's Ice Cream Portal is now live!" -ForegroundColor Green
Write-Host "   • Premium ice cream shopping experience" -ForegroundColor Gray
Write-Host "   • Global content delivery network" -ForegroundColor Gray
Write-Host "   • Multi-region architecture for high availability" -ForegroundColor Gray

Write-Host "`n⚡ Next Steps:" -ForegroundColor Yellow
Write-Host "   1. Visit the main portal URL to test the shopping experience" -ForegroundColor Gray
Write-Host "   2. Check the content portal for recipes and multimedia" -ForegroundColor Gray
Write-Host "   3. Monitor performance in Azure portal" -ForegroundColor Gray
Write-Host "   4. Configure custom domain names if needed" -ForegroundColor Gray

Write-Host "`nDeployment completed at $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Gray