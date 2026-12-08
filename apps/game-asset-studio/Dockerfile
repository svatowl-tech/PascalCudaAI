# GameAssetStudio — Pascal/CUDA-12.6 rebuild.
# Upstream JaySpiffy/GameAssetStudio ships a CUDA-13.0/sm_120 (Blackwell) image
# with no sm_61 (Pascal) wheels. This image rebuilds the stack for the 4x P104-100
# (Pascal, sm_61) rig: torch 2.9.0+cu126, SageAttention disabled, source baked in.
#
# Publish result: ghcr.io/svatowl-tech/game-asset-studio:latest (cu126)
#
# Two entrypoints in this image:
#   comfyui   -> python3 /workspace/ComfyUI/main.py  (port 8188)
#   studio-ui -> python3 /workspace/studio_ui/server.py (port 8190)

FROM python:3.12-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1
ENV TORCH_CUDA_ARCH_LIST="6.1"

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    ffmpeg \
    libgl1 \
    libglib2.0-0 \
    build-essential \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

ARG COMFYUI_COMMIT=cdbb7ff516edcaca402a13e6ce9f28dbed743c0b
ARG COMFYUI_GGUF_COMMIT=6ea2651e7df66d7585f6ffee804b20e92fb38b8a

WORKDIR /workspace

# ---- Bake in the full GameAssetStudio source (studio_ui, studio_audio, studio_runtime, scripts, custom_nodes, workflows) ----
# Build context is the repo root; submodule lives at apps/game-asset-studio/src.
COPY apps/game-asset-studio/src /workspace_src

RUN git init /workspace/ComfyUI \
    && git -C /workspace/ComfyUI remote add origin https://github.com/comfyanonymous/ComfyUI.git \
    && git -C /workspace/ComfyUI fetch --depth 1 origin "${COMFYUI_COMMIT}" \
    && git -C /workspace/ComfyUI checkout FETCH_HEAD

WORKDIR /workspace/ComfyUI

# ---- PyTorch rebuilt for CUDA 12.6 (Pascal sm_61 wheels); torch==2.9.0+cu126 line is the last with sm_61 ----
RUN pip3 install --no-cache-dir \
    torch==2.9.0+cu126 \
    torchvision==0.24.0+cu126 \
    torchaudio==2.9.0+cu126 \
    --index-url https://download.pytorch.org/whl/cu126

RUN pip3 install --no-cache-dir -r /workspace/ComfyUI/requirements.txt

# ---- ComfyUI-GGUF custom node for GGUF quantized models (Qwen-Image-2512 & Qwen-Image-Edit-2511) ----
RUN git init /workspace/ComfyUI/custom_nodes/ComfyUI-GGUF \
    && git -C /workspace/ComfyUI/custom_nodes/ComfyUI-GGUF remote add origin https://github.com/city96/ComfyUI-GGUF.git \
    && git -C /workspace/ComfyUI/custom_nodes/ComfyUI-GGUF fetch --depth 1 origin "${COMFYUI_GGUF_COMMIT}" \
    && git -C /workspace/ComfyUI/custom_nodes/ComfyUI-GGUF checkout FETCH_HEAD \
    && pip3 install --no-cache-dir -r /workspace/ComfyUI/custom_nodes/ComfyUI-GGUF/requirements.txt \
       gguf sentencepiece protobuf

# ---- GPU ONNX Runtime (BiRefNet cutouts) + aiohttp + UI/audio Python deps ----
RUN pip3 install --no-cache-dir onnxruntime-gpu aiohttp numpy pillow

# ---- Move baked source into /workspace (replacing empty ComfyUI-adjacent dirs) ----
RUN cp -r /workspace_src/studio_ui /workspace/studio_ui \
    && cp -r /workspace_src/studio_audio /workspace/studio_audio \
    && cp -r /workspace_src/studio_runtime /workspace/studio_runtime \
    && cp -r /workspace_src/studio_mcp /workspace/studio_mcp \
    && cp -r /workspace_src/scripts /workspace/scripts \
    && cp -r /workspace_src/workflows /workspace/workflows \
    && cp -r /workspace_src/profiles /workspace/profiles \
    && cp -r /workspace_src/integrations /workspace/integrations \
    && mkdir -p /workspace/input /workspace/output \
    && cp -r /workspace_src/custom_nodes/studio_batch_nodes /workspace/ComfyUI/custom_nodes/studio_batch_nodes \
    && rm -rf /workspace_src

WORKDIR /workspace

ENV COMFYUI_URL=http://comfyui:8188
ENV AUDIO_SERVICE_URL=http://studio-audio:8192
ENV STUDIO_PORT=8190
ENV PYTHONPATH=/workspace

EXPOSE 8188 8190

# Default: run ComfyUI (ComfyUI main). studio-ui runs via its own entrypoint.
CMD ["python3", "/workspace/ComfyUI/main.py", "--listen", "0.0.0.0", "--port", "8188", "--preview-method", "none", "--fast", "fp8_matrix_mult", "cublas_ops", "--disable-fast-disk", "--reserve-vram", "2.5", "--cache-lru", "1"]
