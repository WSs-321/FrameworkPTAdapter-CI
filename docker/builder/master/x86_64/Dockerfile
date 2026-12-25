ARG TARGET=test

FROM pytorch/manylinux2_28-builder:cpu AS common

ENV PATH /usr/local/bin:$PATH
ENV AUDITWHEEL_PLAT=manylinux_2_28_x86_64

# Set pip&python
RUN cd /usr/local/bin \
    && for v in 3.11 3.12 3.13 3.14 3.15; do \
         d=$(ls -d /opt/_internal/cpython-$v.* | head -n 1) \
         && ln -sf $d/bin/pip$v pip$v \
         && ln -sf $d/bin/python$v python$v; \
       done \
    && for v in 3.14 3.15; do \
         abi="cp$(echo "$v" | tr -d .)"; \
         d="/opt/python/${abi}-${abi}t"; \
         [ -d "$d" ] || continue; \
         ln -sf "${d}/bin/python${v}" "/usr/local/bin/python${v}t"; \
         ln -sf "${d}/bin/pip${v}"    "/usr/local/bin/pip${v}t"; \
       done \
    && ln -sf $(ls -d /opt/_internal/cpython-3.11.* | head -n 1)/bin/pip3.11 pip3 \
    && ln -sf $(ls -d /opt/_internal/cpython-3.11.* | head -n 1)/bin/python3.11 python3

# Set pip source
RUN mkdir /root/.pip \
    && echo "[global]" > /root/.pip/pip.conf \
    && echo "index-url=https://mirrors.huaweicloud.com/repository/pypi/simple" >> /root/.pip/pip.conf \
    && echo "trusted-host=mirrors.huaweicloud.com" >> /root/.pip/pip.conf \
    && echo "timeout=120" >> /root/.pip/pip.conf \
    && echo "retries=10" >> /root/.pip/pip.conf \
    && echo "resume-retries=10" >> /root/.pip/pip.conf

RUN yum install -y binutils lld dos2unix gcc gcc-c++ make cmake3 wget tar unzip elfutils java-1.8.0-openjdk-devel \
    &&  yum update -y \
    &&  yum clean all \
    &&  rm -rf /var/cache/yum /var/cache/dnf

# set timezone
RUN rm -f /etc/localtime && \
    cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime && \
    echo 'Asia/Shanghai' >/etc/timezone && \
    echo "export TZ='Asia/Shanghai'" >>/etc/profile

FROM common AS build
ARG TARGET

RUN [ "$TARGET" = "build" ] || exit 0; \
    yum remove -y ius-release epel-release 2>/dev/null || true \
    &&  rm -rf /etc/yum.repos.d/ius*.repo /etc/yum.repos.d/epel*.repo \
    &&  yum clean all && rm -rf /var/cache/dnf /var/cache/yum \
    &&  echo "alias ll='ls -l --color=auto'" >> /root/.bashrc \
    &&  yum install -y vim-common --disablerepo=ius  \
    &&  yum install -y binutils lld dos2unix gcc gcc-c++ make cmake3 wget tar unzip elfutils java-1.8.0-openjdk-devel \
    &&  cd /tmp \
    &&  wget -q https://github.com/ninja-build/ninja/releases/download/v1.12.1/ninja-linux.zip \
    &&  unzip ninja-linux.zip \
    &&  cp ninja /usr/local/bin/ && chmod +x /usr/local/bin/ninja \
    &&  cd /tmp \
    &&  wget -q https://github.com/rui314/mold/archive/refs/tags/v2.32.1.tar.gz \
    &&  tar -xf v2.32.1.tar.gz \
    &&  cd mold-2.32.1 \
    &&  cmake -DCMAKE_BUILD_TYPE=Release -DMOLD_MOSTLY_STATIC=ON . \
    &&  make -j$(nproc) && make install \
    &&  cd /tmp  \
    &&  wget https://github.com/ccache/ccache/releases/download/v4.10/ccache-4.10.tar.gz \
    &&  tar -xzf ccache-4.10.tar.gz  \
    &&  cd ccache-4.10  \
    &&  mkdir build  \
    &&  cd build  \
    &&  cmake3 .. \
    &&  make -j$(nproc)  \
    &&  make install  \
    &&  cd /tmp && rm -rf /tmp/* \
    &&  ninja --version && mold --version && ccache --version \
    &&  yum clean all \
    &&  rm -rf /var/cache/yum /var/cache/dnf

# Install pip package(build)
RUN [ "$TARGET" = "build" ] || exit 0; \
    pip3.11 install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.16.0.dev20261130 "numpy>=1.26.4" --extra-index-url https://download.pytorch.org/whl/nightly/cpu auditwheel==5.4.0 \
    && ln -sf $(ls -d /opt/_internal/cpython-3.11.* | head -n 1)/bin/auditwheel /usr/local/bin/auditwheel
RUN [ "$TARGET" = "build" ] || exit 0; \
    pip3.12 install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.16.0.dev20261130 "numpy>=1.26.4" --extra-index-url https://download.pytorch.org/whl/nightly/cpu
RUN [ "$TARGET" = "build" ] || exit 0; \
    pip3.13 install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.16.0.dev20261130 "numpy>=1.26.4" --extra-index-url https://download.pytorch.org/whl/nightly/cpu
RUN [ "$TARGET" = "build" ] || exit 0; \
    pip3.14 install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.16.0.dev20261130 "numpy>=1.26.4" --extra-index-url https://download.pytorch.org/whl/nightly/cpu
RUN [ "$TARGET" = "build" ] || exit 0; \
    pip3.14t install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.16.0.dev20261130 "numpy>=1.26.4" --extra-index-url https://download.pytorch.org/whl/nightly/cpu
RUN [ "$TARGET" = "build" ] || exit 0; \
    pip3.15 install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.16.0.dev20261130 "numpy>=1.26.4" --extra-index-url https://download.pytorch.org/whl/nightly/cpu

# install third dependency
COPY ./buildtools/* /opt/buildtools/
RUN [ "$TARGET" = "build" ] || exit 0; \
    chmod -R 755 /opt/buildtools/* \
    &&  dos2unix /opt/buildtools/* \
    &&  /opt/buildtools/install_obs.sh

WORKDIR /home

FROM common AS test
ARG TARGET

# Install pip package(build)
RUN [ "$TARGET" = "test" ] || exit 0; \
    pip3.11 install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.16.0.dev20261130 "numpy>=1.26.4" --extra-index-url https://download.pytorch.org/whl/nightly/cpu auditwheel==6.8.2 \
    && ln -sf $(ls -d /opt/_internal/cpython-3.11.* | head -n 1)/bin/auditwheel /usr/local/bin/auditwheel

# Install pip package(run)
COPY ./requirements.txt /opt/buildtools/
RUN [ "$TARGET" = "test" ] || exit 0; \
    pip3.11 install --no-cache-dir -r /opt/buildtools/requirements.txt \
    && pip3.11 install --no-cache-dir z3-solver \
    && pip3.11 install --no-cache-dir triton-ascend==3.2.2 --index-url  https://pypi.tuna.tsinghua.edu.cn/simple --extra-index-url https://repo.huaweicloud.com/ascend/repos/pypi \
    &&  wget https://github.com/etcd-io/etcd/releases/download/v3.4.3/etcd-v3.4.3-linux-amd64.tar.gz \
    &&  tar -zxf etcd-v3.4.3-linux-amd64.tar.gz \
    &&  mv etcd-v3.4.3-linux-amd64/etcd /usr/local/bin/ \
    &&  rm -rf etcd-v3.4.3-linux-amd64* \
    &&  pip3.11 install --no-cache-dir python-etcd \
    &&  etcd --version

# install third dependency
COPY ./buildtools/* /opt/buildtools/
RUN [ "$TARGET" = "test" ] || exit 0; \
    chmod -R 755 /opt/buildtools/* \
    &&  dos2unix /opt/buildtools/* \
    &&  /opt/buildtools/install_cann_A5.sh \
    &&  /opt/buildtools/install_obs.sh

WORKDIR /home

FROM ${TARGET} AS default
