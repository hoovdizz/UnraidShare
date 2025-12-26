# UNRAID Network Drive Auto-Reconnect Script

## Overview
This PowerShell script automates the reconnection of a Windows network drive mapped to an **UNRAID SMB share**. It addresses a common issue where persistent network drives fail to reconnect after a system reboot due to timing and network availability problems.

The script ensures the UNRAID server is reachable **before** attempting to map the drive, preventing disconnected or “red X” drive states in Windows Explorer.

---

## Problem Statement
Windows often attempts to reconnect mapped network drives during user logon **before**:
- The network stack is fully initialized
- The UNRAID server has completed startup
- SMB services are available

This results in:
- Disconnected network drives after reboot
- Manual intervention required to reconnect
- Persistent credential or session failures

---

## Solution
This script introduces a controlled and deterministic reconnection process by:
- Verifying server reachability
- Removing stale or conflicting mappings
- Re-mapping the network drive with valid credentials

---

## What the Script Does

1. **Defines Drive Mapping Variables**
   - Drive letter to assign
   - UNC path to the UNRAID share
   - Credentials for authentication

2. **Extracts the Server Hostname**
   - Automatically parses the hostname from the UNC path
   - Ensures the correct target is tested for connectivity

3. **Performs a Connectivity Check**
   - Uses `Test-Connection` (ping) to verify the UNRAID server is online
   - Prevents premature mapping attempts

4. **Removes Existing or Stale Mappings**
   - Cleans up previously failed or partially connected drives
   - Avoids drive letter conflicts

5. **Maps the Network Drive**
   - Creates a persistent SMB mapping
   - Makes the drive immediately available in Windows Explorer

6. **Handles Failures Gracefully**
   - Exits cleanly if the server is unreachable
   - Prevents Windows logon delays or false mappings

---

## Why This Is Necessary for UNRAID
UNRAID servers frequently experience delayed SMB availability after boot due to:
- Docker and VM initialization
- Network service startup order
- Storage pool mounting delays

Windows does not retry failed persistent drive mappings reliably. This script eliminates that race condition.

---

## Benefits

- ✅ Reliable drive reconnection after reboot
- ✅ No more disconnected (“red X”) drives
- ✅ Prevents premature or failed mappings
- ✅ Safe to run at every logon
- ✅ Works with credential-based SMB shares

---

## Recommended Usage

- **User Logon Script**
- **Task Scheduler** (with 30–60 second delay)
- **Group Policy / Intune**
- **RMM deployment**

---

## Security Notes
Avoid hardcoding passwords in production environments. Use:
- `Get-Credential`
- Windows Credential Manager
- Secure vault integrations where possible

---

## Tested Environment

- Windows 10 / 11
- Windows Server 2016+
- UNRAID SMB shares

---

## Summary
This script provides a reliable solution for Windows systems that fail to reconnect to UNRAID SMB shares after reboot. By validating connectivity before mapping, it ensures stable and consistent drive availability without manual intervention.

---

## License
MIT (or specify your preferred license)
