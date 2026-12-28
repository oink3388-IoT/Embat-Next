# Embat-Next — EMBA 論文寫作平台 Docker 單機版

> **Docker 版版本：1.8.18-dev（Pre-release）**
> NEXT 功能已合併至雲端正式版並部署 **v1.8.23**：https://thesis.stevewang1122.com/
> 雲端版較新（含附件待補還原、文獻包分片/直傳上傳修復）；Docker 單機版停在 1.8.18-dev，功能大致一致，考慮雲端通道與資料庫免費存儲空間限制，請使用Docker版本：資料全在本機用 Docker，雲端架構僅供原開發者部署測試。

## 下載

**👉 [v1.8.18-dev Release 下載頁](https://github.com/oink3388-IoT/Embat-Next/releases/tag/v1.8.18-dev)**（測試版 / Pre-release）

- **Docker image tar（安裝用這個）**：[emba-thesis-platform-next-1.8.18-dev.tar](https://github.com/oink3388-IoT/Embat-Next/releases/download/v1.8.18-dev/emba-thesis-platform-next-1.8.18-dev.tar)
- **說明書 PDF**：[EMBA-Thesis-Platform-Manual-1.8.18-dev.pdf](https://github.com/oink3388-IoT/Embat-Next/releases/download/v1.8.18-dev/EMBA-Thesis-Platform-Manual-1.8.18-dev.pdf)（67 頁）；HTML 版也在本 repo：[docs/manual-1.8.18-dev.html](docs/manual-1.8.18-dev.html)（每次更新同步放本 repo）
- `emba-next-bat-1.8.18-dev.zip` — Windows 啟動/停止/備份 bat（Release 資產）
- `emba-thesis-platform-next-1.8.18-dev-source.tar.gz` — 原始碼＋Dockerfile＋docker-compose.yml（Release 資產，想自己 build image 時用）

### 安裝三步驟（Windows + Docker Desktop）

1. 下載 tar（連結在上方），安裝並啟動 Docker Desktop，等它顯示 Running。
2. 載入 image：

   ```powershell
   docker load -i emba-thesis-platform-next-1.8.18-dev.tar
   ```

3. 執行 `start-next.bat`（本 repo 根目錄，或 bat zip 解壓後），瀏覽器開啟 http://localhost:8001 。首次登入 `admin` / `admin`，登入後強制改密碼。

## 安裝（自己 build 原始碼）

1. 安裝並啟動 Docker Desktop，等它顯示 Running。
2. 解壓原始碼 tar.gz 到一個資料夾，bat zip 解壓到同一資料夾。
3. 執行 `start-next.bat`：找不到 image 時自動用原始碼 build（首次需要幾分鐘），啟動後開啟 http://localhost:8001
4. 首次登入 `admin` / `admin`，登入後強制改密碼。

不用 bat 也可以在資料夾內執行：

```powershell
docker compose up -d --build
```

- 網址：http://localhost:8001
- Container：`emba-thesis-next`；Volume：`emba-next-data`（資料持久化，更新 image 不遺失）
- 與正式 Docker 版（8000 / emba-data）隔離，可並存。

## 更新

```powershell
docker compose down
docker rm -f emba-thesis-next
# 換上新版原始碼後
docker compose up -d --build
```

資料在 volume `emba-next-data`，更新不影響既有論文。**不要**執行 `docker compose down -v`，那會刪掉資料 volume。

## 停止與備份

- 停止：`stop-next.bat` 或 `docker compose down`
- 備份：`backup-next.bat`（備份 volume 資料）；也建議定期在平台內匯出封存 JSON 與文獻 bundle。

## 版本說明（1.8.18-dev 重點）

- 修「換資料夾啟動論文不見」volume 根因：資料 volume 名稱固定 `emba-next-data`（compose 寫死 name），compose 與 start-next.bat 共用同一資料庫
- start-next.bat 遷移保護：偵測舊前綴 volume（`*_emba-next-data`），正式 volume 為空時跳警告並給複製遷移指令，不靜默開空機
- backup-next.bat 備份前驗證 volume 非空，空則中止，不產生假備份
- 1.8.17-dev：引用 chip 選單加文獻附件清單（原文/譯稿/補充/筆記點開另開分頁）
- 以下為 1.8.16-dev 以前功能：

- 引用引擎：敘述式/括號式引用、文獻類型八種、APA 7 組裝＋斜體、APA 檢查＋DOI 重抓、APA 排序
- 文獻多附件、引用標記可點開 PDF、純文字引用轉標記、表說去重＋草稿清理
- 論文檢查：無支撐主張、文獻描述一致性、訪談大綱對應、文體掃描、送審前檢查清單
- AI 評審模式、AI 紀錄原文彈出＋採納比對、外部 AI PDF 匯入
- 48 章論文框架、章節拖拉排序（編號用戶自編）

詳細操作見說明書 PDF。

## 注意

- Docker 版為 Pre-release，雲端版（v1.8.23）為正式版且較新；重要論文請保留 Word 母版與封存備份。
- AI 功能為 BYOK（自備 LLM API 金鑰），平台不提供金鑰；金鑰只存本機資料庫，不要分享。
- 問題回報請附版本號（頁尾顯示）與截圖。
