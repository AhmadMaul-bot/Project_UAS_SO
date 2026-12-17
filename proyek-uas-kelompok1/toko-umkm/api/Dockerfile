FROM python:3.12-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
RUN useradd -u 10001 -M -s /usr/sbin/nologin app
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
USER 10001
EXPOSE 8000
# jumlah worker diambil dari env WEB_CONCURRENCY (default gunicorn: 1)
CMD ["gunicorn","-b","0.0.0.0:8000","--worker-class","gthread","--threads","4","--timeout","60","app:app"]
