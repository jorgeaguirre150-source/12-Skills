# 12-Skills Pro · Website (Demo)

> Web comercial completa lista para revisar localmente. Cuando quieras lanzar a producción real, sigue las secciones "Deploy" y "Conectar Stripe" más abajo.

---

## 📂 Archivos

```
website/
├── index.html       ← Landing comercial (pricing, FAQ, waitlist modal)
├── dashboard.html   ← Área de miembros post-compra (mock)
├── thanks.html      ← Página de gracias post-pago
└── README.md        ← Esta guía
```

## 🎬 Cómo verla AHORA (modo demo)

### Opción 1 — Doble click
1. Abre `C:\Users\Aguir\Desktop\Jorge\SKILLS\12-skills-pro-package\website\index.html` con doble click
2. Se abre en tu navegador
3. Navega: landing → modal "Reservar acceso" → al confirmar te lleva al dashboard mock

### Opción 2 — Servidor local (mejor)
```powershell
cd "C:\Users\Aguir\Desktop\Jorge\SKILLS\12-skills-pro-package\website"
npx serve .
# Abre http://localhost:3000
```

### Opción 3 — Live preview
Si tienes VSCode: instala extensión "Live Server" → click derecho en `index.html` → "Open with Live Server"

## 🧪 Qué probar en la demo

- ✅ Click en "Reservar acceso" → abre modal waitlist
- ✅ Rellenar email + "Reservar" → muestra confirmación + link al dashboard
- ✅ El email entra en `localStorage` (puedes verlo con DevTools → Application → Local Storage)
- ✅ Navegar al dashboard → filtros por categoría, búsqueda, modal de detalle
- ✅ Click en "Copiar prompt" en cualquier skill → copia al clipboard
- ✅ Visitar `thanks.html` directamente → ve la página de éxito con confetti

---

## 🚀 PASAR A PRODUCCIÓN (cuando estés listo)

Sigue estos 5 pasos en orden. Tiempo total: ~2-3 horas.

### Paso 1 — Comprar dominio (5 min, $10-15)

Opciones recomendadas:
- **Porkbun** ([porkbun.com](https://porkbun.com)) — barato, buena UI
- **Cloudflare Registrar** ([cloudflare.com](https://cloudflare.com)) — precio coste + DNS gratis

Dominios sugeridos (verifica disponibilidad):
- `12skills.pro` (recomendado)
- `12skills.ai`
- `get12skills.com`
- `claude12skills.com`

### Paso 2 — Deploy en Vercel (10 min, gratis)

```bash
# Instala Vercel CLI
npm i -g vercel

# Desde la carpeta website/
cd website/

# Deploy preview
vercel

# Deploy a producción
vercel --prod
```

Te dará una URL tipo `https://12-skills-pro.vercel.app`.

**Conectar tu dominio** (en Vercel dashboard → Settings → Domains → Add):
- Añade `12skills.pro`
- Vercel te dice qué DNS records añadir:
  - `A` record: `@` → `76.76.21.21`
  - `CNAME`: `www` → `cname.vercel-dns.com`
- Espera 5-30 min para propagación
- SSL automático

### Paso 3 — Crear Stripe Payment Links (15 min, gratis)

1. Crea cuenta en [stripe.com](https://stripe.com) (modo test primero)
2. Dashboard → **Products** → "Add product":

#### Producto 1: Single Skill
- Name: `12-Skills Pro · Single Skill`
- Price: `$97 USD` · One-time
- Description: "1 skill a elegir + bilingüe ES/EN + updates 12 meses"

#### Producto 2: 12-Skills Pro Bundle ⭐
- Name: `12-Skills Pro · Bundle Completo`
- Price: `$297 USD` · One-time
- Description: "Las 12 skills + comunidad Discord + updates lifetime"
- En el producto → "Payment links" → "Create payment link"
- After payment: redirect a `https://12skills.pro/thanks.html?order={CHECKOUT_SESSION_ID}`
- Collect: email (obligatorio)

#### Producto 3: Founders Pack
- Name: `12-Skills Pro · Founders Pack`
- Price: `$497 USD` · One-time
- Description: "Bundle + 1h call 1-a-1 con Jorge"

**Después de crear cada Payment Link**, copia la URL (ej: `https://buy.stripe.com/xxxxx`) y reemplaza en `index.html`:

Busca todos los `onclick="openWaitlist()"` en los botones de pricing y cámbialos por:
```html
<a href="https://buy.stripe.com/TU_PAYMENT_LINK" class="...">Comprar bundle</a>
```

### Paso 4 — Configurar email transaccional (20 min, gratis)

**Opción rápida (sin servidor):**
1. Crea cuenta en [Zapier.com](https://zapier.com) (free tier)
2. Crea Zap: Stripe "New Successful Payment" → Gmail/Resend "Send Email"
3. Template del email:
```
Subject: 🎉 ¡Bienvenido a 12-Skills Pro!

Hola {{first_name}},

¡Gracias por tu compra! Aquí tienes todo:

📥 Descarga el ZIP: [LINK_GOOGLE_DRIVE_O_S3]
📖 Guía de instalación: https://12skills.pro/dashboard.html
💬 Discord: [DISCORD_INVITE]

Cualquier duda, responde a este email.

Jorge Aguirre
```

**Opción pro (con backend):**
- Usa el plugin `saas-starter-kit` para construir Next.js + Resend + Supabase
- Webhook Stripe → Crea cuenta Supabase → Envía email con link único de descarga

### Paso 5 — Hosting del ZIP (10 min)

Necesitas alojar el `.zip` de 5-10MB con los 12 plugins:

**Opción gratis: Google Drive**
1. Crea ZIP de la carpeta `~/.claude/plugins/`:
   ```bash
   cd ~/.claude
   zip -r 12-skills-pro-v1.zip plugins/
   ```
2. Sube a Google Drive
3. Compartir → "Cualquier persona con el enlace"
4. Copia link de descarga directa

**Opción pro: Cloudflare R2 / Vercel Blob / S3**
- Más rápido + tracking de descargas
- $0-5/mes según volumen
- Requiere setup técnico

### Paso 6 — Analytics + métricas (5 min)

Añade al `<head>` de cada HTML (descomenta en el código):
```html
<!-- Plausible (privacy-first) -->
<script defer data-domain="12skills.pro" src="https://plausible.io/js/script.js"></script>

<!-- O Google Analytics -->
<script async src="https://www.googletagmanager.com/gtag/js?id=G-XXXXXXXXXX"></script>
```

---

## 📊 Métricas a vigilar tras lanzar

Semana 1:
- **Visitas a la landing** (Plausible)
- **Click en "Reservar/Comprar"** (event tracking)
- **Conversión visit → email** (objetivo 15-25%)
- **Conversión email → buyer** (objetivo 3-8% en lanzamiento)

Si **<10% visit → email**: hero/copy falla
Si **<2% email → buyer**: pricing o garantía no convencen

---

## ✏️ Personalización

### Cambiar pricing
Edita `index.html` líneas en la sección `<!-- ─── PRICING ───`. Hay 3 tarjetas con precios `$97`, `$297`, `$497`. Cámbialos al valor que quieras.

### Cambiar idioma
La landing está en español. Para versión inglés:
1. Duplica `index.html` como `en.html`
2. Traduce el contenido
3. Añade selector de idioma en el nav

### Añadir testimoniales reales
Tras conseguir tus primeros 5-10 clientes:
1. Pídeles testimonio con foto + resultado medible
2. Añade una sección `<!-- TESTIMONIALS -->` entre "How it works" y "Pricing"
3. Plantilla en `funnel-copy-architect/templates/sales-page-skeleton.md`

### Cambiar el waitlist a producción
El waitlist actual guarda en `localStorage` (demo). Para producción:

1. **Opción simple — Formspree**:
   - Crea cuenta en [formspree.io](https://formspree.io)
   - Sustituye el `submitWaitlist()` por:
   ```javascript
   fetch('https://formspree.io/f/TU_ID', {
     method: 'POST',
     body: new FormData(form)
   });
   ```

2. **Opción pro — Supabase**:
   - Crea tabla `waitlist` en Supabase
   - Insert via REST API o Supabase JS client
   - Te permite segmentar emails después y mandar broadcast

3. **Opción todo-en-uno — ConvertKit / Beehiiv**:
   - Mejor para gestionar campañas de email
   - Tienen formularios embebibles

---

## 🎨 Brand assets recomendados (cuando lances)

- [ ] **OG image** 1200x630 px (`og.png`) con título + visual
- [ ] **Favicon** SVG con el "12" del logo
- [ ] **Demo video** 60-90s mostrando una skill en acción
- [ ] **Screenshots** del dashboard, modal, y triggers funcionando en Claude
- [ ] **Logo** PNG + SVG (variantes light/dark)

---

## ✅ Checklist pre-lanzamiento público

### Tecnológico
- [ ] Dominio comprado y conectado
- [ ] Deploy en Vercel funcionando
- [ ] SSL activo (verde en navegador)
- [ ] OG image se renderiza correctamente (test en [opengraph.dev](https://www.opengraph.xyz))
- [ ] Mobile responsive verificado (iPhone + Android real)
- [ ] Lighthouse score >85

### Pagos
- [ ] Stripe Payment Links en LIVE mode (no test)
- [ ] Email automatizado tras compra (Zapier o backend)
- [ ] ZIP hospedado y link único funcionando
- [ ] Testado con tarjeta real (no solo 4242)
- [ ] Refund manual probado desde Stripe dashboard

### Legal
- [ ] Términos y Condiciones publicados
- [ ] Política de Privacidad publicada
- [ ] Política de Cookies (si tracking con cookies)
- [ ] EU VAT configurado en Stripe (si vendes a EU)

### Marketing
- [ ] Email a 100 personas warm de tu network
- [ ] Twitter thread preparado
- [ ] LinkedIn post personal (no de página)
- [ ] Product Hunt programado (martes-jueves 00:01 PT)
- [ ] Hacker News title preparado

### Soporte
- [ ] Email `support@12skills.pro` redirigido a tu inbox principal
- [ ] Plantillas de respuesta para bugs/preguntas comunes
- [ ] Discord creado con canales: #general, #help, #showcase, #feature-requests

---

## 🎯 Conexión con los plugins

Recuerda: usa **el plugin `saas-starter-kit`** dentro de Claude Code para construir la versión "pro" de esta web (con auth + dashboard real + área de descargas dinámicas). Es exactamente lo que dicho plugin enseña.

Comando: `/saas` después de reiniciar Claude Code.

---

## 📞 Dudas

Si te bloqueas en cualquier paso:
- Email: Aguirre_coslada@hotmail.com
- Pregunta directamente a Claude Code con el plugin `ship-it` activo (te guía deploy completo)

¡A vender!

— Jorge
