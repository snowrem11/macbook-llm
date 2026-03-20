#!/bin/bash
# Установка LLM на MacBook Air 2010 (Debian 12)
# Модель: Qwen2.5-0.5B-Instruct

set -e

MODEL_DIR="/opt/models"
MODEL_FILE="qwen2.5-0.5b-instruct-q4_k_m.gguf"
MODEL_URL="https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF/resolve/main/qwen2.5-0.5b-instruct-q4_k_m.gguf"

echo "=== Установка macbook-llm ==="

# 1. Обновление пакетов
echo "[1/5] Обновление пакетов..."
apt update

# 2. Установка зависимостей
echo "[2/5] Установка зависимостей..."
apt install -y python3 python3-pip curl

# 3. Установка llama-cpp-python
echo "[3/5] Установка llama-cpp-python..."
pip3 install --break-system-packages llama-cpp-python

# 4. Скачивание модели
echo "[4/5] Скачивание модели Qwen2.5-0.5B..."
mkdir -p $MODEL_DIR
if [ ! -f "$MODEL_DIR/$MODEL_FILE" ]; then
    curl -L -o "$MODEL_DIR/$MODEL_FILE" "$MODEL_URL"
else
    echo "Модель уже существует, пропускаем загрузку."
fi

# 5. Установка скрипта запуска
echo "[5/5] Установка скрипта запуска..."
cp "$(dirname "$0")/qwen" /usr/local/bin/qwen
chmod +x /usr/local/bin/qwen

# 6. Установка systemd-сервиса
echo "Настройка автозапуска..."
cp "$(dirname "$0")/macbook-llm.service" /etc/systemd/system/
systemctl daemon-reload
systemctl enable macbook-llm.service

echo ""
echo "=== Установка завершена! ==="
echo ""
echo "Использование:"
echo "  qwen              - запустить интерактивный чат"
echo "  systemctl start macbook-llm.service  - запустить сервер"
echo "  systemctl status macbook-llm.service - проверить статус"
echo ""
