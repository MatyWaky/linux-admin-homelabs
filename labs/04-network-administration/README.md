# Lab 04 — Network Administration

## Objective

Inspect network interfaces, DNS configuration and routing tables, change static IP addresses, and configure firewall rules for HTTP and FTP traffic.

Perform all tasks on every lab server unless stated otherwise.

## IP Addressing

This lab changes the IP addresses assigned during Lab 00.

| Server   | Current IP Address | New IP Address  |
| -------- | ------------------ | --------------- |
| Server 1 | `192.168.1.190`    | `192.168.1.191` |
| Server 2 | `192.168.1.192`    | `192.168.1.193` |
| Server 3 | `192.168.1.194`    | `192.168.1.195` |

Network configuration:

- Network: `192.168.1.0/24`

- Gateway: `192.168.1.1`

- DNS server: `192.168.1.1`

> Before changing an address, verify that the target address is available and that you have an alternative way to access the machine. Changing network settings over SSH may interrupt the connection.
>
> Update the IP addresses used in subsequent labs to match the new configuration.

## Task 1 — Identify Network Interfaces

List all available network interfaces and save their names to `~/network_data.txt`.

```
ip -br a > ~/network_data.txt
```

### Verification

```
cat ~/network_data.txt
```

## Task 2 — Identify DNS Servers

Inspect the DNS configuration and save the resolver status to `~/network_data.txt`.

```
grep -v '^#' /etc/resolv.conf >> ~/network_data.txt
```

### Verification

```
cat /network_data.txt
```

Identify the DNS servers configured for the active network interface.

## Task 3 — Inspect the Routing Table

Display the current routing table and save it to `~/network_data.txt`.

```
ip route show >> ~/network_data.txt
```

### Verification

```
cat ~/network_data.txt
```

Identify the default gateway and the route used to reach the local network.

You can also display the routing table directly:

```
ip route
```

## Task 4 — Change Static IP Addresses

Change the static IP address of each server according to the table in the IP Addressing section.

Keep the existing network configuration method for each distribution.

### Solution

[*Please check Task 2 - Configure static IP address in 00-machine-preparation*](../00-machine-preparation/README.md#task-2-configure-static-ip-address)

### Verification

Check the new IP address:

```
ip -br address
```

Check the routing table:

```
ip route
```

Test connectivity to the gateway:

```
ping -c 4 192.168.1.1
```

Test connectivity between the lab servers using their new IP addresses.

> Make sure the new address, gateway and DNS settings are correct before proceeding.

## Task 5 — Allow HTTP and FTP Traffic Through the Firewall

Configure the firewall to allow incoming HTTP traffic on TCP port `80`.

Configure the firewall to allow incoming FTP control connections on TCP port `21`.

Use the appropriate firewall tool for each distribution.

[*Please check Task 4 - Configure the Firewall and SSH Access in 00-machine-preparation*](../00-machine-preparation/README.md#task-4-configure-the-Firewall-and-SSH-Access)

Save firewall rules to `~/firewall_rules.txt`:

**Ubuntu — UFW:**

```bash
sudo ufw status verbose > ~/firewall_rules.txt
```

**Rocky Linux — firewalld:**

```bash
sudo firewall-cmd --list-all > ~/firewall_rules.txt
```

**Debian — nftables:**

```bash
sudo nft list ruleset > ~/firewall_rules.txt
```

### Verification

From another lab server, test the HTTP connection:

```bash
curl -I http://192.168.1.191
```

## Task 6 — Verify Network Services

Check the status of the services used in the lab.

### Check Apache

Apache was installed during Lab 00.

**Debian / Ubuntu:**

```
systemctl is-active apache2
systemctl is-enabled apache2
```

**Rocky Linux:**

```
systemctl is-active httpd
systemctl is-enabled httpd
```

### Check SSH

```
systemctl is-active ssh
```

On Rocky Linux, the service is named `sshd`:

```
systemctl is-active sshd
```

### Check Listening Ports

Display services listening for TCP connections:

```
sudo ss -tlnp
```

Identify whether the expected services are listening on their respective ports:

- SSH — TCP `22`

- HTTP — TCP `80`

> A firewall rule does not start a service or make a port listen. Verify the service status and listening sockets separately.

## Troubleshooting

If network connectivity or service access fails, check:

- Network interface status and IP address: `ip -br address`

- Routing table: `ip route`

- DNS configuration: `resolvectl status`

- Connectivity to the gateway: `ping -c 4 192.168.1.1`

- Listening TCP ports: `sudo ss -tlnp`

- Firewall configuration using the appropriate firewall tool.

- Service status using `systemctl status SERVICE_NAME`.

- Recent service logs using `sudo journalctl -u SERVICE_NAME -n 50 --no-pager`.


