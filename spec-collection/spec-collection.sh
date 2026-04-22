#!/bin/bash

source /etc/profile
source /usr/local/Ascend/ascend-toolkit/set_env.sh
if [ -e /usr/local/Ascend/nnal/atb/set_env.sh ]; then
    source /usr/local/Ascend/nnal/atb/set_env.sh
fi

# ==============================================
# 华为Atlas服务器 硬件信息采集脚本
# 功能：获取CPU总核数、内存总大小(GB)、NPU总核数
# 适配：物理机/容器 | Ubuntu/Centos/openEuler/Linx/麒麟
# NPU获取方式：npu-smi info -l 解析 Total Count
# 额外输出：npu-smi info 完整回显
# ==============================================

# -------------------------- 1. 获取CPU总核数（逻辑核心） --------------------------
get_cpu_cores() {
    cpu_cores=$(grep -c '^processor' /proc/cpuinfo 2>/dev/null)
    echo "${cpu_cores:-0}"
}

# -------------------------- 2. 获取物理内存总大小（单位：GB） --------------------------
get_memory_total() {
    mem_kb=$(grep -i '^memtotal' /proc/meminfo 2>/dev/null | awk '{print $2}')
    if [ -z "$mem_kb" ] || [ "$mem_kb" -eq 0 ] 2>/dev/null; then
        echo "0.00"
        return
    fi
    mem_gb=$(awk -v mem="$mem_kb" 'BEGIN{printf "%.2f", mem/1024/1024}')
    echo "$mem_gb"
}

# -------------------------- 3. 获取昇腾NPU总核数（通过 npu-smi info -l） --------------------------
get_npu_cores() {
    npu_total=$(npu-smi info -l 2>/dev/null | grep -i 'Total Count' | awk -F ':' '{print $2}' | tr -d ' ')
    echo "${npu_total:-0}"
}

# -------------------------- 4. 打印 npu-smi info 完整输出 --------------------------
print_npu_smi_info() {
    echo -e "\n=============================================="
    echo "                 npu-smi info                 "
    echo "=============================================="
    # 执行并打印，无权限/命令不存在则提示
    npu-smi info 2>/dev/null || echo "NPU 驱动未安装或 npu-smi 命令不可用"
    echo "==============================================\n"
}

# -------------------------- 主函数：输出结果 --------------------------
main() {
    # 调用函数获取硬件信息
    local CPU_CORES=$(get_cpu_cores)
    local MEM_TOTAL_GB=$(get_memory_total)
    local NPU_CORES=$(get_npu_cores)

    # ======================== 新增：程序可解析的JSON输出 ========================
    # 前缀标识：#HARDWARE_INFORMATION
    # JSON格式：{ "cpu_cores": int, "memory_total_gb": "string", "npu_cores": int }
    echo "#HARDWARE_INFORMATION:{\\"cpu_cores\\": $CPU_CORES,\\"memory_total_gb\\": \\"$MEM_TOTAL_GB\\",\\"npu_cores\\": $NPU_CORES}"

    # 基础硬件信息
    echo "=============================================="
    echo "              华为Atlas硬件信息                "
    echo "=============================================="
    echo "CPU总核数:    ${CPU_CORES} 核"
    echo "内存总大小:   ${MEM_TOTAL_GB} GB"
    echo "NPU总卡数:    ${NPU_CORES} 卡"
    echo "=============================================="

    # 额外打印 npu-smi info 完整输出
    print_npu_smi_info
}

# 执行主函数
main
