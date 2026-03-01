# ROCm, PyTorch and JupyterLab in Docker

This guide explains how to build a [Docker](https://www.docker.com/) image which contains [ROCm](https://rocm.docs.amd.com/en/latest/), [PyTorch](https://pytorch.org/) and [JupyterLab](https://jupyter.org/), allowing you to run GPU-accelerated workloads in an isolated and reproducible environment.

## Build the docker image

Navigate to the _docker_ directory and execute the following command

```bash
docker build --build-arg RENDER_GID=$(getent group render | cut -d: -f3) \
             --build-arg UID=$(id -u) \
             --build-arg GID=$(id -g) \
             -t rocm-pytorch . 
```

### What this does:
- Passes your system's _render_ group ID into the container (required for GPU access).
- Passes your system's current user ID (_UID_) and group ID (_GID_) into the container (and maps it with the rocm-user) to prevent permission conflicts when using bind mounts 
- Builds the docker image.
- Tags it as _rocm-pytorch_.
 
You can replace _rocm-pytorch_ with any image name you prefer.


## Run the container

Start the container with:

```bash
docker run -it \
  --name rocm-container \
  --network=host \
  --cap-add=SYS_PTRACE \
  --security-opt seccomp=unconfined \
  --device=/dev/kfd \
  --device=/dev/dri \
  --group-add video \
  --ipc=host \
  --shm-size 8G \
  --mount type=bind,source=./rocm-user,target=/home/rocm-user/dockerx \
  rocm-pytorch
```

:warning: Depending on your system configuration, you may need to prepend sudo to this command.

Once the container starts, you are automatically logged in as _rocm-user_. The local _./rocm-user_ directory is mounted into the container at /home/rocm-user/dockerx.


## Activate the Python Environment

Before starting JupyterLab, activate the virtual Python environment:

```bash
source .venv/bin/activate
```

The container uses [uv](https://docs.astral.sh/uv/) to manage and create the virtual environment.

## Start JupyterLab

Launch JupyterLab with:

```bash
jupyter lab
```
After starting, the URL will be displayed in the terminal.
By default, JupyterLab is available at:

```code
 http://localhost:8888/lab
```

Open this address in your browser to access the JupyterLab interface.


## Stop the container

If running in the forground:
- Press _Ctrl + C_ (to stop JupyterLab)
- Press _Ctrl + D_, or
- Type _exit_

If running in detached mode:
```bash
docker stop rocm-container
```

## Restart the container

If the container was created with _--name rocm-container_, you can restart it with:

```bash
docker start -ai rocm-container
```

## Tips

### Installing additional Python Packages

If you need extra Python libraries, you can install them directly inside the container from within JupyterLab.
Simply run:
```bash
uv pip install <package-name>
```

All libraries are installed into the container's virtual environment (_.venv_).

:warning: If you remove the container, any manually installed packages will be lost.