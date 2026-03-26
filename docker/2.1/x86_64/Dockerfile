FROM pytorch/manylinux-builder:cpu-2.1

ENV PATH /usr/local/bin:$PATH
ENV AUDITWHEEL_PLAT=manylinux_2_17_x86_64

RUN echo "alias ll='ls -l --color=auto'" >> /root/.bashrc

# Set pip&python
RUN cd /usr/local/bin \
    && ln -sf /opt/_internal/cpython-3.8.1/bin/pip3.8 pip3.8 \
    && ln -sf /opt/_internal/cpython-3.9.0/bin/pip3.9 pip3.9 \
    && ln -sf /opt/_internal/cpython-3.10.1/bin/pip3.10 pip3.10 \
    && ln -sf /opt/_internal/cpython-3.11.0/bin/pip3.11 pip3.11 \
    && ln -sf /opt/_internal/cpython-3.10.1/bin/pip3.10 pip3 \
    && ln -sf /opt/_internal/cpython-3.8.1/bin/python3.8 python3.8 \
    && ln -sf /opt/_internal/cpython-3.9.0/bin/python3.9 python3.9 \
    && ln -sf /opt/_internal/cpython-3.10.1/bin/python3.10 python3.10 \
    && ln -sf /opt/_internal/cpython-3.11.0/bin/python3.11 python3.11 \
    && ln -sf /opt/_internal/cpython-3.10.1/bin/python3.10 python3

# Set pip source
RUN mkdir /root/.pip \
    && echo "[global]" > /root/.pip/pip.conf \
    && echo "index-url=https://mirrors.huaweicloud.com/repository/pypi/simple" >> /root/.pip/pip.conf \
    && echo "trusted-host=repo.huaweicloud.com" >> /root/.pip/pip.conf \
    && echo "timeout=120" >> /root/.pip/pip.conf

# Install pip package(build)
RUN pip3.9 install pyyaml torch==2.1.0+cpu numpy==1.24.4  --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.10 install pyyaml setuptools==75.3.2 torch==2.1.0+cpu numpy==1.24.4 --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.11 install pyyaml setuptools==75.3.2 torch==2.1.0+cpu numpy==1.24.4 --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.11 install pyyaml setuptools==75.3.2 torch==2.1.0+cpu numpy==1.24.4 --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.11 install auditwheel==5.4.0 \
    && ln -sf /opt/_internal/cpython-3.11.0/bin/auditwheel /usr/local/bin/auditwheel

# Install pip package(run)
COPY requirements.txt /home/
RUN pip3.9 install -r requirements.txt \
    && pip3.10 install -r requirements.txt \
    && pip3.11 install -r requirements.txt \
    && pip3.11 install -r requirements.txt

WORKDIR /home
