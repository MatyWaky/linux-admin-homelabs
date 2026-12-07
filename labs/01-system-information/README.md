# Lab 01 - System Information and SSH

## Objective

Practice connecting to remote servers using SSH with password authentication and SSH keys. Identify the Linux distribution and its version, and save basic system information to a file.

## Task 1 - Identify the Distribution and System Version

Connect to each server via SSH. Identify the Linux distribution and its version, then save the information to `~/system-info.txt`.

### Solution

**Option 1 — Preserve the original values from `/etc/os-release`:**

```bash
grep -E '^(NAME|VERSION)=' /etc/os-release > ~/system-info.txt
```

This method preserves the original formatting, including quotation marks.

**Option 2 — Use readable labels:**

```bash
(
    . /etc/os-release
    echo "Distribution: $NAME"
    echo "Version: $VERSION"
) > ~/system-info.txt
```

This method uses readable labels and removes the quotation marks surrounding the values.

Verify the output:

```bash
cat ~/system-info.txt
```

## Task 2 - Configure SSH Key Authentication

Generate a dedicated SSH key pair on your workstation:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/lab-only-key
```

> **ONLY IN HOME LAB** You can leave passphrase empty.

Copy the public key to each server:

```bash
ssh-copy-id -i ~/.ssh/lab-only-key.pub <USER>@<SERVER_IP>
```

Repeat this process for all three servers.

After copying the public key, test the connection:

```bash
ssh -i ~/.ssh/lab-only-key <USER>@<SERVER_IP>
```

Verify that you can connect without entering the account password.

> **Important:**
>
> - The `.pub` file contains the `public key`. It is installed on the remote server.
>
> - The file without the `.pub` extension contains the `private key`. **NEVER** copy it to servers or commit it to the repository.
>
> - Keep your `private key` secure. Anyone with access to it may be able to authenticate as you.
>
> - If you configured a passphrase, you may still be prompted to enter it when using the key. This is different from being asked for the remote account password.

## Task 3 — Change the Hostname

Change the hostname on each server according to its Linux distribution.

### Solution

On each server, run:

```
sudo hostnamectl set-hostname homelab-<distro>
```

Replace `distro` with the appropriate distribution name, for example:

- `homelab-debian`

- `homelab-ubuntu`

- `homelab-rocky`

### Verification

```
hostnamectl
hostname
```

Confirm that the hostname has been changed correctly.
