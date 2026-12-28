@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"
title EMBA 論文平台 NEXT 1.8.18-dev - 啟動

set IMAGE=emba-thesis-platform-next:1.8.18-dev
set TAR=emba-thesis-platform-next-1.8.18-dev.tar
set URL=http://localhost:8001
set VOL=emba-next-data

echo ============================================
echo  EMBA 論文平台 NEXT 1.8.18-dev（本機測試版）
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

rem ============================================================
rem 遷移保護（1.8.18-dev）：舊版 compose 未寫死 volume 名稱，
rem 資料可能在 <資料夾名>_emba-next-data 前綴 volume 裡。
rem 若正式 volume %VOL% 是空的、但舊前綴 volume 存在，
rem 先警告並給複製指令，不得靜默掛空資料庫讓人以為論文不見。
rem ============================================================
set OLDVOLS=
for /f "delims=" %%v in ('docker volume ls --format "{{.Name}}" ^| findstr /r "_emba-next-data$"') do (
  set OLDVOLS=!OLDVOLS! %%v
)
if defined OLDVOLS (
  rem 判斷正式 volume 是否為空（不存在視為空；需要 image 才能檢查，
  rem image 不存在走 build 路徑時保守視為空、一律警告）
  set VOLEMPTY=1
  docker volume inspect %VOL% >nul 2>&1
  if not errorlevel 1 (
    docker image inspect %IMAGE% >nul 2>&1
    if not errorlevel 1 (
      docker run --rm -v %VOL%:/data --entrypoint sh %IMAGE% -c "test -n \"$(ls -A /data)\"" >nul 2>&1
      if not errorlevel 1 set VOLEMPTY=0
    )
  )
  if "!VOLEMPTY!"=="1" (
    echo.
    echo ============================================================
    echo  [警告] 偵測到舊版資料 volume，但正式 volume %VOL% 是空的！
    echo ============================================================
    echo  舊前綴 volume：!OLDVOLS!
    echo.
    echo  這是舊版 compose 依資料夾名加前綴留下的資料庫，
    echo  你的論文很可能在裡面，沒有被刪。直接啟動會開一台
    echo  空機，看起來像論文不見。
    echo.
    echo  遷移方式（先停止平台，再逐一複製你需要的那個舊 volume）：
    for %%v in (!OLDVOLS!) do (
      echo    docker run --rm -v %%v:/from -v %VOL%:/to --entrypoint sh %IMAGE% -c "cp -a /from/. /to/"
    )
    echo  複製完成後重新執行 start-next.bat 即可。
    echo  在確認前不要執行 docker volume prune 或 docker compose down -v。
    echo.
    set /p GOON="仍要以空資料庫啟動嗎？輸入 Y 繼續，其他鍵中止："
    if /i not "!GOON!"=="Y" (
      echo 已中止啟動。請先依上方指令遷移舊資料。
      pause
      exit /b 1
    )
    echo 你選擇以空資料庫啟動，舊 volume 保留不動。
    echo.
  )
)

rem --- 有 docker-compose.yml 用 compose；沒有就直接 docker run ---
rem 兩條路徑的 volume 名稱自 1.8.18-dev 起統一為 %VOL%（compose 已寫死 name）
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
  docker volume create %VOL% >nul
  docker rm -f emba-thesis-next >nul 2>&1
  docker run -d --name emba-thesis-next --restart unless-stopped -p 8001:8000 -v %VOL%:/data -e SEED_ADMIN=1 %IMAGE%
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
echo 資料 volume：%VOL%（名稱固定，換資料夾啟動不會換資料庫）
echo 停止請執行 stop-next.bat；備份請執行 backup-next.bat。
echo.
pause
endlocal
