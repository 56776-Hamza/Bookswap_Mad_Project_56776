# BookSwap Automated Installer & Build Script
Write-Host "===================================================" -ForegroundColor Green
Write-Host "         BookSwap Application Installer           " -ForegroundColor Green
Write-Host "===================================================" -ForegroundColor Green
Write-Host "1. Fetching dependencies..." -ForegroundColor Yellow
flutter pub get

Write-Host "2. Building Web Release Production App..." -ForegroundColor Yellow
flutter build web --release

Write-Host "3. Launching BookSwap Web Application..." -ForegroundColor Green
flutter run -d chrome --web-port=8080
