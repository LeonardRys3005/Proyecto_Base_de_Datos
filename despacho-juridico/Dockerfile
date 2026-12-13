FROM python:3.12-slim
RUN apt-get update && apt-get install -y --no-install-recommends postgresql-client bc \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /repo
COPY app/requirements.txt app/requirements.txt
RUN pip install --no-cache-dir -r app/requirements.txt
COPY . .
RUN chmod +x db/*.sh db/poblar/*.sh tests/*.sh
EXPOSE 8000
CMD ["gunicorn", "-b", "0.0.0.0:8000", "--workers", "2", "--chdir", "app", "app:app"]
