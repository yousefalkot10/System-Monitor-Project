#!/bin/bash

SENSOR_SCRIPT="./monitor.sh"
HTML_FILE="index.html"

if [ ! -x "$SENSOR_SCRIPT" ]; then chmod +x "$SENSOR_SCRIPT"; fi

# --- WEB DASHBOARD ENGINE (Background) ---
# Starts Python Web Server on Port 8080
nohup python3 -m http.server 8080 >/dev/null 2>&1 &

(
    while true; do
        # Generate HTML with Blue Theme
        echo "<html><head>" > $HTML_FILE
        echo "<title>System Monitor</title>" >> $HTML_FILE
        echo "<meta charset='UTF-8'>" >> $HTML_FILE
        echo "<meta http-equiv='refresh' content='3'>" >> $HTML_FILE
        # CSS: Matches the Blue Dialog Theme
        echo "<style>body { background-color: #0000FF; color: #FFFFFF; font-family: Consolas, monospace; font-weight: bold; } h1 { text-align: center; background: #AAAAAA; color: #000000; padding: 5px; } pre { font-size: 16px; }</style>" >> $HTML_FILE
        echo "</head><body>" >> $HTML_FILE
        echo "<h1>PROJECT 12th: WEB DASHBOARD</h1>" >> $HTML_FILE
        echo "<pre>" >> $HTML_FILE
        
        # Run Sensor
        $SENSOR_SCRIPT >> $HTML_FILE
        
        echo "</pre></body></html>" >> $HTML_FILE
        sleep 3
    done
) &

# --- GUI MENU (Foreground) ---
while true; do
    CHOICE=$(dialog --clear \
                    --backtitle "Project 12th - System Monitor" \
                    --title "Main Menu" \
                    --menu "Server running at http://localhost:8080" \
                    15 60 5 \
                    1 "View System Report" \
                    2 "View Disk Only" \
                    3 "Export Report to HTML" \
                    4 "About This Project" \
                    5 "Exit" \
                    2>&1 >/dev/tty)
    clear
    case $CHOICE in
        1)
            $SENSOR_SCRIPT > temp.txt
            dialog --title "System Report" --textbox temp.txt 50 120
            rm temp.txt
            ;;
        2)
            df -h / > temp.txt
            dialog --title "Disk Usage" --textbox temp.txt 20 80
            rm temp.txt
            ;;
        3)
            # EXPORT SNAPSHOT
            F="report_$(date +%Y%m%d_%H%M%S).html"
            cp $HTML_FILE $F
            dialog --title "Success" --msgbox "Snapshot saved as:\n$F" 10 60
            ;;
        4)
            dialog --title "About" --msgbox "Project 12th\nWeb Dashboard Active" 10 40
            ;;
        5)
            echo "Exiting..."
            # Kill background processes
            pkill -f "python3 -m http.server"
            pkill -f "sleep 3"
            break
            ;;
        *) break ;;
    esac
done
