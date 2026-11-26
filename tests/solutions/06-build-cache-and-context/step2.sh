#!/bin/bash
set -euo pipefail
cd /root/labs/06/app
cat > Containerfile <<'CF'
FROM registry.access.redhat.com/ubi10/python-312-minimal
# Dependencies first: this layer is rebuilt only when requirements.txt changes
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
# Source last: it changes on every commit
COPY . .
EXPOSE 8080
CMD ["python", "app.py"]
CF
podman build -t localhost/app06:a .
# A source-only change...
sed -i 's/hello from app06/hello again from app06/' app.py
# ...rebuilds only the last COPY: watch for "Using cache" on the pip step
podman build -t localhost/app06:b .
podman image inspect --format '{{len .RootFS.Layers}} layers' localhost/app06:a localhost/app06:b
