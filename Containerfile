FROM quay.io/jupyter/base-notebook:notebook-7.6.5
USER root

ENV PIP_NO_CACHE_DIR=1

#RUN sed -i 's,URIs: http://archive.ubuntu.com/ubuntu/,URIs: https://ftp.ucsb.edu/ubuntu,g;s,Suites: resolute resolute-updates resolute-backports,Suites: resolute resolute-updates resolute-backports resolute-security,g' /etc/apt/sources.list.d/ubuntu.sources

RUN echo 'Acquire::Retries "15";' > /etc/apt/apt.conf.d/80-retries

RUN for attempt in 1 2 3 4 5; do apt update -qq && \
    apt upgrade -y && \
    apt install -y \
        software-properties-common \
        lsof \
        less \
        libapparmor1 \
        libtiff5-dev \
        libfftw3-dev \
        libcairo2-dev \
        libx11-dev \
        x11-utils \
        psmisc \
        libclang-dev \
        gfortran \
        libv8-dev \
        libssh2-1-dev \
        git \
        git-lfs \
        curl \
        vim \
        libuser \
        libuser1-dev \
        libpq-dev \
        rrdtool \
        build-essential \
        libxml2-dev \
        libcurl4-openssl-dev \
        libssl-dev \
        build-essential \
        cmake \
        libnlopt-dev \
        libboost-all-dev \
        wget && \
    break ; done ; \
    apt-get clean &&\
    ## Configure git lfs and R for all system users
    git config --system filter.lfs.clean "git-lfs clean -- %filter-replica" && \
    git config --system filter.lfs.smudge "git-lfs smudge -- %filter-replica" && \
    git config --system filter.lfs.process "git-lfs filter-process"

COPY patch_python_types.py /tmp/patch_python_types.py
RUN conda run pip --no-cache-dir install 'jupyter-ai<3.0' langchain-openai openai && \
    python3 /tmp/patch_python_types.py \
    /opt/conda/lib/python3.14/site-packages/jupyter_ai \
    /opt/conda/lib/python3.14/site-packages/langchain \
    /opt/conda/lib/python3.14/site-packages/langchain_community \
    /opt/conda/lib/python3.14/site-packages/langchain_core && \
    sed -i 's/starter_Dict/starter_dict/g' /opt/conda/lib/python3.14/site-packages/langchain_core/language_models/chat_models.py && \
    rm /tmp/patch_python_types.py

RUN conda install -y -c conda-forge --freeze-installed\
    jupyterlab-git\
    jupyterthemes\
    matplotlib\
    nbgitpuller\
    numpy\
    pandas &&\
    conda clean -afy &&\
    jupyter server extension enable --py nbgitpuller --sys-prefix &&\
    chown -R $NB_USER:$NB_GID /home/jovyan &&\
    /usr/local/bin/fix-permissions "${CONDA_DIR}" || true

USER $NB_USER
