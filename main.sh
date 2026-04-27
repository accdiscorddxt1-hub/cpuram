#!/usr/bin/env bash

# =====================
# DXT SYSTEM TOOL
# CHECK CPU & RAM THUC TE
# ANTI RAM AO
# =====================

logo_dxt() {
echo " ___________________"
echo "|                 |"
echo "|  D X T   v1.0   |"
echo "|_________________|"
echo " [--]---[--]"
echo "  ||     ||"
echo "  CPU    RAM"
echo ""
}

logo_dxt

# LAY THONG TIN CPU (phan tram dang su dung)
get_cpu_usage() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux: dung /proc/stat
        CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}' | cut -d. -f1)
        echo "$CPU_USAGE"
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        CPU_USAGE=$(top -l1 | grep "CPU usage" | awk '{print 100 - $7}' | cut -d. -f1)
        echo "$CPU_USAGE"
    elif [[ "$OSTYPE" == "msys"* ]] || [[ "$OSTYPE" == "cygwin"* ]]; then
        # Windows (Git Bash / WSL)
        CPU_USAGE=$(wmic cpu get loadpercentage | grep -Eo '[0-9]+')
        echo "$CPU_USAGE"
    else
        # fallback
        CPU_USAGE=$(top -n1 | grep "%Cpu" | awk '{print 100 - $8}' | cut -d. -f1)
        echo "${CPU_USAGE:-0}"
    fi
}

# LAY RAM VAT LY (khong bao gom swap / ram ao)
get_ram_physical() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux: doc tu /proc/meminfo, bo swap
        TOTAL_RAM=$(grep MemTotal /proc/meminfo | awk '{print $2}')
        AVAIL_RAM=$(grep MemAvailable /proc/meminfo | awk '{print $2}')
        USED_RAM=$((TOTAL_RAM - AVAIL_RAM))
        echo "USED: $((USED_RAM / 1024)) MB"
        echo "TOTAL: $((TOTAL_RAM / 1024)) MB"
        PERCENT=$((USED_RAM * 100 / TOTAL_RAM))
        echo "PERCENT: $PERCENT%"
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS: vm_stat
        TOTAL_RAM=$(sysctl hw.memsize | awk '{print $2}')
        TOTAL_RAM_MB=$((TOTAL_RAM / 1048576))
        PAGE_SIZE=$(vm_stat | grep "page size" | awk '{print $8}')
        FREE_PAGES=$(vm_stat | grep "Pages free" | awk '{print $3}' | sed 's/\.//')
        USED_PAGES=$(vm_stat | grep "Pages active" | awk '{print $3}' | sed 's/\.//')
        USED_RAM_MB=$((USED_PAGES * PAGE_SIZE / 1048576))
        echo "USED: $USED_RAM_MB MB"
        echo "TOTAL: $TOTAL_RAM_MB MB"
        PERCENT=$((USED_RAM_MB * 100 / TOTAL_RAM_MB))
        echo "PERCENT: $PERCENT%"
    elif [[ "$OSTYPE" == "msys"* ]] || [[ "$OSTYPE" == "cygwin"* ]]; then
        # Windows: bo RAM ao
        TOTAL_RAM=$(wmic memorychip get capacity | grep -Eo '[0-9]+' | awk '{sum+=$1} END {print sum/1048576}')
        FREE_RAM=$(wmic os get freephysicalmemory | grep -Eo '[0-9]+' | awk '{print $1/1024}')
        USED_RAM=$(echo "$TOTAL_RAM - $FREE_RAM" | bc)
        echo "USED: ${USED_RAM%.*} MB"
        echo "TOTAL: ${TOTAL_RAM%.*} MB"
        PERCENT=$(echo "scale=0; $USED_RAM * 100 / $TOTAL_RAM" | bc)
        echo "PERCENT: $PERCENT%"
    else
        echo "USED: N/A"
        echo "TOTAL: N/A"
        echo "PERCENT: N/A"
    fi
}

# HIEN THI KET QUA
echo "========================"
echo "CPU DANG SU DUNG: $(get_cpu_usage)%"
echo "========================"
echo "RAM VAT LY (KHONG AO):"
get_ram_physical
echo "========================"
echo "DXT - KHONG BAO RAM AO"
