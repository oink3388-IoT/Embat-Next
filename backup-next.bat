@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"
title EMBA 論文平台 NEXT 1.8.18-dev - 備份

set IMAGE=emba-thesis-platform-next:1.8.18-dev
set VOL=emba-next-data

rem --- 時間戳 yyyyMMdd-HHmm ---
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmm"') do set TS=%%i
set OUTDIR=backup-%TS%

echo ============================================
echo  備份 NEXT 1.8.18-dev 到 %OUTDIR%\
echo ============================================
echo.

docker info >nul 2>&1
if errorlevel 1 (
  echo [錯誤] Docker 沒有在跑。請先開啟 Docker Desktop 再重跑。
  pause
  exit /b 1
)

rem ============================================================
rem 備份前驗證（1.8.18-dev）：volume 不存在或為空就中止，
rem 不產生假備份。舊版 compose 的資料可能在前綴 volume 裡，
rem 一併提醒未納入本次備份。
rem ============================================================
docker volume inspect %VOL% >nul 2>&1
if errorlevel 1 (
  echo [錯誤] 找不到資料 volume %VOL%，中止備份。
  echo        平台還沒啟動過，或資料在舊前綴 volume 裡（見下方）。
  call :warnold
  pause
  exit /b 1
)
docker run --rm -v %VOL%:/data alpine sh -c "test -n \"$(ls -A /data)\"" >nul 2>&1
if errorlevel 1 (
  echo [錯誤] 資料 volume %VOL% 是空的，中止備份，不產生假備份。
  echo        若你用舊版 compose 啟動過，論文可能在舊前綴 volume，
  echo        請先執行 start-next.bat 依遷移警告複製回 %VOL% 再備份。
  call :warnold
  pause
  exit /b 1
)
call :warnold

mkdir "%OUTDIR%" 2>nul

echo [1/2] 備份 image（docker save，約 87MB）...
docker image inspect %IMAGE% >nul 2>&1
if errorlevel 1 (
  echo [警告] 找不到 image %IMAGE%，跳過。請先 start-next.bat build/load 一次。
) else (
  docker save %IMAGE% -o "%OUTDIR%\emba-thesis-platform-next-1.8.18-dev.tar"
  if errorlevel 1 echo [錯誤] image 備份失敗。
)

echo.
echo [2/2] 備份資料 volume %VOL%...
docker run --rm -v %VOL%:/data -v "%CD%\%OUTDIR%":/backup alpine tar czf /backup/emba-next-data-%TS%.tar.gz -C /data .
if errorlevel 1 (
  echo [錯誤] volume 備份失敗。
  pause
  exit /b 1
)

echo.
echo 備份完成，檔案在 %OUTDIR%\：
for %%F in ("%OUTDIR%\*") do echo   %%~nxF  ^(%%~zF bytes^)
echo.
echo 還原方式：
echo   image：docker load -i emba-thesis-platform-next-1.8.18-dev.tar
echo   資料：docker volume create %VOL% 後，
echo         docker run --rm -v %VOL%:/data -v "%%CD%%":/backup alpine tar xzf /backup/emba-next-data-%TS%.tar.gz -C /data
echo.
pause
endlocal
exit /b 0

:warnold
set OLDVOLS=
for /f "delims=" %%v in ('docker volume ls --format "{{.Name}}" ^| findstr /r "_emba-next-data$"') do (
  set OLDVOLS=!OLDVOLS! %%v
)
if defined OLDVOLS (
  echo [提醒] 偵測到舊前綴 volume：!OLDVOLS!
  echo        這些不在本次備份範圍內；確認資料已遷移回 %VOL% 後，
  echo        才可自行刪除舊 volume。
  echo.
)
goto :eof
