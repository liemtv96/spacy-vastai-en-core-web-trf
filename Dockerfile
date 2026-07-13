FROM vastai/pytorch:2.12.0-cu126-cuda-12.9-mini-py312-2026-06-15

ENV PYTHONUNBUFFERED=1

WORKDIR /app

RUN . /venv/main/bin/activate && \
    pip install --no-cache-dir --upgrade pip

RUN . /venv/main/bin/activate && \
    pip install --no-cache-dir \
      "spacy==3.8.14" \
      "spacy-curated-transformers==0.2.2" \
      "https://github.com/explosion/spacy-models/releases/download/en_core_web_trf-3.8.0/en_core_web_trf-3.8.0-py3-none-any.whl"

# Optional: force model load at build time so fail fast if the image is broken
RUN . /venv/main/bin/activate && \
    python -c "import spacy, spacy_curated_transformers; spacy.load('en_core_web_trf'); print('ok')"