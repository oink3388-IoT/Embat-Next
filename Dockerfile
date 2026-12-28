# EMBA 論文寫作平台 — Docker 單機版 NEXT 1.8.18-dev（單一 image：前端 + 後端 + SQLite）
# 同學用法見 docker-compose.yml 與說明文件；雲端版仍用 backend/Dockerfile，不受影響。

# ---- Stage 1: 建置前端 ----
FROM node:20-alpine AS frontend-build
WORKDIR /build
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci
COPY frontend/ ./
RUN npm run build

# ---- Stage 2: Python runtime ----
FROM python:3.12-slim
LABEL org.opencontainers.image.version="1.8.18-dev" \
      org.opencontainers.image.title="emba-thesis-platform-next"
WORKDIR /app
COPY backend/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY backend/app ./app
COPY --from=frontend-build /build/dist ./static

# 單機版預設：SQLite + 資料目錄 /data（掛 volume 持久化）、文獻 PDF 存 /data/uploads（同 volume，更新 image 不遺失）、首次啟動種子 admin/admin 強制改密碼
# JWT_SECRET 未設定時自動產生並存 /data/.jwt_secret（重啟不換值）
ENV PORT=8000 \
    DATA_DIR=/data \
    STATIC_DIR=/app/static \
    SEED_ADMIN=1 \
    UPLOAD_DIR=/data/uploads \
    DATABASE_URL=sqlite:////data/emba.db
VOLUME ["/data"]
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/api/health')" || exit 1
CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
