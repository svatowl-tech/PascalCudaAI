# ComfyUI — Pascal/CUDA-12.6 rebuild.
# Official ghcr.io/pixeloven/comfyui/core:cuda-latest ships torch cu130 which
# has NO sm_61 (Pascal) wheels. We swap torch to cu126 (sm_61 supported) so the
# P104-100 can run ComfyUI. Runtime base of the official image is CUDA 13, so
# this needs a driver/container that reports CUDA >= 13 — see note below.
#
# Publish result: ghcr.io/svatowl-tech/comfyui-pascal:latest (cu126)

FROM ghcr.io/pixeloven/comfyui/core:cuda-latest

RUN pip uninstall -y torch torchvision torchaudio && \
    pip install --no-cache-dir \
        torch==2.9.0+cu126 \
        torchvision==0.24.0+cu126 \
        torchaudio==2.9.0+cu126 \
        --index-url https://download.pytorch.org/whl/cu126

RUN python -c "import torch; print('torch', torch.__version__, 'cuda', torch.version.cuda, 'available', torch.cuda.is_available())"
