@echo off
cd /d "%~dp0"
echo Installing project dependencies...
npm install
if errorlevel 1 goto failed
echo Opening Cloudflare login...
npx wrangler login
if errorlevel 1 goto failed
echo Deploying NEXUS AI code and static assets...
echo This script does NOT delete or reset Worker Secrets.
npx wrangler deploy
if errorlevel 1 goto failed
echo.
echo Deployment finished. Open the workers.dev URL shown above.
echo Check /api/health to verify server-side providers.
pause
exit /b 0
:failed
echo.
echo Deployment failed. Read the error above and README-BN-EN.md / DEPLOY-BN.txt.
pause
exit /b 1
