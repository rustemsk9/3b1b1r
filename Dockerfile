FROM my-manim-ssh:latest

WORKDIR /home/manimuser
USER root

# Install SSH server and useful utilities
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    openssh-server \
    sudo \
    vim \
    nano \
    curl \
    git \
 && mkdir -p /var/run/sshd \
 && ssh-keygen -A \
 && rm -rf /var/lib/apt/lists/*

# Configure SSH
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin no/' /etc/ssh/sshd_config \
 && sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config \
 && sed -i 's/#PubkeyAuthentication yes/PubkeyAuthentication yes/' /etc/ssh/sshd_config \
 && sed -i 's/#Port 22/Port 22/' /etc/ssh/sshd_config \
 && echo "UseDNS no" >> /etc/ssh/sshd_config \
 && echo "GSSAPIAuthentication no" >> /etc/ssh/sshd_config

# Setup manimuser with sudo access
RUN usermod -aG sudo manimuser \
 && echo "manimuser ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Set default password for manimuser (change this!)
ARG MANIM_PASS=manim123
RUN echo "manimuser:${MANIM_PASS}" | chpasswd

# Optional: Add your SSH public key for key-based authentication
ARG SSH_PUB_KEY
RUN if [ -n "$SSH_PUB_KEY" ]; then \
    mkdir -p /home/manimuser/.ssh && \
    echo "$SSH_PUB_KEY" > /home/manimuser/.ssh/authorized_keys && \
    chown -R manimuser:manimuser /home/manimuser/.ssh && \
    chmod 700 /home/manimuser/.ssh && \
    chmod 600 /home/manimuser/.ssh/authorized_keys; \
    fi

# Install additional Python packages
RUN pip install --no-cache-dir scipy pandas matplotlib seaborn

# Install additional LaTeX packages
RUN tlmgr update --self && \
    tlmgr install physics amsmath amscls babel-english

# Create workspace directory
RUN mkdir -p /home/manimuser/manim && \
    chown -R manimuser:manimuser /home/manimuser/manim

# Switch to manimuser for default operations
USER manimuser
WORKDIR /home/manimuser/manim

# Switch back to root for SSH daemon
USER root

EXPOSE 22

# Start SSH daemon
CMD ["/usr/sbin/sshd", "-D", "-e"]
