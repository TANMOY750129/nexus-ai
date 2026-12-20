@echo off
cd /d "%~dp0"
echo.
echo Required for the default hosted Ollama Cloud provider:
npx wrangler secret put OLLAMA_API_KEY
if errorlevel 1 goto failed
echo.
set /p ADD_GEMINI=Do you also want to configure Gemini fallback? (Y/N):
if /I "%ADD_GEMINI%"=="Y" (
  echo Ensure GEMINI_PROJECT_ID is set in wrangler.jsonc before continuing.
  npx wrangler secret put GEMINI_API_KEY
  if errorlevel 1 goto failed
)
echo.
echo Secrets are stored by Cloudflare and are not written to HTML or this folder.
echo For code-only updates, run npx wrangler deploy. Do not run wrangler secret delete.
pause
exit /b 0
:failed
echo Secret setup stopped. You can retry using npx wrangler secret put SECRET_NAME.
pause
exit /b 1
