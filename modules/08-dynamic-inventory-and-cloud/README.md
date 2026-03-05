# Module 08: Dynamic Inventory & Cloud

| | |
|---|---|
| **Time** | 4 hours |
| **Difficulty** | Advanced |
| **Prerequisites** | Module 07 completed |

---

## 🎯 Learning Objectives

- Understand why dynamic inventory is needed (auto-scaling, cloud environments)
- Configure AWS EC2 dynamic inventory plugin
- Write a custom dynamic inventory script in Python
- Use cloud modules (ec2, azure, gcp) for resource management
- Combine static and dynamic inventory sources

---

## 📖 Concepts

### Why Dynamic Inventory?

Static inventory works for fixed environments, but in the cloud, servers come and go automatically (auto-scaling). Dynamic inventory queries your cloud provider's API in real-time to discover servers.

**Static:** You maintain a file listing every server manually.
**Dynamic:** Ansible asks AWS/Azure/GCP "what servers exist right now?" every time you run a command.

---

## 🔬 Hands-On Lab

### Exercise 1: AWS EC2 Dynamic Inventory Plugin

Create `~/inventory/aws_ec2.yml`:
```yaml
---
plugin: amazon.aws.aws_ec2
regions:
  - us-east-1
  - us-west-2

keyed_groups:
  - key: tags.Environment
    prefix: env
    separator: "_"
  - key: instance_type
    prefix: type
  - key: placement.availability_zone
    prefix: az

filters:
  tag:ManagedBy: ansible
  instance-state-name: running

compose:
  ansible_host: public_ip_address
  ansible_user: "'ec2-user'"

hostnames:
  - tag:Name
  - instance-id
```

### Exercise 2: Custom Dynamic Inventory Script

Create `~/inventory/custom_inventory.py`:
```python
#!/usr/bin/env python3
"""
Custom dynamic inventory script for Ansible.
This queries a hypothetical CMDB (Configuration Management Database).
"""
import json
import argparse

def get_inventory():
    """Return inventory data structure."""
    return {
        "webservers": {
            "hosts": ["web-node-1", "web-node-2"],
            "vars": {
                "http_port": 80,
                "app_env": "production"
            }
        },
        "databases": {
            "hosts": ["db-node-1"],
            "vars": {
                "db_port": 5432
            }
        },
        "_meta": {
            "hostvars": {
                "web-node-1": {
                    "ansible_host": "172.20.0.11",
                    "server_role": "primary"
                },
                "web-node-2": {
                    "ansible_host": "172.20.0.12",
                    "server_role": "secondary"
                },
                "db-node-1": {
                    "ansible_host": "172.20.0.13",
                    "db_role": "primary"
                }
            }
        }
    }

def get_host(hostname):
    """Return variables for a specific host."""
    inventory = get_inventory()
    return inventory["_meta"]["hostvars"].get(hostname, {})

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--list", action="store_true")
    parser.add_argument("--host")
    args = parser.parse_args()

    if args.list:
        print(json.dumps(get_inventory(), indent=2))
    elif args.host:
        print(json.dumps(get_host(args.host), indent=2))
```

```bash
chmod +x ~/inventory/custom_inventory.py

# Test the script
python3 ~/inventory/custom_inventory.py --list

# Use it with Ansible
ansible -i ~/inventory/custom_inventory.py all -m ping
```

### Exercise 3: AWS Cloud Modules

Create `~/playbooks/08-cloud-provision.yml`:
```yaml
---
- name: Provision AWS Infrastructure
  hosts: localhost
  connection: local
  gather_facts: false

  vars:
    region: us-east-1
    instance_type: t3.micro
    ami_id: ami-0c55b159cbfafe1f0  # Amazon Linux 2
    key_name: ansible-key
    vpc_id: vpc-12345678

  tasks:
    - name: Create a security group
      amazon.aws.ec2_security_group:
        name: ansible-managed-sg
        description: Security group managed by Ansible
        vpc_id: "{{ vpc_id }}"
        region: "{{ region }}"
        rules:
          - proto: tcp
            from_port: 22
            to_port: 22
            cidr_ip: 0.0.0.0/0
          - proto: tcp
            from_port: 80
            to_port: 80
            cidr_ip: 0.0.0.0/0
        tags:
          ManagedBy: ansible

    - name: Launch EC2 instances
      amazon.aws.ec2_instance:
        name: "web-server-{{ item }}"
        instance_type: "{{ instance_type }}"
        image_id: "{{ ami_id }}"
        key_name: "{{ key_name }}"
        region: "{{ region }}"
        security_group: ansible-managed-sg
        count: 1
        state: present
        tags:
          Environment: production
          ManagedBy: ansible
          Role: webserver
      loop:
        - 1
        - 2
      register: ec2_instances
```

---

## 🎉 You Know You've Completed This Module When...

- [ ] You understand the difference between static and dynamic inventory
- [ ] You've configured the AWS EC2 inventory plugin
- [ ] You've written a custom inventory script in Python
- [ ] You understand cloud modules for provisioning
- [ ] Validation script passes

---

**Next: [Module 09: CI/CD Integration →](../09-ci-cd-integration/)**
