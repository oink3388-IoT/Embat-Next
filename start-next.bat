@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
title EMBA 論文平台 NEXT 1.8.16-dev - 啟動

set IMAGE=emba-thesis-platform-next:1.8.16-dev
set TAR=emba-thesis-platform-next-1.8.16-dev.tar
set URL=http://localhost:8001

echo ============================================
echo  EMBA 論文平台 NEXT 1.8.16-dev（本機測試版）
echo  網址：%URL%
echo ============================================
echo.

docker info >nul 2>&1
if errorlevel 1 (
  echo [錯誤] Docker 沒有在跑。請先開啟 Docker Desktop，等它顯示 Running 再重跑這個檔案。
  pause
  exit /b 1
)

rem --- image 不存在時：先找 tar 載入，找不到就用原始碼 build ---
docker image inspect %IMAGE% >nul 2>&1
if errorlevel 1 (
  if exist "%TAR%" (
    echo 找不到 image，從 %TAR% 載入中（約 87MB，請稍候）...
    docker load -i "%TAR%"
    if errorlevel 1 (
      echo [錯誤] tar 載入失敗。
      pause
      exit /b 1
    )
  ) else (
    echo 找不到 image 也找不到 %TAR%，改用原始碼 build（需要本資料夾有 Dockerfile 與原始碼）...
  )
)

rem --- 有 docker-compose.yml 用 compose；沒有就直接 docker run ---
if exist "docker-compose.yml" (
  docker image inspect %IMAGE% >nul 2>&1
  if errorlevel 1 (
    echo 啟動中（首次 build 需要幾分鐘）...
    docker compose up -d --build
  ) else (
    echo 啟動中...
    docker compose up -d
  )
) else (
  echo 找不到 docker-compose.yml，改用 docker run 啟動...
  docker volume create emba-next-data >nul
  docker rm -f emba-thesis-next >nul 2>&1
  docker run -d --name emba-thesis-next --restart unless-stopped -p 8001:8000 -v emba-next-data:/data -e SEED_ADMIN=1 %IMAGE%
)

if errorlevel 1 (
  echo [錯誤] 啟動失敗，請看上方訊息。常見原因：8001 port 被占用、Docker Desktop 未啟動。
  pause
  exit /b 1
)

echo.
echo 等待服務就緒...
timeout /t 5 /nobreak >nul
start "" "%URL%"
echo.
echo 已啟動：%URL%
echo 首次登入 admin / admin，登入後會強制改密碼。
echo 停止請執行 stop-next.bat；備份請執行 backup-next.bat。
echo.
pause
endlocal
