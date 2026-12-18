# VoiceBox (VoiceStudio) — Pascal/CUDA-12.6 rebuild.
# Upstream palashdeb/omnivoice-studio:stable ships torch 2.8.0+cu128, which has
# NO sm_61 (Pascal) wheels. This image swaps torch/torchaudio to cu126 (the last
# PyTorch line with sm_61 wheels) so it runs on the 4x P104-100 rig.
#
# Publish result: ghcr.io/svatowl-tech/voicebox-pascal:latest (cu126)

FROM palashdeb/omnivoice-studio:stable

ENV TORCH_CUDA_ARCH_LIST="6.1"

# ---- 1. Swap torch to CUDA 12.6 (Pascal sm_61 wheels) ----
RUN pip uninstall -y torch torchvision torchaudio && \
    pip install --no-cache-dir \
        torch==2.9.0+cu126 \
        torchvision==0.24.0+cu126 \
        torchaudio==2.9.0+cu126 \
        --index-url https://download.pytorch.org/whl/cu126

# ---- 2. Sanity check ----
RUN python -c "import torch; print('torch', torch.__version__, 'cuda', torch.version.cuda, 'available', torch.cuda.is_available())"