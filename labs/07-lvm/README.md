# Lab 07 — Logical Volume Management (LVM)

## Objective

Practice managing storage using Logical Volume Management (LVM): create physical volumes, volume groups and logical volumes, format and mount filesystems, extend storage, and perform basic LVM maintenance.

## Environment

- Debian Server 1 192.168.1.191

- One additional 10 GB virtual disk

- One additional 5 GB virtual disk

**Important:** Device names such as `/dev/sdX` and `/dev/sdY` are placeholders. Identify the correct disks using `lsblk` and replace `X` and `Y` with the appropriate device letters before running commands. Never assume that a disk has a specific device name. Make sure you do not select the disk containing the operating system.

The 10 GB disk will be used first. The 5 GB disk will be added to the volume group later.

---

## Task 1 — Inspect the storage configuration

Display the available block devices and their partitions.

### Solution

```
lsblk
sudo fdisk -l
```

### Verification

Identify:

- The disk containing the operating system

- The additional 10 GB disk

- The additional 5 GB disk

---

## Task 2 — Inspect the additional disks

Check the two additional disks before using them.

### Solution

```
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
sudo wipefs -n /dev/sdX
sudo wipefs -n /dev/sdY
```

### Verification

Confirm that:

- `/dev/sdX` is the 10 GB disk

- `/dev/sdY` is the 5 GB disk

- Neither disk contains data that must be preserved

- Neither disk is mounted or used by the operating system

Do not continue until the correct disks have been identified.

---

## Task 3 — Create a physical volume

Initialize the 10 GB disk as an LVM physical volume.

### Solution

```
sudo pvcreate /dev/sdX
```

### Verification

```
sudo pvs
sudo pvdisplay
```

Confirm that the disk is listed as a physical volume.

---

## Task 4 — Create a volume group

Create a volume group named `vg_data` using the physical volume.

### Solution

```
sudo vgcreate vg_data /dev/sdX
```

### Verification

```
sudo vgs
sudo vgdisplay vg_data
```

Confirm that `vg_data` is available and has approximately 10 GB of storage.

---

## Task 5 — Create a logical volume

Create a 5 GB logical volume named `lv_dane`.

### Solution

```
sudo lvcreate -L 5G -n lv_data vg_data
```

### Verification

```
sudo lvs
sudo lvdisplay vg_data/lv_data
```

Confirm that `lv_data` exists and has the expected size.

---

## Task 6 — Format and mount the logical volume

Create an ext4 filesystem and mount the logical volume at `/mnt/dane`.

### Solution

```
sudo mkfs.ext4 /dev/vg_data/lv_data
sudo mkdir -p /mnt/data
sudo mount /dev/vg_data/lv_data /mnt/data
```

### Verification

```
df -hT /mnt/data
lsblk
```

Confirm that the logical volume is mounted at `/mnt/data` and uses ext4.

---

## Task 7 — Configure persistent mounting

Configure the logical volume to mount automatically after a reboot.

### Solution

Get the filesystem UUID:

```
sudo blkid /dev/vg_data/lv_dane
```

Edit `/etc/fstab`:

```
sudo vim /etc/fstab
```

Add an entry using the UUID obtained above:

```
UUID=<filesystem-uuid> /mnt/data ext4 defaults 0 2
```

Replace `<filesystem-uuid>` with the actual UUID.

Test the configuration:

```
sudo umount /mnt/data
sudo mount -a
```

### Verification

```
findmnt /mnt/data
df -hT /mnt/data
```

Confirm that the filesystem mounts correctly using the `/etc/fstab` configuration.

---

## Task 8 — Move `/home` to a logical volume

Create a 3 GB logical volume named `lv_home` and move the `/home` directory to it.

### Solution

Create the logical volume:

```
sudo lvcreate -L 3G -n lv_home vg_data
sudo mkfs.ext4 /dev/vg_data/lv_home
```

Prepare a temporary mount point:

```
sudo mkdir -p /mnt/new_home
sudo mount /dev/vg_data/lv_home /mnt/new_home
```

Copy the contents of `/home` while preserving file metadata:

```
sudo rsync -aAXH --numeric-ids /home/ /mnt/new_home/
```

Before switching `/home`, perform the migration in a maintenance environment or ensure that users and services using `/home` are stopped. Do not copy an actively changing home directory and assume the result is consistent.

Get the filesystem UUID:

```
sudo blkid /dev/vg_data/lv_home
```

Back up the current fstab file:

```
sudo cp /etc/fstab /etc/fstab.bak
```

Edit `/etc/fstab`:

```
sudo vim /etc/fstab
```

Add an entry for the new `/home` filesystem:

```
UUID=<filesystem-uuid> /home ext4 defaults 0 2
```

Replace `<filesystem-uuid>` with the actual UUID.

Complete the migration from a maintenance environment or after stopping processes that use `/home`:

1. Ensure the new filesystem is mounted at `/mnt/new_home`.

2. Rename the existing `/home` directory to keep it as a temporary copy.

3. Create a new `/home` mount point.

4. Mount the new filesystem at `/home`.

Example:

```
sudo mv /home /home.old
sudo mkdir /home
sudo mount /home
```

The `mount /home` command uses the `/etc/fstab` entry.

### Verification

```
findmnt /home
df -hT /home
ls -la /home
```

Confirm that:

- The new logical volume is mounted at `/home`

- User directories and files are present

- File ownership and permissions are preserved

- Users can access their home directories

Keep `/home.old` until the migration has been verified. Remove it only when you are certain that the new filesystem works correctly.

---

## Task 9 — Extend a logical volume

Extend `lv_home` by 2 GB.

### Solution

```
sudo lvextend -r -L +2G /dev/vg_data/lv_home
```

The `-r` option attempts to resize the filesystem along with the logical volume.

### Verification

```
sudo lvs
df -hT /home
```

Confirm that the logical volume and filesystem have increased in size.

---

## Task 10 — Add the second disk to the volume group

Initialize the 5 GB disk and add it to `vg_data`.

### Solution

```
sudo pvcreate /dev/sdY
sudo vgextend vg_data /dev/sdY
```

### Verification

```
sudo pvs
sudo vgs
```

Confirm that both physical volumes belong to `vg_data` and that the volume group has additional free space.

---

## Task 11 — Extend a logical volume using all free space

Extend `lv_home` using all currently available free space in `vg_data`.

### Solution

```
sudo lvextend -r -l +100%FREE /dev/vg_data/lv_home
```

This allocates all remaining free extents in the volume group to `lv_home`.

### Verification

```
sudo lvs
sudo vgs
df -hT /home
```

Confirm that `lv_home` has increased in size.

**Note:** This operation may leave the volume group with no free extents. Any future extension will require additional storage or free extents.

---

## Task 12 — Generate an LVM report

Create a text file containing information about the LVM configuration.

### Solution

```
sudo pvs > lvm_report.txt
sudo vgs >> lvm_report.txt
sudo lvs >> lvm_report.txt
```

### Verification

```
cat lvm_report.txt
```

Confirm that the report contains information about physical volumes, volume groups and logical volumes.

## Task 13 — Move data between physical volumes

Practice moving allocated LVM extents from one physical volume to another and removing a physical volume from a volume group.

### Important

The destination physical volume must have enough free space to hold all allocated extents that need to be moved.

In this lab, the 10 GB disk may contain more allocated data than the 5 GB disk can hold. If the destination does not have enough free space, do not run the migration. You would need to free or add sufficient storage first.

### Solution

Inspect the physical volumes and their allocated space:

```
sudo pvs
sudo pvdisplay
```

If the destination has sufficient free space, move the extents:

```
sudo pvmove /dev/sdX /dev/sdY
```

Verify that no allocated extents remain on the source physical volume:

```
sudo pvs
```

Remove the source physical volume from the volume group:

```
sudo vgreduce vg_data /dev/sdX
```

### Verification

```
sudo pvs
sudo vgs
```

Confirm that `/dev/sdX` is no longer part of `vg_data`.

Do not remove or repurpose the source disk until the migration has completed successfully and the data has been verified.
