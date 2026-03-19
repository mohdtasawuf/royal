@echo off
setlocal EnableDelayedExpansion

:: ============================================================
::  CONFIG - Edit these if your setup differs
:: ============================================================
set AVD_NAME=Medium_Phone_API_36.1
set EMULATOR_PATH=D:\androidstudio\emulator\emulator.exe
set GPU_MODE=swiftshader_indirect
:: ============================================================

:MENU
cls
echo.
echo  ==============================================================
echo   King's Rebellion - Android Dev Launcher
echo  ==============================================================
echo.
echo   [1]  Launch Emulator only
echo   [2]  Run app on Emulator (debug, hot reload)
echo   [3]  Build DEBUG APK
echo   [4]  Build RELEASE APK
echo   [5]  Build + Install APK on Emulator
echo   [6]  Install existing APK on Emulator (skip build)
echo   [7]  Run Flutter tests
echo   [8]  Open Flutter logs (logcat)
echo   [9]  Kill Emulator
echo   [0]  Exit
echo.
set /p CHOICE="  Enter option: "

if "%CHOICE%"=="1" goto LAUNCH_EMULATOR_ONLY
if "%CHOICE%"=="2" goto RUN_DEBUG
if "%CHOICE%"=="3" goto BUILD_DEBUG
if "%CHOICE%"=="4" goto BUILD_RELEASE
if "%CHOICE%"=="5" goto BUILD_AND_INSTALL
if "%CHOICE%"=="6" goto INSTALL_ONLY
if "%CHOICE%"=="7" goto RUN_TESTS
if "%CHOICE%"=="8" goto LOGCAT
if "%CHOICE%"=="9" goto KILL_EMULATOR
if "%CHOICE%"=="0" goto EXIT
echo   Invalid option, try again.
timeout /t 2 >nul
goto MENU

:: ============================================================
::  SHARED: Start emulator and wait for boot
:: ============================================================
:START_EMULATOR
echo.
echo  [*] Checking if emulator is already running...
adb devices | findstr "emulator-" >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=1" %%d in ('adb devices ^| findstr "emulator-"') do set "DEVICE_ID=%%d"
    echo  [*] Emulator already running as !DEVICE_ID!
    goto BOOT_CHECK
)

echo  [*] Starting emulator "%AVD_NAME%" in a new window...
start "Android Emulator" cmd /k ""%EMULATOR_PATH%" -avd %AVD_NAME% -gpu %GPU_MODE% -no-snapshot-load"

echo  [*] Waiting for emulator to appear on ADB...
:WAIT_ADB
ping 127.0.0.1 -n 3 >nul
adb devices | findstr "emulator-" >nul 2>&1
if %errorlevel% neq 0 goto WAIT_ADB
for /f "tokens=1" %%d in ('adb devices ^| findstr "emulator-"') do set "DEVICE_ID=%%d"
echo  [*] Emulator connected as !DEVICE_ID!

:BOOT_CHECK
echo  [*] Waiting for Android OS to fully boot (may take 60+ seconds first time)...
:WAIT_BOOT
ping 127.0.0.1 -n 4 >nul
adb -s !DEVICE_ID! shell getprop sys.boot_completed 2>nul | findstr "^1" >nul
if %errorlevel% neq 0 goto WAIT_BOOT
echo  [OK] Emulator is ready!
goto :EOF

:: ============================================================
::  SHARED: Get device ID (emulator must already be running)
:: ============================================================
:GET_DEVICE
adb devices | findstr "emulator-" >nul 2>&1
if %errorlevel% neq 0 (
    echo  [!] No emulator running. Launch one first (Option 1).
    pause
    goto MENU
)
for /f "tokens=1" %%d in ('adb devices ^| findstr "emulator-"') do set "DEVICE_ID=%%d"
goto :EOF

:: ============================================================
::  OPTION 1 - Launch emulator only
:: ============================================================
:LAUNCH_EMULATOR_ONLY
call :START_EMULATOR
echo.
echo  [OK] Emulator is up. Use other options to build/run.
pause
goto MENU

:: ============================================================
::  OPTION 2 - Run debug app (hot reload)
:: ============================================================
:RUN_DEBUG
call :START_EMULATOR
echo.
echo  [*] Launching Flutter app in debug mode on !DEVICE_ID!...
echo      Press 'r' = Hot Reload  |  'R' = Hot Restart  |  'q' = Quit
echo.
flutter run -d !DEVICE_ID!
if %errorlevel% neq 0 (
    echo.
    echo  [ERROR] flutter run failed. Check logs above.
)
pause
goto MENU

:: ============================================================
::  OPTION 3 - Build debug APK
:: ============================================================
:BUILD_DEBUG
echo.
echo  [*] Building DEBUG APK...
flutter build apk --debug
if %errorlevel% equ 0 (
    echo.
    echo  [OK] Debug APK built successfully!
    echo       Location: build\app\outputs\flutter-apk\app-debug.apk
) else (
    echo  [ERROR] Build failed. Check logs above.
)
pause
goto MENU

:: ============================================================
::  OPTION 4 - Build release APK
:: ============================================================
:BUILD_RELEASE
echo.
echo  [*] Building RELEASE APK...
flutter build apk --release
if %errorlevel% equ 0 (
    echo.
    echo  [OK] Release APK built successfully!
    echo       Location: build\app\outputs\flutter-apk\app-release.apk
) else (
    echo  [ERROR] Build failed. Check logs above.
)
pause
goto MENU

:: ============================================================
::  OPTION 5 - Build + Install on emulator
:: ============================================================
:BUILD_AND_INSTALL
call :START_EMULATOR
echo.
set /p BUILD_TYPE="  Build debug or release? (d/r): "
if /i "%BUILD_TYPE%"=="r" (
    set APK_TYPE=release
    set APK_FILE=app-release.apk
) else (
    set APK_TYPE=debug
    set APK_FILE=app-debug.apk
)
echo  [*] Building %APK_TYPE% APK...
flutter build apk --%APK_TYPE%
if %errorlevel% neq 0 (
    echo  [ERROR] Build failed. Aborting install.
    pause
    goto MENU
)
echo  [*] Installing on !DEVICE_ID!...
adb -s !DEVICE_ID! install -r build\app\outputs\flutter-apk\%APK_FILE%
if %errorlevel% equ 0 (
    echo  [OK] APK installed! Launching app...
    for /f "tokens=*" %%p in ('flutter run --machine 2^>nul ^| findstr "packageName"') do set PKG=%%p
    adb -s !DEVICE_ID! shell monkey -p com.example.flutter_app 1 >nul 2>&1
    echo  [OK] App launched on emulator.
) else (
    echo  [ERROR] Install failed.
)
pause
goto MENU

:: ============================================================
::  OPTION 6 - Install existing APK (no build)
:: ============================================================
:INSTALL_ONLY
call :GET_DEVICE
echo.
echo   Which APK to install?
echo   [1] app-debug.apk
echo   [2] app-release.apk
echo   [3] Custom path
set /p APK_CHOICE="  Choice: "
if "%APK_CHOICE%"=="1" set APK_PATH=build\app\outputs\flutter-apk\app-debug.apk
if "%APK_CHOICE%"=="2" set APK_PATH=build\app\outputs\flutter-apk\app-release.apk
if "%APK_CHOICE%"=="3" set /p APK_PATH="  Enter full APK path: "

if not exist "%APK_PATH%" (
    echo  [ERROR] File not found: %APK_PATH%
    pause
    goto MENU
)
echo  [*] Installing %APK_PATH% on %DEVICE_ID%...
adb -s %DEVICE_ID% install -r "%APK_PATH%"
if %errorlevel% equ 0 (
    echo  [OK] Installed successfully!
) else (
    echo  [ERROR] Install failed.
)
pause
goto MENU

:: ============================================================
::  OPTION 7 - Run Flutter tests
:: ============================================================
:RUN_TESTS
echo.
echo   Which tests to run?
echo   [1] Unit tests (flutter test)
echo   [2] Integration tests (flutter drive)
echo   [3] Both
set /p TEST_CHOICE="  Choice: "

if "%TEST_CHOICE%"=="1" goto UNIT_TESTS
if "%TEST_CHOICE%"=="2" goto INTEGRATION_TESTS
if "%TEST_CHOICE%"=="3" (
    call :UNIT_TESTS_INLINE
    goto INTEGRATION_TESTS
)
goto MENU

:UNIT_TESTS
echo.
echo  [*] Running unit tests...
flutter test
pause
goto MENU

:UNIT_TESTS_INLINE
echo.
echo  [*] Running unit tests...
flutter test
goto :EOF

:INTEGRATION_TESTS
call :START_EMULATOR
echo.
echo  [*] Running integration tests on !DEVICE_ID!...
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart -d !DEVICE_ID!
if %errorlevel% neq 0 echo  [ERROR] Integration tests failed.
pause
goto MENU

:: ============================================================
::  OPTION 8 - Logcat
:: ============================================================
:LOGCAT
call :GET_DEVICE
echo.
echo  [*] Opening Flutter logs on %DEVICE_ID%... (Ctrl+C to stop)
echo.
adb -s %DEVICE_ID% logcat -s flutter
pause
goto MENU

:: ============================================================
::  OPTION 9 - Kill emulator
:: ============================================================
:KILL_EMULATOR
call :GET_DEVICE
echo.
echo  [*] Shutting down %DEVICE_ID%...
adb -s %DEVICE_ID% emu kill
echo  [OK] Emulator stopped.
pause
goto MENU

:: ============================================================
:EXIT
echo.
echo  Goodbye!
exit /b 0