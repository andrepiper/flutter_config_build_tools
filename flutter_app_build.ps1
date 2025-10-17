# Flutter Android Emulator Build Script
# Finds existing emulator, starts it if needed, and runs flutter build

Write-Host "=== Flutter Android Emulator Build Script ===" -ForegroundColor Cyan

# Check if Flutter is installed
Write-Host "`nChecking Flutter installation..." -ForegroundColor Yellow
$flutterCheck = flutter --version 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Flutter is not installed or not in PATH" -ForegroundColor Red
    exit 1
}


# --- CONFIGURATION SECTION ---
$sdkDir = "$env:USERPROFILE\AppData\Local\Android\Sdk"
$emulatorExe = "$sdkDir\emulator\emulator.exe"
$adbExe = "$sdkDir\platform-tools\adb.exe"

if (!(Test-Path $emulatorExe)) {
    Write-Host "Emulator not found at: $emulatorExe" -ForegroundColor Red
    Write-Host "Please ensure the Android SDK is installed correctly." -ForegroundColor Red
    exit 1
}

# List available AVDs
Write-Host "`nChecking available Android virtual devices..." -ForegroundColor Yellow
$avds = & $emulatorExe -list-avds
if (-not $avds) {
    Write-Host "No Android Virtual Devices found." -ForegroundColor Red
    Write-Host "Please create one first using Android Studio or avdmanager." -ForegroundColor Red
    exit 1
}
Write-Host "Available AVDs:" -ForegroundColor Green
$avds | ForEach-Object { Write-Host "  - $_" }

# Prompt for AVD selection
$defaultAvd = ($avds | Select-Object -First 1)
$avdName = Read-Host "Enter the AVD name to launch (press Enter for default: $defaultAvd)"
if ([string]::IsNullOrWhiteSpace($avdName)) { $avdName = $defaultAvd }

# Kill previous emulator instances
Write-Host "`nStopping any existing emulator instances..." -ForegroundColor Yellow
& $adbExe kill-server | Out-Null
Get-Process | Where-Object { $_.ProcessName -like "qemu-system-*" } | ForEach-Object { $_.Kill() }

# Launch emulator
Write-Host "`nLaunching Android Emulator: $avdName" -ForegroundColor Cyan
$emulatorArgs = @("-avd", $avdName, "-gpu", "auto", "-no-snapshot", "-no-boot-anim", "-accel", "on", "-camera-back", "virtualscene", "-camera-front", "emulated", "-no-audio", "-netspeed", "full", "-netdelay", "none")
Start-Process -FilePath $emulatorExe -ArgumentList $emulatorArgs -WindowStyle Hidden

Write-Host ("`n✅ Emulator {0} is starting up! (This may take 30-60 seconds)" -f $avdName) -ForegroundColor Green

# Wait for device to be ready
$timeout = 180 # 3 minutes timeout
$elapsed = 0
$bootComplete = $false
while ($elapsed -lt $timeout) {
    Start-Sleep -Seconds 5
    $elapsed += 5
    $bootCheck = & $adbExe shell getprop sys.boot_completed 2>&1
    Write-Host ("sys.boot_completed: {0}" -f $bootCheck) -ForegroundColor Gray
    if ($bootCheck -match "1") {
        $bootComplete = $true
        Write-Host "Emulator is ready!" -ForegroundColor Green
        break
    }
    Write-Host ("Still booting... ({0} seconds)" -f $elapsed) -ForegroundColor Gray
}
if (-not $bootComplete) {
    Write-Host "Emulator failed to boot within timeout period" -ForegroundColor Red
    exit 1
}
Start-Sleep -Seconds 5

# Run Flutter on the emulator
Write-Host "`nRunning Flutter project on emulator..." -ForegroundColor Cyan
flutter run -d emulator-5554

Write-Host "`nScript completed!" -ForegroundColor Green