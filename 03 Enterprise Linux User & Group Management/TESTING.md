
# Testing and Validation

![Testing](https://img.shields.io/badge/Testing-Functional-blue?style=for-the-badge)
![Security](https://img.shields.io/badge/Testing-Access%20Control-orange?style=for-the-badge)

## 1. Testing Overview

The purpose of this document is to validate
the functionality, reliability, and security
of the Enterprise Linux User & Group Management lab.

Testing includes account provisioning,
group management, filesystem permissions,
privileged access, ACLs, and employee offboarding.

A negative test is considered successful only
when access is denied for the intended reason.

---

## 2. Test Environment

| Component | Configuration |
|---|---|
| Operating System | To be recorded |
| Environment | Linux Virtual Machine |
| Shell | Bash |
| Authentication | Local Linux Accounts |
| Access Control | POSIX Permissions and ACL |
| Test Administrator | Michael Smith |
| Testing Status | Pending personal validation |

Record the actual operating system:

```bash
cat /etc/os-release
uname -r
```

---

## 3. Acceptance Test Results

| Test ID | Test Description | Expected Result | Status |
|---|---|---|---|
| TC-01 | Bash syntax validation | Exit code 0 | Pending |
| TC-02 | Department group creation | Success | Pending |
| TC-03 | Employee account creation | Success | Pending |
| TC-04 | Invalid argument handling | Denied | Pending |
| TC-05 | Duplicate account creation | Denied | Pending |
| TC-06 | Home directory permissions | 0700 | Pending |
| TC-07 | Department directory permissions | 2770 | Pending |
| TC-08 | SGID group inheritance | Correct group | Pending |
| TC-09 | Authorized group collaboration | Allowed | Pending |
| TC-10 | Unauthorized department access | Denied | Pending |
| TC-11 | Password aging configuration | Correct policy | Pending |
| TC-12 | Sudo configuration validation | Valid syntax | Pending |
| TC-13 | Approved sudo command | Allowed | Pending |
| TC-14 | Unapproved sudo command | Denied | Pending |
| TC-15 | Approved ACL file access | Allowed | Pending |
| TC-16 | Unauthorized ACL modification | Denied | Pending |
| TC-17 | Unauthorized directory listing | Denied | Pending |
| TC-18 | Employee offboarding | Access revoked | Pending |
| TC-19 | Post-offboarding file access | Denied | Pending |
| TC-20 | Post-offboarding interactive login | Denied | Pending |

---

## 4. Script Syntax Validation

```bash
bash -n onboard-user.sh
echo $?
```

Expected result:

```text
0
```

An exit code of zero indicates successful
Bash syntax validation.

---

## 5. Group Creation Validation

```bash
getent group lab-it lab-engineering lab-finance
```

Expected result:

All three department groups exist.

---

## 6. User Account Validation

```bash
id lab-alex
id lab-jordan
id lab-taylor
id lab-morgan
```

Expected result:

Each employee belongs to the appropriate
private primary group and supplementary
department group.

---

## 7. Input Validation Testing

### Missing Arguments

```bash
sudo ./onboard-user.sh
```

Expected result:

```text
Usage: ./onboard-user.sh lab-username {it|engineering|finance}
```

### Invalid Department

```bash
sudo ./onboard-user.sh lab-example marketing
```

Expected result:

The script rejects the unsupported department.

### Duplicate Account

```bash
sudo ./onboard-user.sh lab-jordan engineering
```

Expected result:

The script rejects the existing account
without modifying it.

---

## 8. Home Directory Validation

```bash
stat -c '%a %U %G %n' /home/lab-{alex,jordan,taylor,morgan}
```

Expected result:

Each home directory is owned by its respective
employee and has permissions set to 700.

---

## 9. Department Directory Validation

```bash
ls -ld /srv/linux-lab/*
```

Expected result:

```text
drwxrws--- root lab-engineering engineering
drwxrws--- root lab-finance finance
drwxrws--- root lab-it it
```

The example output omits timestamps and other
environment-specific information.

The `s` permission indicates that SGID is enabled.

---

## 10. Authorized Access Testing

Create an Engineering document:

```bash
sudo -u lab-jordan bash -c 'umask 0007; echo "Engineering notes" > /srv/linux-lab/engineering/notes.txt'
```

Test collaboration:

```bash
sudo -u lab-taylor bash -c 'echo "Taylor update" >> /srv/linux-lab/engineering/notes.txt'
```

Verify file contents:

```bash
sudo -u lab-taylor cat /srv/linux-lab/engineering/notes.txt
```

Verify inherited group ownership:

```bash
ls -l /srv/linux-lab/engineering/notes.txt
```

Expected result:

```text
Engineering notes
Taylor update
```

Both Engineering employees should have
appropriate access to the shared file.

---

## 11. Unauthorized Access Testing

Before configuring ACLs, execute:

```bash
sudo -u lab-morgan cat /srv/linux-lab/engineering/notes.txt
```

Expected result:

```text
Permission denied
```

This confirms departmental isolation.

---

## 12. Password Policy Validation

```bash
sudo chage -l lab-alex
sudo chage -l lab-jordan
sudo chage -l lab-taylor
sudo chage -l lab-morgan
```

Expected configuration:

| Setting | Expected Value |
|---|---|
| Minimum password age | 1 day |
| Maximum password age | 90 days |
| Expiration warning | 14 days |

---

## 13. Privileged Access Testing

Validate sudoers configuration:

```bash
sudo visudo -c
```

Review IT employee privileges:

```bash
sudo -l -U lab-alex
```

### Approved Command

```bash
sudo -u lab-alex sudo -n /usr/bin/id
```

Expected result includes:

```text
uid=0(root)
```

### Unapproved Command

```bash
sudo -u lab-alex sudo -n /usr/bin/whoami
```

Expected result:

Access denied.

### Unauthorized Department

```bash
sudo -u lab-morgan sudo -n /usr/bin/id
```

Expected result:

Access denied.

---

## 14. ACL Testing

Complete the ACL configuration described
in the project README before testing.

### Verify ACL Configuration

```bash
getfacl /srv/linux-lab/engineering
getfacl /srv/linux-lab/engineering/budget.txt
```

### Approved Read Access

```bash
sudo -u lab-morgan cat /srv/linux-lab/engineering/budget.txt
```

Expected result:

```text
Approved budget summary
```

### Unauthorized Write Access

```bash
sudo -u lab-morgan bash -c 'echo "Unauthorized change" >> /srv/linux-lab/engineering/budget.txt'
```

Expected result:

```text
Permission denied
```

### Unauthorized Directory Listing

```bash
sudo -u lab-morgan ls /srv/linux-lab/engineering
```

Expected result:

```text
Permission denied
```

### Unauthorized File Access

```bash
sudo -u lab-morgan cat /srv/linux-lab/engineering/notes.txt
```

Expected result:

```text
Permission denied
```

---

## 15. Employee Offboarding Validation

Complete employee offboarding using the
procedures in the project README.

Verify password status:

```bash
sudo passwd -S lab-morgan
```

Verify account expiration:

```bash
sudo chage -l lab-morgan
```

Verify group removal:

```bash
id lab-morgan
```

Verify login shell:

```bash
getent passwd lab-morgan
```

Verify post-offboarding file access:

```bash
sudo -u lab-morgan cat /srv/linux-lab/engineering/budget.txt
```

Expected results:

- Password authentication is locked.
- Account is expired.
- Finance group membership is removed.
- Additional ACL permissions are removed.
- Login shell is set to nologin.
- Confidential file access is denied.
- Original employee data remains preserved.

Note: Administrator-initiated `sudo -u` commands
do not constitute interactive login tests.

Test interactive authentication separately if
the account was activated before offboarding.

---

## 16. Troubleshooting Documentation

### Scenario 1: Shared File Permission Denied

**Symptoms:**

An authorized Engineering employee cannot
modify a departmental document.

**Investigation:**

```bash
id lab-taylor
ls -l /srv/linux-lab/engineering/notes.txt
getfacl /srv/linux-lab/engineering/notes.txt
```

**Potential Root Cause:**

Incorrect file permissions, group ownership,
ACL configuration, or file creation mask.

**Resolution:**

Identify the permission issue, apply the
appropriate correction, and repeat the test.

---

### Scenario 2: Incorrect Group Membership

**Investigation:**

```bash
id lab-jordan
getent group lab-engineering
```

**Potential Resolution:**

```bash
sudo usermod -aG lab-engineering lab-jordan
```

Start a new user session to refresh membership
and repeat access validation.

---

### Scenario 3: Invalid Sudo Configuration

**Investigation:**

```bash
sudo visudo -c
```

**Resolution:**

Correct the dedicated sudoers configuration
using `visudo` and validate the syntax again.

---

## 17. Testing Evidence

Add sanitized screenshots or actual command
output after performing each test.

---

## 18. Test Summary

| Metric | Result |
|---|---|
| Total acceptance tests | 20 |
| Passed | 0 |
| Failed | 0 |
| Pending | 20 |

Update these values after completing the tests.

---

## 19. Reference Implementation Validation

The supplied onboarding script was tested
in a Debian 13 container.

Reference checks included Bash syntax,
account provisioning, invalid arguments,
duplicate account detection, group inheritance,
shared-file permissions, restricted sudo access,
password aging, and account expiration.

ACL utilities were unavailable in the
reference test environment.

Interactive authentication, ACL operations,
and Rocky Linux compatibility require
additional verification.

These reference checks do not represent
my personal lab testing results.

---

## 20. Conclusion

The project will be considered successfully
validated when all required administrative
and access control tests have been performed
and their actual results documented.
