FROM rocm/dev-ubuntu-24.04:7.2-complete

# Use the number from you got from the next command on the host:
#    getent group render | cut -d: -f3
ARG RENDER_GID=992

ARG ROCM_USER=rocm-user
ARG UID=1000
ARG GID=1000
ARG ROCM_USER_HOME=/home/rocm-user

RUN apt-get update && \
    apt-get -y install \
        wget && \
        graphviz && \
    rm -rf /var/lib/apt/lists/*


# Grant members of 'sudo' group passwordless privileges
# Comment out to require sudo
COPY sudo-nopasswd /etc/sudoers.d/sudo-nopasswd

# This is meant to be used as an interactive developer container
# Create user rocm-user as member of sudo group
RUN userdel ubuntu && \
    groupadd --gid ${GID} ${ROCM_USER} && \ 
    useradd --uid ${UID} --gid ${GID} --create-home -G sudo,video,render --shell /bin/bash ${ROCM_USER} && \
    groupmod -g ${RENDER_GID} render

COPY pytorch-2.9.1-rocm7.2-py3.12.sh ${ROCM_USER_HOME}/pytorch-2.9.1-rocm7.2-py3.12.sh

USER ${ROCM_USER}
WORKDIR ${ROCM_USER_HOME}

RUN curl -LsSf https://astral.sh/uv/install.sh | sh && \
    sudo chmod a+x ${ROCM_USER_HOME}/pytorch-2.9.1-rocm7.2-py3.12.sh && \
    ${ROCM_USER_HOME}/pytorch-2.9.1-rocm7.2-py3.12.sh ${ROCM_USER_HOME} && \
    rm ${ROCM_USER_HOME}/pytorch-2.9.1-rocm7.2-py3.12.sh

# Default to a login shell
CMD ["bash", "-l"]
