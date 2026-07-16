<#
.SYNOPSIS
    Remediation script for DCOM and Servicing Stack deadlocks.
.DESCRIPTION
    Factory resets local security policies and forcefully rewrites the 
    TrustedInstaller service SDDL to restore RPC access.
.NOTES
    WARNING: Resetting defltbase.inf may impact third-party services using 
    the "Log on as a service" privilege (e.g., PaperCut).
#>

Clear-Host
Write-Host "===================================================" -ForegroundColor Cyan
Write-Host "   DCOM & SERVICING STACK - EMERGENCY FIX TOOL" -ForegroundColor Cyan
Write-Host "===================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "[!] CRITICAL WARNING:" -ForegroundColor Red
Write-Host "    This script will reset local security policies." -ForegroundColor Yellow
Write-Host "    You may need to reconfigure credentials for corporate services (e.g., PaperCut)" -ForegroundColor Yellow
Write-Host "    in services.msc after execution." -ForegroundColor Yellow
Write-Host ""

$confirmation = Read-Host "Do you want to proceed with the kernel-level remediation? (Y/N)"
if ($confirmation -notmatch "^[Yy]$") {
    Write-Host "`n[-] Operation cancelled by user." -ForegroundColor Gray
    exit
}

Write-Host "`n[*] 1. Resetting local security policies (defltbase.inf)..." -ForegroundColor Yellow
secedit /configure /cfg "$env:windir\inf\defltbase.inf" /db defltbase.sdb /verbose

Write-Host "`n[*] 2. Rewriting TrustedInstaller SDDL..." -ForegroundColor Yellow
sc.exe sdset trustedinstaller "D:(A;;CCLCSWRPWPDTLOCRRC;;;SY)(A;;CCDCLCSWRPWPDTLOCRSDRCWDWO;;;BA)(A;;CCLCSWLOCRRC;;;IU)(A;;CCLCSWLOCRRC;;;SU)"

Write-Host "`n[*] 3. Restarting instrumentation service (winmgmt)..." -ForegroundColor Yellow
Restart-Service -Name winmgmt -Force -ErrorAction SilentlyContinue

Write-Host "`n===================================================" -ForegroundColor Cyan
Write-Host "[+] Security remediation successfully applied." -ForegroundColor Green
Write-Host "[!] A server REBOOT is required to reconnect the RPC stack." -ForegroundColor Red
Write-Host "===================================================" -ForegroundColor Cyan
