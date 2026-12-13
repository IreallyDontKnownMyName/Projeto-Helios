param(
    [string]$Destination = (Join-Path $env:TEMP ("HeliosBossDemo-" + [guid]::NewGuid().ToString("N")))
)

$ErrorActionPreference = "Stop"
$repoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "../..")).Path
$target = [System.IO.Path]::GetFullPath($Destination)
if (-not (Test-Path -LiteralPath (Join-Path $repoRoot "scripts/weapons/weapon_catalog.gd"))) {
    throw "O módulo de armas não foi encontrado. Atualize a branch gpt-sol antes de preparar a arena."
}
if (Test-Path -LiteralPath $target) {
    throw "A pasta de destino já existe: $target. Escolha uma pasta nova para preservar seus arquivos."
}

New-Item -ItemType Directory -Path $target | Out-Null
New-Item -ItemType Directory -Path (Join-Path $target "scripts") | Out-Null
New-Item -ItemType Directory -Path (Join-Path $target "scenes") | Out-Null
Copy-Item -LiteralPath (Join-Path $repoRoot "scripts/bosses") -Destination (Join-Path $target "scripts/bosses") -Recurse
Copy-Item -LiteralPath (Join-Path $repoRoot "scenes/bosses") -Destination (Join-Path $target "scenes/bosses") -Recurse
New-Item -ItemType Directory -Path (Join-Path $target "scripts/weapons") | Out-Null
Get-ChildItem -LiteralPath (Join-Path $repoRoot "scripts/weapons") -Filter "*.gd" -File |
    Copy-Item -Destination (Join-Path $target "scripts/weapons")
Copy-Item -LiteralPath (Join-Path $repoRoot "scripts/powerups") -Destination (Join-Path $target "scripts/powerups") -Recurse
New-Item -ItemType Directory -Path (Join-Path $target "scripts/weapons/lab") | Out-Null
Copy-Item -LiteralPath (Join-Path $repoRoot "scripts/weapons/lab/lab_player.gd") -Destination (Join-Path $target "scripts/weapons/lab/lab_player.gd")
New-Item -ItemType Directory -Path (Join-Path $target "scenes/weapons") | Out-Null
Copy-Item -LiteralPath (Join-Path $repoRoot "scenes/weapons/weapon_reward.tscn") -Destination (Join-Path $target "scenes/weapons/weapon_reward.tscn")
Copy-Item -LiteralPath (Join-Path $repoRoot "scenes/powerups") -Destination (Join-Path $target "scenes/powerups") -Recurse
New-Item -ItemType Directory -Path (Join-Path $target "assets/placeholders") -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $repoRoot "assets/placeholders/items") -Destination (Join-Path $target "assets/placeholders/items") -Recurse

$project = @'
config_version=5

[application]
config/name="Helios - Arena de Chefes"
run/main_scene="res://scenes/bosses/demo_periastro.tscn"

[display]
window/size/viewport_width=1280
window/size/viewport_height=720
window/stretch/mode="canvas_items"

[rendering]
renderer/rendering_method="gl_compatibility"
'@
[System.IO.File]::WriteAllText((Join-Path $target "project.godot"), $project, [System.Text.UTF8Encoding]::new($false))
Write-Host "Projeto de demonstração criado em: $target"
Write-Host "No Godot 4, importe o project.godot dessa pasta e execute o projeto."
