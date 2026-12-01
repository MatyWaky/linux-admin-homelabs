# Linux Admin Labs

A collection of labs and notes for practicing Linux system administration.

## Contents

| No. | Topic                                                                    | Description                                                               |
| ---:| ------------------------------------------------------------------------ | ------------------------------------------------------------------------- |
| 00  | [Machine preparation](labs/00-machine-preparation/README.md)             | Machine, network, user, file and snapshot preparation                     |
| 01  | [System information and SSH](labs/01-system-information-ssh/README.md)   | System information, SSH and key-based authentication                      |
| 02  | [Users and groups](labs/02-users-and-groups/README.md)                   | User accounts, groups and group membership                                |
| 03  | [Environment variables](labs/03-environment-variables/README.md)         | Environment variables and shell profiles                                  |
| 04  | [Network administration](labs/04-network-administration/README.md)       | Network interfaces, IP addressing, DNS and firewall                       |
| 05  | [Packages and services](labs/05-packages-and-services/README.md)         | Packages, systemd, Apache and Nginx                                       |
| 06  | [NFS](labs/06-nfs/README.md)                                             | NFS exports and mounts                                                    |
| 07  | [Logical Volume Management](labs/07-lvm/README.md)                       | LVM, logical volumes, volume groups and filesystem resizing *in progress* |
| 08  | [Basic Bash scripting](labs/08-bash-basic/README.md)                     | Basic archiving, remote execution and file transfers *in progress*        |
| 09  | [Bash scripting — error handling](labs/09-bash-error-handling/README.md) | Input validation, error handling and script reliability *in progress*     |

## Execution order

Complete [Lab 00 - Machine preparation](labs/00-machine-preparation/README.md) first, then continue with Labs in numerical order.

## Lab environment

The lab environment consists of three Linux servers:

| Server   | Initial IP      | Target IP       | Distribution  |
| -------- | ---------------:| ---------------:| ------------- |
| Server 1 | `192.168.1.190` | `192.168.1.191` | `Debian`      |
| Server 2 | `192.168.1.192` | `192.168.1.193` | `Rocky Linux` |
| Server 3 | `192.168.1.194` | `192.168.1.195` | `Ubuntu`      |

Before running the exercises, verify the current network configuration and make sure the target addresses are not already in use.

You can use different IP addresses in your lab environment, but keep in mind that many exercises rely on the addresses listed above. If you change them, you will also need to update the corresponding values in those exercises.

## Supported distribution families

The labs primarily cover:

- Debian and Ubuntu — typically `apt`, `dpkg`, `nftables` or UFW.
- Rocky Linux — typically `dnf`, `rpm`, `firewalld` and SELinux.

Do not assume that every machine has the same configuration. Identify the available tools, active services, and network management mechanism before making changes.

## Repository structure

- `labs/` — exercises grouped by topic.
- `scripts/` — scripts created as part of the labs.
- `docs/` — command reference and troubleshooting notes.

## Secrets and security

Never commit passwords, private SSH keys, access tokens, or files containing credentials.

The repository should contain documentation and code, not secrets or sensitive command output. Before committing files, check that they do not contain credentials, private keys, or other sensitive information.
