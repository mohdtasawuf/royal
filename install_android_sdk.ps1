$ErrorActionPreference = "Stop"

# URLs
$JdkUrl = "https://aka.ms/download-jdk/microsoft-jdk-17.0.9-windows-x64.zip"
$CmdLineToolsUrl = "https://dl.google.com/android/repository/commandlinetools-win-11076708_latest.zip"

# Paths
$InstallRoot = "C:\Android"
$JdkPath = "$InstallRoot\jdk-17"
$SdkPath = "$InstallRoot\sdk"
$CmdLineToolsPath = "$SdkPath\cmdline-tools"

# Create Directories
New-Item -ItemType Directory -Force -Path $InstallRoot | Out-Null
New-Item -ItemType Directory -Force -Path $SdkPath | Out-Null

# ----------------------------------------------------------------
# 1. Install Java (OpenJDK 17)
# ----------------------------------------------------------------
if (-not (Test-Path "$JdkPath\bin\java.exe")) {
    Write-Host "Downloading OpenJDK 17..."
    $JdkZip = "$env:TEMP\jdk.zip"
    Invoke-WebRequest -Uri $JdkUrl -OutFile $JdkZip
    
    Write-Host "Extracting OpenJDK..."
    Expand-Archive -Path $JdkZip -DestinationPath $InstallRoot -Force
    
    # Rename extracted folder to jdk-17 (it usually contains version number)
    $ExtractedJdk = Get-ChildItem -Path $InstallRoot -Filter "jdk-*" | Where-Object { $_.PSIsContainer } | Select-Object -First 1
    if ($ExtractedJdk) {
        Rename-Item -Path $ExtractedJdk.FullName -NewName "jdk-17" -Force
    }
    Remove-Item $JdkZip
} else {
    Write-Host "OpenJDK 17 already installed."
}

# Set JAVA_HOME temporarily for this session
$env:JAVA_HOME = $JdkPath
$env:Path = "$JdkPath\bin;$env:Path"

# ----------------------------------------------------------------
# 2. Install Android Command Line Tools
# ----------------------------------------------------------------
if (-not (Test-Path "$CmdLineToolsPath\latest\bin\sdkmanager.bat")) {
    Write-Host "Downloading Android Command Line Tools..."
    $SdkZip = "$env:TEMP\cmdline-tools.zip"
    Invoke-WebRequest -Uri $CmdLineToolsUrl -OutFile $SdkZip
    
    Write-Host "Extracting Command Line Tools..."
    # Extract to temp location first to handle structure
    $TempExtract = "$InstallRoot\temp_cmdline"
    New-Item -ItemType Directory -Force -Path $TempExtract | Out-Null
    Expand-Archive -Path $SdkZip -DestinationPath $TempExtract -Force
    
    # Move to correct path: cmdline-tools/latest
    New-Item -ItemType Directory -Force -Path "$CmdLineToolsPath\latest" | Out-Null
    
    # The zip extracts a 'cmdline-tools' folder. We need to move its contents to 'latest'
    Copy-Item -Path "$TempExtract\cmdline-tools\*" -Destination "$CmdLineToolsPath\latest" -Recurse -Force
    
    Remove-Item $TempExtract -Recurse -Force
    Remove-Item $SdkZip
} else {
    Write-Host "Android Command Line Tools already installed."
}

# ----------------------------------------------------------------
# 3. Setup Environment & Install SDK Components
# ----------------------------------------------------------------
$env:ANDROID_HOME = $SdkPath
$env:Path = "$CmdLineToolsPath\latest\bin;$env:Path"

Write-Host "Accepting Licenses..."
# Create licenses directory manually to accept licenses
$LicensesDir = "$SdkPath\licenses"
New-Item -ItemType Directory -Force -Path $LicensesDir | Out-Null

# Common license hashes (This is a workaround to avoid interactive accept)
# android-sdk-license
"24333f8a63b6825ea9c5514f83c2829b004d1fee" | Out-File "$LicensesDir\android-sdk-license" -Encoding ASCII
# android-googletv-license
"601085b94cd77f0b54ff86406957099ebe79c4d6" | Out-File "$LicensesDir\android-googletv-license" -Encoding ASCII
# android-sdk-preview-license
"84831b9409646a918e30573bab4c9c91346d8abd" | Out-File "$LicensesDir\android-sdk-preview-license" -Encoding ASCII


Write-Host "Installing SDK Components (platform-tools, platforms;android-34, build-tools;34.0.0)..."
& "$CmdLineToolsPath\latest\bin\sdkmanager.bat" "platform-tools" "platforms;android-34" "build-tools;34.0.0"

# ----------------------------------------------------------------
# 4. Configure Flutter
# ----------------------------------------------------------------
Write-Host "Configuring Flutter..."
flutter config --android-sdk $SdkPath
flutter config --jdk-dir $JdkPath

Write-Host "Done! Please restart your terminal/VSCode to ensure environment variables are refreshed."
