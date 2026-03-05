FROM ubuntu:22.04

# Avoid interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Install Ansible and essential tools
RUN apt-get update && apt-get install -y \
    software-properties-common \
    python3 \
    python3-pip \
    openssh-client \
    sshpass \
    vim \
    curl \
    git \
    jq \
    && pip3 install ansible ansible-lint boto3 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Create ansible user
RUN useradd -m -s /bin/bash ansible && \
    echo "ansible ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Generate SSH key for ansible user (no passphrase)
USER ansible
RUN mkdir -p /home/ansible/.ssh && \
    ssh-keygen -t rsa -b 4096 -f /home/ansible/.ssh/id_rsa -N "" -q && \
    chmod 700 /home/ansible/.ssh && \
    chmod 600 /home/ansible/.ssh/id_rsa

# Create default ansible.cfg
RUN mkdir -p /home/ansible/playbooks && \
    echo "[defaults]" > /home/ansible/.ansible.cfg && \
    echo "inventory = /home/ansible/inventory" >> /home/ansible/.ansible.cfg && \
    echo "host_key_checking = False" >> /home/ansible/.ansible.cfg && \
    echo "remote_user = ansible" >> /home/ansible/.ansible.cfg && \
    echo "retry_files_enabled = False" >> /home/ansible/.ansible.cfg && \
    echo "" >> /home/ansible/.ansible.cfg && \
    echo "[privilege_escalation]" >> /home/ansible/.ansible.cfg && \
    echo "become = True" >> /home/ansible/.ansible.cfg && \
    echo "become_method = sudo" >> /home/ansible/.ansible.cfg && \
    echo "become_user = root" >> /home/ansible/.ansible.cfg && \
    echo "become_ask_pass = False" >> /home/ansible/.ansible.cfg

WORKDIR /home/ansible
CMD ["/bin/bash"]
