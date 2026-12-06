# Lab 00 — Machine preparation

## Objective

Prepare the three lab machines for the exercises that follow. Complete this stage **before Lab 01**.

After completing the preparation, take a snapshot of each virtual machine. This will allow you to restore the environment to a known baseline state whenever necessary.

> You can use any virtualization platform. I am currently using Proxmox VE.

## Task 0 — Operating System Installation and Initial Configuration

Install the following operating systems on three separate virtual machines:

- Debian Server
- Ubuntu Server
- Rocky Linux

> **Important:** Install the server editions without a graphical user interface (GUI).

During installation:

1. Create a user account with `sudo` privileges. You can choose any username. In the following examples, the username `user` is used.
2. Configure basic system settings according to your preferences, such as:
   - Hostname
   - Time zone
   - Keyboard layout
   - System language
   - NTP server (time synchronization)
3. Configure disk partitioning according to your preferences. Make sure each machine has sufficient disk space for the upcoming exercises.

After installation, verify that you can log in using the created user account and execute commands with `sudo`.

Proceed to **Task 1** once all three virtual machines are installed and accessible.

## Task 1 - Update the Operating System

Update the package index and upgrade installed packages on each server.

### Debian/Ubuntu

```bash
sudo apt update && sudo apt upgrade
```

### Rocky Linux

```bash
sudo dnf upgrade
```

If necessary, reboot the machine after the update and verify that the system starts correctly.

## Task 2 - Configure static IP address

> The following addresses are examples based on my local network. Before using them, check your router's network configuration and make sure the addresses are available and outside the DHCP allocation range.

Configure the following static network settings:

| Server   | IP Address         | Gateway       | DNS Server    |
| -------- | ------------------:| ------------- | ------------- |
| Server 1 | `192.168.1.190/24` | `192.168.1.1` | `192.168.1.1` |
| Server 2 | `192.168.1.192/24` | `192.168.1.1` | `192.168.1.1` |
| Server 3 | `192.168.1.194/24` | `192.168.1.1` | `192.168.1.1` |

> **Important:** Changing the IP address will disconnect your current SSH session. If you need to terminate the SSH connection manually, press `Enter `and type `~.` at the beginning of a new line.

First, identify the network interface name on each machine:

```bash
ip -br a
```

The following examples use ens18. Replace it with the actual interface name on your system.

### Debian - if using ifupdown

Edit the network configuration:

```bash
sudo vim /etc/network/interfaces
```

Example configuration for Server 1:

```textile
auto ens18
iface ens18 inet static
    address 192.168.1.190
    netmask 255.255.255.0
    gateway 192.168.1.1
    dns-nameservers 192.168.1.1
```

Apply the configuration and verify the network settings:

```bash
sudo systemctl restart networking
ip a show ens18
ip route
```

### Ubuntu - if using Netplan

Edit the Netplan configuration file. The filename may differ depending on the installation:

```bash
ls /etc/netplan/
sudo vim /etc/netplan/00-installer-config.yaml
```

Example configuration for Server 3:

```textile
network:
    version: 2
    ethernets:
        ens18:
            dhcp4: false
            dhcp6: true
            addresses:
                - 192.168.1.194/24
            routes:
                - to: default
                  via: 192.168.1.1
            nameservers:
                addresses:
                    - 192.168.1.1
```

Validate, apply the configuration and verify network settings:

```bash
sudo netplan generate
sudo netplan try
ip a
ip route
```

### Rocky Linux - if using NetworkManager (nmcli)

First, identify the existing connection profile:

```bash
nmcli connection show
```

Example configuration for Server 2:

```bash
sudo nmcli connection modify ens18 ipv4.method manual
sudo nmcli connection modify ens18 ipv4.addresses 192.168.1.192/24
sudo nmcli connection modify ens18 ipv4.gateway 192.168.1.1
sudo nmcli connection modify ens18 ipv4.dns 192.168.1.1
```

Apply the configuration.:

**If connected through SSH, use:**

```bash
sudo nmcli device reapply ens18
```

**If working directly from the VM console, use:**

```bash
sudo nmcli connection down ens18
sudo nmcli connection up ens18
```

Verify the network settings:

```bash
ip a
ip route
```

## Task 3 - Install necessary packages

Install apache, vim, curl, fdisk, lvm, rsync on each server, enable and start Apache service and verify that the service is running and enabled.

### Debian/Ubuntu

```bash
sudo apt install apache2 vim curl fdisk lvm2 rsync

sudo systemctl enable apache2 --now

systemctl is-active apache2
systemctl is-enabled apache2
```

### Rocky Linux

```bash
sudo dnf install httpd vim curl fdisk lvm2 rsync

sudo systemctl enable httpd --now

systemctl is-active httpd
systemctl is-enabled httpd
```

## Task 4 - Configure the Firewall and SSH Access

First, identify which firewall mechanism is active:

```bash
systemctl is-active firewalld
sudo ufw status verbose
sudo nft list ruleset
```

Check the SSH service status. On Debian / Ubuntu, the service is usually named `ssh`, while on Rocky Linux it is usually named `sshd.`

```bash
systemctl status ssh
systemctl status sshd
```

> Make sure the SSH server is installed, running and enabled.

> In every server check the current firewall configuration, allow HTTP traffic permanently and verify the configuration:

### Firewalld — commonly used on Rocky Linux

```bash
sudo firewall-cmd --list-all

sudo firewall-cmd --permanent --add-service=http

sudo firewall-cmd --list-all
sudo firewall-cmd --reload
```

### UFW — commonly used on Ubuntu

```bash
sudo ufw status verbose

sudo ufw allow 80/tcp comment 'HTTP'

sudo ufw status verbose
sudo ufw enable
```

### NFTables —commonly used on Debian

```bash
sudo nft list ruleset

sudo vim /etc/nftables.conf
```

Add the following rule inside the existing `chain input` block, before any rules that reject or drop incoming traffic:

```textile
tcp dport 80 accept
```

```bash
sudo nft -c -f /etc/nftables.conf
sudo nft -f /etc/nftables.conf
sudo systemctl restart nftables
```

### Final verification

From another terminal, test SSH connectivity to each server:

```bash
ssh user@<SERVER_IP>
```

Replace the address with the appropriate server IP.

If the connection fails, check the SSH service status and firewall configuration from the VM console.

## Task 5 - Create User Accounts

Create the following user accounts on each server:

```bash
sudo useradd -m user3
sudo useradd -m user4
```

Set passwords for both accounts:

```bash
sudo passwd user3
sudo passwd user4
```

Verify that the accounts have been created:

```bash
id user3
id user4
getent passwd user3 user4
```

## Task 6 - Prepare Directories

Create and verify the `/home/env-lab` directory:

```bash
sudo mkdir -p /home/env-lab

ls -ld /home/env-lab
```

## Task 7 - Prepare files

Copy the following files from your workstation to each server:

- env-lab.env

- script-env-lab.sh

Use SCP:

```bash
scp env-lab.env script-env-lab.sh user@<SERVER_IP>:/tmp/
```

> Replace <SERVER_IP> with the appropriate server address.

Move the files to the destination directory:

```bash
sudo mv /tmp/env-lab.env /tmp/script-env-lab.sh /home/env-lab/
ls -l /home/env-lab
```

Set the appropriate ownership, permissions and verify them:

```bash
sudo chown root:root /home/env-lab
sudo chmod +x /home/env/script-env-lab.sh

ls -ld /home/env-lab
ls -l /home/env-lab
```

## Task 8 — Additional Disks

In your hypervisor, add two additional virtual disks to the Debian server (`192.168.1.190`), if supported by your environment:

- Disk 1: 10 GB

- Disk 2: 5 GB

Both disks must be completely uninitialized and contain no partitions or filesystems. Do not initialize, partition, format, or mount them.

These disks will be used in the following labs to practice LVM operations.

Verify that the disks are visible to the system:

```bash
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
```

Identify the two newly added disks by their size and verify that they have no partitions, filesystems, or mount points.

> **Important:** Device names may vary depending on the order in which the system detects disks. Always identify the correct disk before performing storage operations. Do not rely on example device names.

## Task 9 - Snapshot

After all three servers have been prepared successfully, take a snapshot of each virtual machine in the hypervisor.

Suggested name:

```text
00-lab-ready
```

The snapshot should capture the state after completing all previous tasks:

- Operating system updates.

- Static network configuration.

- Apache and Vim installation.

- Firewall configuration and SSH access.

- User account creation.

- Directory and file preparation in /home/env-lab.

This snapshot provides a consistent baseline that can be restored before repeating the labs.

> A snapshot is not a substitute for a backup. Choose snapshot settings appropriate for your hypervisor.
