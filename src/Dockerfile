ARG REPOSITORY_URL=""
FROM ${REPOSITORY_URL}/base/python:3.12.11-slim

RUN apt-get update \
    && apt-get install --no-install-recommends -y \
        # deps for installing poetry
        curl \
        # deps for building python deps
        build-essential \
        # deps for using opencv
        libgl1-mesa-glx

ENV LD_LIBRARY_PATH="$LD_LIBRARY_PATH:/usr/local/lib" \
    PYTHONUNBUFFERED=1 \
    LC_ALL=C

WORKDIR /app/

# Copy poetry.lock* in case it doesn't exist in the repo
COPY ./src/pyproject.toml ./src/poetry.lock* /app/

# Upgrade pip version so cryptography wheel could be installed
RUN pip install pip==23.1.2 poetry~=1.5.1 && poetry config virtualenvs.create false && \
    poetry install --no-interaction --no-ansi --no-root

COPY ./src /app

ENV PYTHONPATH=/app
