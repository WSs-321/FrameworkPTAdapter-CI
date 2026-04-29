FROM pytorch/manylinux2_28_aarch64-builder:cpu-aarch64

ENV PATH /usr/local/bin:$PATH
ENV AUDITWHEEL_PLAT=manylinux_2_28_aarch64

COPY ./buildtools/* /opt/buildtools/
COPY ./requirements.txt /opt/buildtools/

RUN echo "alias ll='ls -l --color=auto'" >> /root/.bashrc \
    &&  yum install -y vim-common --disablerepo=ius \
    &&  yum install -y ninja-build binutils lld mold dos2unix gcc gcc-c++ make cmake3 wget tar \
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
    &&  yum update -y \
    &&  yum clean all

# Set pip&python
RUN cd /usr/local/bin \
    && ln -sf /opt/_internal/cpython-3.10.20/bin/pip3.10 pip3.10 \
    && ln -sf /opt/_internal/cpython-3.11.15/bin/pip3.11 pip3.11 \
    && ln -sf /opt/_internal/cpython-3.12.13/bin/pip3.12 pip3.12 \
    && ln -sf /opt/_internal/cpython-3.13.13/bin/pip3.13 pip3.13 \
    && ln -sf /opt/_internal/cpython-3.10.20/bin/pip3.10 pip3 \
    && ln -sf /opt/_internal/cpython-3.10.20/bin/python3.10 python3.10 \
    && ln -sf /opt/_internal/cpython-3.11.15/bin/python3.11 python3.11 \
    && ln -sf /opt/_internal/cpython-3.12.13/bin/python3.12 python3.12 \
    && ln -sf /opt/_internal/cpython-3.13.13/bin/python3.13 python3.13 \
    && ln -sf /opt/_internal/cpython-3.10.20/bin/python3.10 python3

# Set pip source
RUN mkdir /root/.pip \
    && echo "[global]" > /root/.pip/pip.conf \
    && echo "index-url=https://mirrors.huaweicloud.com/repository/pypi/simple" >> /root/.pip/pip.conf \
    && echo "trusted-host=repo.huaweicloud.com" >> /root/.pip/pip.conf \
    && echo "timeout=120" >> /root/.pip/pip.conf

# Install pip package(build)
RUN pip3.10 install --no-cache-dir pyyaml setuptools==75.3.2 torch==2.12.0.dev20260301+cpu numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/nightly/cpu \
    && pip3.11 install --no-cache-dir pyyaml setuptools==75.3.2 torch==2.12.0.dev20260301+cpu numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/nightly/cpu \
    && pip3.12 install --no-cache-dir pyyaml setuptools==75.3.2 torch==2.12.0.dev20260301+cpu numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/nightly/cpu \
    && pip3.13 install --no-cache-dir pyyaml setuptools==75.3.2 torch==2.12.0.dev20260301+cpu numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/nightly/cpu auditwheel==5.4.0 \
    && ln -sf /opt/_internal/cpython-3.13.13/bin/auditwheel /usr/local/bin/auditwheel

# Install pip package(run)
RUN pip3.10 install --no-cache-dir -r /opt/buildtools/requirements.txt \
    && source /opt/rh/gcc-toolset-14/enable && pip3.10 install --no-cache-dir z3-solver \
    && pip3.11 install --no-cache-dir -r /opt/buildtools/requirements.txt \
    && pip3.12 install --no-cache-dir -r /opt/buildtools/requirements.txt

# set timezone
RUN rm -f /etc/localtime && \
    cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime && \
    echo 'Asia/Shanghai' >/etc/timezone && \
    echo "export TZ='Asia/Shanghai'" >>/etc/profile

# install third dependency
RUN chmod -R 755 /opt/buildtools/* \
    &&  dos2unix /opt/buildtools/* \
    &&  /opt/buildtools/install_cann_A2.sh \
    &&  /opt/buildtools/install_obs.sh

WORKDIR /home
