# Lab 05 — Packages and services

## Objective

Practice package management, generate a list of installed packages, manage systemd services, install and configure Nginx, and set up a reverse proxy between lab servers.

Perform all tasks on every lab server unless stated otherwise.

## Task 1 — Update the System and Generate a Package List

Update the package index, upgrade installed packages and save the list of installed packages to `~/installed_packages.txt`.

### Debian / Ubuntu

```bash
sudo apt update
sudo apt upgrade
dpkg --get-selections | awk '{print $1}' | sort > ~/installed_packages.txt
```

### Rocky Linux

```bash
sudo dnf upgrade
rpm -qa --qf '%{NAME}\n' | sort -u > ~/installed_packages.txt
```

### Verification

```bash
cat ~/installed_packages.txt
```

## Task 2 — Disable and Remove Apache

Apache is installed on each server. Disable the service so it does not start automatically at boot. Save its status to `~/apache_status.txt`, then uninstall the package.

### Debian / Ubuntu

```bash
sudo systemctl disable apache2 --now
systemctl status apache2 > ~/apache_status.txt 2>&1
sudo apt purge apache2
sudo apt autoremove --purge
```

### Rocky Linux

```bash
sudo systemctl disable httpd --now
systemctl status httpd > ~/apache_status.txt 2>&1
sudo dnf remove httpd
```

### Verification

```bash
cat ~/apache_status.txt
systemctl is-enabled apache2
```

## Task 3 — Install and Enable Nginx

Install Nginx and configure the service to start automatically at boot.

### Debian / Ubuntu

```bash
sudo apt install nginx
sudo systemctl enable --now nginx
```

### Rocky Linux

```bash
sudo dnf install nginx
sudo systemctl enable --now nginx
sudo setsebool -P httpd_can_network_connect 1
```

### Verification

```bash
systemctl is-active nginx
systemctl is-enabled nginx
systemctl status nginx
```

## Task 4 — Customize the Default Nginx Page

Modify the default Nginx page so that each server displays its distribution name and IP address.

Use the following HTML structure:

```html
<h1><DISTRIBUTION> <SERVER_IP></h1>
```

Replace the distribution name and IP address according to the server you are configuring.

### Finding the Default Page

First, inspect the Nginx configuration to identify the document root and index file:

```bash
sudo nginx -T | grep -E '^\s*(root|index)\s'
```

Typical default locations:

| System      | Typowy file                             |
| ----------- | --------------------------------------- |
| Debian      | `/var/www/html/index.nginx-debian.html` |
| Ubuntu      | `/var/www/html/index.html`              |
| Rocky Linux | `/usr/share/nginx/html/index.html`      |

Edit the appropriate file:

```bash
sudo vim /PATH/TO/INDEX_FILE
```

Replace its contents with the appropriate HTML heading.

Check the configuration and reload service:

```bash
sudo nginx -t
sudo systemctl reload nginx
```

## Task 5 — Configure Nginx as a Reverse Proxy

Configure Nginx to forward incoming HTTP requests to another lab server.

Use the following reverse proxy chain:

**After lab 04-network-administration**

| Source Server   | Backend Server                |
| --------------- | ----------------------------- |
| `192.168.1.191` | `192.168.1.193`               |
| `192.168.1.193` | `192.168.1.194`               |
| `192.168.1.195` | `Local Nginx page (no proxy)` |

**Before lab 04-network-administration**

| Source Server   | Backend Server                |
| --------------- | ----------------------------- |
| `192.168.1.190` | `192.168.1.192`               |
| `192.168.1.192` | `192.168.1.194`               |
| `192.168.1.194` | `Local Nginx page (no proxy)` |

> The third server should serve its own default page. Do not configure it as a reverse proxy.

### Configuration

On Server 1 and Server 2, edit the appropriate Nginx configuration file.

**Debian / Ubuntu:**

```bash
sudo vim /etc/nginx/sites-available/default
```

**Rocky Linux:**

```bash
sudo vim /etc/nginx/conf.d/default.conf
```

If the file does not exist, inspect the main configuration and its included files to identify the appropriate location.

Inside the existing `server {}` block, configure the following `location` block:

```nginx
location / {
    proxy_pass http://<BACKEND_IP>;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
}
```

Replace `<BACKEND_IP>` with the backend address assigned to the source server in the table above.

> Do not add another `location /` block if one already exists. Modify the existing block instead.

### SELinux Configuration — Rocky Linux

If SELinux is enforcing, Nginx may be prevented from connecting to the backend server.

Check the current SELinux mode:

```bash
getenforce
```

If SELinux is enforcing, allow Nginx to establish network connections:

```bash
sudo setsebool -P httpd_can_network_connect 1
```

### Apply and Verify Changes

Check the Nginx configuration:

```bash
sudo nginx -t
```

Reload Nginx:

```bash
sudo systemctl reload nginx
```

Test the reverse proxy from workstation using web browser.

### Troubleshooting

Check the Nginx service:

```bash
systemctl status nginx
```

Check recent service logs:

```bash
sudo journalctl -u nginx -n 50 --no-pager
```

Check the Nginx error log:

```bash
sudo tail -n 50 /var/log/nginx/error.log
```

If the backend does not respond, check:

- Network connectivity between the servers.

- Firewall rules on the backend server.

- Whether Nginx is running and listening on port 80.

- SELinux restrictions on Rocky Linux.

- The `proxy_pass` address and Nginx configuration.
