
FROM python:3.11-slim

WORKDIR /app

ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

# Install application dependencies
COPY requirements-serve.txt .
RUN pip install --no-cache-dir -r requirements-serve.txt

# Install CPU-only PyTorch
RUN pip install --no-cache-dir \
    torch --index-url https://download.pytorch.org/whl/cpu

# Install unzip and download the production model
RUN apt-get update && apt-get install -y --no-install-recommends curl unzip \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p models \
    && curl -fL https://github.com/shradhatcodes/ticketrouter/releases/download/model-v1.0.0/ticketrouter-model-v1.zip -o /tmp/model.zip \
    && unzip /tmp/model.zip -d models \
    && rm /tmp/model.zip

# Copy backend and model source code
COPY app/ ./app/
COPY src/ ./src/

# Render provides PORT at runtime
CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
