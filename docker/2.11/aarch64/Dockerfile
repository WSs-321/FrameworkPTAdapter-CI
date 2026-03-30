FROM pytorch/manylinux2_28_aarch64-builder:cpu-aarch64-v2.11.0-rc6

ENV PATH /usr/local/bin:$PATH
ENV AUDITWHEEL_PLAT=manylinux_2_28_aarch64

RUN echo "alias ll='ls -l --color=auto'" >> /root/.bashrc
COPY ./aarch64/buildtools/* /opt/buildtools/
COPY ./requirements.txt /opt/buildtools/
RUN yum install -y vim-common --disablerepo=ius
RUN yum install -y dos2unix

# Set pip&python
RUN cd /usr/local/bin \
    && ln -sf /opt/_internal/cpython-3.10.20/bin/pip3.10 pip3.10 \
    && ln -sf /opt/_internal/cpython-3.11.15/bin/pip3.11 pip3.11 \
    && ln -sf /opt/_internal/cpython-3.12.13/bin/pip3.12 pip3.12 \
    && ln -sf /opt/_internal/cpython-3.13.12/bin/pip3.13 pip3.13 \
    && ln -sf /opt/_internal/cpython-3.10.20/bin/pip3.10 pip3 \
    && ln -sf /opt/_internal/cpython-3.10.20/bin/python3.10 python3.10 \
    && ln -sf /opt/_internal/cpython-3.11.15/bin/python3.11 python3.11 \
    && ln -sf /opt/_internal/cpython-3.12.13/bin/python3.12 python3.12 \
    && ln -sf /opt/_internal/cpython-3.13.12/bin/python3.13 python3.13 \
    && ln -sf /opt/_internal/cpython-3.10.20/bin/python3.10 python3

# Set pip source
RUN mkdir /root/.pip \
    && echo "[global]" > /root/.pip/pip.conf \
    && echo "index-url=https://mirrors.huaweicloud.com/repository/pypi/simple" >> /root/.pip/pip.conf \
    && echo "trusted-host=repo.huaweicloud.com" >> /root/.pip/pip.conf \
    && echo "timeout=120" >> /root/.pip/pip.conf

# install pip package(build)
RUN pip3.10 install pyyaml setuptools==75.3.2 torch==2.11.0+cpu numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.10 install -r /opt/buildtools/requirements.txt \
    && source /opt/rh/gcc-toolset-14/enable && pip3.10 install z3-solver \
    && pip3.11 install pyyaml setuptools==75.3.2 torch==2.11.0+cpu numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.12 install pyyaml setuptools==75.3.2 torch==2.11.0+cpu numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.13 install pyyaml setuptools==75.3.2 torch==2.11.0+cpu numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/cpu

RUN chmod -R 755 /opt/buildtools/*
RUN dos2unix /opt/buildtools/*
RUN /opt/buildtools/install_cann_A2.sh
RUN /opt/buildtools/install_obs.sh

# install ccache
#RUN cd /opt/buildtools && git clone -b v1.5.0 https://codehub.devcloud.cn-north-4.huaweicloud.com/a9b188a62f334fc0963bcfb523426d17/zstd.git && \
#    mkdir -p /opt/buildtools/zstd-1.5.0 && cd /opt/buildtools/zstd && \
#    make -j32 && make install DESTDIR=/opt/buildtools/zstd-1.5.0 && \
#    cp /opt/buildtools/zstd-1.5.0/usr/local/lib/libzstd.a /usr/local/lib/ && \
#    cd /opt/buildtools && git clone -b v1.1.0 https://codehub.devcloud.cn-north-4.huaweicloud.com/a9b188a62f334fc0963bcfb523426d17/hiredis.git && \
#    mkdir -p /opt/buildtools/hiredis-1.1.0 && cd /opt/buildtools/hiredis && \
#    make -j32 prefix=/opt/buildtools/hiredis-1.1.0 all && make prefix=/opt/buildtools/hiredis-1.1.0 install && \
#    cd /opt/buildtools && git clone -b v4.6.1 https://codehub.devcloud.cn-north-4.huaweicloud.com/a9b188a62f334fc0963bcfb523426d17/ccache.git && \
#    mkdir -p /opt/buildtools/ccache/build && cd /opt/buildtools/ccache/build && \
#    cmake -DCMAKE_BUILD_TYPE=Release -DZSTD_INCLUDE_DIR=/opt/buildtools/zstd-1.5.0/usr/local/include/ -DHIREDIS_LIBRARY=/usr/local/lib/libhiredis.a -DHIREDIS_INCLUDE_DIR=/usr/local/include .. && \
#    make -j32 && make install && \
#    ln -sf /usr/local/bin/ccache /usr/bin/ccache

# set timezone
RUN rm -f /etc/localtime && \
    cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime && \
    echo 'Asia/Shanghai' >/etc/timezone && \
    echo "export TZ='Asia/Shanghai'" >>/etc/profile

WORKDIR /home
