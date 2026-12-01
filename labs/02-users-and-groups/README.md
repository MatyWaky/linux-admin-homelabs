# Lab 02 - Users and groups

## Objective

Practice managing Linux users and groups. Create groups and user accounts, configure primary and supplementary group membership, modify existing accounts and remove users.

Perform all tasks on each lab server.

## Task 1 - Create Groups

Create two groups: `it` and `hr`.

### Solution

```bash
sudo groupadd it
sudo groupadd hr
```

### Verification

```bash
getent group it hr
```

Alternatively:

```bash
grep -E '^(it|hr):' /etc/group
```

## Task 2 - Create user `user1`

Create the `user1` account with `/home/user1` as its home directory and `it` as its primary group.

Set a password for the account.

### Solution

```bash
sudo useradd -m -d /home/user1 -g it user1
sudo passwd user1
```

### Verification

```bash
id user1
getent passwd user1
ls -ld /home/user1
```

You can also test whether the user can log in:

```bash
su - user1
```

## Task 3 - Create user `user2`

Create the `user2` account with `/home/user2` as its home directory. Configure `it` as the primary group and `hr` as a supplementary group.

Set a password for the account.

### Solution

```bash
sudo useradd -m -d /home/user2 -g it -G hr user2
sudo passwd user2
```

### Verification

```bash
id user2
getent passwd user2
ls -ld /home/user2
```

You can also test whether the user can log in:

```bash
su - user2
```

## Task 4 - Add an Existing User to a Supplementary Group

Add the existing user `user3` to the supplementary group `hr` without removing the user from any existing supplementary groups.

### Solution

```bash
sudo usermod -aG hr user3
```

### Verification

```bash
id user3
getent passwd user3
ls -ld /home/user3
```

> If the user is already logged in, they may need to log out and log back in for the updated group membership to take effect in their session.

## Task 5 - Delete a User Along with Their Home Directory

Remove the existing user `user4` along with their home directory and mail spool, if present.

### Solution

```bash
sudo userdel -r user4
```

### Verification

```bash
id user4
getent passwd user4
ls -ld /home/user4
```

If the account does not exist, id and getent passwd should return no user entry.

If the home directory does not exist, ls should report that the directory cannot be found.
