FROM python:3.12-slim-bookworm AS builder

ENV PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1 \
    VIRTUAL_ENV=/venv/main \
    PATH=/venv/main/bin:$PATH

RUN python -m venv /venv/main && \
    pip install --upgrade pip setuptools wheel && \
    pip install \
      "click>=8.1,<9" \
      "spacy==3.8.14" \
      "spacy-curated-transformers==0.2.2" \
      "https://github.com/explosion/spacy-models/releases/download/en_core_web_trf-3.8.0/en_core_web_trf-3.8.0-py3-none-any.whl" && \
    python -c "import spacy, spacy_curated_transformers; spacy.load('en_core_web_trf'); print('ok')" && \
    find /venv/main -type d -name '__pycache__' -prune -exec rm -rf {} + && \
    find /venv/main -type f -name '*.pyc' -delete && \
    rm -rf /root/.cache/pip

FROM vastai/pytorch:2.12.0-cu126-cuda-12.9-mini-py312-2026-06-15 AS runtime

ENV PYTHONUNBUFFERED=1 \
    VIRTUAL_ENV=/venv/main \
    PATH=/venv/main/bin:$PATH

COPY --from=builder /venv/main /venv/main

WORKDIR /app

CMD ["python", "-c", "import spacy, spacy_curated_transformers; print(spacy.load('en_core_web_trf').pipe_names)"]
