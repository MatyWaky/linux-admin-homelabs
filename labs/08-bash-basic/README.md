# Lab 08 — Bash Scripting: Basic Automation

## Objective

Create simple Bash scripts to archive text files on remote servers, transfer the archives to a workstation, and extract them into separate directories.

The scripts should perform only the required operations. Do not add error handling, input validation or additional safeguards at this stage.

> ***Note!*** replace `user` with actual username

## Task 1 — Create a Basic Archiving Script

Create a script named `zip_basic.sh`.

The script should:

1. Change to `/home/user` on the remote server.
2. Create a ZIP archive containing all `.txt` files in that directory.
3. Name the archive using the hostname and current date.

Expected filename format:

`HOSTNAME_YYYY-MM-DD.zip`

Example:

```bash
#!/bin/bash

cd /home/user
zip "$(hostname)_$(date +%F).zip" ./*.txt
```

Execute the script remotely from the workstation:

```bash
ssh user@192.168.1.191 'bash -s' < zip_basic.sh
```

Repeat for the other servers.

## Task 2 — Copy Archives to the Workstation

Copy the ZIP archives from all three servers to the current workstation directory.

```bash
scp user@192.168.1.191:/home/user/*.zip .
scp user@192.168.1.193:/home/user/*.zip .
scp user@192.168.1.195:/home/user/*.zip .
```

Verify that the archives have been downloaded:

```bash
ls -lh *.zip
```

## Task 3 — Combine Remote Archiving and File Transfer

Create a script named `zip_and_scp_basic.sh`.

The script should:

1. Connect to each remote server.
2. Create a ZIP archive containing the `.txt` files from `/home/user`.
3. Transfer the newly created archive to the workstation.
4. Repeat the process for all three servers.

Example:

```bash
#!/bin/bash

for server in 192.168.1.191 192.168.1.193 192.168.1.195; do
    archive=$(ssh user@$server \
        'cd /home/user && \
        archive="$(hostname)_$(date +%F).zip" && \
        zip -q "$archive" ./*.txt && \
        printf "%s" "$archive"')

    scp "user@$server:/home/user/$archive" .
done
```

Execute the script:

```bash
chmod +x zip_and_scp_basic.sh
./zip_and_scp_basic.sh
```

## Task 4 — Extract Archives into Separate Directories

Create a script named `archive_basic.sh`.

The script should:

1. Create a directory named `archive`.
2. Create directories named after each server's hostname.
3. Iterate through all ZIP archives in the current directory.
4. Extract each archive into a separate subdirectory named after the originating server.

Expected directory structure:

```text
archive/
├── server1/
│   └── *.txt
├── server2/
│   └── *.txt
└── server3/
    └── *.txt
```

Example:

```bash
#!/bin/bash

for archive in *_????-??-??.zip; do
    hostname="${archive%_????-??-??.zip}"

    mkdir -p "archive/$hostname"
    unzip "$archive" -d "archive/$hostname"
done
```

### Verification

```bash
find archive -type f
```

Verify that files from each archive have been extracted into the correct directory.
