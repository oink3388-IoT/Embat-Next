@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
title EMBA 論文平台 NEXT 1.8.16-dev - 備份

set IMAGE=emba-thesis-platform-next:1.8.16-dev

rem --- 時間戳 yyyyMMdd-HHmm ---
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmm"') do set TS=%%i
set OUTDIR=backup-%TS%
mkdir "%OUTDIR%" 2>nul

echo ============================================
echo  備份 NEXT 1.8.16-dev 到 %OUTDIR%\
echo ============================================
echo.

docker info >nul 2>&1
if errorlevel 1 (
  echo [錯誤] Docker 沒有在跑。請先開啟 Docker Desktop 再重跑。
  pause
  exit /b 1
)

echo [1/2] 備份 image（docker save，約 87MB）...
docker image inspect %IMAGE% >nul 2>&1
if errorlevel 1 (
  echo [警告] 找不到 image %IMAGE%，跳過。請先 start-next.bat build/load 一次。
) else (
  docker save %IMAGE% -o "%OUTDIR%\emba-thesis-platform-next-1.8.16-dev.tar"
  if errorlevel 1 echo [錯誤] image 備份失敗。
)

echo.
echo [2/2] 備份資料 volume emba-next-data...
docker volume inspect emba-next-data >nul 2>&1
if errorlevel 1 (
  echo [警告] 找不到 volume emba-next-data（還沒啟動過？），跳過。
) else (
  docker run --rm -v emba-next-data:/data -v "%CD%\%OUTDIR%":/backup alpine tar czf /backup/emba-next-data-%TS%.tar.gz -C /data .
  if errorlevel 1 echo [錯誤] volume 備份失敗。
)

echo.
echo 備份完成，檔案在 %OUTDIR%\：
dir /b "%OUTDIR%"
echo.
echo 還原方式：
echo   image：docker load -i emba-thesis-platform-next-1.8.16-dev.tar
echo   資料：docker volume create emba-next-data 後，
echo         docker run --rm -v emba-next-data:/data -v "%%CD%%":/backup alpine tar xzf /backup/emba-next-data-%TS%.tar.gz -C /data
echo.
pause
endlocal
