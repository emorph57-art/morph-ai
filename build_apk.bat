@echo off
echo ==================================================
echo              Morph AI APK Local Builder            
echo ==================================================

:: 1. Check Java
where java >nul 2>nul
if %ERRORLEVEL% equ 0 (
    echo [✓] Java is installed.
    set JAVA_OK=1
) else (
    if defined JAVA_HOME (
        if exist "%JAVA_HOME%\bin\java.exe" (
            echo [✓] Java found via JAVA_HOME.
            set JAVA_OK=1
        ) else (
            echo [✗] Java JDK 17 was not found in PATH or JAVA_HOME.
            set JAVA_OK=0
        )
    ) else (
        echo [✗] Java JDK 17 was not found in PATH or JAVA_HOME.
        set JAVA_OK=0
    )
)

:: 2. Check Android SDK
if defined ANDROID_HOME (
    if exist "%ANDROID_HOME%" (
        echo [✓] Android SDK found at: %ANDROID_HOME%
        set ANDROID_OK=1
    ) else (
        set ANDROID_OK=0
    )
) else if defined ANDROID_SDK_ROOT (
    if exist "%ANDROID_SDK_ROOT%" (
        echo [✓] Android SDK found at: %ANDROID_SDK_ROOT%
        set ANDROID_OK=1
        set ANDROID_HOME=%ANDROID_SDK_ROOT%
    ) else (
        set ANDROID_OK=0
    )
) else (
    if exist "%LOCALAPPDATA%\Android\Sdk" (
        echo [✓] Android SDK found in default AppData location.
        set ANDROID_OK=1
        set ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk
    ) else (
        echo [✗] Android SDK not found.
        set ANDROID_OK=0
    )
)

echo --------------------------------------------------

if "%JAVA_OK%"=="1" if "%ANDROID_OK%"=="1" (
    echo Build Environment is READY! Starting compilation...
    
    echo 1. Building frontend assets...
    cd frontend
    call npm.cmd run build
    if %ERRORLEVEL% neq 0 (
        echo [✗] Frontend build failed.
        goto end
    )
    
    echo 2. Syncing Capacitor assets with Android...
    call npx.cmd cap sync android
    if %ERRORLEVEL% neq 0 (
        echo [✗] Capacitor sync failed.
        goto end
    )
    
    echo 3. Compiling APK using Gradle...
    cd android
    call gradlew.bat assembleDebug
    if %ERRORLEVEL% equ 0 (
        echo ==================================================
        echo [★] SUCCESS! APK compiled successfully.
        echo Your APK is located at:
        echo D:\ai2.0\frontend\android\app\build\outputs\apk\debug\app-debug.apk
        echo ==================================================
    ) else (
        echo [✗] Gradle compilation failed.
    )
    cd ..\..
    goto end
)

echo Local Build Environment is incomplete.
echo.
echo Recommended Alternative: Cloud Build
echo Since we configured GitHub Actions in this project, simply:
echo 1. Commit and push these files to a GitHub repository.
echo 2. Go to the Actions tab on your GitHub repository.
echo 3. Download the compiled morph-ai-debug-apk artifact once the build completes.
echo.
echo How to build locally instead:
echo 1. Install JDK 17: Download and install JDK 17 e.g. from Microsoft Build of OpenJDK.
echo 2. Install Android Studio: Download and install Android Studio.
echo 3. Set up environment variables in Windows settings:
echo    - JAVA_HOME = C:\Path\To\Your\JDK\Folder
echo    - ANDROID_HOME = %%LOCALAPPDATA%%\Android\Sdk
echo 4. Re-run this script: build_apk.bat

:end
