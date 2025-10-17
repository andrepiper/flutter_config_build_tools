@echo off
:: ===========================================================
:: Android Emulator Quick Launch Script (Windows)
:: Author: Andre Piper
:: Description: Starts an existing Android Emulator quickly
:: ===========================================================

setlocal enabledelayedexpansion

echo.
echo ============================================
echo     Android Emulator Quick Launcher
echo ============================================
echo.

:: --- CONFIGURATION SECTION ---
set "SDK_DIR=%USERPROFILE%\AppData\Local\Android\Sdk"
set "EMULATOR=%SDK_DIR%\emulator\emulator.exe"
set "ADB=%SDK_DIR%\platform-tools\adb.exe"
:: ------------------------------

:: Check if emulator binary exists
if not exist "%EMULATOR%" (
    echo ❌ Emulator not found at: %EMULATOR%
    echo Please ensure the Android SDK is installed correctly.
    pause
    exit /b 1
)

:: List available AVDs
echo 🔍 Checking available virtual devices...
for /f "tokens=*" %%A in ('"%EMULATOR%" -list-avds') do (
    echo   - %%A
    set "foundAVD=%%A"
)

if "%foundAVD%"=="" (
    echo ❌ No Android Virtual Devices found.
    echo Please create one first using:
    echo     avdmanager create avd -n MyDevice -k "system-images;android-34;google_apis;x86_64"
    pause
    exit /b 1
)

echo.
set /p avdName="Enter the AVD name to launch (press Enter for default: %foundAVD%): "
if "%avdName%"=="" set "avdName=%foundAVD%"

:: Kill any previous emulator instances
echo.
echo 🧹 Stopping any existing emulator instances...
"%ADB%" kill-server >nul 2>&1
taskkill /IM "qemu-system-x86_64.exe" /F >nul 2>&1

:: Launch emulator
echo.
echo 🚀 Launching Android Emulator: %avdName%
start "" "%EMULATOR%" ^
 -avd "%avdName%" ^
 -gpu auto ^
 -no-snapshot ^
 -no-boot-anim ^
 -accel on ^
 -camera-back virtualscene ^
 -camera-front emulated ^
 -no-audio ^
 -netspeed full ^
 -netdelay none

echo.
echo ✅ Emulator %avdName% is starting up!
echo (This may take 30–60 seconds)
echo.
pause
exit /b 0
