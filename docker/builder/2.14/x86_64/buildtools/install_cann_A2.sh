#!/usr/bin/bash

rm -rf cann
mkdir -p cann && cd cann
curl -O https://ascend-repo.obs.cn-east-2.myhuaweicloud.com/CANN/CANN%209.2.0/Ascend-cann-toolkit_9.2.0_linux-x86_64.run

if [[ $? -ne 0 ]]; then
  echo "Failed to download"
  exit 1
fi

chmod +x Ascend-cann*.run
./Ascend-cann-toolkit*.run --full --quiet --install-path=/usr/local/Ascend && source /usr/local/Ascend/ascend-toolkit/set_env.sh && echo "toolkit install success"
rm -rf *