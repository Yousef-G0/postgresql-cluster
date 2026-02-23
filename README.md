# PostgreSQL HA Cluster with Virtual IP

A highly available PostgreSQL database cluster with automatic failover using Ansible, Vagrant, and Keepalived.

## What It Does

Sets up 3 virtual machines running PostgreSQL. If the main database server crashes, the system automatically moves the connection point to a working server — no manual intervention needed.

## How It Works

- **pg-master** is the primary database that handles all writes
- **pg-replica1** and **pg-replica2** are copies that stay in sync with the master
- **Keepalived** manages a Virtual IP (`192.168.56.100`) that always points to the healthy primary
- If the master dies, the VIP moves to a replica automatically

## Project Structure

```
postgresql-cluster/
├── Vagrantfile               # Creates the 3 virtual machines
├── bootstrap.sh              # Installs Python on each VM for Ansible
├── ansible.cfg               # Ansible settings
├── inventory                 # List of servers and their IPs
├── playbook.yml              # Main file that runs everything in order
└── roles/
    ├── common/               # Installs PostgreSQL on all 3 nodes
    ├── postgres-master/      # Configures the primary database server
    ├── postgres-replica/     # Configures the replica servers
    └── keepalived/           # Sets up the Virtual IP management
```

## Servers

| Server | IP |
|---|---|
| pg-master | 192.168.56.10 |
| pg-replica1 | 192.168.56.11 |
| pg-replica2 | 192.168.56.12 |
| Virtual IP | 192.168.56.100 |

## Quick Start

```bash
# 1. Start the 3 virtual machines (run in Windows CMD)
vagrant up

# 2. Configure everything automatically (run in Linux)
ansible-playbook playbook.yml

# 3. Connect to the database via the Virtual IP
psql -h 192.168.56.100 -U postgres
```

## Verify It Works

```bash
# Check replication is active (run on pg-master)
sudo -u postgres psql -c "SELECT client_addr, state FROM pg_stat_replication;"

# Check a replica is in standby mode
sudo -u postgres psql -c "SELECT pg_is_in_recovery();"

# Check VIP is assigned to the primary
ip addr show enp0s8
```

## Tech Stack

- **VirtualBox + Vagrant** — virtual machines
- **Ansible** — automated configuration
- **PostgreSQL 14** — database with streaming replication
- **Keepalived** — Virtual IP and failover management
- **Ubuntu 22.04** — operating system

![alt text](images/image6.png)