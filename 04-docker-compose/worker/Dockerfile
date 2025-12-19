FROM python:3.10-slim

WORKDIR /app

RUN pip install --no-cache-dir redis

COPY . .

RUN addgroup --system appgroup && adduser --system --ingroup appgroup appuser
USER appuser

CMD ["python", "worker.py"]
