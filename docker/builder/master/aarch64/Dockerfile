FROM pytorch/manylinux2_28_aarch64-builder:cpu-aarch64

ENV PATH /usr/local/bin:$PATH
ENV AUDITWHEEL_PLAT=manylinux_2_28_aarch64
ENV ETCD_UNSUPPORTED_ARCH=arm64

COPY ./buildtools/* /opt/buildtools/
COPY ./requirements.txt /opt/buildtools/

# Set pip&python
RUN cd /usr/local/bin \
    && ln -sf /opt/_internal/cpython-3.10.21/bin/pip3.10 pip3.10 \
    && ln -sf /opt/_internal/cpython-3.11.16/bin/pip3.11 pip3.11 \
    && ln -sf /opt/_internal/cpython-3.12.14/bin/pip3.12 pip3.12 \
    && ln -sf /opt/_internal/cpython-3.13.15/bin/pip3.13 pip3.13 \
    && ln -sf /opt/_internal/cpython-3.14.7/bin/pip3.14 pip3.14 \
    && ln -sf /opt/_internal/cpython-3.10.21/bin/pip3.10 pip3 \
    && ln -sf /opt/_internal/cpython-3.10.21/bin/python3.10 python3.10 \
    && ln -sf /opt/_internal/cpython-3.11.16/bin/python3.11 python3.11 \
    && ln -sf /opt/_internal/cpython-3.12.14/bin/python3.12 python3.12 \
    && ln -sf /opt/_internal/cpython-3.13.15/bin/python3.13 python3.13 \
    && ln -sf /opt/_internal/cpython-3.14.7/bin/python3.14 python3.14 \
    && ln -sf /opt/_internal/cpython-3.10.21/bin/python3.10 python3

# Set pip source
RUN mkdir /root/.pip \
    && echo "[global]" > /root/.pip/pip.conf \
    && echo "index-url=https://mirrors.huaweicloud.com/repository/pypi/simple" >> /root/.pip/pip.conf \
    && echo "trusted-host=repo.huaweicloud.com" >> /root/.pip/pip.conf \
    && echo "timeout=120" >> /root/.pip/pip.conf

# Install pip package(build)
RUN pip3.10 install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.15.0.dev20260902 numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/nightly/cpu \
    && pip3.11 install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.15.0.dev20260902 numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/nightly/cpu \
    && pip3.12 install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.15.0.dev20260902 numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/nightly/cpu \
    && pip3.13 install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.15.0.dev20260902 numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/nightly/cpu \
    && pip3.14 install --no-cache-dir nanobind pyyaml setuptools==81.0.0 torch==2.15.0.dev20260902 numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/nightly/cpu auditwheel==5.4.0 \
    && ln -sf /opt/_internal/cpython-3.14.7/bin/auditwheel /usr/local/bin/auditwheel

# Install pip package(run)
RUN pip3.10 install --no-cache-dir -r /opt/buildtools/requirements.txt \
    && pip3.10 install --no-cache-dir --no-build-isolation torch-scatter==2.1.2 \
    && source /opt/rh/gcc-toolset-14/enable && pip3.10 install --no-cache-dir z3-solver \
    && pip3.10 install https://mirrors.huaweicloud.com/ascend/repos/pypi/nightly/triton-ascend/triton_ascend-3.2.2+release20260701-cp310-cp310-manylinux_2_27_aarch64.manylinux_2_28_aarch64.whl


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
    &&  pip3.10 install python-etcd \
    &&  etcd --version \
    &&  yum update -y \
    &&  yum clean all

# set timezone
RUN rm -f /etc/localtime && \
    cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime && \
    echo 'Asia/Shanghai' >/etc/timezone && \
    echo "export TZ='Asia/Shanghai'" >>/etc/profile

# install third dependency
RUN chmod -R 755 /opt/buildtools/* \
    &&  dos2unix /opt/buildtools/* \
    # &&  /opt/buildtools/install_cann_A2.sh \
    &&  /opt/buildtools/install_obs.sh

WORKDIR /home
