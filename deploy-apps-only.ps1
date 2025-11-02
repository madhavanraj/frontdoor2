# Quick Deploy - Deploy only applications to existing Azure resources
# Use this script if infrastructure is already deployed

param(
    [Parameter(Mandatory=$true)]
    [string]$ShoppingCartAppName,
    
    [Parameter(Mandatory=$true)]
    [string]$ContentCdnAppName,
    
    [Parameter(Mandatory=$false)]
    [string]$ResourceGroupName = "rg-madhav-icecream-southeast-asia"
)

Write-Host "🍦 Quick Deploy - Madhav's Ice Cream Applications" -ForegroundColor Cyan
Write-Host "🛒 Shopping Cart App: $ShoppingCartAppName" -ForegroundColor Green
Write-Host "🎬 Content CDN App: $ContentCdnAppName" -ForegroundColor Green
Write-Host "📦 Resource Group: $ResourceGroupName" -ForegroundColor Green
Write-Host "=" * 60

# Check if logged into Azure
$azAccount = az account show --query "user.name" -o tsv 2>$null
if (-not $azAccount) {
    Write-Host "❌ Not logged into Azure. Please run 'az login' first." -ForegroundColor Red
    exit 1
}
Write-Host "✅ Logged into Azure as: $azAccount" -ForegroundColor Green

# Deploy Shopping Cart
Write-Host "`n🛒 Deploying Shopping Cart Application..." -ForegroundColor Cyan
Set-Location "shopping-cart-app"

npm install
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to install shopping cart dependencies" -ForegroundColor Red
    exit 1
}

$zipFile = "deployment.zip"
if (Test-Path $zipFile) { Remove-Item $zipFile -Force }

Compress-Archive -Path @("server.js", "index.html", "package.json", "node_modules") -DestinationPath $zipFile -Force

az webapp deployment source config-zip --resource-group $ResourceGroupName --name $ShoppingCartAppName --src $zipFile
az webapp config appsettings set --resource-group $ResourceGroupName --name $ShoppingCartAppName --settings NODE_ENV=production
az webapp config set --resource-group $ResourceGroupName --name $ShoppingCartAppName --startup-file "node server.js"

Write-Host "✅ Shopping cart deployed!" -ForegroundColor Green
Set-Location ".."

# Deploy Content CDN
Write-Host "`n🎬 Deploying Content CDN Application..." -ForegroundColor Cyan
Set-Location "content-cdn-app"

npm install
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to install content CDN dependencies" -ForegroundColor Red
    exit 1
}

$zipFile = "deployment.zip"
if (Test-Path $zipFile) { Remove-Item $zipFile -Force }

Compress-Archive -Path @("server.js", "index.html", "package.json", "node_modules") -DestinationPath $zipFile -Force

az webapp deployment source config-zip --resource-group $ResourceGroupName --name $ContentCdnAppName --src $zipFile
az webapp config appsettings set --resource-group $ResourceGroupName --name $ContentCdnAppName --settings NODE_ENV=production
az webapp config set --resource-group $ResourceGroupName --name $ContentCdnAppName --startup-file "node server.js"

Write-Host "✅ Content CDN deployed!" -ForegroundColor Green
Set-Location ".."

Write-Host "`n🎉 Quick deployment completed!" -ForegroundColor Green
Write-Host "🛒 Shopping Cart: https://$ShoppingCartAppName.azurewebsites.net" -ForegroundColor Green
Write-Host "🎬 Content Portal: https://$ContentCdnAppName.azurewebsites.net" -ForegroundColor Green