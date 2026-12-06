# The recipe for your container image. Azure builds it for you with `az acr build`.
FROM python:3.12-slim

WORKDIR /app

# Install packages first, so this layer is reused when only your code changes.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py .

EXPOSE 80
CMD ["gunicorn", "--bind", "0.0.0.0:80", "--workers", "2", "--timeout", "120", "app:app"]
