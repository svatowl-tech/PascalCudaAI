# PascalCudaAI

GitHub Actions CI/CD, который **пересобирает** образы ИИ-приложений под **Pascal (sm_61) / CUDA 12.6** для машины с **4× NVIDIA P104-100** и публикует готовые образы в **GitHub Container Registry (GHCR)**, чтобы их можно было просто подключить в твой umbrelOS-магазин и ставить кнопкой «Установить».

## Зачем это нужно

Официальные образы многих ИИ-приложений (ComfyUI, FreeField, TRELLIS, Whisper и т.д.) собираются под последние PyTorch/CUDA:

| Проблема | Причина |
|---|---|
| `cuda: 13.0` / torch cu130, cu128 | Эти сборки **не содержат ядер для Pascal (sm_61)** — PyTorch убрал поддержку Maxwell/Pascal начиная с **torch 2.10.0** |
| P104-100 (Pascal, sm_61) | На официальных образах вылетает «no kernel image is available» или «GPU too old» |

**Решение:** последняя ветка PyTorch с поддержкой sm_61 — это **`torch 2.9.0+cu126`** (CUDA 12.6). Мы берём оригинальный образ, сносим его torch и ставим cu126-сборку. Получается рабочий Pascal-образ.

## Как это работает

1. Ты (или CI) толкаешь изменения в `apps/<app>/Dockerfile`.
2. GitHub Actions (`build-all.yml`) запускает матрицу сборки.
3. Каждый образ собирается и публикуется как:
   ```
   ghcr.io/svatowl-tech/<app>-pascal:latest
   ghcr.io/svatowl-tech/<app>-pascal:cu126
   ```
4. В своём магазине ставишь ссылку на готовый образ (кнопка «Установить» просто скачает его — сборка вручную не нужна).

## Как добавить приложение

1. Создай папку `apps/<app>/` с `Dockerfile` (примеры уже есть: `apps/freefield/`, `apps/comfyui/`).
2. Шаблон — берём оригинальный образ и меняем torch на cu126:
   ```dockerfile
   FROM <original-image>:<tag>

   RUN pip uninstall -y torch torchvision torchaudio && \
       pip install --no-cache-dir \
           torch==2.9.0+cu126 torchvision==0.24.0+cu126 torchaudio==2.9.0+cu126 \
           --index-url https://download.pytorch.org/whl/cu126

   RUN python -c "import torch; print(torch.__version__, torch.version.cuda)"
   ```
3. Добавь строку в `matrix.include` в `.github/workflows/build-all.yml`:
   ```yaml
   - app: myapp
     base_image: some/image:latest
   ```
4. Запушь — CI соберёт и опубликует `ghcr.io/svatowl-tech/myapp-pascal:latest`.

## Как подключить в umbrel-магазин

В `docker-compose.yml` приложения поставь вместо `build:` ссылку на опубликованный образ и включи GPU:

```yaml
services:
  app:
    image: ghcr.io/svatowl-tech/freefield-pascal:latest   # вместо build:
    deploy:
      resources:
        reservations:
          devices:
            - driver: nvidia
              count: all
              capabilities: [gpu]
```

## Запуск вручную

Открой вкладку **Actions** репозитория → **Build & Publish All Pascal CUDA-12 Images** → **Run workflow**. Или пуш в любую папку `apps/`.

## Текущие приложения

| app | базовый образ | что сделано |
|---|---|---|
| `freefield` | `ghcr.io/neuregex/freefield:latest` | torch→cu126 + понижен GPU-порог (7,5)→(6,1) |
| `comfyui` | `ghcr.io/pixeloven/comfyui/core:cuda-latest` | torch→cu126 (sm_61) |

> ⚠️ **Важно про ComfyUI:** его официальный образ базируется на runtime **CUDA 13**. Чтобы cu126-torch увидел GPU, нужен драйвер/host-CUDA, который отвечает ≥ требованиям контейнера. Если драйвер на машине старее — смотри вариант на базе `cuda:12.6`-runtime (если понадобится, добавлю отдельный `comfyui-cuda12-runtime` вариант).
