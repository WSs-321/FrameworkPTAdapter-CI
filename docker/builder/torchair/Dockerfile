FROM pytorch/manylinux2_28_aarch64-builder:cpu-aarch64-2.7

ENV PATH /usr/local/bin:$PATH
ENV AUDITWHEEL_PLAT=manylinux_2_28_aarch64

# ============ System Dependencies ============
RUN yum install -y epel-release && \
    yum install -y \
        git \
        make \
        ninja-build \
        binutils \
        lld \
        mold \
        dos2unix \
        gcc \
        gcc-c++ \
        cmake3 \
        wget \
        tar \
        unzip \
        elfutils \
        java-1.8.0-openjdk-devel \
        lcov \
        perl \
        perl-GD \
        perl-JSON \
        findutils \
    && yum clean all

# Set pip&python
RUN cd /usr/local/bin \
    && ln -sf /opt/_internal/cpython-3.10.16/bin/pip3.10 pip3.10 \
    && ln -sf /opt/_internal/cpython-3.11.11/bin/pip3.11 pip3.11 \
    && ln -sf /opt/_internal/cpython-3.10.16/bin/pip3.10 pip3 \
    && ln -sf /opt/_internal/cpython-3.10.16/bin/pip3.10 pip \
    && ln -sf /opt/_internal/cpython-3.10.16/bin/python3.10 python3.10 \
    && ln -sf /opt/_internal/cpython-3.11.11/bin/python3.11 python3.11 \
    && ln -sf /opt/_internal/cpython-3.10.16/bin/python3.10 python3 \
    && ln -sf /opt/_internal/cpython-3.10.16/bin/python3.10 python

# Set pip source
RUN mkdir /root/.pip \
    && echo "[global]" > /root/.pip/pip.conf \
    && echo "index-url=https://mirrors.huaweicloud.com/repository/pypi/simple" >> /root/.pip/pip.conf \
    && echo "trusted-host=mirrors.huaweicloud.com" >> /root/.pip/pip.conf \
    && echo "timeout=120" >> /root/.pip/pip.conf

# Install pip package(build)
RUN pip3.10 install --no-cache-dir pyyaml setuptools==75.3.2 torch==2.7.1 numpy==1.26.4 \
    && pip3.11 install --no-cache-dir pyyaml setuptools==75.3.2 torch==2.7.1 numpy==1.26.4  auditwheel==5.4.0  \
    && ln -sf /opt/_internal/cpython-3.11.11/bin/auditwheel /usr/local/bin/auditwheel

RUN pip3.10 install --no-cache-dir pyyaml setuptools==75.3.2 torch==2.7.1 numpy==1.26.4 https://gitcode.com/Ascend/pytorch/releases/download/v26.1.0-beta.1-pytorch2.7.1/torch_npu-2.7.1.post5-cp310-cp310-manylinux_2_28_aarch64.whl

# ============ Python Common Dependencies ============
RUN pip3.10 install --no-cache-dir \
    onnx==1.18.0 \
    onnxruntime==1.22.1 \
    onnxscript==0.4.0 \
    protobuf==6.33.0 \
    transformers==4.40.0 \
    tokenizers==0.19.1 \
    accelerate==1.7.0 \
    peft==0.15.2 \
    datasets==3.6.0 \
    sentencepiece==0.2.1 \
    tiktoken==0.12.0 \
    trl==0.9.6 \
    numpy==1.25.2 \
    scipy==1.15.3 \
    pandas==2.3.3 \
    scikit-learn==1.7.2 \
    matplotlib==3.10.9 \
    networkx==3.4.2 \
    sympy==1.14.0 \
    einops==0.8.1 \
    safetensors==0.6.2 \
    ml_dtypes==0.5.1 \
    optree==0.17.0 \
    omegaconf==2.3.0 \
    torch-geometric==2.7.0 \
    pytest==8.4.2 \
    pytest-cov==6.2.1 \
    coverage==7.9.1 \
    hypothesis==6.140.2 \
    parameterized==0.9.0 \
    expecttest==0.3.0 \
    unittest-xml-reporting==3.2.0 \
    xmlrunner==1.7.7 \
    mypy==1.16.0 \
    ruff==0.15.12 \
    typing_extensions==4.15.0 \
    pydantic==2.10.6 \
    cmake==4.1.0 \
    build==1.2.2.post1 \
    setuptools==80.9.0 \
    wheel==0.45.1 \
    requests==2.32.5 \
    aiohttp==3.12.15 \
    httpx==0.28.1 \
    urllib3==2.5.0 \
    PyYAML==6.0.2 \
    tqdm==4.67.1 \
    filelock==3.20.0 \
    packaging==24.2 \
    psutil==7.1.0 \
    cloudpickle==3.1.1 \
    fire==0.7.1 \
    rich==15.0.0 \
    click==8.3.3 \
    jinja2==3.1.6 \
    z3-solver==4.15.3.0 \
    tlparse==0.3.18 \
    coloredlogs==15.0.1 \
    decorator==5.3.1

RUN cd /tmp \
    && wget --no-verbose https://pytorch-package.obs.cn-north-4.myhuaweicloud.com/pta/tools/obsutil_linux_arm64.tar.gz \
    && mkdir -p /opt/buildtools/obsutil \
    && tar -zxvf obsutil_linux_arm64.tar.gz -C /opt/buildtools/obsutil \
    && ln -sf /opt/buildtools/obsutil/obsutil_linux_arm64_5.5.9/obsutil /usr/local/bin/obsutil

RUN rm -rf cann \
    && mkdir -p cann && cd cann \
    && curl -O https://ascend-repo.obs.cn-east-2.myhuaweicloud.com/CANN/CANN%209.1.T6/Ascend-cann-toolkit_9.1.0-beta.3_linux-aarch64.run \
    && curl -O https://ascend-repo.obs.cn-east-2.myhuaweicloud.com/CANN/CANN%209.1.T6/Ascend-cann-910b-ops_9.1.0-beta.3_linux-aarch64.run \
    && curl -O https://ascend-repo.obs.cn-east-2.myhuaweicloud.com/CANN/CANN%209.1.T6/Ascend-cann-nnal_9.1.0-beta.3_linux-aarch64.run \
    && chmod +x Ascend-cann*.run \
    && ./Ascend-cann-toolkit*.run --full --quiet --install-path=/usr/local/Ascend && source /usr/local/Ascend/ascend-toolkit/set_env.sh && echo "toolkit install success" \
    && ./Ascend-cann-910b*.run --install --quiet --install-path=/usr/local/Ascend && echo "ops install success" \
    && ./Ascend-cann-nnal*.run --install --quiet --install-path=/usr/local/Ascend && source /usr/local/Ascend/nnal/atb/set_env.sh && echo "nnal install success" \
    && cd .. && rm -rf cann


# set timezone
RUN rm -f /etc/localtime && \
    cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime && \
    echo 'Asia/Shanghai' >/etc/timezone && \
    echo "export TZ='Asia/Shanghai'" >>/etc/profile

# ============ Ascend CANN Environment ============
ENV ASCEND_HOME=/usr/local/Ascend
ENV ASCEND_TOOLKIT_HOME=${ASCEND_HOME}/ascend-toolkit/latest
ENV LD_LIBRARY_PATH=${ASCEND_TOOLKIT_HOME}/lib64:${LD_LIBRARY_PATH}
ENV PATH=${ASCEND_TOOLKIT_HOME}/bin:${PATH}

# ============ Entrypoint Script ============
RUN echo '#!/bin/bash' > /usr/local/bin/entrypoint.sh && \
    echo 'source /usr/local/Ascend/cann/set_env.sh 2>/dev/null || true' >> /usr/local/bin/entrypoint.sh && \
    echo 'exec "$@"' >> /usr/local/bin/entrypoint.sh && \
    chmod +x /usr/local/bin/entrypoint.sh

# Also add to bashrc for interactive shells
RUN echo 'source /usr/local/Ascend/cann/set_env.sh 2>/dev/null || true' >> /root/.bashrc

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["/bin/bash"]
WORKDIR /home
