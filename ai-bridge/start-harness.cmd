@echo off
setlocal
cd /d "%~dp0"

rem AI Bridge harness start switch: Local (direct) or Hybrid (manual way).
rem   Local  - dsh web talks straight to the local bridge. BRIDGE_API_KEY is
rem            taken from the environment when already set, otherwise read
rem            silently from a nearby .env (repo-root .env, then a sibling
rem            ai-bridge-server\.env) into this process only.
rem   Hybrid - the previous way: the launcher injects nothing; supply the
rem            key through the harness credential setup as before.
rem Usage: start-harness.cmd [local|hybrid] [extra dsh web args...]
rem With no mode argument it asks, defaulting to the last choice saved in
rem .harness-mode.txt (plain Enter keeps it).
rem The overlay also loads the Local AI Bridge provider, and this fork's web
rem profile carries the same provider built in, so plain `dsh web` works too.

set "MODE=%~1"
set "FORWARD=%*"
if /i "%MODE%"=="local" goto mode_from_arg
if /i "%MODE%"=="hybrid" goto mode_from_arg
set "MODE="
if exist ".harness-mode.txt" set /p MODE=<".harness-mode.txt"
echo Harness start mode:
echo   1) Local   - direct: key auto-loaded, no typing in harness
echo   2) Hybrid  - current way: you supply the key in the harness as before
set /p CHOICE="Choose 1 or 2 (Enter keeps the last choice): "
if "%CHOICE%"=="1" set "MODE=local"
if "%CHOICE%"=="2" set "MODE=hybrid"
if not defined MODE set "MODE=local"
goto have_mode

:mode_from_arg
set "MODE=%~1"
set "FORWARD=%2 %3 %4 %5 %6 %7 %8 %9"

:have_mode
set "DSH_BIN="
where dsh >nul 2>&1
if not errorlevel 1 set "DSH_BIN=dsh"
if defined DSH_BIN goto have_dsh
if exist "%~dp0..\apps\cli\lib\bin.js" set DSH_BIN=node "%~dp0..\apps\cli\lib\bin.js"
if defined DSH_BIN goto have_dsh
echo dsh was not found on PATH and no built CLI was found at ..\apps\cli\lib\bin.js.
echo Install the harness (pnpm install) and build it (pnpm run build:artifacts), then rerun this launcher.
exit /b 1

:have_dsh
if /i "%MODE%"=="hybrid" goto hybrid_mode

rem --- Local (direct) -------------------------------------------------------
if defined BRIDGE_API_KEY goto have_key
set "ENVFILE="
if exist "%~dp0..\.env" set "ENVFILE=%~dp0..\.env"
if not defined ENVFILE if exist "%~dp0..\..\ai-bridge-server\.env" set "ENVFILE=%~dp0..\..\ai-bridge-server\.env"
if not defined ENVFILE (
  echo No BRIDGE_API_KEY in the environment and no .env found next to this repo
  echo ^(looked in ..\ .env and ..\..\ai-bridge-server\.env^).
  echo Set BRIDGE_API_KEY or create one of those files first.
  exit /b 1
)
for /f "usebackq delims=" %%a in (`powershell -NoProfile -Command "$l = Get-Content '%ENVFILE%' | Where-Object { $_ -match '^BRIDGE_API_KEY=' } | Select-Object -First 1; if ($l) { $l.Split('=',2)[1].Trim() }"`) do set "BRIDGE_API_KEY=%%a"
if not defined BRIDGE_API_KEY (
  echo BRIDGE_API_KEY was not found in %ENVFILE% - set a unique key of at least 16 characters.
  exit /b 1
)
:have_key
echo Local mode: key ready ^(never shown^). Harness web connects direct to the bridge at 127.0.0.1:8080/v1 - select Local AI Bridge and a *-web model.
goto launch

:hybrid_mode
set "BRIDGE_API_KEY="
echo Hybrid mode: current way - supply your API key in the harness as before. Select Local AI Bridge and a *-web model.

:launch
echo %MODE%>.harness-mode.txt
%DSH_BIN% web --patch "%~dp0bridge.overlay.yml" %FORWARD%
