// =============================================================================
// BNetConfetti Continuous Overlay System + Bottom Banner (Every 30s)
// =============================================================================
class BNetConfetti {
    static _rafId = null;
    static _particles = [];
    static _fireworks = [];
    static _burstTimer = null;
    static _bannerInterval = null;
    static _bannerHideTimer = null;
    static _resizeTimer = null;
    static _activeType = null;
    static _themeObserver = null;
    static _visibilityBound = false;
    static _lastBannerText = null;
    static _isDarkCached = false;

    static _canvas = null;
    static _ctx = null;
    static _banner = null;
    static _bannerTrack = null;
    static _dpr = 1;
    static _width = 0;
    static _height = 0;

    static _options = {
        density: 40,              // Lower default for smoother FPS on WebForms pages
        speed: 1.0,               // Speed multiplier
        fireworkInterval: 1300,   // ms between New Year firework launches
        maxFireworks: 5,          // Cap concurrent fireworks to avoid frame spikes
        bannerIntervalMs: 30000,  // Show bottom label every 30 seconds
        bannerVisibleMs: 28000,   // Stay visible per cycle (0 = always visible)
        bannerScrollSec: 28,      // Marquee pass duration
        bannerText: null          // Optional custom override string
    };

    static _readDarkTheme() {
        return document.documentElement.getAttribute('data-theme') === 'dark';
    }

    static _isNewYearType(type) {
        const t = (type || '').toLowerCase();
        return t === 'newyear' || t === 'new-year' || t === 'new_year';
    }

    static _ensureCanvas(forceSize = false) {
        if (!this._canvas || !this._canvas.isConnected) {
            let canvas = document.getElementById('bnet-confetti-canvas');
            if (!canvas) {
                canvas = document.createElement('canvas');
                canvas.id = 'bnet-confetti-canvas';
                canvas.className = 'bnet-confetti-canvas';
                canvas.setAttribute('aria-hidden', 'true');
                document.body.appendChild(canvas);
            }
            this._canvas = canvas;
            this._ctx = canvas.getContext('2d', { alpha: true });
            forceSize = true;
        }

        if (forceSize || this._width === 0 || this._height === 0) {
            const dpr = Math.min(window.devicePixelRatio || 1, 2); // Cap DPR for smoother GPU fill
            const width = Math.max(1, document.documentElement.clientWidth || window.innerWidth);
            const height = Math.max(1, window.innerHeight);
            const targetW = Math.floor(width * dpr);
            const targetH = Math.floor(height * dpr);

            if (this._canvas.width !== targetW || this._canvas.height !== targetH) {
                this._canvas.width = targetW;
                this._canvas.height = targetH;
            }

            this._dpr = dpr;
            this._width = width;
            this._height = height;

            if (this._ctx) {
                this._ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
            }
        }

        return {
            canvas: this._canvas,
            ctx: this._ctx,
            width: this._width,
            height: this._height
        };
    }

    static _ensureBanner() {
        if (!this._banner || !this._banner.isConnected) {
            let banner = document.getElementById('bnet-confetti-banner');
            if (!banner) {
                banner = document.createElement('div');
                banner.id = 'bnet-confetti-banner';
                banner.className = 'bnet-confetti-banner';
                banner.setAttribute('aria-hidden', 'true');

                const track = document.createElement('div');
                track.className = 'bnet-confetti-banner-track';
                banner.appendChild(track);

                document.body.appendChild(banner);
            }
            this._banner = banner;
            this._bannerTrack = banner.querySelector('.bnet-confetti-banner-track');
        }

        return { banner: this._banner, track: this._bannerTrack };
    }

    static _defaultBannerText(type) {
        switch ((type || '').toLowerCase()) {
            case 'christmas':
            case 'snow':
                return 'MERRY CHRISTMAS FROM BNET CAFE  •  STAY WARM & ENJOY YOUR SESSION  •  ';
            case 'valentine':
            case 'valentines':
            case 'hearts':
                return 'HAPPY VALENTINE\'S DAY FROM BNET CAFE ';
            case 'newyear':
            case 'new-year':
            case 'new_year':
                return 'HAPPY NEW YEAR FROM BNET CAFE  •  NEW LEVEL, NEW HIGHS  •  ';
            default:
                return 'HAPPY BIRTHDAY FROM BNET CAFE  •  GGWP & HAVE A GREAT ONE  •  ';
        }
    }

    static _showBannerOnce() {
        if (!this._activeType || document.hidden) return;

        const { banner, track } = this._ensureBanner();
        if (!track) return;

        const rawText = this._options.bannerText || this._defaultBannerText(this._activeType);
        const duration = `${this._options.bannerScrollSec}s`;

        if (track.textContent !== rawText) {
            track.textContent = rawText;
        }
        if (track.style.getPropertyValue('--banner-duration') !== duration) {
            track.style.setProperty('--banner-duration', duration);
        }

        // Only force reflow when restarting after a hidden/inactive cycle
        if (this._lastBannerText !== rawText || !banner.classList.contains('show')) {
            track.style.animation = 'none';
            void track.offsetWidth;
            track.style.animation = '';
            this._lastBannerText = rawText;
        }

        if (this._bannerHideTimer) {
            clearTimeout(this._bannerHideTimer);
            this._bannerHideTimer = null;
        }

        banner.classList.add('show');

        if (this._options.bannerVisibleMs > 0) {
            this._bannerHideTimer = setTimeout(() => {
                banner.classList.remove('show');
            }, this._options.bannerVisibleMs);
        }
    }

    static _startBannerLoop() {
        if (this._bannerInterval) {
            clearInterval(this._bannerInterval);
            this._bannerInterval = null;
        }

        this._showBannerOnce();
        this._bannerInterval = setInterval(() => {
            this._showBannerOnce();
        }, this._options.bannerIntervalMs);
    }

    static _randomColorBirthday() {
        const hue = Math.floor(Math.random() * 360);
        return `hsl(${hue}, 90%, 60%)`;
    }

    static _christmasColors() {
        return this._isDarkCached
            ? {
                fill: '#ffffff',
                strokePalette: ['#7dd3fc', '#38bdf8'],
                alphaMin: 0.85,
                alphaSpan: 0.08
            }
            : {
                fill: '#f8fafc',
                strokePalette: ['#0284c7', '#38bdf8', '#2563eb'],
                alphaMin: 0.92,
                alphaSpan: 0.08
            };
    }

    static _fireworkPalette() {
        return this._isDarkCached
            ? ['#facc15', '#38bdf8', '#f472b6', '#a78bfa', '#34d399', '#fb7185']
            : ['#d97706', '#2563eb', '#db2777', '#7c3aed', '#059669', '#e11d48'];
    }

    static _createParticle(type, width, height, spawnAtTop = true) {
        const normalized = (type || 'birthday').toLowerCase();

        if (normalized === 'christmas' || normalized === 'snow') {
            const theme = this._christmasColors();
            return {
                type: 'christmas',
                x: Math.random() * width,
                y: spawnAtTop ? -Math.random() * height * 0.5 : Math.random() * height,
                size: 4 + Math.random() * 5,
                vy: (0.85 + Math.random() * 1.35) * this._options.speed,
                vx: (Math.random() - 0.5) * 0.7,
                swayPhase: Math.random() * Math.PI * 2,
                swaySpeed: 0.015 + Math.random() * 0.02,
                rotation: Math.random() * Math.PI * 2,
                vr: (Math.random() - 0.5) * 0.02,
                fill: theme.fill,
                stroke: theme.strokePalette[Math.floor(Math.random() * theme.strokePalette.length)],
                alpha: theme.alphaMin + Math.random() * theme.alphaSpan
            };
        }

        if (normalized === 'valentine' || normalized === 'valentines' || normalized === 'hearts') {
            const palette = ['#fb7185', '#f43f5e', '#e11d48', '#fda4af', '#ff85a1'];
            return {
                type: 'valentine',
                x: Math.random() * width,
                y: spawnAtTop ? -Math.random() * height * 0.5 : Math.random() * height,
                size: 8 + Math.random() * 8,
                vy: (1.0 + Math.random() * 1.5) * this._options.speed,
                vx: (Math.random() - 0.5) * 0.9,
                swayPhase: Math.random() * Math.PI * 2,
                swaySpeed: 0.02 + Math.random() * 0.025,
                rotation: (Math.random() - 0.5) * 0.5,
                vr: (Math.random() - 0.5) * 0.03,
                color: palette[Math.floor(Math.random() * palette.length)],
                alpha: 0.75 + Math.random() * 0.25
            };
        }

        return {
            type: 'birthday',
            x: Math.random() * width,
            y: spawnAtTop ? -Math.random() * height * 0.5 : Math.random() * height,
            size: 6 + Math.random() * 7,
            aspect: 0.45 + Math.random() * 0.55,
            vy: (1.6 + Math.random() * 2.4) * this._options.speed,
            vx: (Math.random() - 0.5) * 1.6,
            swayPhase: Math.random() * Math.PI * 2,
            swaySpeed: 0.03 + Math.random() * 0.04,
            rotation: Math.random() * Math.PI * 2,
            vr: (Math.random() - 0.5) * 0.12,
            color: this._randomColorBirthday(),
            alpha: 0.85 + Math.random() * 0.15
        };
    }

    static _spawnFirework(width, height) {
        if (this._fireworks.length >= this._options.maxFireworks) return;

        const palette = this._fireworkPalette();
        const color = palette[Math.floor(Math.random() * palette.length)];

        this._fireworks.push({
            phase: 'rocket',
            x: width * (0.15 + Math.random() * 0.7),
            y: height + 10,
            targetY: height * (0.16 + Math.random() * 0.34),
            vx: (Math.random() - 0.5) * 0.8,
            vy: -(7.5 + Math.random() * 3.5) * this._options.speed,
            color,
            trail: []
        });
    }

    static _explodeFirework(fw) {
        const palette = this._fireworkPalette();
        const count = 26 + Math.floor(Math.random() * 12);
        const sparks = new Array(count);

        for (let i = 0; i < count; i++) {
            const angle = (Math.PI * 2 * i) / count + (Math.random() - 0.5) * 0.18;
            const speed = (2.1 + Math.random() * 4.0) * this._options.speed;
            sparks[i] = {
                x: fw.x,
                y: fw.y,
                vx: Math.cos(angle) * speed,
                vy: Math.sin(angle) * speed,
                color: Math.random() < 0.75 ? fw.color : palette[Math.floor(Math.random() * palette.length)],
                alpha: 1,
                decay: 0.018 + Math.random() * 0.014,
                size: 2 + Math.random() * 1.4
            };
        }

        fw.phase = 'burst';
        fw.sparks = sparks;
    }

    static _drawSnowflake(ctx, p) {
        const r = p.size;
        const strokeW = Math.max(1.2, p.size * 0.24);

        ctx.save();
        ctx.translate(p.x, p.y);
        ctx.rotate(p.rotation);
        ctx.globalAlpha = p.alpha;
        ctx.lineCap = 'round';

        // Single combined path for the blue outline
        ctx.beginPath();
        for (let i = 0; i < 6; i++) {
            const angle = (i * Math.PI) / 3;
            const cos = Math.cos(angle);
            const sin = Math.sin(angle);
            ctx.moveTo(0, 0);
            ctx.lineTo(sin * r, -cos * r);

            const bx = sin * r * 0.55;
            const by = -cos * r * 0.55;
            const tx = sin * r * 0.8;
            const ty = -cos * r * 0.8;
            const px = cos * r * 0.28;
            const py = sin * r * 0.28;

            ctx.moveTo(bx, by);
            ctx.lineTo(tx - px, ty - py);
            ctx.moveTo(bx, by);
            ctx.lineTo(tx + px, ty + py);
        }
        ctx.strokeStyle = p.stroke;
        ctx.lineWidth = strokeW + 1.2;
        ctx.stroke();

        ctx.strokeStyle = p.fill;
        ctx.lineWidth = Math.max(0.8, strokeW * 0.5);
        ctx.stroke();
        ctx.restore();
    }

    static _drawHeart(ctx, p) {
        const s = p.size * 0.5;
        ctx.save();
        ctx.translate(p.x, p.y);
        ctx.rotate(p.rotation);
        ctx.fillStyle = p.color;
        ctx.globalAlpha = p.alpha;

        ctx.beginPath();
        ctx.moveTo(0, s * 0.6);
        ctx.bezierCurveTo(-s * 1.2, -s * 0.4, -s * 0.6, -s * 1.5, 0, -s * 0.5);
        ctx.bezierCurveTo(s * 0.6, -s * 1.5, s * 1.2, -s * 0.4, 0, s * 0.6);
        ctx.closePath();
        ctx.fill();
        ctx.restore();
    }

    static _drawBirthdayPiece(ctx, p) {
        const w = p.size;
        const h = p.size * p.aspect;
        ctx.save();
        ctx.translate(p.x, p.y);
        ctx.rotate(p.rotation);
        ctx.fillStyle = p.color;
        ctx.globalAlpha = p.alpha;
        ctx.fillRect(-w * 0.5, -h * 0.5, w, h);
        ctx.restore();
    }

    static _updateAndDrawFireworks(ctx) {
        const gravity = 0.065 * this._options.speed;

        for (let i = this._fireworks.length - 1; i >= 0; i--) {
            const fw = this._fireworks[i];

            if (fw.phase === 'rocket') {
                fw.trail.push(fw.x, fw.y);
                if (fw.trail.length > 10) fw.trail.splice(0, 2);

                fw.x += fw.vx;
                fw.y += fw.vy;
                fw.vy += 0.09 * this._options.speed;

                ctx.fillStyle = fw.color;
                for (let t = 0; t < fw.trail.length; t += 2) {
                    ctx.globalAlpha = ((t + 2) / fw.trail.length) * 0.65;
                    ctx.fillRect(fw.trail[t] - 1.5, fw.trail[t + 1] - 1.5, 3, 3);
                }

                if (fw.vy >= -0.6 || fw.y <= fw.targetY) {
                    this._explodeFirework(fw);
                }
            } else {
                let alive = 0;
                const sparks = fw.sparks;

                for (let s = 0; s < sparks.length; s++) {
                    const sp = sparks[s];
                    if (sp.alpha <= 0) continue;

                    sp.vx *= 0.985;
                    sp.vy = sp.vy * 0.985 + gravity;
                    sp.x += sp.vx;
                    sp.y += sp.vy;
                    sp.alpha -= sp.decay;

                    if (sp.alpha <= 0) continue;
                    alive++;

                    ctx.globalAlpha = sp.alpha;
                    ctx.fillStyle = sp.color;
                    ctx.fillRect(sp.x - sp.size * 0.5, sp.y - sp.size * 0.5, sp.size, sp.size);
                }

                ctx.globalAlpha = 1;
                if (alive === 0) {
                    this._fireworks.splice(i, 1);
                }
            }
        }
    }

    static _handleResize = () => {
        if (!this._activeType) return;
        clearTimeout(this._resizeTimer);
        this._resizeTimer = setTimeout(() => {
            if (this._activeType) this._ensureCanvas(true);
        }, 120);
    };

    static _handleVisibility = () => {
        if (!this._activeType) return;

        if (document.hidden) {
            if (this._rafId) {
                cancelAnimationFrame(this._rafId);
                this._rafId = null;
            }
            if (this._burstTimer) {
                clearInterval(this._burstTimer);
                this._burstTimer = null;
            }
        } else {
            this._ensureCanvas(true);
            this._startBurstTimer();
            this._startRaf();
        }
    };

    static _watchTheme() {
        if (this._themeObserver || typeof MutationObserver === 'undefined') return;
        this._themeObserver = new MutationObserver(() => {
            const nextDark = this._readDarkTheme();
            if (nextDark !== this._isDarkCached) {
                this._isDarkCached = nextDark;
                this.refreshTheme();
            }
        });
        this._themeObserver.observe(document.documentElement, {
            attributes: true,
            attributeFilter: ['data-theme']
        });
    }

    static refreshTheme() {
        if (this._activeType !== 'christmas' && this._activeType !== 'snow') return;
        const theme = this._christmasColors();
        for (let i = 0; i < this._particles.length; i++) {
            const p = this._particles[i];
            if (p.type !== 'christmas') continue;
            p.fill = theme.fill;
            p.stroke = theme.strokePalette[Math.floor(Math.random() * theme.strokePalette.length)];
            p.alpha = theme.alphaMin + Math.random() * theme.alphaSpan;
        }
    }

    static _startBurstTimer() {
        if (this._burstTimer) {
            clearInterval(this._burstTimer);
            this._burstTimer = null;
        }
        if (!this._isNewYearType(this._activeType)) return;

        this._burstTimer = setInterval(() => {
            if (!this._activeType || document.hidden) return;
            this._spawnFirework(this._width, this._height);
        }, this._options.fireworkInterval);
    }

    static _clearTimers() {
        if (this._burstTimer) {
            clearInterval(this._burstTimer);
            this._burstTimer = null;
        }
        if (this._bannerInterval) {
            clearInterval(this._bannerInterval);
            this._bannerInterval = null;
        }
        if (this._bannerHideTimer) {
            clearTimeout(this._bannerHideTimer);
            this._bannerHideTimer = null;
        }
        if (this._resizeTimer) {
            clearTimeout(this._resizeTimer);
            this._resizeTimer = null;
        }
        if (this._rafId) {
            cancelAnimationFrame(this._rafId);
            this._rafId = null;
        }
    }

    static _startRaf() {
        if (this._rafId) return;

        const isNewYear = this._isNewYearType(this._activeType);
        const tick = () => {
            if (!this._activeType || document.hidden) {
                this._rafId = null;
                return;
            }

            const ctx = this._ctx;
            const w = this._width;
            const h = this._height;
            if (!ctx || w === 0 || h === 0) {
                this._rafId = requestAnimationFrame(tick);
                return;
            }

            ctx.clearRect(0, 0, w, h);

            if (isNewYear) {
                this._updateAndDrawFireworks(ctx);
            } else {
                const particles = this._particles;
                for (let i = 0; i < particles.length; i++) {
                    const p = particles[i];
                    p.swayPhase += p.swaySpeed;
                    p.x += p.vx + Math.sin(p.swayPhase) * 0.6;
                    p.y += p.vy;
                    p.rotation += p.vr;

                    if (p.type === 'christmas') {
                        this._drawSnowflake(ctx, p);
                    } else if (p.type === 'valentine') {
                        this._drawHeart(ctx, p);
                    } else {
                        this._drawBirthdayPiece(ctx, p);
                    }

                    if (p.y - p.size * 2 > h || p.x < -50 || p.x > w + 50) {
                        particles[i] = this._createParticle(this._activeType, w, h, true);
                    }
                }
            }

            this._rafId = requestAnimationFrame(tick);
        };

        this._rafId = requestAnimationFrame(tick);
    }

    static start(type = 'birthday', options = {}) {
        const normalized = (type || 'birthday').toLowerCase();
        const isNewYear = this._isNewYearType(normalized);

        this._clearTimers();
        this._activeType = normalized;
        this._options = { ...this._options, ...options };
        this._isDarkCached = this._readDarkTheme();
        this._particles = [];
        this._fireworks = [];

        const { canvas, width, height } = this._ensureCanvas(true);

        if (isNewYear) {
            this._spawnFirework(width, height);
            this._startBurstTimer();
        } else {
            const count = Math.max(10, Math.min(this._options.density, 120));
            this._particles = new Array(count);
            for (let i = 0; i < count; i++) {
                this._particles[i] = this._createParticle(normalized, width, height, false);
            }
        }

        this._watchTheme();

        if (!this._visibilityBound) {
            document.addEventListener('visibilitychange', this._handleVisibility);
            this._visibilityBound = true;
        }

        window.removeEventListener('resize', this._handleResize);
        window.addEventListener('resize', this._handleResize, { passive: true });

        this._startBannerLoop();
        canvas.classList.add('show');
        this._startRaf();
    }

    static setType(type, options = {}) {
        this.start(type, options);
    }

    static stop() {
        this._activeType = null;
        this._lastBannerText = null;
        this._clearTimers();

        window.removeEventListener('resize', this._handleResize);
        if (this._visibilityBound) {
            document.removeEventListener('visibilitychange', this._handleVisibility);
            this._visibilityBound = false;
        }

        if (this._themeObserver) {
            this._themeObserver.disconnect();
            this._themeObserver = null;
        }

        if (this._canvas) {
            this._canvas.classList.remove('show');
            if (this._ctx) {
                this._ctx.clearRect(0, 0, this._width, this._height);
            }
        }

        if (this._banner) {
            this._banner.classList.remove('show');
        }

        this._particles = [];
        this._fireworks = [];
    }

    static isRunning() {
        return Boolean(this._activeType);
    }
}

window.BNetConfetti = BNetConfetti;

function ShowConfetti(type = 'birthday', options = {}) {
    BNetConfetti.start(type, options);
}