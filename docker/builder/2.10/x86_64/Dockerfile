FROM pytorch/manylinux2_28-builder:cpu-2.10

ENV PATH /usr/local/bin:$PATH
ENV AUDITWHEEL_PLAT=manylinux_2_28_x86_64

RUN echo "alias ll='ls -l --color=auto'" >> /root/.bashrc

# Set pip&python
RUN cd /usr/local/bin \
    && ln -sf /opt/_internal/cpython-3.10.19/bin/pip3.10 pip3.10 \
    && ln -sf /opt/_internal/cpython-3.11.14/bin/pip3.11 pip3.11 \
    && ln -sf /opt/_internal/cpython-3.12.12/bin/pip3.12 pip3.12 \
    && ln -sf /opt/_internal/cpython-3.10.19/bin/pip3.10 pip3 \
    && ln -sf /opt/_internal/cpython-3.10.19/bin/python3.10 python3.10 \
    && ln -sf /opt/_internal/cpython-3.11.14/bin/python3.11 python3.11 \
    && ln -sf /opt/_internal/cpython-3.12.12/bin/python3.12 python3.12 \
    && ln -sf /opt/_internal/cpython-3.10.19/bin/python3.10 python3

# Set pip source
RUN mkdir /root/.pip \
    && echo "[global]" > /root/.pip/pip.conf \
    && echo "index-url=https://mirrors.huaweicloud.com/repository/pypi/simple" >> /root/.pip/pip.conf \
    && echo "trusted-host=repo.huaweicloud.com" >> /root/.pip/pip.conf \
    && echo "timeout=120" >> /root/.pip/pip.conf

# Install pip package(build)
RUN pip3.10 install pyyaml setuptools==75.3.2 torch==2.10.0+cpu numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.11 install pyyaml setuptools==75.3.2 torch==2.10.0+cpu numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.12 install pyyaml setuptools==75.3.2 torch==2.10.0+cpu numpy==1.26.4 --extra-index-url https://download.pytorch.org/whl/cpu \
    && pip3.12 install auditwheel==5.4.0 \
    && ln -sf /opt/_internal/cpython-3.12.12/bin/auditwheel /usr/local/bin/auditwheel

# Install pip package(run)
COPY requirements.txt /home/
RUN pip3.9 install -r requirements.txt \
    && pip3.10 install -r requirements.txt \
    && pip3.11 install -r requirements.txt \
    && pip3.12 install -r requirements.txt

WORKDIR /home
