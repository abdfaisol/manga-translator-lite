# syntax=docker/dockerfile:1
FROM python:3.10-slim

ENV PYTHONUNBUFFERED=1 \
    DEBIAN_FRONTEND=noninteractive \
    OPENBLAS_NUM_THREADS=4 \
    LOCALAPPDATA=/root/.local/share

# Install dependencies sistem untuk OpenCV, font rendering, & image processing
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libgl1 \
    libglib2.0-0 \
    libgomp1 \
    libfontconfig1 \
    libharfbuzz0b \
    libfribidi0 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy dependency list
COPY requirements.txt .

# Install dependencies (gunakan torch cpu agar image tidak membengkak berpuluh-puluh GB)
RUN pip install --no-cache-dir torch torchvision --index-url https://download.pytorch.org/whl/cpu && \
    pip install --no-cache-dir fastapi uvicorn[standard] python-multipart && \
    pip install --no-cache-dir -r requirements.txt

# Copy source code project
COPY . .

# Buat direktori config dan copy default config jika ada
RUN mkdir -p /root/.local/share/MangaTranslator

EXPOSE 8000

# Jalankan API server
CMD ["python", "api.py", "--host", "0.0.0.0", "--port", "8000"]
