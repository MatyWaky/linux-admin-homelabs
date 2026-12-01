# Lab 03 - Environment variables

## Objective

Understand environment variables, login shell profiles and how shell configuration files are loaded. Practice modifying environment variables and making commands available through the PATH variable.

## Task 1 - Set the `LABENV` Environment Variable

Set the `LABENV` environment variable to `LAB` for the current user. Make sure the variable is automatically available in future login sessions.

### Solution

Open the `~/.profile` configuration file:

```bash
vim ~/.profile
```

Append the following line:

```textile
export LABENV=LAB
```

Load the changes into the current shell session:

```bash
source ~/.profile
```

### Verification

```bash
echo "$LABENV"
```

Expected output:

```textile
LAB
```

## Task 2 - Execute `script-env-lab.sh`

Try to execute the following command:

```bash
script-env-lab.sh
```

At this stage, the command should fail with a command not found message because its directory has not yet been added to the PATH environment variable.

## Task 3 - Load `env-lab.env`

Load `/home/env-lab/env-lab.env` to current user. Configure the current user's login profile to load `/home/env-lab/env-lab.env` automatically.

The configuration file should add /home/env-lab to the PATH environment variable without overwriting other existing directories.

### Solution

Open `~/.profile`:

```bash
vim ~/.profile
```

Add:

```textile
source /home/env-lab/env-lab.env
```

Load the profile:

```bash
source ~/.profile
```

### Verification

Check the current `PATH`:

```bash
echo "$PATH"
```

Verify that the script can now be found:

```bash
command -v script-env-lab.sh
```

Expected output:

```text
/home/env-lab/script-env-lab.sh
```

## Task 4 - Execute the Script and Save Its Output

Run the script and redirect its output to `~/script_result_info.txt`:

```bash
script-env-lab.sh > ~/script_result_info.txt
```

### Verification

```bash
cat ~/script_result_info.txt
```

Expected output:

```text
Variable is set to LAB
```

## Task 5 - Change the Environment Variable and Execute the Script Again

Change the value of `LABENV` from LAB to `PROD`.

Make sure the updated value is loaded into the current shell session.

### Solution

Open `~/.profile`, change variable and load changes:

```bash
vim ~/.profile

export LABENV=PROD

source ~/.profile
```

Run script and append output to the file:

```bash
script-env-lab.sh >> ~/script_result_info.txt
```

### Verification

```bash
cat ~/script_result_info.txt
```

Expected output:

```text
Variable is set to LAB
Variable is set to PROD
```


