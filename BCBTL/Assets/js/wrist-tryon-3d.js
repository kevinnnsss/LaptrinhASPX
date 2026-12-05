/* ==========================================================================
   KEVLOUIS 3D WRIST TRY-ON STUDIO & FIT ADVISOR
   - Pure HTML5 / CSS3 3D + Vanilla JS + Canvas PNG Export (100% Offline)
   ========================================================================== */
(function (window, document) {
    'use strict';

    var PX_PER_MM = 3.2;

    var SKINS = {
        light: {
            grad: 'linear-gradient(90deg, #e7bfa5 0%, #f5d4be 50%, #e3b597 100%)',
            c1: '#e7bfa5', c2: '#f5d4be', c3: '#e3b597'
        },
        medium: {
            grad: 'linear-gradient(90deg, #cd9570 0%, #e1ae8b 50%, #c68b65 100%)',
            c1: '#cd9570', c2: '#e1ae8b', c3: '#c68b65'
        },
        tan: {
            grad: 'linear-gradient(90deg, #956243 0%, #ae7858 50%, #8c593b 100%)',
            c1: '#956243', c2: '#ae7858', c3: '#8c593b'
        }
    };

    var STRAPS = {
        steel: {
            bg: 'linear-gradient(90deg, #7c848e 0%, #d8dee6 48%, #777f89 100%)',
            caseColor: '#b8c0ca',
            bezelBorder: '#cbd5e1',
            c1: '#7c848e', c2: '#d8dee6', c3: '#777f89'
        },
        demi: {
            bg: 'linear-gradient(90deg, #8b929b 0%, #8b929b 28%, #dfc065 30%, #f6df92 50%, #caa035 70%, #8b929b 72%, #7f8690 100%)',
            caseColor: '#d4af37',
            bezelBorder: '#dfc065',
            c1: '#8b929b', c2: '#f0d57d', c3: '#7f8690'
        },
        leather: {
            bg: 'linear-gradient(90deg, #1f1916 0%, #463830 50%, #191411 100%)',
            caseColor: '#b8c0ca',
            bezelBorder: '#d6dce5',
            c1: '#1f1916', c2: '#463830', c3: '#191411'
        },
        sport: {
            bg: 'linear-gradient(90deg, #111419 0%, #2b313c 50%, #0e1014 100%)',
            caseColor: '#475569',
            bezelBorder: '#64748b',
            c1: '#111419', c2: '#2b313c', c3: '#0e1014'
        }
    };

    var state = {
        initialized: false,
        wristCm: 16.5,
        watchMm: 41,
        zoomPct: 125,
        skin: 'medium',
        strap: 'steel',
        rotX: -16,
        rotY: 18,
        showRuler: true,
        activeImageUrl: ''
    };

    function byId(id) {
        return document.getElementById(id);
    }

    function formatMm(val) {
        var r = Math.round(val * 10) / 10;
        return (r % 1 === 0) ? r.toFixed(0) : r.toFixed(1);
    }

    function getConfig() {
        var cfg = window.KEVLOUIS_TRYON_CONFIG || {};
        var mainImg = byId('imgMainProduct');
        if (!cfg.imageUrl && mainImg) {
            cfg.imageUrl = mainImg.src;
        }
        return cfg;
    }

    function calcMetrics() {
        var wristWidthMm = (state.wristCm * 10) / 3.05;
        var lugToLugMm = state.watchMm * 1.18;
        var ratio = lugToLugMm / wristWidthMm;
        var pct = Math.round(ratio * 100);
        return {
            wristWidthMm: wristWidthMm,
            lugToLugMm: lugToLugMm,
            ratio: ratio,
            pct: pct
        };
    }

    function renderScene() {
        var m = calcMetrics();
        var wristPx = Math.round(m.wristWidthMm * PX_PER_MM);
        var watchPx = Math.round(state.watchMm * PX_PER_MM);
        var lugPx = Math.round(m.lugToLugMm * PX_PER_MM);
        var strapWidthPx = Math.round(watchPx * 0.54);

        var skinInfo = SKINS[state.skin] || SKINS.medium;
        var strapInfo = STRAPS[state.strap] || STRAPS.steel;

        // 1. Co giãn cổ tay 3D theo tỷ lệ thật
        var wristBase = byId('tryonWristBase');
        if (wristBase) {
            wristBase.style.height = wristPx + 'px';
        }
        ['tryonWristTop', 'tryonWristMid', 'tryonWristDepth'].forEach(function (id) {
            var layer = byId(id);
            if (!layer) return;
            layer.style.background = skinInfo.grad;
            layer.style.borderRadius = Math.round(wristPx * 0.48) + 'px';
        });

        // 2. Dây đeo ôm cổ tay
        var totalStrapH = Math.max(wristPx + 22, lugPx + 18);
        var halfGap = Math.round(watchPx * 0.42);
        var eachStrapH = Math.max(14, Math.round((totalStrapH - halfGap * 2) / 2));

        var strapTop = byId('tryonStrapTop');
        var strapBottom = byId('tryonStrapBottom');
        var strapGap = byId('tryonStrapGap');
        if (strapTop && strapBottom && strapGap) {
            strapTop.style.width = strapWidthPx + 'px';
            strapTop.style.height = eachStrapH + 'px';
            strapTop.style.background = strapInfo.bg;

            strapBottom.style.width = strapWidthPx + 'px';
            strapBottom.style.height = eachStrapH + 'px';
            strapBottom.style.background = strapInfo.bg;

            strapGap.style.height = (halfGap * 2) + 'px';
        }

        // 3. Thân vỏ + Càng (Lug-to-Lug) + Ảnh mặt đồng hồ thật
        var watchHead = byId('tryonWatchHead');
        if (watchHead) {
            watchHead.style.width = watchPx + 'px';
            watchHead.style.height = watchPx + 'px';
            watchHead.style.borderColor = strapInfo.bezelBorder;
        }

        var slice1 = byId('tryonCaseSlice1');
        var slice2 = byId('tryonCaseSlice2');
        if (slice1 && slice2) {
            slice1.style.width = (watchPx + 2) + 'px';
            slice1.style.height = (watchPx + 2) + 'px';
            slice1.style.background = '#475569';
            slice2.style.width = (watchPx + 2) + 'px';
            slice2.style.height = (watchPx + 2) + 'px';
            slice2.style.background = strapInfo.caseColor;
        }

        var lugsBox = byId('tryonLugsBox');
        if (lugsBox) {
            lugsBox.style.width = Math.round(strapWidthPx + 14) + 'px';
            lugsBox.style.height = lugPx + 'px';
            var lugArmH = Math.max(12, Math.round((lugPx - watchPx) * 0.85 + 14));
            var arms = lugsBox.querySelectorAll('.tryon-lug-arm');
            for (var i = 0; i < arms.length; i++) {
                arms[i].style.height = lugArmH + 'px';
                arms[i].style.background = strapInfo.caseColor;
            }
        }

        var crown = byId('tryonCrown');
        if (crown) {
            crown.style.height = Math.max(12, Math.round(watchPx * 0.17)) + 'px';
            crown.style.left = Math.round(watchPx * 0.5 - 1) + 'px';
            crown.style.background = strapInfo.caseColor;
        }

        var watchImg = byId('tryonWatchImg');
        if (watchImg) {
            watchImg.style.transform = 'scale(' + (state.zoomPct / 100).toFixed(2) + ')';
        }

        // 4. Thước đo mm trực quan
        var wristRuler = byId('tryonWristRuler');
        var lugRuler = byId('tryonLugRuler');
        if (wristRuler && lugRuler) {
            wristRuler.style.display = state.showRuler ? 'flex' : 'none';
            lugRuler.style.display = state.showRuler ? 'flex' : 'none';
        }
        if (byId('tryonWristRulerVal')) byId('tryonWristRulerVal').textContent = Math.round(m.wristWidthMm) + ' mm';
        if (byId('tryonLugRulerVal')) byId('tryonLugRulerVal').textContent = Math.round(m.lugToLugMm) + ' mm';

        // 5. Cập nhật số đo & Fit Advisor
        if (byId('tryonWristReadout')) {
            byId('tryonWristReadout').textContent = state.wristCm.toFixed(1) + ' cm (~' + Math.round(m.wristWidthMm) + ' mm)';
        }
        if (byId('tryonWatchReadout')) {
            byId('tryonWatchReadout').textContent = formatMm(state.watchMm) + ' mm (càng ~' + Math.round(m.lugToLugMm) + ' mm)';
        }
        if (byId('tryonZoomReadout')) {
            byId('tryonZoomReadout').textContent = state.zoomPct + '%';
        }
        if (byId('tryonScaleText')) {
            byId('tryonScaleText').textContent = '1 mm = ' + PX_PER_MM + ' px';
        }
        if (byId('tryonCoverText')) {
            byId('tryonCoverText').textContent = m.pct + '%';
        }

        updateFitAdvisor(m);
    }

    function updateFitAdvisor(m) {
        var badge = byId('tryonFitBadge');
        var bar = byId('tryonFitBar');
        var desc = byId('tryonFitDesc');
        var suggest = byId('tryonFitSuggest');
        if (!badge || !bar || !desc || !suggest) return;

        bar.style.width = Math.min(100, Math.max(14, m.pct)) + '%';

        var idealMin = Math.max(22, Math.round((m.wristWidthMm * 0.72) / 1.18));
        var idealMax = Math.min(50, Math.round((m.wristWidthMm * 0.85) / 1.18));
        suggest.textContent = 'Gợi ý cho cổ tay ' + state.wristCm.toFixed(1) + ' cm: đẹp nhất từ ' + idealMin + ' mm – ' + idealMax + ' mm.';

        if (m.ratio > 0.95) {
            badge.textContent = 'Hơi to (Tràn càng)';
            badge.className = 'tryon-fit-badge is-danger';
            bar.style.background = '#dc2626';
            desc.textContent = 'Càng đồng hồ (~' + Math.round(m.lugToLugMm) + ' mm) gần chạm hoặc nhô ra khỏi mép cổ tay (~' + Math.round(m.wristWidthMm) + ' mm). Đeo thực tế dễ bị cảm giác nuốt tay.';
        } else if (m.ratio > 0.85) {
            badge.textContent = 'Hơi lớn (Thể thao)';
            badge.className = 'tryon-fit-badge is-warning';
            bar.style.background = '#d97706';
            desc.textContent = 'Chiếm ' + m.pct + '% bề rộng cổ tay. Lên tay rất nổi bật và nam tính, phù hợp phong cách thể thao hoặc đồng hồ lặn.';
        } else if (m.ratio >= 0.72) {
            badge.textContent = 'Vừa vặn hoàn hảo';
            badge.className = 'tryon-fit-badge is-good';
            bar.style.background = '#15803d';
            desc.textContent = 'Tỷ lệ vàng (' + m.pct + '% bề rộng cổ tay): hai đầu càng nằm gọn trên mặt tay và vẫn lộ đẹp phần dây ôm cổ tay.';
        } else {
            badge.textContent = 'Hơi nhỏ (Thanh lịch)';
            badge.className = 'tryon-fit-badge is-small';
            bar.style.background = '#2563eb';
            desc.textContent = 'Chiếm ' + m.pct + '% bề rộng cổ tay. Đeo rất gọn nhẹ theo phong cách cổ điển (Dress Watch), dễ lọt tay áo sơ mi.';
        }
    }

    function populateGalleryStrip(activeUrl) {
        var strip = byId('tryonGalleryStrip');
        if (!strip) return;
        strip.innerHTML = '';

        var thumbs = document.querySelectorAll('#detailGalleryThumbs img');
        if (!thumbs || thumbs.length === 0) return;

        var maxShow = Math.min(thumbs.length, 4);
        for (var i = 0; i < maxShow; i++) {
            (function (srcUrl, idx) {
                var btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'tryon-gallery-mini' + (srcUrl === activeUrl ? ' active' : '');
                btn.title = 'Dùng ảnh góc #' + (idx + 1);
                btn.onclick = function () {
                    setWatchImage(srcUrl);
                    var all = strip.querySelectorAll('.tryon-gallery-mini');
                    for (var j = 0; j < all.length; j++) all[j].classList.remove('active');
                    btn.classList.add('active');
                };
                var img = document.createElement('img');
                img.src = srcUrl;
                img.alt = 'Ảnh ' + (idx + 1);
                btn.appendChild(img);
                strip.appendChild(btn);
            })(thumbs[i].src, i);
        }
    }

    function setWatchImage(url) {
        state.activeImageUrl = url;
        var watchImg = byId('tryonWatchImg');
        if (watchImg && url) {
            watchImg.src = url;
        }
    }

    function syncActiveButtons(selector, attr, value) {
        var nodes = document.querySelectorAll(selector);
        for (var i = 0; i < nodes.length; i++) {
            nodes[i].classList.toggle('active', nodes[i].getAttribute(attr) === value);
        }
    }

    function bindEventsOnce() {
        if (state.initialized) return;
        state.initialized = true;

        var wristSlider = byId('tryonWristSlider');
        var watchSlider = byId('tryonWatchSlider');
        var zoomSlider = byId('tryonZoomSlider');

        if (wristSlider) {
            wristSlider.addEventListener('input', function (e) {
                state.wristCm = parseFloat(e.target.value);
                renderScene();
            });
        }
        if (watchSlider) {
            watchSlider.addEventListener('input', function (e) {
                state.watchMm = parseFloat(e.target.value);
                renderScene();
            });
        }
        if (zoomSlider) {
            zoomSlider.addEventListener('input', function (e) {
                state.zoomPct = parseInt(e.target.value, 10);
                renderScene();
            });
        }

        // Kéo chuột xoay 3D
        var stage = byId('tryonStage3D');
        var rig = byId('tryonRig3D');
        var dragging = false;
        var lastX = 0;
        var lastY = 0;

        if (stage && rig) {
            stage.addEventListener('pointerdown', function (e) {
                dragging = true;
                lastX = e.clientX;
                lastY = e.clientY;
                if (stage.setPointerCapture) stage.setPointerCapture(e.pointerId);
            });
            stage.addEventListener('pointermove', function (e) {
                if (!dragging) return;
                var dx = e.clientX - lastX;
                var dy = e.clientY - lastY;
                lastX = e.clientX;
                lastY = e.clientY;
                state.rotY = Math.max(-55, Math.min(55, state.rotY + dx * 0.45));
                state.rotX = Math.max(-55, Math.min(45, state.rotX - dy * 0.45));
                rig.style.transform = 'rotateX(' + state.rotX + 'deg) rotateY(' + state.rotY + 'deg)';
            });
            stage.addEventListener('pointerup', function () { dragging = false; });
            stage.addEventListener('pointercancel', function () { dragging = false; });
        }

        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') {
                var modal = byId('wristTryOnModal');
                if (modal && modal.classList.contains('show')) {
                    closeWristTryOnModal();
                }
            }
        });
    }

    function openModal() {
        var modal = byId('wristTryOnModal');
        if (!modal) return;

        bindEventsOnce();
        var cfg = getConfig();

        // Lấy ảnh đang hiển thị trên trang chi tiết
        var mainImg = byId('imgMainProduct');
        var currentImgUrl = (mainImg && mainImg.src) ? mainImg.src : (cfg.imageUrl || '');
        setWatchImage(currentImgUrl);
        populateGalleryStrip(currentImgUrl);

        // Thiết lập thông số mặc định của sản phẩm lần đầu mở
        if (cfg.defaultSizeMm && !modal.dataset.userEdited) {
            state.watchMm = Math.max(22, Math.min(50, parseFloat(cfg.defaultSizeMm) || 40));
            if (byId('tryonWatchSlider')) byId('tryonWatchSlider').value = state.watchMm;
        }
        if (cfg.defaultStrap && !modal.dataset.userEdited) {
            state.strap = cfg.defaultStrap;
            syncActiveButtons('.tryon-strap-btn', 'data-strap', state.strap);
        }
        modal.dataset.userEdited = '1';

        if (byId('tryonProductSubtitle')) {
            byId('tryonProductSubtitle').textContent = (cfg.title || 'Đồng hồ KevLouis') + (cfg.priceText ? ' • ' + cfg.priceText : '');
        }

        var btnCart = byId('btnTryonAddCart');
        if (btnCart && cfg.inStock === false) {
            btnCart.disabled = true;
            btnCart.textContent = 'Tạm hết hàng';
        }

        renderScene();
        modal.classList.add('show');
        document.body.style.overflow = 'hidden';
    }

    function closeModal() {
        var modal = byId('wristTryOnModal');
        if (modal) {
            modal.classList.remove('show');
            document.body.style.overflow = '';
        }
    }

    function snapAngle(rx, ry) {
        var rig = byId('tryonRig3D');
        if (!rig) return;
        rig.classList.add('snapping');
        state.rotX = rx;
        state.rotY = ry;
        rig.style.transform = 'rotateX(' + rx + 'deg) rotateY(' + ry + 'deg)';
        setTimeout(function () {
            rig.classList.remove('snapping');
        }, 460);
    }

    function toggleRuler() {
        state.showRuler = !state.showRuler;
        var btn = byId('btnTryonRuler');
        if (btn) btn.textContent = 'Thước mm: ' + (state.showRuler ? 'Bật' : 'Tắt');
        renderScene();
    }

    function setSkin(skinKey, btnEl) {
        state.skin = skinKey;
        syncActiveButtons('.tryon-skin-swatch', 'data-skin', skinKey);
        if (btnEl) btnEl.classList.add('active');
        renderScene();
    }

    function setStrap(strapKey, btnEl) {
        state.strap = strapKey;
        syncActiveButtons('.tryon-strap-btn', 'data-strap', strapKey);
        if (btnEl) btnEl.classList.add('active');
        renderScene();
    }

    function addToCartFromModal() {
        closeModal();
        var realBtn = document.querySelector('[id$="_btnAddToCart"], #btnAddToCart');
        if (realBtn && !realBtn.disabled) {
            realBtn.click();
        }
    }

    function drawRoundRect(ctx, x, y, w, h, r) {
        ctx.beginPath();
        ctx.moveTo(x + r, y);
        ctx.lineTo(x + w - r, y);
        ctx.quadraticCurveTo(x + w, y, x + w, y + r);
        ctx.lineTo(x + w, y + h - r);
        ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h);
        ctx.lineTo(x + r, y + h);
        ctx.quadraticCurveTo(x, y + h, x, y + h - r);
        ctx.lineTo(x, y + r);
        ctx.quadraticCurveTo(x, y, x + r, y);
        ctx.closePath();
    }

    function exportPng() {
        var cfg = getConfig();
        var m = calcMetrics();
        var canvas = document.createElement('canvas');
        canvas.width = 820;
        canvas.height = 500;
        var ctx = canvas.getContext('2d');

        // 1. Nền studio Obsidian
        var bgGrad = ctx.createRadialGradient(410, 230, 40, 410, 250, 460);
        bgGrad.addColorStop(0, '#1e2430');
        bgGrad.addColorStop(1, '#0b0d10');
        ctx.fillStyle = bgGrad;
        ctx.fillRect(0, 0, canvas.width, canvas.height);

        // Khung viền vàng champagne
        ctx.strokeStyle = 'rgba(197, 160, 89, 0.45)';
        ctx.lineWidth = 2;
        ctx.strokeRect(14, 14, canvas.width - 28, canvas.height - 28);

        // Header text
        ctx.fillStyle = '#c5a059';
        ctx.font = 'bold 13px Arial, sans-serif';
        ctx.fillText('KEVLOUIS HAUTE HORLOGERIE • 3D WRIST TRY-ON', 34, 46);

        ctx.fillStyle = '#f8f6f2';
        ctx.font = 'bold 20px Georgia, serif';
        ctx.fillText(cfg.title || 'Đồng Hồ KevLouis', 34, 74);

        var cx = 410;
        var cy = 248;
        var wristPx = Math.round(m.wristWidthMm * PX_PER_MM * 1.15);
        var watchPx = Math.round(state.watchMm * PX_PER_MM * 1.15);
        var lugPx = Math.round(m.lugToLugMm * PX_PER_MM * 1.15);
        var strapW = Math.round(watchPx * 0.54);

        var skinInfo = SKINS[state.skin] || SKINS.medium;
        var strapInfo = STRAPS[state.strap] || STRAPS.steel;

        // 2. Vẽ cổ tay
        var armW = 540;
        var wristGrad = ctx.createLinearGradient(cx - armW / 2, cy, cx + armW / 2, cy);
        wristGrad.addColorStop(0, skinInfo.c1);
        wristGrad.addColorStop(0.5, skinInfo.c2);
        wristGrad.addColorStop(1, skinInfo.c3);
        ctx.fillStyle = wristGrad;
        drawRoundRect(ctx, cx - armW / 2, cy - wristPx / 2, armW, wristPx, Math.min(wristPx / 2, 70));
        ctx.fill();

        // Bóng sáng 3D trên cổ tay
        var sheen = ctx.createLinearGradient(0, cy - wristPx / 2, 0, cy + wristPx / 2);
        sheen.addColorStop(0, 'rgba(255,255,255,0.20)');
        sheen.addColorStop(0.5, 'rgba(255,255,255,0)');
        sheen.addColorStop(1, 'rgba(0,0,0,0.32)');
        ctx.fillStyle = sheen;
        drawRoundRect(ctx, cx - armW / 2, cy - wristPx / 2, armW, wristPx, Math.min(wristPx / 2, 70));
        ctx.fill();

        // 3. Vẽ dây đeo
        var totalStrapH = Math.max(wristPx + 24, lugPx + 20);
        var strapGrad = ctx.createLinearGradient(cx - strapW / 2, 0, cx + strapW / 2, 0);
        strapGrad.addColorStop(0, strapInfo.c1);
        strapGrad.addColorStop(0.5, strapInfo.c2);
        strapGrad.addColorStop(1, strapInfo.c3);
        ctx.fillStyle = strapGrad;
        drawRoundRect(ctx, cx - strapW / 2, cy - totalStrapH / 2, strapW, totalStrapH, 8);
        ctx.fill();

        // 4. Vẽ càng đồng hồ (Lug-to-Lug)
        ctx.fillStyle = strapInfo.caseColor;
        var lugXLeft = cx - strapW / 2 - 8;
        var lugXRight = cx + strapW / 2 + 1;
        ctx.fillRect(lugXLeft, cy - lugPx / 2, 7, lugPx);
        ctx.fillRect(lugXRight, cy - lugPx / 2, 7, lugPx);

        // 5. Vẽ vỏ tròn + ảnh mặt đồng hồ thật
        var watchImg = byId('tryonWatchImg');
        ctx.save();
        ctx.beginPath();
        ctx.arc(cx, cy, watchPx / 2, 0, Math.PI * 2);
        ctx.fillStyle = '#ffffff';
        ctx.fill();
        ctx.clip();

        if (watchImg && watchImg.complete && watchImg.naturalWidth > 0) {
            var scale = state.zoomPct / 100;
            var imgRatio = watchImg.naturalWidth / watchImg.naturalHeight;
            var drawW = imgRatio >= 1 ? watchPx * scale * imgRatio : watchPx * scale;
            var drawH = imgRatio >= 1 ? watchPx * scale : (watchPx * scale) / imgRatio;
            ctx.drawImage(watchImg, cx - drawW / 2, cy - drawH / 2, drawW, drawH);
        }
        ctx.restore();

        // Viền bezel kim loại
        ctx.beginPath();
        ctx.arc(cx, cy, watchPx / 2, 0, Math.PI * 2);
        ctx.lineWidth = 5;
        ctx.strokeStyle = strapInfo.bezelBorder;
        ctx.stroke();

        // Footer thông số tư vấn
        var badge = byId('tryonFitBadge');
        var fitLabel = badge ? badge.textContent : '';
        ctx.fillStyle = '#e5c98b';
        ctx.font = 'bold 14px Arial, sans-serif';
        ctx.fillText(
            'Co tay: ' + state.wristCm.toFixed(1) + ' cm (~' + Math.round(m.wristWidthMm) + ' mm)   |   ' +
            'Mat: ' + formatMm(state.watchMm) + ' mm (Lug-to-Lug ~' + Math.round(m.lugToLugMm) + ' mm)   |   ' +
            'Do phu: ' + m.pct + '% — ' + fitLabel,
            34,
            canvas.height - 34
        );

        try {
            var link = document.createElement('a');
            link.download = 'kevlouis-tryon-' + (cfg.productId || 'watch') + '.png';
            link.href = canvas.toDataURL('image/png');
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        } catch (err) {
            alert('Không thể xuất ảnh trên trình duyệt này: ' + err.message);
        }
    }

    window.WristTryOn = {
        open: openModal,
        close: closeModal,
        snapAngle: snapAngle,
        toggleRuler: toggleRuler,
        setSkin: setSkin,
        setStrap: setStrap,
        exportPng: exportPng,
        addToCart: addToCartFromModal
    };

    window.openWristTryOnModal = openModal;
    window.closeWristTryOnModal = closeModal;
})(window, document);
