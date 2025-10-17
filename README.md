# Flutter Config Build Tools

A collection of Windows automation scripts to streamline Flutter development setup, Android emulator management, and app building.

## 📋 Overview

This repository contains four powerful scripts designed to eliminate the manual setup headaches often encountered when setting up Flutter development environments on Windows. Whether you're a beginner getting started with Flutter or an experienced developer setting up a new machine, these scripts will save you time and ensure consistent configuration.

## 🚀 Scripts Breakdown

### 1. `first_time_setup.bat`
**Purpose**: Complete Flutter and Android SDK installation and configuration

**What it does**:
- ✅ Downloads and installs Flutter SDK (v3.24.5-stable) 
- ✅ Downloads and installs Android Command Line Tools
- ✅ Automatically accepts all SDK licenses
- ✅ Installs required SDK components (platform-tools, Android 34, emulator, system images)
- ✅ Configures environment variables (`ANDROID_SDK_ROOT`, `PATH`)
- ✅ Runs `flutter doctor` to verify installation
- ✅ Sets up system images for Android 34 with Google APIs (x86_64)

**When to use**: First time setting up Flutter on a new Windows machine

**Prerequisites**: Windows with PowerShell and internet connection

---

### 2. `setup_and_run_android_emulator.bat`
**Purpose**: Automated Android emulator creation and launch

**What it does**:
- 🔧 Installs Android SDK if missing
- 🔧 Accepts SDK licenses automatically
- 🔧 Creates a new AVD (Pixel 7 Pro API 34) if none exists
- 🔧 Launches the emulator with optimized settings
- 🔧 Configures emulator with GPU acceleration and performance optimizations
- 🔧 Kills any existing emulator instances before starting

**Emulator Configuration**:
- Device: Pixel 7 Pro
- API Level: 34 (Android 14)
- System Image: Google APIs x86_64
- GPU: Auto acceleration
- Performance optimizations: No snapshots, no boot animation, full network speed

**When to use**: When you need to create and run an Android emulator for the first time

---

### 3. `start_android_emulator.bat`
**Purpose**: Quick launcher for existing Android emulators

**What it does**:
- 🚀 Lists all available AVDs on your system
- 🚀 Allows you to select which emulator to launch
- 🚀 Kills any running emulator instances
- 🚀 Starts the selected emulator with optimized settings
- 🚀 Uses the same performance optimizations as the setup script

**When to use**: Daily development when you need to quickly start an existing emulator

---

### 4. `flutter_app_build.ps1`
**Purpose**: Automated Flutter app building and deployment to emulator

**What it does**:
- 🏗️ Verifies Flutter installation
- 🏗️ Lists available Android Virtual Devices
- 🏗️ Prompts for AVD selection with default option
- 🏗️ Launches the selected emulator if not running
- 🏗️ Waits for emulator to fully boot (monitors `sys.boot_completed`)
- 🏗️ Automatically runs `flutter run` on the emulator
- 🏗️ Includes timeout handling (3 minutes boot timeout)

**Smart Features**:
- Boot completion detection
- Timeout handling for slow emulators
- Automatic device targeting (`emulator-5554`)
- Process cleanup before starting

**When to use**: When you want to build and run your Flutter app on an emulator in one command

## 🔄 Recommended Workflow

### First-Time Setup (New Machine)
```batch
1. Run: first_time_setup.bat
2. Run: setup_and_run_android_emulator.bat
```

### Daily Development
```batch
# Option 1: Just start emulator
start_android_emulator.bat

# Option 2: Start emulator and run your app
flutter_app_build.ps1
```

## 📁 Installation & Usage

1. **Clone or download** this repository to your Windows machine
2. **Open Command Prompt or PowerShell** as Administrator (recommended)
3. **Navigate** to the script directory
4. **Run the scripts** in the recommended order

```powershell
# Clone the repository
git clone https://github.com/andrepiper/flutter_config_build_tools.git
cd flutter_config_build_tools

# First time setup
.\first_time_setup.bat

# Create and run emulator
.\setup_and_run_android_emulator.bat

# For daily use
.\start_android_emulator.bat
# OR
.\flutter_app_build.ps1
```

## ⚙️ Configuration

### Default Paths
- **Flutter SDK**: `%USERPROFILE%\flutter`
- **Android SDK**: `%USERPROFILE%\AppData\Local\Android\Sdk`
- **System Image**: Android 34 with Google APIs (x86_64)
- **Default AVD**: Pixel_7_Pro_API_34

### Customization
You can modify the configuration sections in each script:

```batch
:: Example from first_time_setup.bat
set "FLUTTER_DIR=%USERPROFILE%\flutter"
set "SDK_DIR=%USERPROFILE%\AppData\Local\Android\Sdk"
set "SYSTEM_IMAGE=system-images;android-34;google_apis;x86_64"
```

## 🛠️ Requirements

- **Operating System**: Windows 10/11
- **PowerShell**: Version 5.1 or higher
- **Internet Connection**: Required for downloading SDKs
- **Disk Space**: ~3-4 GB for Flutter + Android SDK
- **RAM**: 8GB+ recommended for emulator performance

## 🐛 Troubleshooting

### Common Issues

**"Flutter not found"**
- Ensure the first_time_setup.bat completed successfully
- Check that `%USERPROFILE%\flutter\bin` is in your PATH

**"Emulator won't start"**
- Enable Hyper-V and HAXM in Windows Features
- Ensure virtualization is enabled in BIOS
- Try running as Administrator

**"No AVDs found"**
- Run `setup_and_run_android_emulator.bat` to create one
- Manually create AVD using Android Studio

**PowerShell execution policy errors**
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

## 📝 Author

**Andre Piper**

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

## 🤝 Contributing

Contributions, issues, and feature requests are welcome! Feel free to check the [issues page](https://github.com/andrepiper/flutter_config_build_tools/issues).

## ⭐ Support

If these scripts helped you, please consider giving this repository a star! It helps others discover these tools.

---

**Happy Flutter Development! 🚀📱**