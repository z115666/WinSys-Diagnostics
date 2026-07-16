# Windows Server: DCOM & Servicing Stack Troubleshooting 🛠️

*[🇪🇸 Leer versión en Español](README_es.md) | [🇬🇧 Read in English](README.md)*

Base de conocimiento y *Post-Mortem* técnico sobre la resolución avanzada de incidentes críticos en la pila de actualizaciones de Windows Server (Servicing Stack), enfocándose en fallos estructurales de permisos a nivel de kernel y comunicaciones RPC.

## 📌 Caso de Estudio: Corrupción DCOM en Windows Update

### Contexto de la Incidencia
Fallo crítico en la instalación de actualizaciones acumulativas (paquetes `.msu` manuales y vía OTA) en Windows Server 2019. El proceso de actualización abortaba de forma instantánea al iniciarse.

### Root Cause Analysis (RCA)
- **Indicadores de Compromiso (Event IDs):** `7023`, `10005`, `1115`.
- **Causa Raíz:** Corrupción profunda en los descriptores de seguridad (SDDL) y directivas de seguridad locales. El servicio `DCOM` denegaba el acceso por RPC al instalador de módulos (`TrustedInstaller` - CLSID `{752073A1-23F2-4396-85F0-8FDB879ED0ED}`) reportando un *"identificador de seguridad distinto"*.
- **Impacto:** Parálisis total del motor de actualizaciones (`UsoSvc`).

### Resolución Aplicada (Bypass de In-Place Upgrade)
Para evitar la reconstrucción total del sistema operativo, se intervino la capa de seguridad mediante consola de comandos con privilegios elevados:

1. **Restablecimiento de directivas locales de seguridad a valores de fábrica:**
   ```powershell
   secedit /configure /cfg "$env:windir\inf\defltbase.inf" /db defltbase.sdb /verbose
   ```
2. **Reescritura forzada del SDDL de TrustedInstaller:**
   ```powershell
   sc.exe sdset trustedinstaller "D:(A;;CCLCSWRPWPDTLOCRRC;;;SY)(A;;CCDCLCSWRPWPDTLOCRSDRCWDWO;;;BA)(A;;CCLCSWLOCRRC;;;IU)(A;;CCLCSWLOCRRC;;;SU)"
   ```
3. **Reinicio de la pila winmgmt y reinicio del servidor**, restableciendo con éxito la comunicación RPC y permitiendo la inyección del paquete.

*(Nota de Daños Colaterales: Restablecer el archivo `defltbase.inf` puede retirar el privilegio "Iniciar sesión como servicio" a servicios corporativos de terceros que utilicen usuarios específicos, como PaperCut. Es necesario volver a introducir las credenciales en `services.msc` tras la ejecución para restaurar su arranque automático).*
