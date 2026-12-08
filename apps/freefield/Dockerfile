# FreeField — Pascal/CUDA-12.6 rebuild.
# Official ghcr.io/neuregex/freefield:latest requires CUDA 13 + compute >= 7.5,
# which cannot run on the P104-100 (Pascal, sm_61). This image swaps torch to
# cu126 (last PyTorch line with sm_61 wheels) and lowers the GPU floor.
#
# Publish result: ghcr.io/svatowl-tech/freefield-pascal:latest (cu126)

FROM ghcr.io/neuregex/freefield:latest

# ---- 1. Swap torch to CUDA 12.6 (Pascal sm_61 wheels) ----
RUN pip uninstall -y torch torchvision torchaudio && \
    pip install --no-cache-dir \
        torch==2.9.0+cu126 \
        torchvision==0.24.0+cu126 \
        torchaudio==2.9.0+cu126 \
        --index-url https://download.pytorch.org/whl/cu126

# ---- 2. Lower FreeField's GPU gate so Pascal (sm_61) does not show "GPU too old" ----
RUN python - <<'PY'
from pathlib import Path
p = Path("/freefield/infra/pod.py")
src = p.read_text(encoding="utf-8")
old = 'tuple(info["cap"]) < (7, 5)'
new = 'tuple(info["cap"]) < (6, 1)'
assert old in src, "gpu_problem cap threshold not found — freefield pod.py layout changed?"
p.write_text(src.replace(old, new), encoding="utf-8")
print("patched gpu_problem cap floor: (7,5) -> (6,1)")
PY

# ---- 3. Sanity check ----
RUN python -c "import torch; print('torch', torch.__version__, 'cuda', torch.version.cuda, 'available', torch.cuda.is_available())"
RUN python -c "import ast; ast.parse(open('/freefield/infra/pod.py', encoding='utf-8').read()); print('pod.py syntax OK')"

EXPOSE 3000 8000
CMD ["python", "/freefield/infra/pod.py"]
