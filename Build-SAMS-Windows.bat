@echo off
setlocal
cd /d "%~dp0"
where node >nul 2>nul
if errorlevel 1 (
  echo Node.js 20 or newer is required.
  pause
  exit /b 1
)
if not exist "node_modules" call npm install
if errorlevel 1 (
  echo Dependency installation failed.
  pause
  exit /b 1
)
call npm run build
if errorlevel 1 (
  echo Build failed. Review the error messages above.
) else (
  echo Production files created in the dist folder.
)
pause
