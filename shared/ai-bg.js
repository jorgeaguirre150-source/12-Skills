/**
 * AI Neural Network Background · v2 Pro
 *
 * Características pro:
 * - Sistema de nodos hub + partículas secundarias (jerarquía visual)
 * - Reactividad inteligente:
 *   · Detecta velocidad del cursor → más actividad si te mueves rápido
 *   · Detecta idle (3s sin movimiento) → modo "respiración" zen
 *   · Click → onda expansiva ripple
 *   · Scroll → parallax sutil
 * - Paleta desaturada (sage profesional, no juguetón)
 * - Performance optimizada (FPS limit + spatial culling)
 *
 * Usage:
 *   <canvas data-ai-bg></canvas>
 *   <script src="../shared/ai-bg.js"></script>
 */

class AIBackground {
  constructor(canvas, options = {}) {
    this.canvas = canvas;
    this.ctx = canvas.getContext('2d', { alpha: true });

    this.config = {
      // Densidad y tamaño
      density: options.density || 18000,        // 1 partícula por X px² (más bajo = más denso)
      hubCount: options.hubCount || 6,          // nº de nodos "hub" grandes
      maxDistance: options.maxDistance || 130,
      hubMaxDistance: options.hubMaxDistance || 220,

      // Movimiento
      baseSpeed: options.baseSpeed || 0.15,
      idleSpeed: options.idleSpeed || 0.08,     // velocidad cuando idle

      // Reactividad
      mouseRadius: options.mouseRadius || 180,
      mouseRepelForce: options.mouseRepelForce || 0.8,
      idleThreshold: options.idleThreshold || 3000,  // ms para considerar idle
      cursorVelocityMax: 5,                     // px/frame max para mapping

      // Visual (paleta desaturada profesional)
      colors: {
        particle: 'rgba(138, 155, 138, 0.45)',         // sage desaturado
        hub: 'rgba(154, 178, 154, 0.85)',              // sage hub más visible
        hubGlow: 'rgba(154, 178, 154, 0.15)',
        line: '138, 155, 138',                          // RGB para alpha dinámico
        lineHub: '154, 178, 154',
        cursor: '184, 168, 138',                        // beige polvo
        ripple: 'rgba(154, 178, 154, ',                 // se completa
      },

      particleSize: [0.8, 1.6],                 // tamaño partículas pequeño
      hubSize: [2.5, 3.5],                      // tamaño hubs
    };

    this.particles = [];
    this.hubs = [];
    this.ripples = [];
    this.mouse = { x: null, y: null, vx: 0, vy: 0, lastX: null, lastY: null, speed: 0 };
    this.scroll = { y: window.scrollY, lastY: window.scrollY, delta: 0 };
    this.lastMouseMove = Date.now();
    this.isIdle = false;
    this.idleFactor = 1;            // 1 = activo, 0 = idle profundo
    this.dpr = Math.min(window.devicePixelRatio || 1, 2);
    this.frameCount = 0;
    this.lastFrameTime = 0;
    this.targetFPS = 60;

    this.init();
  }

  init() {
    this.resize();
    this.createParticles();
    this.bindEvents();
    this.animate();
  }

  resize() {
    const rect = this.canvas.getBoundingClientRect();
    this.width = rect.width;
    this.height = rect.height;
    this.canvas.width = rect.width * this.dpr;
    this.canvas.height = rect.height * this.dpr;
    this.canvas.style.width = `${rect.width}px`;
    this.canvas.style.height = `${rect.height}px`;
    this.ctx.scale(this.dpr, this.dpr);
  }

  createParticles() {
    this.particles = [];
    this.hubs = [];

    // HUBS — pocos pero importantes
    for (let i = 0; i < this.config.hubCount; i++) {
      this.hubs.push({
        x: Math.random() * this.width,
        y: Math.random() * this.height,
        vx: (Math.random() - 0.5) * this.config.baseSpeed * 0.6,
        vy: (Math.random() - 0.5) * this.config.baseSpeed * 0.6,
        size: Math.random() * (this.config.hubSize[1] - this.config.hubSize[0]) + this.config.hubSize[0],
        pulse: Math.random() * Math.PI * 2,
        pulseSpeed: 0.008 + Math.random() * 0.004,
        isHub: true,
      });
    }

    // Partículas secundarias
    const count = Math.min(
      150,
      Math.max(40, Math.floor((this.width * this.height) / this.config.density))
    );
    for (let i = 0; i < count; i++) {
      this.particles.push({
        x: Math.random() * this.width,
        y: Math.random() * this.height,
        vx: (Math.random() - 0.5) * this.config.baseSpeed,
        vy: (Math.random() - 0.5) * this.config.baseSpeed,
        size: Math.random() * (this.config.particleSize[1] - this.config.particleSize[0]) + this.config.particleSize[0],
        pulse: Math.random() * Math.PI * 2,
        pulseSpeed: 0.012 + Math.random() * 0.008,
        isHub: false,
      });
    }
  }

  bindEvents() {
    window.addEventListener('resize', () => {
      this.resize();
      this.createParticles();
    });

    // Cursor tracking con velocidad
    const parent = this.canvas.parentElement;
    parent.addEventListener('mousemove', (e) => {
      const rect = this.canvas.getBoundingClientRect();
      const newX = e.clientX - rect.left;
      const newY = e.clientY - rect.top;

      if (this.mouse.lastX !== null) {
        this.mouse.vx = newX - this.mouse.lastX;
        this.mouse.vy = newY - this.mouse.lastY;
        this.mouse.speed = Math.sqrt(this.mouse.vx ** 2 + this.mouse.vy ** 2);
      }

      this.mouse.lastX = newX;
      this.mouse.lastY = newY;
      this.mouse.x = newX;
      this.mouse.y = newY;
      this.lastMouseMove = Date.now();
      this.isIdle = false;
    });

    parent.addEventListener('mouseleave', () => {
      this.mouse.x = null;
      this.mouse.y = null;
      this.mouse.speed = 0;
    });

    // Click → ripple expansive
    parent.addEventListener('click', (e) => {
      const rect = this.canvas.getBoundingClientRect();
      this.ripples.push({
        x: e.clientX - rect.left,
        y: e.clientY - rect.top,
        radius: 0,
        maxRadius: 300,
        alpha: 0.6,
        speed: 4,
      });
    });

    // Scroll parallax sutil
    window.addEventListener('scroll', () => {
      this.scroll.lastY = this.scroll.y;
      this.scroll.y = window.scrollY;
      this.scroll.delta = this.scroll.y - this.scroll.lastY;
    }, { passive: true });
  }

  // Suaviza el factor idle: de 1 (activo) a 0 (idle profundo)
  updateIdleState() {
    const sinceMove = Date.now() - this.lastMouseMove;
    if (sinceMove > this.config.idleThreshold) {
      this.isIdle = true;
      this.idleFactor = Math.max(0.25, this.idleFactor - 0.005);
    } else {
      this.idleFactor = Math.min(1, this.idleFactor + 0.02);
    }

    // Decay de velocidad del cursor cuando no se mueve
    this.mouse.speed *= 0.92;
  }

  updateParticles() {
    const speedMul = this.idleFactor;       // ralentiza cuando idle
    const all = [...this.hubs, ...this.particles];

    all.forEach((p) => {
      // Movimiento base
      p.x += p.vx * speedMul;
      p.y += p.vy * speedMul;

      // Drift sutil con scroll (parallax)
      if (Math.abs(this.scroll.delta) > 1) {
        p.y -= this.scroll.delta * 0.03 * (p.isHub ? 0.5 : 1);
      }

      // Wrap suave en bordes
      if (p.x < -10) p.x = this.width + 10;
      if (p.x > this.width + 10) p.x = -10;
      if (p.y < -10) p.y = this.height + 10;
      if (p.y > this.height + 10) p.y = -10;

      // Mouse interaction: repele suavemente
      if (this.mouse.x !== null) {
        const dx = p.x - this.mouse.x;
        const dy = p.y - this.mouse.y;
        const dist = Math.sqrt(dx * dx + dy * dy);
        if (dist < this.config.mouseRadius && dist > 0) {
          const force = Math.pow(1 - dist / this.config.mouseRadius, 2);
          // Cuando el cursor es rápido, la repulsión es más fuerte
          const speedBoost = 1 + (this.mouse.speed / this.config.cursorVelocityMax) * 0.5;
          p.x += (dx / dist) * force * this.config.mouseRepelForce * speedBoost;
          p.y += (dy / dist) * force * this.config.mouseRepelForce * speedBoost;
        }
      }

      // Actualizar pulso (en idle late más lento = "respiración")
      p.pulse += p.pulseSpeed * (this.isIdle ? 0.4 : 1);
    });

    // Decay scroll delta
    this.scroll.delta *= 0.85;
  }

  drawConnections() {
    const { maxDistance, hubMaxDistance } = this.config;
    const all = [...this.hubs, ...this.particles];

    // Particle-to-particle
    for (let i = 0; i < all.length; i++) {
      const p1 = all[i];
      const limit = p1.isHub ? hubMaxDistance : maxDistance;

      for (let j = i + 1; j < all.length; j++) {
        const p2 = all[j];
        const dx = p1.x - p2.x;
        const dy = p1.y - p2.y;
        const distSq = dx * dx + dy * dy;

        if (distSq > limit * limit) continue;

        const dist = Math.sqrt(distSq);
        const alpha = Math.pow(1 - dist / limit, 1.5) * 0.45;

        const isHubConn = p1.isHub || p2.isHub;
        const color = isHubConn ? this.config.colors.lineHub : this.config.colors.line;

        this.ctx.strokeStyle = `rgba(${color}, ${alpha})`;
        this.ctx.lineWidth = isHubConn ? 0.7 : 0.4;
        this.ctx.beginPath();
        this.ctx.moveTo(p1.x, p1.y);
        this.ctx.lineTo(p2.x, p2.y);
        this.ctx.stroke();
      }
    }

    // Líneas al cursor (más intensas si te mueves rápido)
    if (this.mouse.x !== null) {
      const cursorRadius = 220;
      const speedAlpha = Math.min(1, 0.3 + this.mouse.speed / 8);

      all.forEach((p) => {
        const dx = p.x - this.mouse.x;
        const dy = p.y - this.mouse.y;
        const dist = Math.sqrt(dx * dx + dy * dy);
        if (dist < cursorRadius) {
          const alpha = (1 - dist / cursorRadius) * 0.5 * speedAlpha;
          this.ctx.strokeStyle = `rgba(${this.config.colors.cursor}, ${alpha})`;
          this.ctx.lineWidth = p.isHub ? 0.8 : 0.5;
          this.ctx.beginPath();
          this.ctx.moveTo(p.x, p.y);
          this.ctx.lineTo(this.mouse.x, this.mouse.y);
          this.ctx.stroke();
        }
      });
    }
  }

  drawParticles() {
    // Hubs primero (con glow)
    this.hubs.forEach((p) => {
      const pulse = Math.sin(p.pulse) * 0.5 + 1;
      const size = p.size * pulse;

      // Glow grande sutil
      const glowSize = size * 8;
      const gradient = this.ctx.createRadialGradient(p.x, p.y, 0, p.x, p.y, glowSize);
      gradient.addColorStop(0, this.config.colors.hubGlow);
      gradient.addColorStop(1, 'rgba(154, 178, 154, 0)');
      this.ctx.fillStyle = gradient;
      this.ctx.beginPath();
      this.ctx.arc(p.x, p.y, glowSize, 0, Math.PI * 2);
      this.ctx.fill();

      // Núcleo del hub
      this.ctx.fillStyle = this.config.colors.hub;
      this.ctx.beginPath();
      this.ctx.arc(p.x, p.y, size, 0, Math.PI * 2);
      this.ctx.fill();

      // Centro brillante
      this.ctx.fillStyle = 'rgba(255, 255, 255, 0.5)';
      this.ctx.beginPath();
      this.ctx.arc(p.x, p.y, size * 0.4, 0, Math.PI * 2);
      this.ctx.fill();
    });

    // Partículas pequeñas
    this.particles.forEach((p) => {
      const pulse = Math.sin(p.pulse) * 0.3 + 1;
      const size = p.size * pulse;

      this.ctx.fillStyle = this.config.colors.particle;
      this.ctx.beginPath();
      this.ctx.arc(p.x, p.y, size, 0, Math.PI * 2);
      this.ctx.fill();
    });
  }

  drawRipples() {
    this.ripples = this.ripples.filter((r) => r.alpha > 0.01);

    this.ripples.forEach((r) => {
      r.radius += r.speed;
      r.alpha *= 0.96;

      this.ctx.strokeStyle = `${this.config.colors.ripple}${r.alpha})`;
      this.ctx.lineWidth = 1.5;
      this.ctx.beginPath();
      this.ctx.arc(r.x, r.y, r.radius, 0, Math.PI * 2);
      this.ctx.stroke();

      // Segundo anillo más pequeño
      if (r.radius > 30) {
        this.ctx.strokeStyle = `${this.config.colors.ripple}${r.alpha * 0.5})`;
        this.ctx.lineWidth = 0.8;
        this.ctx.beginPath();
        this.ctx.arc(r.x, r.y, r.radius * 0.6, 0, Math.PI * 2);
        this.ctx.stroke();
      }
    });
  }

  animate(currentTime = 0) {
    // FPS limiter (60fps target)
    const elapsed = currentTime - this.lastFrameTime;
    const frameTime = 1000 / this.targetFPS;

    if (elapsed >= frameTime) {
      this.lastFrameTime = currentTime - (elapsed % frameTime);

      this.ctx.clearRect(0, 0, this.width, this.height);
      this.updateIdleState();
      this.updateParticles();
      this.drawConnections();
      this.drawRipples();
      this.drawParticles();

      this.frameCount++;
    }

    this.rafId = requestAnimationFrame((t) => this.animate(t));
  }

  destroy() {
    if (this.rafId) cancelAnimationFrame(this.rafId);
  }
}

// Auto-inicializar
document.addEventListener('DOMContentLoaded', () => {
  document.querySelectorAll('[data-ai-bg]').forEach((canvas) => {
    new AIBackground(canvas);
  });
});

// Export
if (typeof window !== 'undefined') window.AIBackground = AIBackground;
