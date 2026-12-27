@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
title EMBA 論文平台 NEXT 1.8.16-dev - 停止

echo 停止 NEXT 測試版（資料 volume emba-next-data 保留，不會刪除）...
echo.

if exist "docker-compose.yml" (
  docker compose down
) else (
  docker stop emba-thesis-next
)

if errorlevel 1 (
  echo [錯誤] 停止失敗，Docker Desktop 是否有在跑？
  pause
  exit /b 1
)

echo.
echo 已停止。資料還在 volume emba-next-data，下次 start-next.bat 會接續使用。
echo 注意：不要執行 docker compose down -v，那會把測試資料一起刪掉。
echo.
pause
endlocal
