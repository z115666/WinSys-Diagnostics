# WinSys-Diagnostics
Automated Incident Response and advanced diagnostics tool for Windows Server (DCOM &amp; Servicing Stack troubleshooting)
# Windows Server Triage & Diagnostics 🛠️
*[🇪🇸 Leer versión en Español](README_es.md) | [🇬🇧 Read in English](README.md)*

This repository contains tools and documentation for advanced Incident Response (IR) in Windows Server environments, focusing on structural kernel-level permissions, DCOM, and Servicing Stack failures.

## 📌 Case Study: DCOM Corruption in Windows Update (Event ID 1115 / 7023)

### Incident Context
Critical failure during the installation of Cumulative Updates (OTA and standalone `.msu` packages) on Windows Server 2019. The update process aborted instantly upon initialization.

### Root Cause Analysis (RCA)
- Indicators of Compromise/Errors: `Event ID 7023`, `10005`, `1115`.
- Root Cause: Deep corruption in Security Descriptor Definition Language (SDDL) strings and local security policies. The `DCOM` service denied RPC access to the Windows Modules Installer (`TrustedInstaller` - CLSID `{752073A1-23F2-4396-85F0-8FDB879ED0ED}`) reporting a *"security identifier mismatch"*.
- Impact: Complete deadlock of the Update Orchestrator Service (`UsoSvc`).

### Applied Resolution (In-Place Upgrade Bypass)
To avoid a full OS rebuild, the security layer was remediated via an elevated command line:

1. Local security policies factory reset:
   ```powershell
   secedit /configure /cfg "$env:windir\inf\defltbase.inf" /db defltbase.sdb /verbose
