# Gera os PNGs do ícone do app e da splash a partir de assets/marca/emblema.svg,
# usando o Edge em modo headless. Depois rode:
#   dart run flutter_launcher_icons
#   dart run flutter_native_splash:create
$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
$marca = Join-Path $raiz 'marca'
$emblema = 'file:///' + ((Join-Path $raiz 'assets\marca\emblema.svg') -replace '\\', '/')
$edge = @('C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe', 'C:\Program Files\Microsoft\Edge\Application\msedge.exe') |
    Where-Object { Test-Path $_ } | Select-Object -First 1
$perfil = Join-Path $env:TEMP 'elsword_marca_edge'
$fundo = 'radial-gradient(circle at 50% 38%, #3A2F86 0%, #1E1A4A 45%, #0F1020 80%)'

function Gerar-Png([string]$nome, [int]$tamanho, [string]$css, [int]$larguraEmblema) {
    $html = Join-Path $marca "_$nome.html"
    $img = if ($larguraEmblema -gt 0) { "<img src='$emblema' style='width:${larguraEmblema}px;height:${larguraEmblema}px'>" } else { '' }
    Set-Content -Encoding utf8 $html "<html><body style='margin:0;width:${tamanho}px;height:${tamanho}px;overflow:hidden;background:transparent'><div style='width:${tamanho}px;height:${tamanho}px;display:flex;align-items:center;justify-content:center;$css'>$img</div></body></html>"
    $saida = Join-Path $marca "$nome.png"
    Start-Process -FilePath $edge -Wait -ArgumentList @(
        '--headless=new', '--disable-gpu', '--hide-scrollbars', '--allow-file-access-from-files',
        "--user-data-dir=$perfil", '--force-device-scale-factor=1', '--default-background-color=00000000',
        "--window-size=$tamanho,$tamanho", "--screenshot=$saida", ('file:///' + ($html -replace '\\', '/')))
    Remove-Item $html
    "$nome.png gerado"
}

# Ícone completo (Android antigo): fundo + emblema.
Gerar-Png 'icone_app' 1024 "background:$fundo" 820
# Ícone adaptativo: fundo e frente separados; a frente fica na área segura (~60%).
Gerar-Png 'icone_fundo' 1024 "background:$fundo" 0
Gerar-Png 'icone_frente' 1024 '' 660
# Splash: imagem central (Android até 11) e a do Android 12+, que cabe num círculo de 768 px.
Gerar-Png 'splash' 640 '' 600
Gerar-Png 'splash_android12' 1152 '' 640
