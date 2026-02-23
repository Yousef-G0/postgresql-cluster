# Verification

## 1. Replication Status (on pg-master)

Connect to master and check replication:
```sql
-- Run on pg-master
sudo -u postgres psql -c "SELECT client_addr, state, sent_lsn, write_lsn, flush_lsn, replay_lsn FROM pg_stat_replication;"
```

**Screenshot:**
![alt text](images/image.png)
---

## 2. Replica Recovery State (on each replica)

```sql
-- Run on pg-replica1 and pg-replica2
sudo -u postgres psql -c "SELECT pg_is_in_recovery();"
```
Expected output: `t` (true = replica is in recovery/standby mode)

**Screenshot:**
![alt text](images/image2.png)
---

## 3. Virtual IP Assignment

```bash
# Run on all 3 nodes - VIP should only appear on pg-master
ip addr show enp0s8
```

**Screenshot:**
![alt text](images/image3.png)
---

## 4. Connect via VIP from Control Machine

```bash
# From your local machine (control node)
psql -h 192.168.56.100 -U postgres -c "SELECT inet_server_addr(), pg_is_in_recovery();"
```

**Screenshot:**
![alt text](images/image4.png)
---

## Bonus: Failover Simulation

### Step 1 - Halt pg-master
```bash
vagrant halt pg-master
```

### Step 2 - Check which replica got the VIP
```bash
# SSH into replicas and check
vagrant ssh pg-replica1 -c "ip addr show enp0s8"
vagrant ssh pg-replica2 -c "ip addr show enp0s8"
```

### Step 3 - Promote the replica that has the VIP
```bash
# On the replica that has the VIP:
sudo -u postgres pg_ctl promote -D /var/lib/postgresql/14/main
```

### Step 4 - Connect via VIP again (same address as before)
```bash
psql -h 192.168.56.100 -U postgres -c "SELECT inet_server_addr(), pg_is_in_recovery();"
```
Expected: connects successfully, `pg_is_in_recovery()` returns `f` (false = now primary)

**Screenshot:**
![alt text](images/image5.png)