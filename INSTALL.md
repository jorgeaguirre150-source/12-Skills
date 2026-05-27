# Installation Guide

> Cómo distribuir e instalar los 12 plugins en cualquier máquina.

---

## 🗂 Dónde viven AHORA en tu máquina

```
C:\Users\Aguir\.claude\plugins\
├── ai-agent-builder/
├── automation-forge/
├── brand-identity-lab/
├── customer-voice/
├── funnel-copy-architect/
├── landing-page-pro/
├── mvp-blueprint/
├── pitch-deck-master/
├── saas-starter-kit/
├── seo-content-machine/
├── ship-it/
└── viral-growth-lab/
```

Cada plugin es independiente. Estructura interna:

```
{plugin}/
  .claude-plugin/plugin.json       ← Manifest
  skills/{plugin}/SKILL.md          ← Bilingual ES+EN entry point
  skills/{plugin}/references/       ← Deep dives
  skills/{plugin}/scripts/          ← Executable code (.ts, .py)
  skills/{plugin}/templates/        ← Copy-paste artifacts
  skills/{plugin}/assets/           ← Sample data, examples
  README.md
  LICENSE
```

---

## ✅ Verificar instalación (paso 1)

### En Windows (PowerShell)
```powershell
Get-ChildItem "$env:USERPROFILE\.claude\plugins" -Directory | Select-Object Name
```

Deberías ver los 12 directorios.

### En Mac / Linux
```bash
ls -la ~/.claude/plugins
```

---

## 🔄 Activar los plugins (paso 2)

1. **Cierra completamente Claude Code** (no solo cierres ventana — fuerza salida)
2. **Re-abre Claude Code**
3. En cualquier conversación nueva, escribe `/plugins` o busca el menú de plugins
4. Deberías ver los 12 plugins listados

Si NO aparecen:
- Verifica que cada plugin tiene `.claude-plugin/plugin.json` válido
- Verifica permisos: `chmod -R 755 ~/.claude/plugins/`

---

## 🧪 Test rápido (paso 3)

Abre una nueva conversación Claude Code y prueba estos triggers:

| Escribe esto | Debería activarse |
|---|---|
| "Necesito un MVP de SaaS para freelancers" | `mvp-blueprint` |
| "Hazme una landing para captar leads" | `landing-page-pro` |
| "Quiero un pitch deck para inversores" | `pitch-deck-master` |
| "Help me build an AI agent with RAG" | `ai-agent-builder` |
| "Investiga a mi cliente ideal" | `customer-voice` |

Si la skill se activa correctamente, verás que Claude empieza a aplicar el framework documentado en su `SKILL.md`.

---

## 📦 Empaquetar para distribución

Cuando estés listo para vender / compartir:

### Opción A — ZIP por skill
```bash
cd ~/.claude/plugins/
for plugin in */; do
  zip -r "../12-skills-pro/${plugin%/}.zip" "$plugin"
done
```

12 archivos `.zip`, cada uno instalable individualmente.

### Opción B — ZIP del bundle completo
```bash
cd ~/.claude/plugins/
zip -r ../12-skills-pro-bundle.zip \
  ai-agent-builder automation-forge brand-identity-lab \
  customer-voice funnel-copy-architect landing-page-pro \
  mvp-blueprint pitch-deck-master saas-starter-kit \
  seo-content-machine ship-it viral-growth-lab
```

Un solo `.zip` con todo.

### Opción C — Git repo (recomendado para PROD)
1. Crea repo privado en GitHub: `jorgeaguirre/12-skills-pro`
2. Copia el contenido:
   ```bash
   cp -r ~/.claude/plugins/* /path/to/repo/
   cd /path/to/repo/
   git init
   git add .
   git commit -m "Initial: 12 plugins"
   git remote add origin git@github.com:jorgeaguirre/12-skills-pro.git
   git push -u origin main
   ```
3. Para distribuir: customer ejecuta `git clone` + `cp -r` o usa un instalador (próximo paso)

---

## 🚀 Instalador automático (para customers)

Crea `install.sh` que customers ejecutan:

```bash
#!/bin/bash
set -e

CLAUDE_DIR="$HOME/.claude/plugins"
REPO_URL="https://github.com/jorgeaguirre/12-skills-pro.git"

echo "📦 Installing 12-Skills Pro..."

if [ ! -d "$CLAUDE_DIR" ]; then
  mkdir -p "$CLAUDE_DIR"
fi

# Clone temp
TEMP_DIR=$(mktemp -d)
git clone "$REPO_URL" "$TEMP_DIR"

# Copy each plugin
for plugin in ai-agent-builder automation-forge brand-identity-lab \
              customer-voice funnel-copy-architect landing-page-pro \
              mvp-blueprint pitch-deck-master saas-starter-kit \
              seo-content-machine ship-it viral-growth-lab; do
  echo "  → $plugin"
  cp -r "$TEMP_DIR/$plugin" "$CLAUDE_DIR/"
done

rm -rf "$TEMP_DIR"

echo ""
echo "✅ 12-Skills Pro installed!"
echo ""
echo "Next steps:"
echo "1. Restart Claude Code completely"
echo "2. Open a new conversation"
echo "3. Type '/plugins' to verify all 12 are active"
echo "4. Try: 'Help me build an MVP for [your idea]'"
```

Customer ejecuta: `curl -sSL https://12skills.pro/install.sh | bash`

---

## 🔐 Para versión comercial (con auth)

Cuando vendas, los customers deben **autenticarse** antes de descargar. Flujo:

1. Customer paga en Gumroad/Stripe → recibe email con token único
2. Va a `12skills.pro/download`, introduce email + token
3. Tu backend valida → genera URL temporal de descarga (10 min TTL)
4. ZIP descargable solo a esa URL
5. Customer ejecuta installer

Implementación: usa el plugin **`saas-starter-kit`** para construir esto.

---

## 🆘 Troubleshooting

### Plugin no aparece tras reiniciar
- ¿`.claude-plugin/plugin.json` existe en cada plugin?
- ¿Permisos correctos? `chmod -R 755 ~/.claude/plugins/`
- ¿Cerraste Claude Code COMPLETAMENTE? (no solo X — verifica con Activity Monitor / Task Manager)

### Skill no se activa con un trigger
- Verifica el campo `description` en el frontmatter del `SKILL.md`
- Los triggers están en la descripción separados por comillas. Si tu prompt no contiene ninguno, la skill puede no activarse
- Solución: incluye en tu prompt una palabra clara del dominio (ej: "agente IA", "landing", "MVP")

### Script de plugin falla al ejecutar
- Los scripts requieren `tsx` y deps específicas (Anthropic SDK, Supabase, etc.)
- Instala: `npm install` en el directorio del script
- Lee el header del script para deps específicas

---

## 📋 Checklist de calidad

Antes de distribuir comercialmente, verifica:

- [ ] Los 12 plugins tienen `plugin.json` válido
- [ ] Cada `SKILL.md` tiene description bilingüe completa
- [ ] Cada plugin tiene al menos 1 reference, 1 template, 1 script
- [ ] LICENSE incluido en cada plugin
- [ ] README en cada plugin
- [ ] Testado en máquina Windows limpia
- [ ] Testado en máquina Mac limpia
- [ ] Documentación de instalación clara
- [ ] Email de welcome post-compra preparado
- [ ] Discord/comunidad creado
