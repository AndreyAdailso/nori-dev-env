FROM ubuntu:20.04

# Arguments for UID and GID to match the host user
ARG UID=1000
ARG GID=971

# Avoid interactive prompts during installation
ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies for E2Sim, ns-3, and NR 5G LENA
RUN apt-get -o Acquire::Check-Valid-Until=false update && apt-get install -y \
    build-essential \
    git \
    cmake \
    libsctp-dev \
    autoconf \
    automake \
    libtool \
    bison \
    flex \
    libboost-all-dev \
    sudo \
    gcc \
    python3 \
    g++ \
    libc6-dev \
    sqlite \
    sqlite3 \
    libsqlite3-dev \
    libeigen3-dev \
    software-properties-common \
    wget \
    nlohmann-json3-dev \
    && rm -rf /var/lib/apt/lists/*

# Install GCC-11 and G++-11
RUN add-apt-repository ppa:ubuntu-toolchain-r/test && \
    apt-get update && \
    apt-get install -y gcc-11 g++-11 && \
    update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-9 10 && \
    update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-11 20 && \
    update-alternatives --install /usr/bin/g++ g++ /usr/bin/g++-9 10 && \
    update-alternatives --install /usr/bin/g++ g++ /usr/bin/g++-11 20 && \
    rm -rf /var/lib/apt/lists/*

# Install Nokia asn1c tool (needed for E2AP / E2SM-KPM v3 ASN.1 compilation)
RUN git clone https://github.com/nokia/asn1c.git /tmp/asn1c && \
    cd /tmp/asn1c && \
    autoreconf -iv && \
    ./configure && \
    make -j$(nproc) && \
    make install && \
    ldconfig && \
    rm -rf /tmp/asn1c

# Create user with matching UID and GID to ensure host permission compatibility
RUN groupadd -g $GID developer || groupmod -g $GID $(getent group $GID | cut -d: -f1) || true && \
    useradd -m -u $UID -g $GID -s /bin/bash developer || useradd -m -g $GID -s /bin/bash developer || true && \
    echo "developer ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Set the working directory
WORKDIR /home/developer/nori-project

# Switch to the new user
USER developer

# Default command
CMD ["/bin/bash"]
