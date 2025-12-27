#!/bin/bash
# --- SYSTEM MONITORING SCRIPT V15 (Final + Top CPU & RAM) ---

# --- 1. DATA COLLECTION ---

# [CPU] gets cpu info from process file 
CPU_MODEL=$(grep -m1 'model name' /proc/cpuinfo | awk -F: '{print $2}' | xargs) #gets cpu name
CORES=$(grep -c ^processor /proc/cpuinfo) #gets cores count
THREADS=$CORES #threads = cores
FREQ_MHZ=$(grep -m1 'cpu MHz' /proc/cpuinfo | awk -F: '{print $2}' | cut -d. -f1 | xargs) #gets the frequency of the cores
if [ -z "$FREQ_MHZ" ]; then FREQ_MHZ="N/A"; fi #if there is no available frequency then it will output na

# CPU Usage #shows us the cpu usage
CPU_US=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1}') 

# Temp
if [ -f /sys/class/thermal/thermal_zone0/temp ]; then
    RAW=$(cat /sys/class/thermal/thermal_zone0/temp)
    CPU_TEMP="$((RAW/1000))C" #gets the cpu temp and converts it into  c
else
    CPU_TEMP="N/A"
fi
LOAD=$(uptime | awk -F'load average:' '{ print $2 }' | xargs) #uptime and avg
UPTIME=$(uptime -p | sed 's/up //')

# [MEMORY]
MEM_TOTAL=$(grep MemTotal /proc/meminfo | awk '{print $2/1024}') #gets total memory
MEM_FREE=$(grep MemFree /proc/meminfo | awk '{print $2/1024}') #gets free memory 
BUFFERS=$(grep Buffers /proc/meminfo | awk '{print $2/1024}') #gets buffer
CACHED=$(grep ^Cached /proc/meminfo | awk '{print $2/1024}') #gets cahched 
MEM_USED=$(( ${MEM_TOTAL%.*} - ${MEM_FREE%.*} - ${BUFFERS%.*} - ${CACHED%.*} )) # minusus evreything to get used
MEM_PCT=$(( 100 * MEM_USED / ${MEM_TOTAL%.*} )) #gets precentge

# [SWAP]
SWAP_TOTAL=$(grep SwapTotal /proc/meminfo | awk '{print $2/1024}') # gets swaptotal 
SWAP_FREE=$(grep SwapFree /proc/meminfo | awk '{print $2/1024}') #gets free swap 
SWAP_USED=$(( ${SWAP_TOTAL%.*} - ${SWAP_FREE%.*} )) #gets used by minuis everything
if [ "${SWAP_TOTAL%.*}" -gt 0 ]; then
    SWAP_PCT=$(( 100 * SWAP_USED / ${SWAP_TOTAL%.*} )) #swap percentge
else
    SWAP_PCT=0
fi

# [DISK]
ROOT_TOTAL=$(df -h / | awk 'NR==2 {print $2}') #disk total free files
ROOT_USED=$(df -h / | awk 'NR==2 {print $3}') #disk used 
ROOT_AVAIL=$(df -h / | awk 'NR==2 {print $4}') # disk availabile 
ROOT_PCT=$(df -h / | awk 'NR==2 {print $5}') #disk precentge
DISK_LIST=$(lsblk -d -n -o NAME,SIZE 2>/dev/null | grep -E 'sd|nvme')

# [NETWORK - SPEED + TOTAL]
NET_IF=$(ip route | grep default | awk '{print $5}' | head -n1) #gets networl info ip route 

# 1. Get Total (MB)
R_TOTAL=$(cat /sys/class/net/$NET_IF/statistics/rx_bytes) #gets bytes  
T_TOTAL=$(cat /sys/class/net/$NET_IF/statistics/tx_bytes) #gets total bytes
RX_MB=$(( R_TOTAL / 1024 / 1024 )) #turn to mb
TX_MB=$(( T_TOTAL / 1024 / 1024 )) #turn to mb

# 2. Get Speed (Kbps)
R1=$R_TOTAL #set equal to r1
T1=$T_TOTAL #set equal to total
sleep 1 #stops for 1 seconds
R2=$(cat /sys/class/net/$NET_IF/statistics/rx_bytes) #gets speed and set it to r2  
T2=$(cat /sys/class/net/$NET_IF/statistics/tx_bytes) #gets speed and set it to t2 
RX_KBPS=$(( (R2 - R1) / 1024 )) #minuses r2 and e1 
TX_KBPS=$(( (T2 - T1) / 1024 )) #minusus t2 and t1 

IPV4=$(ip -4 addr show $NET_IF | grep -oP '(?<=inet\s)\d+(\.\d+){3}' | head -n1) #gets ip address and 
IPV6=$(ip -6 addr show $NET_IF | grep -oP '(?<=inet6\s)[0-9a-f:]+' | head -n1)

# [SYSTEM INFO]
HOSTNAME=$(hostname)
KERNEL=$(uname -r)
OS_NAME=$(grep PRETTY_NAME /etc/os-release | cut -d'"' -f2)
PROC_COUNT=$(ps -e --no-headers | wc -l)
USER_COUNT=$(who | wc -l)

# [GPU]
if command -v nvidia-smi &> /dev/null; then
    GPU_TYPE="NVIDIA"
    GPU_MODEL=$(nvidia-smi --query-gpu=name --format=csv,noheader | cut -c1-30)
    GPU_UTIL=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits)
    GPU_TEMP=$(nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits)
    GPU_MEM_USED=$(nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits)
    GPU_MEM_TOTAL=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits)
else
    GPU_TYPE="Integrated"
    GPU_MODEL="No Dedicated GPU"
    GPU_UTIL="0"
    GPU_TEMP="N/A"
    GPU_MEM_USED="0"
    GPU_MEM_TOTAL="0"
fi

# --- 2. VISUALIZATION ---

echo "================================================================"
echo "           COMPREHENSIVE SYSTEM MONITORING DASHBOARD            "
echo "                  $(date '+%Y-%m-%d %H:%M:%S %Z')"
echo "================================================================"
echo ""
echo "+------------- SYSTEM STATUS -------------+"
echo " =============== CPU PERFORMANCE ==============="
printf " Model:       %-35s\n" "$CPU_MODEL"
printf " Cores:       %-5s Threads: %s\n" "$CORES" "$THREADS"
printf " Usage:       %-5s Freq:    %s MHz\n" "${CPU_US}%" "$FREQ_MHZ"
printf " Temp:        %-5s\n" "$CPU_TEMP"
printf " Load Avg:    %s\n" "$LOAD"
printf " Uptime:      %s\n" "$UPTIME"
echo ""
echo " =============== MEMORY CONSUMPTION ============"
printf " Usage:       %s%%\n" "$MEM_PCT"
printf " Total:       %-8.0f MB   Buffers: %.0f MB\n" "$MEM_TOTAL" "$BUFFERS"
printf " Used:        %-8.0f MB   Cached:  %.0f MB\n" "$MEM_USED" "$CACHED"
printf " Free:        %-8.0f MB\n" "$MEM_FREE"
echo ""
echo " Swap Memory:"
printf " Usage:       %s%%\n" "$SWAP_PCT"
printf " Total:       %.0f MB   Used: %.0f MB   Free: %.0f MB\n" "$SWAP_TOTAL" "$SWAP_USED" "$SWAP_FREE"
echo "+-----------------------------------------+"
echo ""
echo "+------------- RESOURCE USAGE ------------+"
echo " =============== DISK USAGE ===================="
if [ ! -z "$DISK_LIST" ]; then
    echo " Devices:"
    echo "$DISK_LIST" | awk '{printf "  /dev/%-6s %s\n", $1, $2}'
else
    echo " Devices:     Virtual/Hidden"
fi
echo ""
printf " Root (/):    %s used\n" "$ROOT_PCT"
printf " Total:       %-8s Used: %-8s Avail: %s\n" "$ROOT_TOTAL" "$ROOT_USED" "$ROOT_AVAIL"
echo ""
echo " =============== NETWORK INFORMATION ==========="
printf " Download:    %-12s (Total: %s MB)\n" "${RX_KBPS} Kbps" "$RX_MB"
printf " Upload:      %-12s (Total: %s MB)\n" "${TX_KBPS} Kbps" "$TX_MB"
printf " Adapter:     %s\n" "$NET_IF"
printf " IPv4:        %s\n" "$IPV4"
printf " IPv6:        %s\n" "${IPV6:-N/A}"
echo ""
echo " =============== GPU UTILIZATION ==============="
printf " Type:        %s\n" "$GPU_TYPE"
printf " Model:       %s\n" "$GPU_MODEL"
printf " Usage:       %s%%       Temp: %sC\n" "$GPU_UTIL" "$GPU_TEMP"
printf " Memory:      %s / %s MB\n" "$GPU_MEM_USED" "$GPU_MEM_TOTAL"
echo ""
echo " =============== SYSTEM LOAD ==================="
printf " Hostname:    %s\n" "$HOSTNAME"
printf " OS:          %s\n" "$OS_NAME"
printf " Kernel:      %s\n" "$KERNEL"
printf " Processes:   %-10s Users: %s\n" "$PROC_COUNT" "$USER_COUNT"
echo ""
echo " =============== TOP 3 PROCESSES (CPU) ========="
# Lists the top 3 processes sorted by CPU Usage
ps -eo pid,comm,%cpu --sort=-%cpu | head -n 4 | awk 'NR==1 {next} {printf " PID: %-6s %-15s CPU: %s%%\n", $1, $2, $3}' #access process ids and names and gets the precnetge usage and then sorts them
echo ""
echo " =============== TOP 3 PROCESSES (RAM) ========="
# Lists the top 3 processes sorted by Memory Usage
ps -eo pid,comm,%mem --sort=-%mem | head -n 4 | awk 'NR==1 {next} {printf " PID: %-6s %-15s RAM: %s%%\n", $1, $2, $3}' #access process ids and names and gets the precnetge usage and then sorts them
echo "+-----------------------------------------+"

# --- 3. ALERT CHECK ---
if [ "$MEM_PCT" -gt 80 ] || [ "${ROOT_PCT%?}" -gt 90 ]; then
    echo ""
    echo " [!] CRITICAL SYSTEM ALERT DETECTED [!]"
    echo "     - Check Memory or Disk Usage immediately."
  if [CPU_TEMP] = > 90
     
     
fi
