# Architecture Documentation

## Lab Environment Architecture

```
┌─────────────────────────────────────────────────┐
│                Docker Host (Your Machine)         │
│                                                   │
│  ┌─────────────────────────────────────────────┐ │
│  │        Docker Network: 172.20.0.0/24         │ │
│  │                                              │ │
│  │  ┌──────────────┐    ┌──────────────┐       │ │
│  │  │ control-node │    │  web-node-1  │       │ │
│  │  │ 172.20.0.10  │───▶│ 172.20.0.11  │       │ │
│  │  │              │    │ Ubuntu 22.04 │       │ │
│  │  │ Ansible 2.15 │    └──────────────┘       │ │
│  │  │ Python 3.10  │                            │ │
│  │  │              │    ┌──────────────┐       │ │
│  │  │              │───▶│  web-node-2  │       │ │
│  │  │              │    │ 172.20.0.12  │       │ │
│  │  │              │    │ Ubuntu 22.04 │       │ │
│  │  │              │    └──────────────┘       │ │
│  │  │              │                            │ │
│  │  │              │    ┌──────────────┐       │ │
│  │  │              │───▶│  db-node-1   │       │ │
│  │  │              │    │ 172.20.0.13  │       │ │
│  │  │              │    │ CentOS S9    │       │ │
│  │  └──────────────┘    └──────────────┘       │ │
│  └─────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────┘
```

## Communication Flow

1. User runs `ansible-playbook` on the control node
2. Ansible reads the inventory to find target hosts
3. Ansible generates Python scripts from modules
4. Scripts are copied to managed nodes via SSH (SFTP)
5. Scripts execute on managed nodes
6. Results are returned to control node via SSH
7. Ansible displays aggregated results

## Security Architecture

- SSH key-based authentication (no passwords in production)
- Ansible Vault for secrets (AES256 encryption)
- Least privilege: `ansible` user with targeted sudo
- No agent = smaller attack surface on managed nodes
