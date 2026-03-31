FROM pytorch/manylinuxaarch64-builder:cpu-aarch64-2.1

ENV PATH /usr/local/bin:$PATH
ENV AUDITWHEEL_PLAT=manylinux_2_17_aarch64

RUN echo "alias ll='ls -l --color=auto'" >> /root/.bashrc
COPY ./buildtools/* /opt/buildtools/
COPY ./requirements.txt /opt/buildtools/
RUN yum install -y vim-common --disablerepo=ius
RUN yum install -y dos2unix

# Set pip&python
RUN cd /usr/local/bin \
    && ln -sf /opt/_internal/cpython-3.8.18/bin/pip3.8 pip3.8 \
    && ln -sf /opt/_internal/cpython-3.9.18/bin/pip3.9 pip3.9 \
    && ln -sf /opt/_internal/cpython-3.10.13/bin/pip3.10 pip3.10 \
    && ln -sf /opt/_internal/cpython-3.11.6/bin/pip3.11 pip3.11 \
    && ln -sf /opt/_internal/cpython-3.10.13/bin/pip3.10 pip3 \
    && ln -sf /opt/_internal/cpython-3.8.18/bin/python3.8 python3.8 \
    && ln -sf /opt/_internal/cpython-3.9.18/bin/python3.9 python3.9 \
    && ln -sf /opt/_internal/cpython-3.10.13/bin/python3.10 python3.10 \
    && ln -sf /opt/_internal/cpython-3.11.6/bin/python3.11 python3.11 \
    && ln -sf /opt/_internal/cpython-3.10.13/bin/python3.10 python3

# Set pip source
RUN mkdir /root/.pip \
    && echo "[global]" > /root/.pip/pip.conf \
    && echo "index-url=https://mirrors.huaweicloud.com/repository/pypi/simple" >> /root/.pip/pip.conf \
    && echo "trusted-host=repo.huaweicloud.com" >> /root/.pip/pip.conf \
    && echo "timeout=120" >> /root/.pip/pip.conf

# Install pip package(build)
RUN pip3.9 install pyyaml torch==2.1.0 numpy==1.24.4 \
    && pip3.10 install pyyaml setuptools==75.3.2 torch==2.1.0 numpy==1.24.4 \
    && pip3.11 install pyyaml setuptools==75.3.2 torch==2.1.0 numpy==1.24.4 \
    && pip3.11 install pyyaml setuptools==75.3.2 torch==2.1.0 numpy==1.24.4 \
    && pip3.11 install auditwheel==5.4.0 \
    && ln -sf /opt/_internal/cpython-3.11.6/bin/auditwheel /usr/local/bin/auditwheel

# Install pip package(run)
RUN pip3.8 install -r /opt/buildtools/requirements.txt \
    && pip3.9 install -r /opt/buildtools/requirements.txt \
    && pip3.10 install -r /opt/buildtools/requirements.txt \
    && pip3.11 install -r /opt/buildtools/requirements.txt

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
