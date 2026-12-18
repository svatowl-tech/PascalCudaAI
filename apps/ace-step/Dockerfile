# ACE-Step (Sun-Bear sampler) rebuilt for NVIDIA Pascal (sm_61).
#
# The upstream ACE-Music/ACE-Step Dockerfile already pins torch cu126 (which HAS
# sm_61 wheels), BUT its CMD runs  `--bf16 true` and Pascal has no bf16
# (FP16 was also dropped). On a P104-100 that makes ACE-Step crash at startup.
#
# This image = upstream ACE-Step built identically, but the default command
# passes `--bf16 false` so it runs in FP32 on Pascal.
#
# Publishes to: ghcr.io/svatowl-tech/ace-step-pascal:{latest,cu126}

FROM nvidia/cuda:12.6.0-runtime-ubuntu22.04 AS base

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=7865 \
    HF_HUB_ENABLE_HF_TRANSFER=1 \
    DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3.10 python3-pip python3-venv python3-dev build-essential \
    git curl wget \
    && apt-get clean && rm -rf /var/lib/apt/lists/* \
    && ln -s /usr/bin/python3 /usr/bin/python

RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

RUN useradd -m -u 1001 appuser
WORKDIR /app

RUN git clone https://github.com/ace-step/ACE-Step.git .

RUN pip3 install --no-cache-dir --upgrade pip \
    && pip3 install --no-cache-dir hf_transfer peft \
    && pip3 install --no-cache-dir -r requirements.txt --extra-index-url https://download.pytorch.org/whl/cu126 \
    && pip3 install --no-cache-dir .

RUN mkdir -p /app/outputs /app/checkpoints /app/logs && chown -R appuser:appuser /app/outputs /app/checkpoints /app/logs

USER appuser

# --bf16 false  => run FP32 so it works on Pascal (sm_61)
CMD ["python3", "acestep/gui.py", "--server_name", "0.0.0.0", "--bf16", "false"]
