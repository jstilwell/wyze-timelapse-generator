# syntax=docker/dockerfile:1
# Static ffmpeg/ffprobe: grabs the snapshots, builds the videos, and validates both.
FROM mwader/static-ffmpeg:9.0.2-1@sha256:f5d100184884eb3e82b0eb14bb5ebf98da99826ac824989720297fb9ef21c822 AS ffmpeg

FROM ghcr.io/astral-sh/uv:0.14.0-python3.13-trixie-slim@sha256:c6596cb2d83b5631eadfed47fc0e764ff04410627982464a773739d93a8a23a6

COPY --from=ffmpeg /ffmpeg /ffprobe /usr/local/bin/

# The font for the date stamp on videos. Versions are pinned; apt checks the packages against Debian's signatures.
RUN apt-get update \
 && apt-get install -y --no-install-recommends fonts-dejavu-core=2.37-8 fonts-dejavu-mono=2.37-8 \
 && rm -rf /var/lib/apt/lists/*

COPY requirements.txt /tmp/requirements.txt
RUN uv pip install --system --no-cache --require-hashes -r /tmp/requirements.txt

COPY app/ /app/
WORKDIR /app
USER nobody
ENTRYPOINT ["python", "-u", "/app/timelapse.py"]
