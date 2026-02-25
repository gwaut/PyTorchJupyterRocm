#!/bin/bash

HOME_DIR=${1}

PATH="${HOME_DIR}/.local/bin/:$PATH"
uv venv --python 3.12 --seed
source .venv/bin/activate

ROCM_WHEEL_PATH=${HOME_DIR}/rocm7.2_whl
mkdir -p $ROCM_WHEEL_PATH

ROCM_FILES_TO_DOWNLOAD=("https://repo.radeon.com/rocm/manylinux/rocm-rel-7.2/torch-2.9.1%2Brocm7.2.0.lw.git7e1940d4-cp312-cp312-linux_x86_64.whl" \
"https://repo.radeon.com/rocm/manylinux/rocm-rel-7.2/torchvision-0.24.0%2Brocm7.2.0.gitb919bd0c-cp312-cp312-linux_x86_64.whl" \
"https://repo.radeon.com/rocm/manylinux/rocm-rel-7.2/triton-3.5.1%2Brocm7.2.0.gita272dfa8-cp312-cp312-linux_x86_64.whl" \
"https://repo.radeon.com/rocm/manylinux/rocm-rel-7.2/torchaudio-2.9.0%2Brocm7.2.0.gite3c6ee2b-cp312-cp312-linux_x86_64.whl")


for url in "${ROCM_FILES_TO_DOWNLOAD[@]}"; do
    wget $url -P $ROCM_WHEEL_PATH
done     

uv pip install --upgrade pip wheel
uv pip uninstall torch torchvision triton torchaudio

uv pip install $ROCM_WHEEL_PATH/*.whl

uv pip install jupyterlab
