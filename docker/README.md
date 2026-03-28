# Build Docker Image

## Builder
```shell
ARCH=$(uname -m)
TIMESTAMP=`date -d today +%Y%m%d`

cd docker/2.7/${ARCH}
docker build -f Dockerfile -t manylinux2_28_${ARCH}-builder:npu-${TIMESTAMP} .
```
