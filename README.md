# Project 12th: Comprehensive System Monitoring Dashboard

**Course:** Operating Systems Project  

 1. Project Overview
This project is a comprehensive system monitoring solution that collects, analyzes, and reports hardware and software performance metrics. It is built using Bash scripting and Docker to ensure portability across different environments.

 2. Features
- **Real-Time Monitoring:** Tracks CPU, Memory (RAM/Swap), Disk, Network, and GPU metrics.
- **Web Dashboard:** Live HTML visualization accessible via browser at `http://localhost:8080`.
- **Alert System:** Automatically detects critical memory or disk usage events.
- **SMART Health:** Checks physical disk health status (supports smartctl).
- **Cross-Platform:** Runs on Linux and Windows (via WSL2) using Docker.

 3. Prerequisites
- Docker Desktop installed.
- Git (optional, for cloning).
- Web Browser (Chrome/Edge/Firefox).

 4. Installation & Usage

 Step 1: Build the System
Open a terminal in the project folder and run:

docker compose build --no-cache

Step 2: Run the Dashboard
To start the application with web ports open:


docker compose run --service-ports monitor-app
5. Interface Guide
CLI Dashboard (Blue Screen)
Navigate using Up/Down arrows and Enter.

View System Report: Shows the main status board.

View Disk Only: Shows detailed partition layout.

Export Report: Saves the current status as an HTML file in the project folder.

Web Dashboard
Open your browser to: http://localhost:8080

The page auto-refreshes every 3 seconds with live data.

 Technical Components
CPU: Model detection, Core/Thread count, Load Average, Temperature.

Memory: Used/Free RAM, Buffers, Cache, and Swap usage.

Disk: Root partition usage, device list (lsblk), and SMART status.

Network: Real-time Upload/Download speed (Kbps) and Total Traffic (MB).

GPU: NVIDIA GPU detection (Utilization, Temp, Memory).
