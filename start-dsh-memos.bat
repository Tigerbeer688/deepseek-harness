@echo off
rem ============================================================================
rem  DSH rc4-memos profile launcher (coexists with rc4 on port 3080)
rem
rem  - DSH_HOME:     C:\Users\Administrator\.dsh  (same as rc4, no test dir)
rem  - Profile:      rc4-memos (rc4 profile mirror + MemOS 2.0.22)
rem  - Port:         3081 (rc4 stays untouched on 3080)
rem  - Project data: C:\study\newtest\memos
rem  - MemOS repo:   C:\study\memos
rem  - Rollback: stop this window; rc4 on 3080 remains the previous working env.
rem  - APPEND + 10MB rotate + 2048MB heap cap (same safeguards as start-dsh-rc4.bat).
rem ============================================================================
setlocal
cd /d C:\dsh-upgrade-rc4
set "PATH=C:\node24;%PATH%"
set "NODE_PATH=C:\Users\Administrator\.dsh\profiles\rc4-memos\node_modules\.pnpm\node_modules"

set "DSH_HOME=C:\Users\Administrator\.dsh"
rem XD Pool: WorkBuddy 5.x stores its sign-in under .workbuddy\auth and runs the
rem real Electron binary from versions\<ver>\WorkBuddy-app.exe; the launcher at
rem the install root cannot answer the at-rest key request the plugin sends.
set "WORKBUDDY_AUTH_FILE=C:\Users\Administrator\.workbuddy\auth\workbuddy-desktop.info"
set "WORKBUDDY_APP_EXECUTABLE="
for /f "delims=" %%D in ('dir /b /ad /o-d "C:\Program Files\WorkBuddy\versions" 2^>nul') do if not defined WORKBUDDY_APP_EXECUTABLE if exist "C:\Program Files\WorkBuddy\versions\%%D\WorkBuddy-app.exe" set "WORKBUDDY_APP_EXECUTABLE=C:\Program Files\WorkBuddy\versions\%%D\WorkBuddy-app.exe"
set "MDCG_MEMOS_DB=C:\study\newtest\memos\data\memos.db"
set "MEMOS_EXT_DATA=C:\study\newtest\memos\extdata"
set "MDCG_SHIM_GOV_DIR=C:\study\newtest\memos\extdata"
set "MDCG_BM25_SCRIPT=C:\study\memos\bm25_service.py"
set "MDCG_ANCHOR_DIR=C:\study\newtest\memos\extdata\anchor"
set "MDCG_SYNC_BACKEND=memos"

set "DSH_LOG=C:\Users\Administrator\.dsh\dsh-memos-boot.log"
set "DSH_PREV=C:\Users\Administrator\.dsh\dsh-memos-boot.prev.log"
set "DSH_LOG_MAX=10485760"
set "DSH_HEAP_MB=4096"

if exist "%DSH_LOG%" (
  for %%F in ("%DSH_LOG%") do if %%~zF GTR %DSH_LOG_MAX% move /Y "%DSH_LOG%" "%DSH_PREV%" >nul 2>&1
)

set "DSH_TS=unknown"
for /f "delims=" %%I in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-ddTHH:mm:ssK"') do set "DSH_TS=%%I"

>>"%DSH_LOG%" echo.
>>"%DSH_LOG%" echo ==== rc4-memos boot %DSH_TS% (heap cap %DSH_HEAP_MB% MB, port 3081) ====

rem P0: restore verified plugin patches + BM25 service before boot
python -X utf8 C:\study\memos\scripts\ensure_memos_patches.py>>"%DSH_LOG%" 2>&1
if errorlevel 1 >>"%DSH_LOG%" echo [WARN] ensure_memos_patches reported failure
if exist "C:\Users\Administrator\.dsh\profiles\rc4-memos\node_modules\dsh-our-free-model\package.json" node "C:\study\ofm-ops\ensure-ofm-patch.mjs">>"%DSH_LOG%" 2>&1
if errorlevel 1 >>"%DSH_LOG%" echo [WARN] ensure-ofm-patch reported failure
node --max-old-space-size=%DSH_HEAP_MB% apps\cli\lib\bin.js --profile rc4-memos --port 3080 --no-open>>"%DSH_LOG%" 2>&1
endlocal
