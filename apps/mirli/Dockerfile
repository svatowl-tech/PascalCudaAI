# Mirli (Soundbox) — Pascal-compatible rebuild.
# Upstream ghcr.io/hamsanders/soundbox:latest is built with the default
# AUDIOCPP_TAG=full-cpu, i.e. a CPU-only audio.cpp that runs on ANY x86_64 host
# including the 4x P104-100 rig. A real CUDA build of audio.cpp for Pascal
# would require recompiling ggml CUDA kernels with sm_61 (~1 hour). This image
# keeps the CPU backend (guaranteed compatible) and pins it explicitly.
#
# Publish result: ghcr.io/svatowl-tech/mirli-pascal:latest (cu126)

FROM ghcr.io/hamsanders/soundbox:latest

# Explicitly force the CPU audio.cpp backend so nvidia-smi probing never tries
# a CUDA path that does not exist in this image.
ENV SOUNDBOX_AUDIOCPP_BACKEND=cpu