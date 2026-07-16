# Windows Server: DCOM & Servicing Stack Troubleshooting 🛠️

*[🇪🇸 Leer versión en Español](README_es.md) | [🇬🇧 Read in English](README.md)*

Knowledge base and technical *Post-Mortem* on advanced incident resolution for the Windows Server update framework (Servicing Stack), focusing on structural kernel-level permissions and RPC communication failures.

## 📌 Case Study: DCOM Corruption in Windows Update

### Incident Context
Critical failure during the installation of Cumulative Updates (OTA and standalone `.msu` packages) on Windows Server 2019. The update process aborted instantly upon initialization.

### Root Cause Analysis (RCA)
- **Indicators of Compromise (Event IDs):** `7023`, `10005`, `1115`.
- **Root Cause:** Deep corruption in Security Descriptor Definition Language (SDDL) strings and local security policies. The `DCOM` service denied RPC access to the Windows Modules Installer (`TrustedInstaller` - CLSID `{752073A1-23F2-4396-85F0-8FDB879ED0ED}`) reporting a *"security identifier mismatch"*.
- **Impact:** Complete deadlock of the Update Orchestrator Service (`UsoSvc`).

### Applied Resolution (In-Place Upgrade Bypass)
To avoid a full OS rebuild, the security layer was remediated via an elevated command line:

1. **Local security policies factory reset:**
   ```powershell
   secedit /configure /cfg "$env:windir\inf\defltbase.inf" /db defltbase.sdb /verbose
   ```
2. **Forced SDDL rewrite for TrustedInstaller:**
   ```powershell
   sc.exe sdset trustedinstaller "D:(A;;CCLCSWRPWPDTLOCRRC;;;SY)(A;;CCDCLCSWRPWPDTLOCRSDRCWDWO;;;BA)(A;;CCLCSWLOCRRC;;;IU)(A;;CCLCSWLOCRRC;;;SU)"
   ```
3. **Restart the winmgmt stack and reboot the server**, successfully restoring RPC communication and allowing the payload injection.

*(Collateral Damage Note: Resetting the `defltbase.inf` file may revoke the "Log on as a service" privilege for third-party corporate services using specific user accounts, such as PaperCut. Re-entering credentials in `services.msc` post-execution is required to restore their automatic startup).*
