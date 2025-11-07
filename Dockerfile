# Используем официальный образ Python
FROM python:3.10-slim

# Устанавливаем переменные окружения
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    POETRY_VERSION=1.7.1 \
    POETRY_HOME="/opt/poetry" \
    POETRY_NO_INTERACTION=1 \
    POETRY_VIRTUALENVS_CREATE=false \
    POETRY_CACHE_DIR=/tmp/poetry_cache

# Устанавливаем системные зависимости
RUN apt-get update && apt-get install -y \
    gcc \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# Устанавливаем Poetry
RUN pip install "poetry==$POETRY_VERSION"

# Создаем рабочую директорию
WORKDIR /app

# Копируем файлы зависимостей
COPY pyproject.toml poetry.lock* ./

# Устанавливаем зависимости без создания виртуального окружения
RUN poetry install --no-dev --no-root && rm -rf $POETRY_CACHE_DIR

# Копируем весь проект
COPY ./mysite /app/

# Создаем директорию для статических файлов и медиа
RUN mkdir -p /app/staticfiles /app/uploads

# Собираем статические файлы
RUN python manage.py collectstatic --noinput || true

# Применяем миграции при запуске
RUN chmod +x /app/manage.py

# Открываем порт
EXPOSE 8000

# Команда запуска приложения с Gunicorn
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "3", "--timeout", "120", "mysite.wsgi:application"]
