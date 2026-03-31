FROM pytorch/manylinux2_28_aarch64-builder:cpu-aarch64-2.8

ENV PATH /usr/local/bin:$PATH
ENV AUDITWHEEL_PLAT=manylinux_2_28_aarch64

RUN echo "alias ll='ls -l --color=auto'" >> /root/.bashrc
COPY ./buildtools/* /opt/buildtools/
COPY ./requirements.txt /opt/buildtools/
RUN yum install -y vim-common --disablerepo=ius
RUN yum install -y dos2unix

# Set pip&python
RUN cd /usr/local/bin \
    && ln -sf /opt/_internal/cpython-3.9.23/bin/pip3.9 pip3.9 \
    && ln -sf /opt/_internal/cpython-3.10.18/bin/pip3.10 pip3.10 \
    && ln -sf /opt/_internal/cpython-3.11.13/bin/pip3.11 pip3.11 \
    && ln -sf /opt/_internal/cpython-3.12.11/bin/pip3.12 pip3.12 \
    && ln -sf /opt/_internal/cpython-3.13.5/bin/pip3.13 pip3.13 \
    && ln -sf /opt/_internal/cpython-3.10.18/bin/pip3.10 pip3 \
    && ln -sf /opt/_internal/cpython-3.9.23/bin/python3.9 python3.9 \
    && ln -sf /opt/_internal/cpython-3.10.18/bin/python3.10 python3.10 \
    && ln -sf /opt/_internal/cpython-3.11.13/bin/python3.11 python3.11 \
    && ln -sf /opt/_internal/cpython-3.12.11/bin/python3.12 python3.12 \
    && ln -sf /opt/_internal/cpython-3.13.5/bin/python3.13 python3.13 \
    && ln -sf /opt/_internal/cpython-3.10.18/bin/python3.10 python3

# Set pip source
RUN mkdir /root/.pip \
    && echo "[global]" > /root/.pip/pip.conf \
    && echo "index-url=https://mirrors.huaweicloud.com/repository/pypi/simple" >> /root/.pip/pip.conf \
    && echo "trusted-host=repo.huaweicloud.com" >> /root/.pip/pip.conf \
    && echo "timeout=120" >> /root/.pip/pip.conf

# Install pip package(build)
RUN pip3.9 install pyyaml setuptools==75.3.2 torch==2.8.0 numpy==1.26.4 \
    && pip3.10 install pyyaml setuptools==75.3.2 torch==2.8.0 numpy==1.26.4 \
    && pip3.11 install pyyaml setuptools==75.3.2 torch==2.8.0 numpy==1.26.4 \
    && pip3.12 install pyyaml setuptools==75.3.2 torch==2.8.0 numpy==1.26.4 \
    && pip3.13 install pyyaml setuptools==75.3.2 torch==2.8.0 numpy==1.26.4 \
    && pip3.13 install auditwheel==5.4.0 \
    && ln -sf /opt/_internal/cpython-3.13.5/bin/auditwheel /usr/local/bin/auditwheel

# Install pip package(run)
RUN pip3.9 install -r /opt/buildtools/requirements.txt \
    && pip3.10 install -r /opt/buildtools/requirements.txt \
    && source /opt/rh/gcc-toolset-14/enable && pip3.10 install z3-solver \
    && pip3.11 install -r /opt/buildtools/requirements.txt \
    && pip3.12 install -r /opt/buildtools/requirements.txt

# set timezone
RUN rm -f /etc/localtime && \
    cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime && \
    echo 'Asia/Shanghai' >/etc/timezone && \
    echo "export TZ='Asia/Shanghai'" >>/etc/profile

# install third dependency
RUN chmod -R 755 /opt/buildtools/*
RUN dos2unix /opt/buildtools/*
RUN /opt/buildtools/install_cann_A2.sh
RUN /opt/buildtools/install_obs.sh

WORKDIR /home
