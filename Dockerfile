# Use the latest Ubuntu image
FROM ubuntu:latest

# Prevent interactive prompts during installation
ENV DEBIAN_FRONTEND=noninteractive

# 1. Install utilities AND 'locales' (Required for special characters)
RUN apt-get update && apt-get install -y \
    dialog \
    pciutils \
    procps \
    iproute2 \
    smartmontools \
    locales \                                                                                         
    python3 \
    && rm -rf /var/lib/apt/lists/*

# 2. Generate and Set English UTF-8 Locale
RUN locale-gen en_US.UTF-8
ENV LANG en_US.UTF-8
ENV LANGUAGE en_US:en
ENV LC_ALL en_US.UTF-8

# Set the working directory
WORKDIR /app

# Copy the scripts into the container
COPY monitor.sh .
COPY dashboard.sh .

# Make them executable
RUN chmod +x monitor.sh dashboard.sh

# Default command
CMD ["./dashboard.sh"]
