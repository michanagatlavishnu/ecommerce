@echo off
REM deploy.bat — Windows (cmd) convenience wrapper for the deployment workflow
REM Usage examples (cmd.exe):
REM   set IMAGE_PREFIX=youruser/
REM   set IMAGE_TAG=v1.0.0
REM   deploy.bat
REM Or to call the PowerShell script directly from cmd (preferred):
REM   powershell -ExecutionPolicy Bypass -File deploy.ps1












n:usage
necho deploy.bat — builds/pushes (optional) and deploys to Kubernetes from cmd.exe
necho
necho Usage (cmd):
necho   set IMAGE_PREFIX=yourdockerhubuser/
necho   set IMAGE_TAG=v1.0.0
@echo off
REM deploy.bat — Windows (cmd) convenience wrapper for the deployment workflow
REM Usage (cmd.exe):
REM   set IMAGE_PREFIX=youruser/
REM   set IMAGE_TAG=v1.0.0
REM   set VITE_API_URL=http://backend-service:5000
REM   deploy.bat
REM This wrapper forwards existing environment variables to the PowerShell deploy script.

:: support help flags
if "%1"=="-h" goto :usage
if "%1"=="--help" goto :usage

echo Deploying ShopVibe (CMD wrapper)
echo IMAGE_PREFIX=%IMAGE_PREFIX% IMAGE_TAG=%IMAGE_TAG% VITE_API_URL=%VITE_API_URL%

REM Call the PowerShell deployment script while passing through environment variables.
powershell -NoProfile -ExecutionPolicy Bypass -Command "& {
	$env:IMAGE_PREFIX='%IMAGE_PREFIX%';
	$env:IMAGE_TAG='%IMAGE_TAG%';
	$env:VITE_API_URL='%VITE_API_URL%';
	.\deploy.ps1
}"

goto :eof

:usage
echo deploy.bat — builds/pushes (optional) and deploys to Kubernetes from cmd.exe
echo.
echo Usage (cmd):
echo   set IMAGE_PREFIX=yourdockerhubuser/
echo   set IMAGE_TAG=v1.0.0
echo   set VITE_API_URL=http://backend-service:5000
echo   deploy.bat
echo.
echo Or run the PowerShell script directly:
echo   powershell -ExecutionPolicy Bypass -File deploy.ps1
goto :eof