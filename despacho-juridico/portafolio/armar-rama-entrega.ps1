# Copia tu carpeta del equipo al fork del repositorio grupal y crea la rama de entrega.
# Uso (PowerShell):  .\armar-rama-entrega.ps1 -Origen "C:\bd\despacho-juridico\portafolio\proyectos\2CM1\equipo-07" `
#                     -Fork "C:\bd\DB-Coursework-2027-1" -Grupo 2CM1 -Equipo equipo-07
param([Parameter(Mandatory)]$Origen,[Parameter(Mandatory)]$Fork,[Parameter(Mandatory)]$Grupo,[Parameter(Mandatory)]$Equipo)
$ErrorActionPreference = "Stop"
$destino = Join-Path $Fork "proyectos\$Grupo\$Equipo"
Set-Location $Fork
git fetch --all 2>$null
git checkout -b "entrega-$Grupo-$Equipo"
New-Item -ItemType Directory -Force -Path $destino | Out-Null
Copy-Item -Recurse -Force "$Origen\*" $destino
git add "proyectos/$Grupo/$Equipo"
git status --short
Write-Host "`nRevisa la lista. Si todo es tuyo:  git commit -m 'Add portfolio $Grupo $Equipo'  y  git push -u origin entrega-$Grupo-$Equipo"
