# Monkey Swing — Setup Script
# Run this after installing Flutter: https://docs.flutter.dev/get-started/install/windows

Write-Host "=== Monkey Swing Setup ===" -ForegroundColor Green

# 1. Check Flutter
Write-Host "`nChecking Flutter installation..."
$flutterVersion = flutter --version 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "Flutter not found. Install from: https://docs.flutter.dev/get-started/install/windows" -ForegroundColor Red
    exit 1
}
Write-Host $flutterVersion[0] -ForegroundColor Cyan

# 2. flutter doctor quick check
Write-Host "`nRunning flutter doctor..."
flutter doctor

# 3. Install dependencies
Write-Host "`nInstalling dependencies..."
flutter pub get

# 4. Run tests
Write-Host "`nRunning IK solver tests..."
flutter test test/ik_solver_test.dart -v

Write-Host "`n=== Setup complete! ===" -ForegroundColor Green
Write-Host "To run on Android emulator or device:" -ForegroundColor Yellow
Write-Host "  flutter run" -ForegroundColor Cyan
Write-Host "To build release APK:" -ForegroundColor Yellow
Write-Host "  flutter build apk --release" -ForegroundColor Cyan
