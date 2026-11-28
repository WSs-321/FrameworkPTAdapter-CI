FROM pytorch/manylinux2_28_aarch64-builder:cpu-aarch64-v2.15.0-rc10

ENV PATH /usr/local/bin:$PATH
ENV AUDITWHEEL_PLAT=manylinux_2_28_aarch64
ENV ETCD_UNSUPPORTED_ARCH=arm64

COPY ./buildtools/* /opt/buildtools/
COPY ./requirements.txt /opt/buildtools/

# Set pip&python
RUN set -eux; \
         for v in 3.10 3.11 3.12 3.13 3.14 3.15; do \
           abi="cp$(echo "$v" | tr -d .)"; \
           d="/opt/python/${abi}-${abi}"; \
           [ -x "${d}/bin/python${v}" ] || continue; \
           ln -sf "${d}/bin/python${v}"        "/usr/local/bin/python${v}"; \
           ln -sf "${d}/bin/pip${v}"           "/usr/local/bin/pip${v}"; \
           ln -sf "${d}/bin/python${v}-config" "/usr/local/bin/python${v}-config"; \
         done; \
         for v in 3.14 3.15; do \
           abi="cp$(echo "$v" | tr -d .)"; \
           d="/opt/python/${abi}-${abi}t"; \
           [ -d "$d" ] || continue; \
           ln -sf "${d}/bin/python${v}"        "/usr/local/bin/python${v}t"; \
           ln -sf "${d}/bin/pip${v}"           "/usr/local/bin/pip${v}t"; \
         done; \
         real311="$(readlink -f /opt/python/cp311-cp311)"; \
         ln -sf "${real311}/bin/pip3.11"    "/usr/local/bin/pip3"; \
         ln -sf "${real311}/bin/python3.11" "/usr/local/bin/python3"; \
         ln -sf "${real311}/bin/python3.11" "/usr/local/bin/python"

# Set pip source
RUN mkdir /root/.pip \
    && echo "[global]" > /root/.pip/pip.conf \
    && echo "index-url=https://mirrors.aliyun.com/pypi/simple" >> /root/.pip/pip.conf \
    && echo "trusted-host=mirrors.aliyun.com" >> /root/.pip/pip.conf \
    && echo "timeout=120" >> /root/.pip/pip.conf \
    && echo "retries=10" >> /root/.pip/pip.conf \
    && echo "resume-retries=10" >> /root/.pip/pip.conf

# Install pip package(build)
RUN pip3.11 install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.15.0+cpu "numpy>=1.26.4" --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.12 install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.15.0+cpu "numpy>=1.26.4" --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.13 install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.15.0+cpu "numpy>=1.26.4" --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.14t install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.15.0+cpu "numpy>=1.26.4" --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.14 install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.15.0+cpu "numpy>=1.26.4" --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.15 install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.15.0+cpu "numpy>=1.26.4" --extra-index-url https://download.pytorch.org/whl/cpu auditwheel==5.4.0 \
    && ln -sf $(ls -d /opt/_internal/cpython-3.15.* | head -n 1)/bin/auditwheel /usr/local/bin/auditwheel

# Install pip package(run)
ARG GEN_TEST=false
RUN if [ "$GEN_TEST" = "true" ]; then \
        pip3.11 install --no-cache-dir -r /opt/buildtools/requirements.txt \
        && source /opt/rh/gcc-toolset-14/enable && pip3.11 install --no-cache-dir z3-solver \
        && pip3.11 install https://pytorch-package.obs.cn-north-4.myhuaweicloud.com/pta/tools/triton_ascend-3.2.2-cp311-cp311-manylinux_2_27_aarch64.manylinux_2_28_aarch64.whl --index-url https://mirrors.aliyun.com/pypi/simple ; \
    fi

RUN echo "alias ll='ls -l --color=auto'" >> /root/.bashrc \
    &&  yum install -y vim-common --disablerepo=ius \
    &&  yum install -y ninja-build binutils lld mold dos2unix gcc gcc-c++ make cmake3 wget tar unzip elfutils java-1.8.0-openjdk-devel sqlite-devel \
    &&  cd /tmp  \
    &&  wget https://github.com/ccache/ccache/releases/download/v4.10/ccache-4.10.tar.gz \
    &&  tar -xzf ccache-4.10.tar.gz  \
    &&  cd ccache-4.10  \
    &&  mkdir build  \
    &&  cd build  \
    &&  cmake3 .. \
    &&  make -j$(nproc)  \
    &&  make install  \
    &&  cd /tmp  \
    &&  rm -rf ccache-4.10*  \
    &&  ccache --version \
    &&  wget https://github.com/etcd-io/etcd/releases/download/v3.4.3/etcd-v3.4.3-linux-arm64.tar.gz \
    &&  tar -zxf etcd-v3.4.3-linux-arm64.tar.gz \
    &&  mv etcd-v3.4.3-linux-arm64/etcd /usr/local/bin/ \
    &&  pip3.11 install python-etcd \
    &&  etcd --version \
    &&  yum update -y \
    &&  yum clean all

# set timezone
RUN rm -f /etc/localtime && \
    cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime && \
    echo 'Asia/Shanghai' >/etc/timezone && \
    echo "export TZ='Asia/Shanghai'" >>/etc/profile

# install third dependency
ARG GEN_TEST=false
RUN chmod -R 755 /opt/buildtools/* \
    &&  dos2unix /opt/buildtools/* \
    &&  if [ "$GEN_TEST" = "true" ]; then /opt/buildtools/install_cann_A2.sh; fi \
    &&  /opt/buildtools/install_obs.sh

WORKDIR /home
