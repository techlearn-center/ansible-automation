# Module 01: Introduction & Setup

| | |
|---|---|
| **Time** | 2 hours |
| **Difficulty** | Beginner |
| **Prerequisites** | Docker installed |

---

## 🎯 Learning Objectives

By the end of this module, you will:

- Understand what Ansible is and why it's used in the real world
- Know the difference between Ansible and other tools (Chef, Puppet, Terraform)
- Have a working 4-node lab environment running on your laptop
- Run your first Ansible command successfully
- Understand the Ansible architecture (control node, managed nodes, SSH)

---

## 📖 Concepts

### What is Ansible?

Imagine you're a system administrator responsible for 500 servers. Every time there's a security patch, you'd need to:

1. SSH into each server (500 times!)
2. Run the update command
3. Verify it worked
4. Move to the next server

**Ansible automates this.** You write the instructions once, and Ansible executes them on all 500 servers simultaneously.

**Real-world analogy:** Think of Ansible as a TV remote control. Instead of walking to each TV in your house to change the channel, you press one button and they all change. The remote (Ansible) sends instructions to each TV (managed node) wirelessly (SSH).

### Why Ansible Over Other Tools?

| Feature | Ansible | Chef | Puppet | Terraform |
|---|---|---|---|---|
| **Agentless** | ✅ No agent needed | ❌ Requires agent | ❌ Requires agent | ✅ No agent |
| **Language** | YAML (easy!) | Ruby (complex) | Puppet DSL | HCL |
| **Push vs Pull** | Push | Pull | Pull | Push |
| **Best For** | Config management | Config management | Config management | Infrastructure provisioning |
| **Learning Curve** | Low | High | Medium | Medium |

### Ansible Architecture

```
┌──────────────┐         SSH          ┌──────────────┐
│              │ ─────────────────▶   │  Managed     │
│   Control    │         SSH          │  Node 1      │
│   Node       │ ─────────────────▶   │  (web-node-1)│
│              │         SSH          ├──────────────┤
│  (You run    │ ─────────────────▶   │  Managed     │
│   Ansible    │                      │  Node 2      │
│   here)      │                      │  (web-node-2)│
│              │         SSH          ├──────────────┤
│              │ ─────────────────▶   │  Managed     │
│              │                      │  Node 3      │
│              │                      │  (db-node-1) │
└──────────────┘                      └──────────────┘

Key points:
- Ansible is installed ONLY on the control node
- Managed nodes just need SSH and Python
- No agent to install or maintain on managed nodes!
```

### Key Components

| Component | What It Is | Real-World Analogy |
|---|---|---|
| **Control Node** | The machine where Ansible is installed | The conductor of an orchestra |
| **Managed Nodes** | The servers Ansible manages | The musicians in the orchestra |
| **Inventory** | List of managed nodes | The conductor's sheet listing all musicians |
| **Playbook** | YAML file with automation instructions | The musical score |
| **Module** | Pre-built function (e.g., install package) | Individual musical notes |
| **Task** | A single action using a module | One bar of music |

---

## 🔬 Hands-On Lab

### Step 1: Verify Docker is Running

Open your terminal and check that Docker is installed:

```bash
docker --version
```

**Expected output:**
```
Docker version 24.x.x, build xxxxxxx
```

If you don't see this, install Docker Desktop from https://www.docker.com/products/docker-desktop/

### Step 2: Clone This Repository

```bash
git clone https://github.com/techlearn-center/ansible-automation.git
cd ansible-automation
```

### Step 3: Start the Lab Environment

This command builds and starts all 4 containers:

```bash
docker compose up -d --build
```

**Expected output:**
```
[+] Building 45.2s (xx/xx) FINISHED
[+] Running 4/4
 ✔ Network ansible-automation_ansible-lab  Created
 ✔ Container web-node-1                    Started
 ✔ Container web-node-2                    Started
 ✔ Container db-node-1                     Started
 ✔ Container control-node                  Started
```

> **Note:** The first build takes 2-5 minutes. Subsequent starts are instant.

### Step 4: Verify All Containers Are Running

```bash
docker compose ps
```

**Expected output:**
```
NAME           STATUS    PORTS
control-node   Running
web-node-1     Running   0.0.0.0:2221->22/tcp
web-node-2     Running   0.0.0.0:2222->22/tcp
db-node-1      Running   0.0.0.0:2223->22/tcp
```

All 4 containers should show "Running".

### Step 5: Connect to the Control Node

This is where you'll run all Ansible commands:

```bash
docker exec -it control-node bash
```

You should see a prompt like:
```
ansible@control-node:~$
```

### Step 6: Verify Ansible is Installed

```bash
ansible --version
```

**Expected output:**
```
ansible [core 2.15.x]
  config file = /home/ansible/.ansible.cfg
  configured module search path = ['/home/ansible/.ansible/plugins/modules']
  python version = 3.10.x
```

### Step 7: Set Up SSH Key Authentication

Copy the control node's SSH key to all managed nodes:

```bash
# Copy SSH key to web-node-1 (password: ansible)
sshpass -p ansible ssh-copy-id -o StrictHostKeyChecking=no ansible@web-node-1

# Copy SSH key to web-node-2 (password: ansible)
sshpass -p ansible ssh-copy-id -o StrictHostKeyChecking=no ansible@web-node-2

# Copy SSH key to db-node-1 (password: ansible)
sshpass -p ansible ssh-copy-id -o StrictHostKeyChecking=no ansible@db-node-1
```

For each command, you should see:
```
Number of key(s) added: 1
```

### Step 8: Create Your First Inventory File

```bash
cat > ~/inventory << 'EOF'
[webservers]
web-node-1
web-node-2

[databases]
db-node-1

[all:vars]
ansible_user=ansible
EOF
```

This tells Ansible:
- `[webservers]` - A group containing web-node-1 and web-node-2
- `[databases]` - A group containing db-node-1
- `[all:vars]` - Variables applied to ALL hosts

### Step 9: Test Connectivity

The `ping` module verifies Ansible can connect to all managed nodes:

```bash
ansible all -m ping
```

**Expected output (SUCCESS!):**
```
web-node-1 | SUCCESS => {
    "changed": false,
    "ping": "pong"
}
web-node-2 | SUCCESS => {
    "changed": false,
    "ping": "pong"
}
db-node-1 | SUCCESS => {
    "changed": false,
    "ping": "pong"
}
```

> **What just happened?** Ansible SSH'd into all 3 managed nodes simultaneously, ran a small Python script that returns "pong", and reported the results. No agent needed!

### Step 10: Run Your First Ad-Hoc Command

Let's check the uptime of all servers:

```bash
ansible all -m command -a "uptime"
```

**Expected output:**
```
web-node-1 | CHANGED | rc=0 >>
 12:34:56 up 5 min,  0 users,  load average: 0.00, 0.01, 0.00
web-node-2 | CHANGED | rc=0 >>
 12:34:56 up 5 min,  0 users,  load average: 0.00, 0.01, 0.00
db-node-1 | CHANGED | rc=0 >>
 12:34:56 up 5 min,  0 users,  load average: 0.00, 0.01, 0.00
```

**Congratulations! You've just managed 3 servers with a single command!**

---

## ❌ Common Mistakes

| Mistake | Symptom | Fix |
|---|---|---|
| Docker not running | "Cannot connect to Docker daemon" | Start Docker Desktop |
| SSH key not copied | "Permission denied (publickey)" | Re-run ssh-copy-id commands |
| Wrong inventory path | "No hosts matched" | Check ansible.cfg inventory path |
| Typo in hostname | "Could not resolve hostname" | Check inventory file for typos |

---

## ✅ Self-Check Questions

1. What is the difference between a control node and a managed node?
2. Why is Ansible called "agentless"?
3. What protocol does Ansible use to communicate with managed nodes?
4. What does the `ping` module actually test?
5. What file tells Ansible which servers to manage?

---

## 🎉 You Know You've Completed This Module When...

- [ ] All 4 Docker containers are running
- [ ] You can SSH from control-node to all managed nodes without a password
- [ ] `ansible all -m ping` returns SUCCESS for all 3 nodes
- [ ] You understand the control node → managed node architecture
- [ ] You can explain why Ansible is agentless to someone else

---

## ✅ Validate Your Work

```bash
bash ~/modules/01-introduction-and-setup/validation/validate.sh
```

---

**Next: [Module 02: Inventory & Configuration →](../02-inventory-and-configuration/)**
