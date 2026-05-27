# Test Guide — Verifica que tus 12 skills funcionan

> Health check: **✅ 48/48 (100%)**. Todo está correctamente instalado.
> Esta guía te lleva paso a paso a probar que funciona en Claude Code.

---

## 📋 Lo que vas a hacer (15 min)

1. Cerrar Claude Code completamente (1 min)
2. Reiniciar Claude Code (30 seg)
3. Verificar marketplace + plugins en menú (2 min)
4. Probar 3 slash commands (5 min)
5. Probar 2 triggers naturales (5 min)
6. Verificar lectura de archivos de soporte (3 min)

---

## 1️⃣ Cerrar Claude Code COMPLETAMENTE

### En Windows
1. Si tienes Claude Code abierto, ciérralo con la X de la ventana
2. **CRÍTICO**: Mira en la **bandeja del sistema** (esquina inferior derecha, junto al reloj). Si ves el icono de Claude, click derecho → **Quit** / **Exit**
3. Para asegurarte: Abre **Task Manager** (`Ctrl+Shift+Esc`)
4. Pestaña "Processes" → busca cualquier proceso con "Claude" en el nombre
5. Click derecho en cada uno → **End task**

> ⚠️ **Importante**: Si no fuerzas el cierre, Claude Code mantiene la sesión en memoria y NO recargará los plugins.

---

## 2️⃣ Reiniciar Claude Code

Abre Claude Code desde el menú de inicio.

Cuando arranque, **abre una conversación NUEVA** (no continúes una sesión vieja).

---

## 3️⃣ Verificar marketplace en menú

### Comando A: `/plugin marketplace`
Escribe en el chat:
```
/plugin marketplace
```

**Lo que deberías ver:**
```
Marketplaces:
  • 12-skills-pro (local)
    Source: C:\Users\Aguir\.claude\plugins
    12 plugins available
```

### Comando B: `/plugin`
Escribe:
```
/plugin
```

**Lo que deberías ver:**
```
Installed plugins:
  ✓ ai-agent-builder@12-skills-pro
  ✓ automation-forge@12-skills-pro
  ✓ brand-identity-lab@12-skills-pro
  ✓ customer-voice@12-skills-pro
  ✓ funnel-copy-architect@12-skills-pro
  ✓ landing-page-pro@12-skills-pro
  ✓ mvp-blueprint@12-skills-pro
  ✓ pitch-deck-master@12-skills-pro
  ✓ saas-starter-kit@12-skills-pro
  ✓ seo-content-machine@12-skills-pro
  ✓ ship-it@12-skills-pro
  ✓ viral-growth-lab@12-skills-pro
```

> Si el comando no existe, prueba: `/plugins`, `/marketplace`, `/help` (para ver comandos disponibles).

---

## 4️⃣ Probar slash commands

### Test 1 — `/mvp`
Escribe:
```
/mvp
```

**Esperado**: Claude debería responder activando el plugin `mvp-blueprint` y empezando por el **Interrogatorio de scope** (las 5 preguntas: hipótesis, métrica de éxito, deadline, "ya tengo", test de la camarera).

### Test 2 — `/landing`
```
/landing
```

**Esperado**: Claude empieza por las **5 preguntas de descubrimiento** de landing pages (producto, cliente ideal, transformación, CTA, tono).

### Test 3 — `/pitch` o `/deck`
```
/deck
```

**Esperado**: Claude pregunta primero **email deck vs live deck**, stage, monto, tracción, antes de empezar a construir slides.

---

## 5️⃣ Probar triggers naturales

Las skills también se activan SIN comando, solo con lenguaje natural. Esto es lo más impresionante.

### Test 4 — Trigger MVP en español
Abre conversación NUEVA y escribe:
```
Tengo una idea para un SaaS que ayude a coaches a vender cursos con IA personalizada para cada alumno. Quiero validarlo rápido. ¿Por dónde empiezo?
```

**Esperado**: Claude activa **`mvp-blueprint`** + posiblemente `customer-voice`, y responde con estructura clara: Fase 1 → Interrogatorio de scope, Moscow brutal, stack recomendado, roadmap 7 días.

🚫 **Mala respuesta** (skill NO se activó): Claude da una respuesta genérica con 10 consejos sueltos sin estructura.

### Test 5 — Trigger AI agent en inglés
```
I want to build an AI agent for customer support of my email marketing SaaS. It needs to handle billing questions, escalate to human, and remember user preferences. Where do I start?
```

**Esperado**: Claude activa **`ai-agent-builder`** y empieza por la Fase 1 (Definición), preguntando: problema específico, persona, tools necesarias, knowledge base, memoria, métricas de éxito, fallbacks, latencia, coste, modo de fallo.

---

## 6️⃣ Verificar archivos de soporte

Las skills tienen archivos como `references/`, `scripts/`, `templates/`. Claude puede leerlos a demanda.

### Test 6
En la conversación de la skill `mvp-blueprint` que tengas abierta, escribe:
```
Léeme el deep dive del framework Moscow brutal
```

**Esperado**: Claude lee `references/01-moscow-brutal.md` y te muestra/resume su contenido.

### Test 7 — Templates
En conversación con `saas-starter-kit`:
```
Dame el schema SQL completo de saas-starter-kit
```

**Esperado**: Claude lee `templates/schema.sql` y te lo muestra con explicación.

---

## 🆘 Troubleshooting

### "Los comandos slash no existen"
- Prueba `/help` para ver qué comandos están disponibles en tu versión de Claude Code
- Si tu versión es antigua, actualízala: en Claude Code, busca actualizaciones

### "Las skills no se activan con triggers naturales"
- Asegúrate de que abriste **conversación NUEVA**, no continuaste una vieja
- Verifica que el trigger contiene palabras clave del skill (ej: "MVP", "landing", "pitch")
- En conversación nueva, escribe explícitamente: "Usa la skill `mvp-blueprint` para ayudarme con..."

### "Claude responde genérico sin aplicar el framework"
- Probable que la skill NO se cargó al arranque
- Vuelve al paso 1 y fuerza cierre completo de Claude Code
- Re-ejecuta `health-check.ps1` para confirmar que la config sigue OK

### "Quiero ver físicamente los archivos"
- Explorador Windows: `C:\Users\Aguir\.claude\skills\mvp-blueprint\SKILL.md`
- Abre con cualquier editor de texto (Notepad, VSCode, etc.)

### "Necesito desactivar una skill"
Edita `C:\Users\Aguir\.claude\settings.json` y cambia `true` a `false` en `enabledPlugins`:
```json
"mvp-blueprint@12-skills-pro": false
```

---

## ✅ Checklist final

Marca lo que funciona:

- [ ] Claude Code reiniciado completamente
- [ ] `/plugin marketplace` muestra `12-skills-pro`
- [ ] `/plugin` lista los 12 plugins habilitados
- [ ] `/mvp` activa la skill MVP Blueprint
- [ ] `/landing` activa la skill Landing Page Pro
- [ ] `/deck` activa la skill Pitch Deck Master
- [ ] Trigger natural "Tengo una idea SaaS..." activa `mvp-blueprint`
- [ ] Claude lee archivos de `references/` cuando se le pide
- [ ] Claude lee archivos de `templates/` cuando se le pide

Si **todos** los checks pasan → ¡estás listo para vender!
Si **algunos** fallan → vuelve aquí con los detalles y te ayudo a debugear.

---

## 🎯 Siguiente paso recomendado

Una vez validado que las 12 skills funcionan:
1. **Marketing kit**: Twitter thread, LinkedIn post, email outreach, screenshots
2. **Stripe Payment Links**: configurar 3 productos para empezar a vender
3. **Demo videos**: 60-90s por skill (puedes grabar con Loom mientras pruebas)

— Jorge
