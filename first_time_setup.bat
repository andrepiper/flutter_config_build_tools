@echo off
:: ================================================================
:: Flutter + Android SDK First-Time Setup Script (Windows)
:: Author: Andre Piper
:: Description: Installs Flutter & Android SDK, configures PATH,
::              accepts licenses, ensures both integrate correctly.
:: ================================================================

setlocal enabledelayedexpansion

echo.
echo ==============================================
echo       Flutter + Android SDK Setup Wizard
echo ==============================================
echo.

:: --- CONFIGURATION ---
set "FLUTTER_DIR=%USERPROFILE%\flutter"
set "SDK_DIR=%USERPROFILE%\AppData\Local\Android\Sdk"
set "TOOLS_URL=https://dl.google.com/android/repository/commandlinetools-win-11076708_latest.zip"
set "TOOLS_ZIP=%TEMP%\cmdline-tools.zip"
set "SYSTEM_IMAGE=system-images;android-34;google_apis;x86_64"
set "PATH=%FLUTTER_DIR%\bin;%SDK_DIR%\cmdline-tools\latest\bin;%SDK_DIR%\platform-tools;%SDK_DIR%\emulator;%PATH%"
:: ----------------------

:: 1. Check Flutter installation
where flutter >nul 2>nul
if %errorlevel% neq 0 (
    echo ⚙️ Flutter not found. Downloading Flutter SDK...
    powershell -Command "Invoke-WebRequest -Uri 'https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.24.5-stable.zip' -OutFile '%TEMP%\flutter.zip'"
    mkdir "%FLUTTER_DIR%"
    powershell -Command "Expand-Archive -Force '%TEMP%\flutter.zip' '%USERPROFILE%'"
    del "%TEMP%\flutter.zip"
    echo ✅ Flutter installed at: %FLUTTER_DIR%
) else (
    echo ✅ Flutter already installed.
)

:: 2. Check Android SDK installation
if not exist "%SDK_DIR%" (
    echo ⚙️ Android SDK not found. Downloading command line tools...
    powershell -Command "Invoke-WebRequest -Uri '%TOOLS_URL%' -OutFile '%TOOLS_ZIP%'"
    mkdir "%SDK_DIR%\cmdline-tools\latest"
    powershell -Command "Expand-Archive -Force '%TOOLS_ZIP%' '%SDK_DIR%\cmdline-tools\latest'"
    del "%TOOLS_ZIP%"
    echo ✅ Android command-line tools installed at: %SDK_DIR%
) else (
    echo ✅ Android SDK already exists.
)

:: 3. Accept SDK licenses and install packages
echo.
echo 📦 Installing required SDK components...
call "%SDK_DIR%\cmdline-tools\latest\bin\sdkmanager.bat" --licenses
call "%SDK_DIR%\cmdline-tools\latest\bin\sdkmanager.bat" --install "platform-tools" "platforms;android-34" "emulator" "%SYSTEM_IMAGE%"

:: 4. Set environment variables
echo.
echo 🌍 Configuring environment variables...
setx ANDROID_SDK_ROOT "%SDK_DIR%" >nul
setx PATH "%FLUTTER_DIR%\bin;%SDK_DIR%\cmdline-tools\latest\bin;%SDK_DIR%\platform-tools;%SDK_DIR%\emulator;%PATH%" >nul

:: 5. Verify Flutter detects SDK
echo.
echo 🧠 Running flutter doctor...
flutter doctor

echo.
echo ✅ Setup complete!
echo You can now run your next script:
echo     setup_and_run_android_emulator.bat
echo.
pause
exit /b 0
