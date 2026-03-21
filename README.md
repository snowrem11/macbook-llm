# macbook-llm

Локальная LLM (Qwen2.5-0.5B) для MacBook Air 2010 (2 ГБ RAM, Debian 12)

## Быстрый старт

### Установка одной командой

```bash
git clone https://github.com/snowrem11/macbook-llm.git
cd macbook-llm
sudo ./install.sh
```

### Использование

```bash
# Интерактивный чат (терминал)
qwen

# HTTP-сервер (OpenAI-совместимый API) через systemd
systemctl start macbook-llm.service
systemctl status macbook-llm.service

# Запрос к серверу (пример)
curl http://127.0.0.1:8080/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"messages": [{"role": "user", "content": "Привет!"}]}'
```

## Требования

* Debian 12 (Bookworm)
* Python 3.11+
* Минимум 1.5 ГБ свободной RAM
* Интернет для загрузки модели (~300 МБ)

## Модель

* **Название:** Qwen2.5-0.5B-Instruct
* **Формат:** GGUF (Q4\_K\_M квантование)
* **Размер:** ~300 МБ
* **Источник:** [HuggingFace](https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF)

## Архитектура

| Компонент | Назначение |
|---|---|
| `qwen` | Интерактивный CLI-чат с историей диалога |
| `macbook-llm.service` | systemd-сервис с OpenAI-совместимым HTTP API (порт 8080) |
| `/opt/macbook-llm-venv` | Виртуальное окружение Python (изолированные зависимости) |

## Оптимизация для слабого железа

* Размер контекста: 512 токенов
* Квантование: Q4\_K\_M (баланс качество/память)
* История диалога: последние 6 пар сообщений (экономия RAM)
* Chat template: `chatml` (нативный формат Qwen-Instruct)

## Команды systemd

```bash
systemctl start macbook-llm.service    # Запуск
systemctl stop macbook-llm.service     # Остановка
systemctl enable macbook-llm.service   # Автозапуск при загрузке
systemctl status macbook-llm.service   # Статус
journalctl -u macbook-llm -f           # Логи в реальном времени
```

## Структура

```
macbook-llm/
├── install.sh              # Скрипт установки
├── qwen                    # CLI-скрипт запуска (интерактивный чат)
├── macbook-llm.service     # systemd-сервис (HTTP API)
└── README.md               # Документация
```

## Лицензия

MIT
