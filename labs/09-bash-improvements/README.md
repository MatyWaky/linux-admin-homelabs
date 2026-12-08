# Lab 09 — Bash Scripting: Improvements

## Objective

Improve the scripts created in Lab 08 by introducing error handling, input validation and informative output messages.

The scripts should perform the same operations as in the previous lab, but handle common failure scenarios correctly.

## Task 1 — Improve the zip and scp script

Create `zip_and_scp_adv.sh` based on `zip_and_scp_basic.sh`.

### Configuration and structure

- Add the server list to a `SERVERS` variable (a bash array) instead of hardcoding it in the `for` loop.
- Add the username to a `REMOTE_USER` variable.
- Add the remote directory to a `REMOTE_DIR` variable, built from `REMOTE_USER`.
- Add the local directory to a `LOCAL_DIR` variable.
- Add a `failed` variable to track errors across the whole script.
- Add a `handle_result` function that translates exit codes into readable messages.

### Error handling

- Check the exit code (`$?`) after the SSH command runs.

- Add custom error codes on the remote side:

  - `10` - remote directory not accessible (`cd ... || exit 10`),
  - `11` - no `.txt` files found (`compgen -G`),
  - `12` - ZIP creation failed,
  - `13` - ZIP verification failed.

- Handle system exit codes: `127` (command not found) and `255` (SSH connection or authentication failure).

- Handle unexpected exit codes (`*`).

- Add `continue` after an error so the script moves on to the next server.

- Check the result of `scp` and print a success or error message.

- Return the script's overall exit code (`exit "$failed"`).

### Logic improvements

- Check that `.txt` files exist before running `zip`. Treat missing files as informational (INFO), not as a critical error.
- Add archive integrity verification (`unzip -tq`) before downloading.
- Improve how the script is passed to the remote host: instead of a long command in single quotes, use `bash -s` and a quoted here-doc (`<< 'REMOTE'`).
- Pass the directory as an argument (`"$REMOTE_DIR"` → `$1`) instead of hardcoding it.
- Improve variable quoting (`"$server"`, `"$REMOTE_USER@$server"`) to protect against problems with spaces and special characters.
- Improve `scp`: add `-q` (quiet mode), wrap the path in quotes, and write the destination directory as `"$LOCAL_DIR/"`.

### Messages

- Add progress messages prefixed with `[server_address]`, e.g. "Start...", "Downloaded ...".
- Distinguish message levels: `INFO` and `ERROR`.

## Task 2 — Improve the archive script

Create `archive_adv.sh` based on `archive_basic.sh`.

### Configuration and structure

- Add `shopt -s nullglob` so that if no file matches the `*_????-??-??.zip` pattern, the loop does not run at all (without it, the pattern is treated as a literal filename).
- Add a `destination` variable (`"archive/$hostname"`) instead of repeating the same path in several places.

### Error handling

- Add `|| continue` after `mkdir -p` so that if the directory cannot be created, the script moves on to the next archive.
- Check the exit code of `unzip` using an `if ... then ... else ... fi` construct.

### Logic improvements

- Add `-q` (quiet mode) to `unzip` so it doesn't list every extracted file.
- Use the `"$destination"` variable in the `mkdir` and `unzip` commands.

### Messages

- Add a success message prefixed with `[hostname]`: "Extracted successfully."
- Add an error message prefixed with `[hostname]` and the `ERROR` level: "Extraction failed."
