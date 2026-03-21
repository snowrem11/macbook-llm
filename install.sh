#!/bin/bash

# Установка LLM на MacBook Air 2010 (Debian 12)
# Модель: Qwen2.5-0.5B-Instruct

set -e

# ── Проверка root ──────────────────────────────────────────────────────────────
if [ "$EUID" -ne 0 ]; then
    echo "Ошибка: запустите скрипт от root: sudo ./install.sh"
    exit 1
fi

MODEL_DIR="/opt/models"
MODEL_FILE="qwen2.5-0.5b-instruct-q4_k_m.gguf"
MODEL_URL="https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF/resolve/main/qwen2.5-0.5b-instruct-q4_k_m.gguf"
MODEL_SIZE_MIN=250000000  # минимум ~250 МБ для валидного файла

echo "=== Установка macbook-llm ==="

# 1. Обновление пакетов
echo "[1/5] Обновление пакетов..."
apt-get update -q

# 2. Установка зависимостей
echo "[2/5] Установка зависимостей..."
apt-get install -y python3 python3-pip python3-venv curl

# 3. Установка llama-cpp-python в виртуальное окружение
echo "[3/5] Установка llama-cpp-python..."
VENV_DIR="/opt/macbook-llm-venv"
if [ ! -d "$VENV_DIR" ]; then
    python3 -m venv "$VENV_DIR"
fi
"$VENV_DIR/bin/pip" install --quiet --upgrade pip
"$VENV_DIR/bin/pip" install --quiet llama-cpp-python

# 4. Скачивание модели
echo "[4/5] Скачивание модели Qwen2.5-0.5B..."
mkdir -p "$MODEL_DIR"

DEST="$MODEL_DIR/$MODEL_FILE"
PART="$DEST.part"

# Проверяем, существует ли уже валидный файл нужного размера
if [ -f "$DEST" ]; then
    ACTUAL_SIZE=$(stat -c%s "$DEST")
    if [ "$ACTUAL_SIZE" -ge "$MODEL_SIZE_MIN" ]; then
        echo "Модель уже существует и выглядит корректной, пропускаем загрузку."
    else
        echo "Найден неполный файл модели (${ACTUAL_SIZE} байт), перезагружаем..."
        rm -f "$DEST"
    fi
fi

if [ ! -f "$DEST" ]; then
    echo "Загрузка (~300 МБ), это может занять несколько минут..."
    curl -L --progress-bar -o "$PART" "$MODEL_URL"

    # Проверяем размер скачанного файла
    PART_SIZE=$(stat -c%s "$PART")
    if [ "$PART_SIZE" -lt "$MODEL_SIZE_MIN" ]; then
        rm -f "$PART"
        echo "Ошибка: загруженный файл слишком мал (${PART_SIZE} байт). Проверьте URL и интернет-соединение."
        exit 1
    fi

    mv "$PART" "$DEST"
    echo "Модель успешно загружена: $DEST"
fi

# 5. Установка скрипта запуска
echo "[5/5] Установка скрипта запуска..."
SCRIPT_DIR="$(dirname "$0")"
cp "$SCRIPT_DIR/qwen" /usr/local/bin/qwen
chmod +x /usr/local/bin/qwen

# 6. Установка systemd-сервиса
echo "Настройка автозапуска..."
cp "$SCRIPT_DIR/macbook-llm.service" /etc/systemd/system/
systemctl daemon-reload
systemctl enable macbook-llm.service

echo ""
echo "=== Установка завершена! ==="
echo ""
echo "Использование:"
echo "  qwen                                    - интерактивный чат"
echo "  systemctl start macbook-llm.service     - запустить HTTP-сервер"
echo "  systemctl status macbook-llm.service    - проверить статус"
echo "  journalctl -u macbook-llm -f            - смотреть логи"
echo ""
