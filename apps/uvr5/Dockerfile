# UVR5 — Pascal-compatible rebuild (published).
# Upstream AdamRopelewski/UVR5-UI-Docker has NO published Docker image — the
# store app relied on Umbrel building from a remote git context, which Umbrel
# does not do (it only docker-pulls). This image builds the same stack
# (python:3.10.12-slim + CUDA 12.1 + torch 2.4.0+cu121) and publishes it so the
# store can button-install. torch 2.4.0+cu121 already ships sm_61 (Pascal)
# wheels, so no torch swap is needed — this is a publish build of the upstream
# source.
#
# Build context is the PascalCudaAI repo root; the vendored UVR5-UI-Docker
# source lives in the apps/uvr5/src submodule.
#
# Publish result: ghcr.io/svatowl-tech/uvr5-pascal:latest (cu126)

FROM python:3.10.12-slim

WORKDIR /UVR5-UI-Docker

RUN apt-get update \
    && apt-get install --no-install-recommends -y \
        ffmpeg \
        wget \
        curl \
        ca-certificates \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install CUDA 12.1 and cuDNN 9
RUN wget -q https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2004/x86_64/cuda-keyring_1.0-1_all.deb \
    && dpkg -i cuda-keyring_1.0-1_all.deb \
    && rm cuda-keyring_1.0-1_all.deb \
    && apt-get update \
    && apt-get install --no-install-recommends -y \
        cuda-toolkit-12-1 \
        libcudnn9-cuda-12 \
    && rm -rf /var/lib/apt/lists/*

# Vendored upstream source
COPY apps/uvr5/src/requirements.txt .

RUN python -m pip install --upgrade pip \
    && pip install -U -r requirements.txt

COPY apps/uvr5/src/ .

ENV PATH="/UVR5-UI-Docker/env/bin:$PATH"
ENV PYTHONUNBUFFERED=1

VOLUME [ "/UVR5-UI-Docker/models", "/UVR5-UI-Docker/inputs", "/UVR5-UI-Docker/outputs" ]

CMD ["python", "app.py"]