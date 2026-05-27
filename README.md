# 12-Skills Pro

> El stack completo para construir, lanzar y crecer un negocio digital — como 12 skills profesionales de Claude Code instalables individualmente o como pack.
>
> The complete stack to build, launch and grow a digital business — as 12 professional Claude Code skills installable individually or as a bundle.

By **Jorge Aguirre** · 2026 · Commercial license

---

## 🎯 El problema que resuelve

🇪🇸 Cuando emprendes solo o en equipo pequeño, necesitas **competencias profesionales** en 12 áreas críticas. Contratar a un experto en cada área cuesta $5k-$15k al mes. Aprender cada disciplina desde cero te lleva meses. Y los cursos online dan teoría, no entregables.

**12-Skills Pro** mete los 12 expertos dentro de tu Claude Code: cada skill activa un especialista que pregunta lo correcto, aplica frameworks probados, y entrega artefactos listos para usar.

🇬🇧 When you build solo or in a small team, you need **professional skills** in 12 critical areas. Hiring an expert in each costs $5k-$15k/month. Learning each discipline from scratch takes months. Online courses give theory, not deliverables.

**12-Skills Pro** puts the 12 experts inside your Claude Code: each skill activates a specialist that asks the right questions, applies proven frameworks, and delivers usable artifacts.

---

## 📦 Las 12 skills

| # | Skill | Lo que hace | Triggers |
|---|---|---|---|
| 1 | **ai-agent-builder** | Construye agentes IA producción (tool use, RAG, memoria, guardrails, evals, deploy) | "crear agente IA", "chatbot inteligente", "RAG", "Claude con tools" |
| 2 | **automation-forge** | Automatizaciones en n8n / Make / Zapier / código (ROI, idempotency, error handling) | "automatizar X", "conectar [A] con [B]", "n8n", "Zapier", "webhook" |
| 3 | **brand-identity-lab** | Identidad de marca completa (posicionamiento, naming, tono, paleta WCAG, tokens) | "branding", "identidad visual", "naming", "tono de voz", "design tokens" |
| 4 | **customer-voice** | Investigación de cliente (Mom Test, JTBD, personas data-driven, review mining) | "investigar cliente", "buyer persona", "JTBD", "validar idea", "entrevistas" |
| 5 | **funnel-copy-architect** | Embudos de venta con copywriting (AIDA, PAS, StoryBrand, BAB) | "funnel de ventas", "sales page", "VSL", "email sequence", "copywriting" |
| 6 | **landing-page-pro** | Landing pages alta conversión (HTML+Tailwind, CRO, mobile-first) | "landing page", "página de captación", "validar idea" |
| 7 | **mvp-blueprint** | MVP en 7 días (Moscow brutal, stack, scaffolding, roadmap día a día) | "MVP", "validar idea", "lanzar rápido", "alcance mínimo viable" |
| 8 | **pitch-deck-master** | Pitch decks estilo YC/Sequoia (11 slides, narrativa, red flags VC) | "pitch deck", "presentación inversores", "levantar capital", "demo day" |
| 9 | **saas-starter-kit** | SaaS funcional (Next.js + Supabase + Stripe + Resend + Vercel) | "SaaS", "app con login y pagos", "subscription", "boilerplate" |
| 10 | **seo-content-machine** | Contenido SEO (clusters, briefs, schema, calendario editorial) | "SEO content", "blog post", "rankear Google", "topic cluster", "pillar" |
| 11 | **ship-it** | Deploy a producción (dominio, SSL, CI/CD, monitoring, legales, launch) | "deploy", "subir a producción", "lanzar", "Vercel", "DNS" |
| 12 | **viral-growth-lab** | Loops de crecimiento (7 loops, K-factor, north star, ICE experiments) | "growth", "viral", "referrals", "PLG", "retention", "north star" |

Todas **bilingües ES + EN**. Todas con **scripts ejecutables**, **referencias profundas**, **templates listos para copiar** y **checklists pre-producción**.

---

## 🚀 Instalación

### Opción 1 — Ya están instaladas
Si has llegado aquí desde Claude Code de Jorge, ya están en `~/.claude/plugins/`. Solo reinicia Claude Code y empieza a usarlas.

### Opción 2 — Instalar manualmente
```bash
# Clone or download
git clone https://github.com/jorgeaguirre/12-skills-pro.git

# Copia cada plugin a tu Claude
cp -r 12-skills-pro/* ~/.claude/plugins/

# Reinicia Claude Code
```

### Opción 3 — Marketplace (próximamente)
Cuando el marketplace de plugins esté activo:
```bash
/plugin install 12-skills-pro
```

---

## 🧪 Cómo usar

Cada skill se activa automáticamente cuando hablas de su tema. Ejemplos reales:

**"Quiero validar una idea de SaaS para freelancers"** → activa `mvp-blueprint` + `customer-voice`

**"Necesito una landing para captar leads de un curso de IA"** → activa `landing-page-pro` + `funnel-copy-architect`

**"Llevo 2 meses con mi app y quiero más usuarios"** → activa `viral-growth-lab` + `seo-content-machine`

**"Estoy lista para subir mi MVP a producción"** → activa `ship-it`

**"Estoy preparando ronda pre-seed"** → activa `pitch-deck-master`

Las skills colaboran entre sí. Una conversación natural activa las relevantes.

---

## 📚 Estructura de cada plugin

```
plugin-name/
├── .claude-plugin/
│   └── plugin.json             # Manifest
├── skills/
│   └── plugin-name/
│       ├── SKILL.md            # Bilingüe ES+EN, entry point
│       ├── references/         # Deep dives (markdown)
│       ├── scripts/            # TypeScript/Python ejecutable
│       ├── templates/          # HTML, SQL, MD, JSON listos
│       └── assets/             # Datasets, ejemplos
├── README.md
└── LICENSE
```

---

## 💰 Roadmap a producto comercial

Ver [`COMMERCIALIZATION.md`](./COMMERCIALIZATION.md) para el plan completo: modelo de negocio, pricing, canales de distribución y go-to-market.

### TL;DR del plan
1. **Mes 1**: Lanzar como bundle vendible en Gumroad/LemonSqueezy ($297 lifetime / $97 single skill)
2. **Mes 2**: Marketplace Claude oficial cuando abra
3. **Mes 3**: Plataforma propia (12skills.pro) con auth + onboarding + skill-of-the-month subscription ($29/mo)
4. **Mes 6**: Enterprise (white-label para agencias) + cohort-based community ($497/persona/cohorte)

---

## 📞 Contacto

**Jorge Aguirre** · Aguirre_coslada@hotmail.com

Para:
- Licencias comerciales / volume
- Personalización para tu empresa
- Partnerships
- Bug reports / feature requests

---

## 📄 License

Commercial — ver [`LICENSE`](./LICENSE) en cualquier plugin.

> Permitido: uso personal y comercial dentro de tus proyectos.
> No permitido: redistribución, reventa, eliminar atribución.
