@echo off
:: ===============================================================
:: Android Emulator Setup & Launcher Script (Windows)
:: Author: Andre Piper
:: Description: Automatically installs, configures, and runs
::              an Android Emulator — no manual setup needed.
:: ===============================================================

setlocal enabledelayedexpansion

echo.
echo ==============================================
echo     Android Emulator Auto Setup & Launcher
echo ==============================================
echo.

:: --- CONFIGURATION SECTION ---
set "SDK_DIR=%USERPROFILE%\AppData\Local\Android\Sdk"
set "TOOLS_URL=https://dl.google.com/android/repository/commandlinetools-win-11076708_latest.zip"
set "TOOLS_ZIP=%TEMP%\cmdline-tools.zip"
set "AVD_NAME=Pixel_7_Pro_API_34"
set "SYSTEM_IMAGE=system-images;android-34;google_apis;x86_64"
:: -----------------------------

:: 1. Check if SDK exists
if not exist "%SDK_DIR%" (
    echo ?? Android SDK not found. Downloading Command Line Tools...
    powershell -Command "Invoke-WebRequest -Uri '%TOOLS_URL%' -OutFile '%TOOLS_ZIP%'"
    mkdir "%SDK_DIR%\cmdline-tools\latest"
    powershell -Command "Expand-Archive -Force '%TOOLS_ZIP%' '%SDK_DIR%\cmdline-tools\latest'"
    del "%TOOLS_ZIP%"
    echo ? Command-line tools installed at: %SDK_DIR%
)

:: 2. Add SDK tools to PATH temporarily
set "PATH=%SDK_DIR%\cmdline-tools\latest\bin;%SDK_DIR%\platform-tools;%SDK_DIR%\emulator;%PATH%"

:: 3. Accept SDK licenses (Windows-safe)
echo.
echo ?? Accepting SDK licenses...
echo y | sdkmanager --licenses >nul 2>&1
if %errorlevel% neq 0 (
    echo ?? License acceptance may require manual confirmation.
    sdkmanager --licenses
)

:: 4. Install core packages if missing
echo.
echo ?? Installing Android SDK components...
sdkmanager --install "platform-tools" "platforms;android-34" "emulator" "%SYSTEM_IMAGE%" >nul 2>&1

:: 5. Check if AVD exists
echo.
for /f "tokens=*" %%A in ('emulator -list-avds') do set "foundAVD=%%A"

if "%foundAVD%"=="" (
    echo ?? Creating AVD: %AVD_NAME%
    echo no | avdmanager create avd -n "%AVD_NAME%" -k "%SYSTEM_IMAGE%" --device "pixel_7_pro"
) else (
    echo ? Found existing AVD: %foundAVD%
    set "AVD_NAME=%foundAVD%"
)

:: 6. Kill any running emulator instances
adb kill-server >nul 2>&1
taskkill /IM "qemu-system-x86_64.exe" /F >nul 2>&1

:: 7. Launch emulator
echo.
echo ?? Launching Android Emulator: %AVD_NAME%
start "" emulator -avd "%AVD_NAME%" ^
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
echo ? Emulator %AVD_NAME% launched successfully!
echo (It may take a minute to fully boot up)
echo.

:: 8. Save environment variables for future sessions
setx ANDROID_SDK_ROOT "%SDK_DIR%" >nul
setx PATH "%SDK_DIR%\platform-tools;%SDK_DIR%\cmdline-tools\latest\bin;%SDK_DIR%\emulator;%PATH%" >nul

echo ?? Environment variables configured for future sessions.
echo.
pause
exit /b 0
