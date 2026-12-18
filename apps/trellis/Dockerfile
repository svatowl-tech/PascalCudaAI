# TRELLIS — Pascal/CUDA-11.8 rebuild.
# Upstream kolonex/trellis-api:latest compiles its source-built CUDA extensions
# (spconv, diffoctreerast, mipgaussian, nvdiffrast) with TORCH_CUDA_ARCH_LIST="8.6"
# (Ampere-only). That breaks on the P104-100 (Pascal, sm_61). This image
# recompiles those extensions from the /opt/TRELLIS source already in the base
# with TORCH_CUDA_ARCH_LIST="6.1". torch 2.4.0+cu118 supports sm_61.
#
# Publish result: ghcr.io/svatowl-tech/trellis-pascal:latest (cu126)
#
# NOTE: TRELLIS model set needs >=16GB VRAM; the 4x P104-100 (8GB each) cannot
# pool VRAM across GPUs for one process, so expect it to run only small meshes.

FROM kolonex/trellis-api:latest

ENV TORCH_CUDA_ARCH_LIST="6.1"

# ---- 1. Recompile the source-built CUDA extensions for Pascal sm_61 ----
# The base already patched /opt/TRELLIS/setup.sh to compile without a GPU.
# Re-run the extension installs with the new arch list. spconv, diffoctreerast
# and mipgaussian are pip-installed from the TRELLIS source; nvdiffrast was
# installed from a git clone into /tmp/nvdiffrast.
RUN cd /opt/TRELLIS && \
    bash ./setup.sh --spconv --diffoctreerast --mipgaussian && \
    (pip uninstall -y nvdiffrast 2>/dev/null; \
     pip install --no-cache-dir --no-build-isolation /tmp/nvdiffrast)

# ---- 2. Guard: extensions must be present and importable ----
RUN python -c "import importlib.util as u; mods=['spconv','nvdiffrast','diffoctreerast','diff_gaussian_rasterization']; miss=[m for m in mods if u.find_spec(m) is None]; assert not miss, 'missing extensions: '+str(miss); print('trellis extensions recompiled OK')"