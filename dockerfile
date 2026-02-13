# Небходимо использовать конкретную версию образа, необходимую для запуска приложения
FROM python:3.15-rc-trixie

WORKDIR /app

# В начале копировать только requirements.txt для переиспользования слоя
COPY requirements.txt .

# Обновить pip и поставить зависимости без кэша,  
# создать отдельного пользователя для безопасности, все выполнить в одном RUN
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt && \
    useradd -s /bin/bash -m -u 1000 appuser && chown -R appuser:appuser /app && \
    chmod 755 /app
    
# Копируем остальные файлы проекта
COPY . .

USER appuser

EXPOSE 5000

# В целом можно оставить и так, если это не продуктовое решение, но в основном используют связку flask + Gunicorn.
# Поэтому можно выбрать один из двух вариантов
CMD ["python", "app.py"]
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "app:app"]