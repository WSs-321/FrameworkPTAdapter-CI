#!/bin/bash
# ==============================================================================
# 华为Atlas服务器 硬件信息采集脚本 (修正版)
# 功能：获取CPU总核数、内存总大小(GB)、NPU总卡数、Base64混淆IP
# 适配：物理机/容器 | Ubuntu/Centos/openEuler/Linx/麒麟
# ==============================================================================

# -------------------------- 1. 获取CPU总核数 --------------------------
get_cpu_cores() {
    # 如果在容器中，优先读取 cgroup 限制的 CPU 周期
    if [ -f /sys/fs/cgroup/cpu/cpu.cfs_quota_us ] && [ -f /sys/fs/cgroup/cpu/cpu.cfs_period_us ]; then
        local quota=$(cat /sys/fs/cgroup/cpu/cpu.cfs_quota_us)
        local period=$(cat /sys/fs/cgroup/cpu/cpu.cfs_period_us)
        if [ "$quota" -gt 0 ] 2>/dev/null && [ "$period" -gt 0 ] 2>/dev/null; then
            echo $((quota / period))
            return
        fi
    fi
    # 物理机或无限制容器则读取系统核心
    grep -c '^processor' /proc/cpuinfo 2>/dev/null || echo "0"
}

# -------------------------- 2. 获取内存总大小（单位：GB） --------------------------
get_memory_total() {
    # 如果在容器中，优先读取 cgroup 限制的内存
    if [ -f /sys/fs/cgroup/memory/memory.limit_in_bytes ]; then
        local mem_limit_bytes=$(cat /sys/fs/cgroup/memory/memory.limit_in_bytes)
        # 排除无限制的极大值 (例如接近 9223372036854771712)
        if [ -n "$mem_limit_bytes" ] && [ "$mem_limit_bytes" -lt 9000000000000000000 ] 2>/dev/null; then
            awk -v mem="$mem_limit_bytes" 'BEGIN{printf "%.2f", mem/1024/1024/1024}'
            return
        fi
    fi

    # 物理机读取系统真实内存
    local mem_kb=$(grep -i '^memtotal' /proc/meminfo 2>/dev/null | awk '{print $2}')
    if [ -z "$mem_kb" ] || [ "$mem_kb" -eq 0 ] 2>/dev/null; then
        echo "0.00"
        return
    fi
    awk -v mem="$mem_kb" 'BEGIN{printf "%.2f", mem/1024/1024}'
}

# -------------------------- 3. 获取昇腾NPU总核数 --------------------------
get_npu_cores() {
    local npu_total=$(npu-smi info -l 2>/dev/null | grep -i 'Total Count' | awk -F ':' '{print $2}' | tr -d ' ')
    echo "${npu_total:-0}"
}

# -------------------------- 4. 打印 npu-smi info 完整输出 --------------------------
print_npu_smi_info() {
    printf "\n==============================================\n"
    printf "                 npu-smi info                 \n"
    printf "==============================================\n"
    npu-smi info 2>/dev/null || echo "NPU 驱动未安装、未挂载设备或 npu-smi 命令不可用"
    printf "==============================================\n\n"
}

# -------------------------- 5. 网络环境及IP捕获 --------------------------
is_container() {
    if [ -f /.dockerenv ] || [ -f /run/.containerenv ]; then return 0; fi
    if [ -f /proc/1/cgroup ] && grep -qE "docker|pod|kubepods|containerd" /proc/1/cgroup; then return 0; fi
    return 1
}

get_gateway_from_proc() {
    if [ -f /proc/net/route ]; then
        local hex_gw=$(awk '$2=="00000000" {print $3; exit}' /proc/net/route)
        if [ -n "$hex_gw" ] && [ "$hex_gw" != "00000000" ]; then
            printf "%d.%d.%d.%d\n" \
                "0x$(printf %s "$hex_gw" | cut -c7-8)" \
                "0x$(printf %s "$hex_gw" | cut -c5-6)" \
                "0x$(printf %s "$hex_gw" | cut -c3-4)" \
                "0x$(printf %s "$hex_gw" | cut -c1-2)"
            return 0
        fi
    fi
    return 1
}

get_container_host_ips() {
    local host_ips=""
    local gw_ip=$(get_gateway_from_proc)
    [ -n "$gw_ip" ] && host_ips="$gw_ip"
    
    if command -v ip >/dev/null 2>&1; then
        local ip_cmd_gw=$(ip route | awk '/default/ {print $3}')
        for ip in $ip_cmd_gw; do
            case " $host_ips " in *" $ip "*) ;; *) host_ips="$host_ips $ip" ;; esac
        done
    fi
    
    local dns_ip=$(getent hosts host.docker.internal | awk '{print $1}')
    for ip in $dns_ip; do
        case " $host_ips " in *" $ip "*) ;; *) host_ips="$host_ips $ip" ;; esac
    done
    echo "$host_ips"
}

get_bare_metal_ips() {
    local bm_ips=""
    if command -v ip >/dev/null 2>&1; then
        bm_ips=$(ip -o -4 addr show | grep -v -E '\blo\b' | awk '{print $4}' | cut -d/ -f1)
    fi
    if [ -z "$bm_ips" ] && command -v hostname >/dev/null 2>&1; then
        bm_ips=$(hostname -I)
    fi
    echo "$bm_ips"
}

encode_ips_to_base64_csv() {
    local raw_ips="$1"
    local result=""
    local is_first=1

    for ip in $raw_ips; do
        if [ -n "$ip" ] && [ "$ip" != "127.0.0.1" ]; then
            local b64_ip=$(printf "%s" "$ip" | base64 | tr -d '\n' | tr -d '\r')
            if [ $is_first -eq 1 ]; then
                result="$b64_ip"
                is_first=0
            else
                result="$result,$b64_ip"
            fi
        fi
    done
    echo "$result"
}

get_ips(){
    local raw_ip_list=""
    if is_container; then
        raw_ip_list=$(get_container_host_ips)
    else
        raw_ip_list=$(get_bare_metal_ips)
    fi

    if [ -n "$raw_ip_list" ]; then
        encode_ips_to_base64_csv "$raw_ip_list"
    else
        echo "Error_No_IP_Found"
        return 1
    fi
}

# -------------------------- 主函数：输出结果 --------------------------
main() {
    # 修复：去除等号两边空格
    local CPU_CORES=$(get_cpu_cores)
    local MEM_TOTAL_GB=$(get_memory_total)
    local NPU_CORES=$(get_npu_cores)
    local IPS=$(get_ips)
	
    # 修复：重构并简化标准的 JSON 转义结构，确保输出合法合规
    echo "#HARDWARE_INFORMATION:{\"cpu_cores\": $CPU_CORES, \"memory_total_gb\": \"$MEM_TOTAL_GB\", \"npu_cores\": $NPU_CORES, \"ips\": \"$IPS\"}"

    # 基础硬件信息可视化打印
    echo "=============================================="
    echo "              华为Atlas硬件信息                "
    echo "=============================================="
    echo "CPU总核数:    ${CPU_CORES} 核"
    echo "内存总大小:   ${MEM_TOTAL_GB} GB"
    echo "NPU总卡数:    ${NPU_CORES} 卡"
	echo "IPS:    ${IPS}"
    echo "=============================================="

    # 额外打印 npu-smi info 完整输出
    print_npu_smi_info
}

# 执行主函数
main
