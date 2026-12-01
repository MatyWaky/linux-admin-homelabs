# Lab 06 — NFS (Network File System)

## Objective

Learn how to configure NFS servers, export directories with read-write and read-only permissions, mount remote shares on clients and configure persistent mounts.

Perform all tasks on every lab server unless stated otherwise.

## IP addressing

This lab uses the following server addresses, consistent with Lab 04:

- Server 1: 192.168.1.191

- Server 2: 192.168.1.193

- Server 3: 192.168.1.195 

If your environment uses different addresses, identify the current network configuration and adjust all commands and `/etc/exports` entries accordingly.

## Task 1 — Configure NFS Exports

Configure each server to export a directory to the other two servers.

Use the following configuration:

| NFS Server      | Exported Directory | RW Client       | RO Client       |
| --------------- | ------------------ | --------------- | --------------- |
| `192.168.1.191` | `/srv/nfs_191`     | `192.168.1.193` | `192.168.1.195` |
| `192.168.1.193` | `/srv/nfs_193`     | `192.168.1.195` | `192.168.1.191` |
| `192.168.1.195` | `/srv/nfs_195`     | `192.168.1.191` | `192.168.1.193` |

### Package installation

Install the NFS server and client utilities on each machine.

**Debian / Ubuntu:**

```bash
sudo apt update
sudo apt install nfs-kernel-server nfs-common
```

**Rocky Linux:**

```bash
sudo dnf install nfs-utils
```

### Directory preparation

On each server, create the directory assigned to that server:

```bash
sudo mkdir -p /srv/nfs_<END_OF_IP>
```

### Configure `/etc/exports`

Edit the NFS exports configuration:

```bash
sudo vim /etc/exports
```

Add the appropriate entry on each server.

Server 1 - 192.168.1.191:

```exports
/srv/nfs_191 192.168.1.193(rw,sync,no_subtree_check) 192.168.1.195(ro,sync,no_subtree_check)
```

Server 2 - 192.168.1.193:

```exports
/srv/nfs_193 192.168.1.195(rw,sync,no_subtree_check) 192.168.1.191(ro,sync,no_subtree_check)
```

Server 3 - 192.168.1.195:

```exports
/srv/nfs_194 192.168.1.191(rw,sync,no_subtree_check) 192.168.1.193(ro,sync,no_subtree_check)
```

Save the configuration.

### Apply the configuration

Reload the export configuration:

```bash
sudo exportfs -ra
```

Display the active exports:

```bash
sudo exportfs -v
```

Enable and start the NFS service.

**Debian / Ubuntu:**

```bash
sudo systemctl enable --now nfs-kernel-server
sudo systemctl status nfs-kernel-server
```

**Rocky Linux:**

```bash
sudo systemctl enable --now nfs-server
sudo systemctl status nfs-server
```

### Firewall Configuration

Allow NFS traffic through the firewall.

For this lab, use NFSv4 over TCP port `2049`.

**Rocky Linux — firewalld:**

```bash
sudo firewall-cmd --permanent --add-port=2049/tcp
sudo firewall-cmd --reload
sudo firewall-cmd --list-ports
```

**Ubuntu — UFW:**

Allow NFS traffic from the appropriate client addresses.

Example for Server 1:

```bash
sudo ufw allow from 192.168.1.193 to any port 2049 proto tcp
sudo ufw allow from 192.168.1.195 to any port 2049 proto tcp
```

Repeat with the appropriate client addresses on the other servers.

**Debian — nftables:**

Inspect the existing firewall rules:

```bash
sudo nft list ruleset
```

Make sure the input chain allows TCP traffic on port `2049` from the appropriate client addresses.

> Do not overwrite existing firewall rules. Add the necessary rules to the existing input chain and validate the configuration before applying it.
>
> NFSv3 requires additional services and ports, including RPC services. These instructions assume NFSv4.

### SELinux Configuration — Rocky Linux

Check the current SELinux mode:

```bash
getenforce
```

Inspect the security context of the exported directory:

```bash
ls -Zd /srv/nfs_192
```

If NFS access is denied, inspect SELinux audit messages:

```bash
sudo ausearch -m AVC -ts recent
```

Do not disable SELinux or change security booleans blindly. Identify the actual denial and configure the appropriate file context or policy.

### Verify the Exports

On each NFS server:

```bash
sudo exportfs -v
```

From another server, inspect the available exports:

```bash
showmount -e 192.168.1.191
```

Repeat for the other servers.

> `showmount` relies on the mountd service and may not display all information when using an NFSv4-only configuration. Use an actual NFS mount to verify connectivity.

## Task 2 — Mount NFS Shares on Clients

On each server, mount the shares exported by the other servers under `/mnt`.

Mount the exported directories from the other servers under `/mnt`.

Use the following configuration:

### Server 1 — `192.168.1.191`

| Mount Point    | Remote Server   | Access |
| -------------- | --------------- | ------ |
| `/mnt/nfs_193` | `192.168.1.193` | RO     |
| `/mnt/nfs_195` | `192.168.1.195` | RW     |

### Server 2 — `192.168.1.193`

| Mount Point    | Remote Server   | Access |
| -------------- | --------------- | ------ |
| `/mnt/nfs_191` | `192.168.1.191` | RW     |
| `/mnt/nfs_195` | `192.168.1.195` | RO     |

### Server 3 — `192.168.1.195`

| Mount Point    | Remote Server   | Access |
| -------------- | --------------- | ------ |
| `/mnt/nfs_191` | `192.168.1.191` | RO     |
| `/mnt/nfs_193` | `192.168.1.193` | RW     |

### Create Mount Points

Create the required mount directories on each server.

Example for Server 1:

```bash
sudo mkdir -p /mnt/nfs_193 /mnt/nfs_195
```

Repeat with the appropriate directories on the other servers.

### Mount the Shares Manually

Example for Server 1:

```bash
sudo mount -t nfs 192.168.1.193:/srv/nfs_193 /mnt/nfs_192
sudo mount -t nfs 192.168.1.195:/srv/nfs_195 /mnt/nfs_195
```

Repeat with the appropriate server addresses and export paths according to the tables above.

### Configure Persistent Mounts Using `/etc/fstab`

Edit the `/etc/fstab` file:

```bash
sudo vim /etc/fstab
```

Add the appropriate entries.

Example for Server 1:

```fstab
192.168.1.193:/srv/nfs_193  /mnt/nfs_193  nfs  defaults,_netdev,nofail  0  0
192.168.1.195:/srv/nfs_195  /mnt/nfs_195  nfs  defaults,_netdev,nofail  0  0
```

Repeat for the other servers.

> Only add entries for shares that the server is allowed to access according to the export configuration.

Validate the configuration and mount all filesystems:

```bash
sudo mount -a
```

### Verification

Display mounted NFS filesystems:

```bash
findmnt -t nfs,nfs4
```

Alternatively:

```bash
df -hT | grep nfsmount | grep nfs
```

## Task 3 — Test Read and Write Permissions

Verify that the exported directories enforce the intended access permissions.

### Read Test

List the contents of a mounted directory:

```bash
ls -la /mnt/nfs_193/
```

Perform this test on both RW and RO shares.

### Write Test — RW Share

Create a test file on a share configured for read-write access:

```bash
touch /mnt/nfs_193/test_$(hostname).txt
```

Verify that the file exists:

```bash
ls -l /mnt/nfs_193/
```

### Write Test — RO Share

Attempt to create a file on a share configured for read-only access:

```bash
touch /mnt/nfs_195/should_fail.txt
```

Expected result: the operation should fail with a permission-related error.

> The `rw` export option does not automatically grant write permissions. The server-side POSIX permissions and ownership must also allow the operation.
>
> Run the tests on the appropriate mount points according to the access tables.

## Troubleshooting

Check the NFS server service:

**Debian / Ubuntu:**

```bash
systemctl status nfs-kernel-server
```

**Rocky Linux:**

```bash
systemctl status nfs-server
```

Check recent service logs:

```bash
sudo journalctl -u nfs-server -n 50 --no-pager
```

Check active exports:

```bash
sudo exportfs -v
```

Check mounted filesystems:

```bash
findmnt -t nfs,nfs4
```

If mounting or accessing a share fails, check:

- Network connectivity between the NFS server and client.

- Firewall rules and TCP port `2049`.

- NFS service status.

- `/etc/exports` configuration.

- Directory ownership and POSIX permissions.

- Numeric UID/GID consistency.

- SELinux restrictions on Rocky Linux.
