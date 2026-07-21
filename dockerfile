
FROM python:3.12-slim

WORKDIR /app

# Install dependencies for sqlite3
RUN apt-get update && \
  apt-get install -y sqlite3 && \
  rm -rf /var/lib/apt/lists/*

# Install poetry
RUN pip install --no-cache-dir poetry

COPY pyproject.toml poetry.lock /app/
RUN poetry config virtualenvs.create false
RUN poetry install --no-interaction --no-root

COPY . /app

# Initialize an empty SQLite database
RUN sqlite3 /app/app/database.db ""

EXPOSE 8000

CMD ["poetry", "run", "uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]

USER 65532:65532
HEALTHCHECK --interval=30s --timeout=3s CMD curl -f http://localhost:8000/ || exit 1
