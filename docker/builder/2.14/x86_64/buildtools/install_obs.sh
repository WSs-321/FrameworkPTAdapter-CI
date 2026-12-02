#!/usr/bin/bash

wget https://obs-community.obs.cn-north-1.myhuaweicloud.com/obsutil/current/obsutil_linux_amd64.tar.gz
mkdir /usr/local/obsutil
tar -zxvf obsutil_linux_amd64.tar.gz -C  /usr/local/obsutil/
rm -rf obsutil_linux_amd64.tar.gz
ln -sf /usr/local/obsutil/obsutil_linux_amd64_*/obsutil /usr/local/bin/obsutil