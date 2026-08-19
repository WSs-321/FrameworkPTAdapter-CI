#!/bin/bash
# ==============================================================================
# 华为Atlas服务器 硬件信息采集脚本 (容器IP定制 + NPU ID入JSON版)
# 功能：获取CPU总核数、内存总大小(GB)、NPU总卡数、NPU具体ID、Base64混淆IP
# 适配：物理机/容器（支持从 /etc/environment 读取 HOST_IPS）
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

# -------------------------- 3. 通过 /dev 节点获取昇腾NPU总卡数与ID --------------------------
get_npu_info() {
    mapfile -t npu_array < <(find /dev -regextype posix-extended -regex '.*/davinci[0-9]+' 2>/dev/null | sed -E 's/.*davinci([0-9]+)/\1/' | sort -n)
    
    GLOBAL_NPU_COUNT=${#npu_array[@]}
    GLOBAL_NPU_IDS=$(IFS=', '; echo "${npu_array[*]}")
}

# -------------------------- 4. 网络环境及IP捕获 --------------------------
is_container() {
    if [ -f /.dockerenv ] || [ -f /run/.containerenv ]; then return 0; fi
    if [ -f /proc/1/cgroup ] && grep -qE "docker|pod|kubepods|containerd" /proc/1/cgroup; then return 0; fi
    return 1
}

# 从 /etc/environment 中精准提取 HOST_IPS
get_ips_from_environment() {
    if [ -f /etc/environment ]; then
        # 提取形如 HOST_IPS=172.17.1.1,172.18.0.2 的值，去除两端潜在的引号
        local env_ips=$(grep -E '^\s*HOST_IPS\s*=' /etc/environment | awk -F'=' '{print $2}' | tr -d '"' | tr -d "'")
        if [ -n "$env_ips" ]; then
            # 将可能存在的逗号转换为标准空格分隔，以便后续循环处理
            echo "$env_ips" | tr ',' ' '
            return 0
        fi
    fi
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
    
    # 优先尝试从 /etc/environment 获取绑定的宿主机 IPs
    local env_ips=$(get_ips_from_environment)
    if [ -n "$env_ips" ]; then
        echo "$env_ips"
        return
    fi

    # 降级备选的原有网络算路逻辑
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
    local CPU_CORES=$(get_cpu_cores)
    local MEM_TOTAL_GB=$(get_memory_total)
    local IPS=$(get_ips)
    
    get_npu_info
	
    # JSON 结构输出（新增了 "npu_ids" 字段，确保带有双引号包裹）
    echo "#HARDWARE_INFORMATION:{\"cpu_cores\": $CPU_CORES, \"memory_total_gb\": \"$MEM_TOTAL_GB\", \"npu_cores\": $GLOBAL_NPU_COUNT, \"npu_ids\": \"$GLOBAL_NPU_IDS\", \"ips\": \"$IPS\"}"

    # 基础硬件信息可视化打印
    echo "=============================================="
    echo "              华为Atlas硬件信息                "
    echo "=============================================="
    echo "CPU总核数:    ${CPU_CORES} 核"
    echo "内存总大小:   ${MEM_TOTAL_GB} GB"
    echo "NPU总卡数:    ${GLOBAL_NPU_COUNT} 卡"
    echo "NPU具体ID:    [ ${GLOBAL_NPU_IDS:-暂无设备} ]"
    echo "IPS:          ${IPS}"
    echo "=============================================="
}

# 执行主函数
main
