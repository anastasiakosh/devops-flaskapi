FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
PYTHONUNBUFFERED=1 \
PIP_NO_CACHE_DIR=1 \
APP_HOME=/app \
PORT=8000 \
APP_NAME=flask-api

WORKDIR $APP_HOME

RUN apt-get update && apt-get install -y --no-install-recommends \
build-essential \
&& rm -rf /var/lib/apt/lists/*

COPY app/requirements.txt ./requirements.txt
RUN pip install -r requirements.txt

RUN useradd -m -u 10001 appuser

COPY app/ ./

RUN chown -R appuser:appuser $APP_HOME
USER appuser

EXPOSE 8000

CMD ["gunicorn", "wsgi:app", "-w", "2", "-b", "0.0.0.0:8000", "--timeout", "60"]

