FROM pytorch/manylinux2_28-builder:cpu-v2.11.0-rc6

ENV PATH /usr/local/bin:$PATH
ENV AUDITWHEEL_PLAT=manylinux_2_28_x86_64

RUN echo "alias ll='ls -l --color=auto'" >> /root/.bashrc
COPY ./buildtools/* /opt/buildtools/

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

# Install pip package(build)
RUN pip3.10 install pyyaml setuptools==75.3.2 torch==2.11.0+cpu numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.11 install pyyaml setuptools==75.3.2 torch==2.11.0+cpu numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.12 install pyyaml setuptools==75.3.2 torch==2.11.0+cpu numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.13 install pyyaml setuptools==75.3.2 torch==2.11.0+cpu numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/cpu \

WORKDIR /home
