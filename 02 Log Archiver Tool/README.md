# Linux Log Archive Tool

![Linux](https://img.shields.io/badge/OS-Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)
![Bash](https://img.shields.io/badge/Bash-Scripting-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)

## Project Overview

A lightweight command-line utility developed using Bash scripting to automate the archiving, compression, and organization of Linux log files.

The tool accepts a log directory as a command-line argument, compresses its contents into a timestamped `.tar.gz` archive, and stores the archive in a dedicated directory while maintaining a history of archive operations.

The objective of this project is to develop hands-on experience in Linux system administration, shell scripting, file management, backup and recovery, and infrastructure automation.

---

## Project Objectives

- Automate Linux log archiving.
- Reduce storage requirements through compression.
- Organize archives using date and time identifiers.
- Maintain a history of archive operations.
- Implement command-line argument processing.
- Implement error handling and input validation.
- Support scheduled execution using Cron.
- Develop practical Linux administration skills.

---

## Project Structure

```text
linux-log-archive/
├── log-archive
├── README.md
└── LICENSE
```

Generated archive directory:

```text
~/log-archives/
├── logs_archive_YYYYMMDD_HHMMSS.tar.gz
└── archive-history.log
```

## Installation and Usage

### Step 1: Clone the Repository

```bash
git clone https://github.com/MichaelDeshawn/linux-log-archive.git
```

### Step 2: Navigate to the Project Directory

```bash
cd linux-log-archive
```

### Step 3: Grant Executable Permissions

```bash
chmod +x log-archive
```

### Step 4: Execute the Script

```bash
./log-archive /var/log
```

The script accepts a directory containing log files as its argument.

Some system log files may require elevated read permissions.

### Default Archive Location

```text
~/log-archives/
```

### Custom Archive Location

A custom archive destination can be configured using an environment variable.

```bash
LOG_ARCHIVE_DIR="$HOME/backups/logs" ./log-archive /var/log
```

---

## Project Implementation

### Step 1: Initialize the Project

Create a dedicated project directory.

```bash
mkdir linux-log-archive
cd linux-log-archive
touch log-archive
```

Open the script using Nano.

```bash
nano log-archive
```

Define the Bash interpreter.

```bash
#!/usr/bin/env bash
```

The shebang specifies which interpreter should execute the script.

---

### Step 2: Configure Error Handling

```bash
set -euo pipefail
```

These options improve script reliability by detecting command failures, undefined variables, and pipeline errors.

| Option | Purpose |
|---|---|
| `-e` | Exit on unhandled command failures |
| `-u` | Treat undefined variables as errors |
| `pipefail` | Detect failures within pipelines |

---

### Step 3: Configure File Permissions

```bash
umask 077
```

This restricts access to newly created archive files and directories.

System logs may contain sensitive information, making appropriate file permissions an important security consideration.

Existing archive directories must also have appropriate permissions.

---

### Step 4: Validate Command-Line Arguments

```bash
if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <log-directory>" >&2
    exit 1
fi
```

The script verifies that exactly one command-line argument has been provided.

- `$#` represents the number of arguments.
- `$0` represents the script name.
- `$1` represents the first argument.
- `exit 1` terminates execution with an error status.
- `>&2` redirects error messages to standard error.

---

### Step 5: Validate the Source Directory

```bash
if [[ ! -d "$1" ]]; then
    echo "Error: directory does not exist: $1" >&2
    exit 1
fi
```

Directory validation prevents the script from attempting to archive nonexistent locations.

---

### Step 6: Configure Archive Directories

```bash
source_dir=$(realpath -- "$1")
archive_dir=$(realpath -m -- "${LOG_ARCHIVE_DIR:-$HOME/log-archives}")
```

The `realpath` command converts directory paths into absolute paths.

The script also checks that the archive destination is not located inside the source directory to prevent recursive archiving.

Create the archive destination:

```bash
mkdir -p -- "$archive_dir"
```

The `-p` option creates the necessary parent directories and avoids errors if the directory already exists.

---

### Step 7: Generate a Timestamp

```bash
timestamp=$(date +%Y%m%d_%H%M%S)
```

The timestamp is used to generate identifiable archive filenames.

| Format | Description |
|---|---|
| `%Y` | Year |
| `%m` | Month |
| `%d` | Day |
| `%H` | Hour |
| `%M` | Minute |
| `%S` | Second |

Example archive filename:

```text
logs_archive_20261207_230000.tar.gz
```

---

### Step 8: Create a Temporary Archive

```bash
tmp_archive=$(mktemp -- "$archive_dir/.archive.XXXXXXXX")
```

Temporary files prevent incomplete archives from being published under their final filenames.

Configure automatic cleanup:

```bash
trap 'rm -f -- "$tmp_archive"' EXIT
```

The trap removes the temporary file when the script exits.

---

### Step 9: Compress Log Files

```bash
tar -czf "$tmp_archive" -C "$source_dir" .
```

The TAR command combines files and directories into a compressed archive.

| Option | Description |
|---|---|
| `-c` | Create an archive |
| `-z` | Compress using Gzip |
| `-f` | Specify the archive filename |
| `-C` | Change the working directory |
| `.` | Include all directory contents |

The original log files remain unchanged.

---

### Step 10: Publish the Archive

```bash
ln -- "$tmp_archive" "$archive_path"
```

The completed archive is published only after successful compression.

This approach prevents incomplete archives from appearing under their final filenames and avoids overwriting existing archives.

---

### Step 11: Record Archive History

```bash
printf '%s | Archive: %s | Source: %q\n' \
    "$(date '+%F %T %z')" \
    "$archive_name" \
    "$source_dir" >> "$archive_dir/archive-history.log"
```

Every successful archive operation is recorded in a history file.

The history includes:

- Archive creation date
- Archive creation time
- Archive filename
- Source directory

This provides a basic record of archive operations.

---

## Example Output

The following output is illustrative. Actual values depend on the execution environment.

```text
$ ./log-archive ~/log-archive-test/logs

Archive created:
/home/michael/log-archives/logs_archive_20261207_230000.tar.gz

History:
/home/michael/log-archives/archive-history.log
```

Example archive history:

```text
2026-12-07 23:00:00 -0800 | Archive: logs_archive_20261207_230000.tar.gz | Source: /home/michael/log-archive-test/logs
```

---

## Testing and Validation

### Create Sample Log Files

```bash
mkdir -p ~/log-archive-test/logs

echo "INFO: Application started" > ~/log-archive-test/logs/app.log

echo "ERROR: Connection failed" > ~/log-archive-test/logs/error.log

echo "WARNING: High CPU usage" > ~/log-archive-test/logs/system.log
```

### Validate Bash Syntax

```bash
bash -n log-archive
```

### Execute the Script

```bash
./log-archive ~/log-archive-test/logs
```

### Verify Archive Creation

```bash
ls -lh ~/log-archives
```

### Verify Archive History

```bash
cat ~/log-archives/archive-history.log
```

### Inspect Archive Contents

Replace the example timestamp with the actual archive filename.

```bash
tar -tzf ~/log-archives/logs_archive_20261207_230000.tar.gz
```

### Test Archive Extraction

```bash
mkdir -p ~/log-archive-test/restored

tar -xzf ~/log-archives/logs_archive_20261207_230000.tar.gz -C ~/log-archive-test/restored
```

### Verify File Integrity

```bash
diff -r ~/log-archive-test/logs ~/log-archive-test/restored
```

No output from the `diff` command indicates that the directories match.

### Test Error Handling

Execute the script without an argument.

```bash
./log-archive
```

Execute the script with an invalid directory.

```bash
./log-archive /nonexistent-directory
```

Both commands should produce an error and terminate with a nonzero exit status.

---

## Install as a CLI Command

The script can be installed as a reusable Linux command.

```bash
mkdir -p ~/.local/bin

install -m 755 log-archive ~/.local/bin/log-archive
```

Update the PATH environment variable.

```bash
export PATH="$HOME/.local/bin:$PATH"
```

The command can now be executed from any directory.

```bash
log-archive /var/log
```

To make the PATH configuration permanent:

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc

source ~/.bashrc
```

---

## Scheduled Automation Using Cron

Cron allows Linux users to automatically execute commands at specified intervals.

Open the Cron configuration.

```bash
crontab -e
```

Add the following scheduled task to archive the sample logs every day at midnight.

```cron
0 0 * * * /home/michael/.local/bin/log-archive /home/michael/log-archive-test/logs
```

Replace `/home/michael` with your actual Linux home directory.

### Cron Schedule Breakdown

| Field | Value | Description |
|---|---|---|
| Minute | 0 | Beginning of the hour |
| Hour | 0 | Midnight |
| Day of Month | * | Every day |
| Month | * | Every month |
| Day of Week | * | Every day of the week |

Verify the scheduled task.

```bash
crontab -l
```

Cron must be installed and running for scheduled execution to occur.

---

## Real-World Applications

This tool can be utilized for:

- Linux server log management
- Automated log backups
- Storage optimization
- Historical log preservation
- Infrastructure maintenance
- System administration
- Incident investigation
- Backup and recovery procedures
- Scheduled maintenance tasks

## Lessons Learned

This project focuses on developing a practical understanding of:

- How Linux manages system log files.
- How to process command-line arguments.
- How to validate directories and user input.
- How TAR and Gzip work together.
- How Linux file permissions protect sensitive information.
- How to create timestamped files.
- How to implement error handling in Bash.
- How to manage temporary files.
- How to automate recurring tasks using Cron.
- How to verify archive contents and file integrity.
- How to maintain technical projects using Git and GitHub.
