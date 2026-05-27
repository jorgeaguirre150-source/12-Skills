# 12-Skills Pro · Health Check
# Verifica que todo está correctamente instalado y configurado.
# Ejecutar: click derecho > "Run with PowerShell"
# O desde terminal: powershell -ExecutionPolicy Bypass -File health-check.ps1

$ErrorActionPreference = "Continue"

$claude = "$env:USERPROFILE\.claude"
$plugins = "$claude\plugins"
$skills = "$claude\skills"
$settings = "$claude\settings.json"

$pluginNames = @(
    'ai-agent-builder', 'automation-forge', 'brand-identity-lab',
    'customer-voice', 'funnel-copy-architect', 'landing-page-pro',
    'mvp-blueprint', 'pitch-deck-master', 'saas-starter-kit',
    'seo-content-machine', 'ship-it', 'viral-growth-lab'
)

$slashCommands = @{
    'ai-agent-builder' = '/agent'
    'automation-forge' = '/automate'
    'brand-identity-lab' = '/brand'
    'customer-voice' = '/research'
    'funnel-copy-architect' = '/funnel'
    'landing-page-pro' = '/landing'
    'mvp-blueprint' = '/mvp'
    'pitch-deck-master' = '/deck'
    'saas-starter-kit' = '/saas'
    'seo-content-machine' = '/seo'
    'ship-it' = '/ship'
    'viral-growth-lab' = '/growth'
}

$totalChecks = 0
$passedChecks = 0
$warnings = @()
$errors = @()

function Test-Item($description, $condition, $errorMsg = "", $isWarning = $false) {
    $script:totalChecks++
    if ($condition) {
        Write-Host "  [OK] $description" -ForegroundColor Green
        $script:passedChecks++
    } else {
        if ($isWarning) {
            Write-Host "  [!]  $description" -ForegroundColor Yellow
            $script:warnings += $errorMsg
        } else {
            Write-Host "  [X]  $description" -ForegroundColor Red
            if ($errorMsg) { $script:errors += $errorMsg }
        }
    }
}

Clear-Host
Write-Host ""
Write-Host "===================================================================" -ForegroundColor Cyan
Write-Host "     12-Skills Pro - Health Check" -ForegroundColor Cyan
Write-Host "===================================================================" -ForegroundColor Cyan
Write-Host ""

# ------------------------------------------------
# 1. ESTRUCTURA BÁSICA
# ------------------------------------------------
Write-Host "[1/6] Estructura básica de Claude Code" -ForegroundColor Cyan
Write-Host ""

Test-Item "Directorio ~/.claude/ existe" (Test-Path $claude) "Carpeta .claude no encontrada en home"
Test-Item "Directorio plugins/ existe" (Test-Path $plugins) "Carpeta ~/.claude/plugins/ no encontrada"
Test-Item "Directorio skills/ existe" (Test-Path $skills) "Carpeta ~/.claude/skills/ no encontrada"
Test-Item "settings.json existe" (Test-Path $settings) "Archivo settings.json no encontrado"

Write-Host ""

# ------------------------------------------------
# 2. MARKETPLACE
# ------------------------------------------------
Write-Host "[2/6] Marketplace local" -ForegroundColor Cyan
Write-Host ""

$marketplaceFile = "$plugins\.claude-plugin\marketplace.json"
Test-Item "marketplace.json existe" (Test-Path $marketplaceFile) "Falta marketplace.json"

if (Test-Path $marketplaceFile) {
    try {
        $marketplace = Get-Content $marketplaceFile -Raw | ConvertFrom-Json
        Test-Item "marketplace.json es JSON válido" $true
        Test-Item "marketplace.name = '12-skills-pro'" ($marketplace.name -eq '12-skills-pro') "Nombre incorrecto"
        Test-Item "marketplace lista 12 plugins" ($marketplace.plugins.Count -eq 12) "Esperaba 12 plugins en lista"
    } catch {
        Test-Item "marketplace.json es JSON válido" $false "Error parseando JSON: $_"
    }
}

Write-Host ""

# ------------------------------------------------
# 3. SETTINGS.JSON
# ------------------------------------------------
Write-Host "[3/6] Configuración settings.json" -ForegroundColor Cyan
Write-Host ""

if (Test-Path $settings) {
    try {
        $cfg = Get-Content $settings -Raw | ConvertFrom-Json
        Test-Item "settings.json es JSON válido" $true
        Test-Item "Marketplace '12-skills-pro' registrado" ($null -ne $cfg.extraKnownMarketplaces.'12-skills-pro') "Falta extraKnownMarketplaces.12-skills-pro"

        $expectedPath = $plugins
        $actualPath = $cfg.extraKnownMarketplaces.'12-skills-pro'.source.path
        $pathOk = $actualPath -eq $expectedPath -or $actualPath -eq $expectedPath.Replace('\','/')
        Test-Item "Path del marketplace correcto" $pathOk "Esperado: $expectedPath / Actual: $actualPath" $true

        $enabledCount = 0
        if ($cfg.enabledPlugins) {
            $enabledCount = ($cfg.enabledPlugins.PSObject.Properties | Where-Object { $_.Value -eq $true }).Count
        }
        Test-Item "12 plugins habilitados en enabledPlugins" ($enabledCount -eq 12) "Esperaba 12 habilitados, hay $enabledCount"
    } catch {
        Test-Item "settings.json es JSON válido" $false "Error: $_"
    }
}

Write-Host ""

# ------------------------------------------------
# 4. PLUGINS INDIVIDUALES
# ------------------------------------------------
Write-Host "[4/6] Plugins individuales (12 esperados)" -ForegroundColor Cyan
Write-Host ""

foreach ($plugin in $pluginNames) {
    $pluginDir = "$plugins\$plugin"
    $manifest = "$pluginDir\.claude-plugin\plugin.json"
    $skillFile = "$pluginDir\skills\$plugin\SKILL.md"
    $expectedCmd = $slashCommands[$plugin]
    $cmdName = $expectedCmd.TrimStart('/')
    $cmdFile = "$pluginDir\commands\$cmdName.md"

    $ok = (Test-Path $manifest) -and (Test-Path $skillFile) -and (Test-Path $cmdFile)
    Test-Item "$plugin   (manifest + SKILL.md + $expectedCmd)" $ok "Falta algun archivo en $plugin"
}

Write-Host ""

# ------------------------------------------------
# 5. SKILLS PERSONALES
# ------------------------------------------------
Write-Host "[5/6] Skills personales en ~/.claude/skills/" -ForegroundColor Cyan
Write-Host ""

foreach ($plugin in $pluginNames) {
    $skillFile = "$skills\$plugin\SKILL.md"
    Test-Item "skills/$plugin/SKILL.md" (Test-Path $skillFile) "Skill personal faltante: $plugin"
}

Write-Host ""

# ------------------------------------------------
# 6. SKILL.md FORMAT
# ------------------------------------------------
Write-Host "[6/6] Validez de los SKILL.md (frontmatter)" -ForegroundColor Cyan
Write-Host ""

foreach ($plugin in $pluginNames) {
    $skillFile = "$plugins\$plugin\skills\$plugin\SKILL.md"
    if (Test-Path $skillFile) {
        $content = Get-Content $skillFile -Raw
        $hasOpening = $content.StartsWith("---")
        $hasName = $content -match '(?m)^name:\s*\S+'
        $hasDesc = $content -match '(?m)^description:\s*\S'
        $hasClosing = $content -match '(?m)^---\s*$'
        $valid = $hasOpening -and $hasName -and $hasDesc -and $hasClosing
        Test-Item "$plugin SKILL.md tiene frontmatter valido" $valid "Frontmatter mal formado en $plugin"
    }
}

Write-Host ""

# ------------------------------------------------
# RESUMEN
# ------------------------------------------------
Write-Host "===================================================================" -ForegroundColor Cyan
Write-Host "     RESUMEN" -ForegroundColor Cyan
Write-Host "===================================================================" -ForegroundColor Cyan
Write-Host ""

$percentage = [Math]::Round(($passedChecks / $totalChecks) * 100, 1)
$color = if ($percentage -eq 100) { "Green" } elseif ($percentage -ge 90) { "Yellow" } else { "Red" }

Write-Host "  Checks pasados: $passedChecks / $totalChecks ($percentage%)" -ForegroundColor $color

if ($errors.Count -gt 0) {
    Write-Host ""
    Write-Host "  ERRORES:" -ForegroundColor Red
    foreach ($e in $errors) {
        Write-Host "    - $e" -ForegroundColor Red
    }
}

if ($warnings.Count -gt 0) {
    Write-Host ""
    Write-Host "  AVISOS:" -ForegroundColor Yellow
    foreach ($w in $warnings) {
        Write-Host "    - $w" -ForegroundColor Yellow
    }
}

Write-Host ""

if ($percentage -eq 100) {
    Write-Host "  Todo perfecto. Reinicia Claude Code y prueba los slash commands:" -ForegroundColor Green
    Write-Host ""
    Write-Host "  /mvp     /landing    /pitch    /agent    /brand    /research" -ForegroundColor Cyan
    Write-Host "  /funnel  /saas       /seo      /ship     /growth   /automate" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  O escribe natural: 'Quiero construir un MVP de SaaS en 7 dias'" -ForegroundColor Cyan
} elseif ($percentage -ge 90) {
    Write-Host "  Casi todo OK. Revisa los avisos arriba." -ForegroundColor Yellow
} else {
    Write-Host "  Hay errores criticos. Avisa a Jorge con la salida de este script." -ForegroundColor Red
}

Write-Host ""
Write-Host "===================================================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Pulsa Enter para cerrar..." -NoNewline
try { $null = Read-Host } catch { Start-Sleep -Seconds 3 }
