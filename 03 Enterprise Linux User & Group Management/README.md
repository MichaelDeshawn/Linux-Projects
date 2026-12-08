
# Enterprise Linux User & Group Management

![Linux](https://img.shields.io/badge/OS-Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)
![Bash](https://img.shields.io/badge/Bash-Scripting-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)
![Security](https://img.shields.io/badge/Security-Access%20Control-blue?style=for-the-badge)
![Project](https://img.shields.io/badge/Project-System%20Administration-orange?style=for-the-badge)

## Project Overview

A hands-on Linux system administration project simulating
enterprise employee onboarding, user account management,
departmental access control, password management,
privileged access, and employee offboarding.

The objective of this project is to develop practical
experience managing Linux users, groups, permissions,
and system security in a simulated enterprise environment.

---

## Business Scenario

A fictional organization consists of three departments:

- Information Technology (IT)
- Engineering
- Finance

As the Linux System Administrator, I am responsible for
provisioning employee accounts, securing departmental
resources, managing access permissions, and implementing
the principle of least privilege.

---

## Project Objectives

- Create and manage Linux user accounts.
- Configure primary and supplementary groups.
- Implement departmental access controls.
- Configure Linux file ownership and permissions.
- Implement shared directories using SGID.
- Configure password aging policies.
- Implement restricted sudo privileges.
- Configure Access Control Lists (ACLs).
- Automate employee onboarding using Bash.
- Implement secure employee offboarding.
- Validate authorized and unauthorized access.

---

## Project Structure

```text
03 Enterprise Linux User & Group Management/
├── README.md
├── access-policy.md
├── TESTING.md
└── onboard-user.sh
```

---

## Requirements

- Rocky Linux, RHEL, Ubuntu, or Debian
- Disposable Linux virtual machine
- Administrator account with sudo access
- Bash shell
- ACL utilities
- Standard Linux administration utilities

> This project modifies user accounts and security
> configurations. Perform all exercises in an isolated
> virtual machine with a recovery snapshot.

---

## Implementation

### Step 1: Install Required Packages

Rocky Linux / RHEL:

```bash
sudo dnf install -y acl sudo
```

Ubuntu / Debian:

```bash
sudo apt update
sudo apt install -y acl sudo
```

### Step 2: Create Department Groups

```bash
sudo groupadd lab-it
sudo groupadd lab-engineering
sudo groupadd lab-finance
```

Verify group creation:

```bash
getent group lab-it lab-engineering lab-finance
```

Use a fresh lab environment. Investigate existing
accounts or groups before making changes.

### Step 3: Create Employee Accounts

| Employee | Username | Department |
|---|---|---|
| Alex | lab-alex | IT |
| Jordan | lab-jordan | Engineering |
| Taylor | lab-taylor | Engineering |
| Morgan | lab-morgan | Finance |

Create the first employee manually:

```bash
sudo useradd -m -U -s /bin/bash -G lab-it lab-alex
sudo chmod 700 /home/lab-alex
sudo chage -m 1 -M 90 -W 14 lab-alex
```

Verify account creation:

```bash
id lab-alex
```

### Step 4: Automate Employee Onboarding

Grant executable permissions:

```bash
chmod +x onboard-user.sh
```

Validate Bash syntax:

```bash
bash -n onboard-user.sh
```

Create the remaining employee accounts:

```bash
sudo ./onboard-user.sh lab-jordan engineering
sudo ./onboard-user.sh lab-taylor engineering
sudo ./onboard-user.sh lab-morgan finance
```

The onboarding script performs:

- Command-line argument validation
- Username validation
- Department validation
- Duplicate account detection
- User account creation
- Group membership assignment
- Home directory configuration
- Password aging configuration

### Step 5: Create Department Directories

```bash
sudo mkdir -p /srv/linux-lab/{it,engineering,finance}
```

Configure directory ownership:

```bash
sudo chown root:lab-it /srv/linux-lab/it
sudo chown root:lab-engineering /srv/linux-lab/engineering
sudo chown root:lab-finance /srv/linux-lab/finance
```

Configure directory permissions:

```bash
sudo chmod 755 /srv/linux-lab
sudo chmod 2770 /srv/linux-lab/{it,engineering,finance}
```

Verify permissions:

```bash
ls -ld /srv/linux-lab/*
```

The SGID permission ensures newly created files
inherit the department's group ownership.

Group write access also depends on file permissions
and the user's umask.

### Step 6: Configure Password Policies

```bash
sudo chage -m 1 -M 90 -W 14 lab-alex
```

If interactive login is required, set a unique password
and require a password change at first login:

```bash
sudo passwd lab-alex
sudo chage -d 0 lab-alex
```

Verify password settings:

```bash
sudo chage -l lab-alex
```

| Policy | Configuration |
|---|---|
| Minimum password age | 1 day |
| Maximum password age | 90 days |
| Expiration warning | 14 days |
| Initial password change | Required after activation |

These settings represent an example training policy.

### Step 7: Configure Restricted Sudo Access

Open a dedicated sudoers configuration file:

```bash
sudo visudo -f /etc/sudoers.d/linux-lab-it
```

Add the following rule:

```sudoers
%lab-it ALL=(root) NOPASSWD: /usr/bin/id ""
```

This permits IT employees to execute only the
specified command without arguments as root.

Confirm the executable path using `command -v id`
and adjust the rule if necessary.

Validate the configuration:

```bash
sudo chmod 440 /etc/sudoers.d/linux-lab-it
sudo visudo -c
sudo -l -U lab-alex
```

### Step 8: Configure Access Control Lists

Create a shared Engineering document:

```bash
sudo -u lab-jordan bash -c 'umask 0007; echo "Approved budget summary" > /srv/linux-lab/engineering/budget.txt'
```

Grant Morgan directory traversal permission:

```bash
sudo setfacl -m u:lab-morgan:--x /srv/linux-lab/engineering
```

Grant read-only access to the approved file:

```bash
sudo setfacl -m u:lab-morgan:r-- /srv/linux-lab/engineering/budget.txt
```

Verify ACL permissions:

```bash
getfacl /srv/linux-lab/engineering
getfacl /srv/linux-lab/engineering/budget.txt
```

### Step 9: Validate Access Permissions

Create an Engineering file:

```bash
sudo -u lab-jordan bash -c 'umask 0007; echo "Engineering notes" > /srv/linux-lab/engineering/notes.txt'
```

Test authorized group collaboration:

```bash
sudo -u lab-taylor bash -c 'echo "Taylor update" >> /srv/linux-lab/engineering/notes.txt'
```

Test unauthorized access:

```bash
sudo -u lab-morgan cat /srv/linux-lab/engineering/notes.txt
```

Expected result:

```text
Permission denied
```

Test approved ACL access:

```bash
sudo -u lab-morgan cat /srv/linux-lab/engineering/budget.txt
```

Expected result:

```text
Approved budget summary
```

Complete ACL testing before proceeding to offboarding.

### Step 10: Employee Offboarding

Remove additional ACL permissions:

```bash
sudo setfacl -x u:lab-morgan /srv/linux-lab/engineering/budget.txt
sudo setfacl -x u:lab-morgan /srv/linux-lab/engineering
```

Remove departmental access:

```bash
sudo gpasswd -d lab-morgan lab-finance
```

Lock password authentication:

```bash
sudo passwd -l lab-morgan
```

Expire the account:

```bash
sudo chage -E 0 lab-morgan
```

Disable the login shell:

```bash
sudo usermod -s "$(command -v nologin)" lab-morgan
```

Verify account restrictions:

```bash
sudo passwd -S lab-morgan
sudo chage -l lab-morgan
id lab-morgan
```

Original employee data is preserved.

In an enterprise environment, SSH keys, authentication
tokens, privileged access, and active sessions must
also be reviewed and revoked as appropriate.

---

## Linux Commands Practiced

| Command | Purpose |
|---|---|
| useradd | Create user accounts |
| usermod | Modify user accounts |
| groupadd | Create groups |
| gpasswd | Manage group membership |
| passwd | Manage passwords |
| chage | Configure password aging |
| chmod | Modify permissions |
| chown | Modify ownership |
| id | Display user identity |
| getent | Query account databases |
| visudo | Edit sudo configuration |
| setfacl | Configure ACL permissions |
| getfacl | Display ACL permissions |
| umask | Configure default permissions |


## Author

**Michael Smith**
[GitHub Profile](https://github.com/MichaelDeshawn)

