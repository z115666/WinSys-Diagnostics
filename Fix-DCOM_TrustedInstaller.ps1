<#
.SYNOPSIS
    Script de remediación para bloqueos de DCOM y Servicing Stack.
.DESCRIPTION
    Restablece las directivas de seguridad locales a valores de fábrica y reescribe
    forzosamente el SDDL del servicio TrustedInstaller para restaurar el acceso RPC.
.NOTES
    ADVERTENCIA: Restablecer defltbase.inf puede impactar servicios de terceros que
    utilicen el privilegio "Log on as a service" (ej. PaperCut).
#>

Clear-Host
Write-Host "===================================================" -ForegroundColor Cyan
Write-Host "   DCOM & SERVICING STACK - EMERGENCY FIX TOOL" -ForegroundColor Cyan
Write-Host "===================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "[!] ADVERTENCIA CRÍTICA:" -ForegroundColor Red
Write-Host "    Este script restablecerá las directivas locales de seguridad." -ForegroundColor Yellow
Write-Host "    Es posible que deba reconfigurar credenciales de servicios corporativos (ej. PaperCut)" -ForegroundColor Yellow
Write-Host "    en services.msc tras la ejecución." -ForegroundColor Yellow
Write-Host ""

$confirmacion = Read-Host "¿Desea proceder con la remediación a nivel de kernel? (S/N)"
if ($confirmacion -notmatch "^[Ss]$") {
    Write-Host "`n[-] Operación cancelada por el usuario." -ForegroundColor Gray
    exit
}

Write-Host "`n[*] 1. Restableciendo directivas de seguridad locales (defltbase.inf)..." -ForegroundColor Yellow
secedit /configure /cfg "$env:windir\inf\defltbase.inf" /db defltbase.sdb /verbose

Write-Host "`n[*] 2. Reescribiendo SDDL de TrustedInstaller..." -ForegroundColor Yellow
sc.exe sdset trustedinstaller "D:(A;;CCLCSWRPWPDTLOCRRC;;;SY)(A;;CCDCLCSWRPWPDTLOCRSDRCWDWO;;;BA)(A;;CCLCSWLOCRRC;;;IU)(A;;CCLCSWLOCRRC;;;SU)"

Write-Host "`n[*] 3. Reiniciando servicio de instrumentación (winmgmt)..." -ForegroundColor Yellow
Restart-Service -Name winmgmt -Force -ErrorAction SilentlyContinue

Write-Host "`n===================================================" -ForegroundColor Cyan
Write-Host "[+] Remediación de seguridad aplicada con éxito." -ForegroundColor Green
Write-Host "[!] Se requiere un REINICIO del servidor para reconectar la pila RPC." -ForegroundColor Red
Write-Host "===================================================" -ForegroundColor Cyan
