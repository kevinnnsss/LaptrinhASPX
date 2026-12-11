/* ==========================================================================
   KEVLOUIS 3D WRIST TRY-ON STUDIO (THREE.JS WEBGL 360° - PHOTOREALISTIC 3D HAND)
   - Watertight 12,320-vertex anatomical 3D human forearm, wrist, palm & 5 fingers
   - Real photographic dorsal & seamless volar skin UV textures + LUT skin tones
   - Fixed manufacturer watch dimensions per product (no artificial diameter slider)
   - High-impact Fit Advisor gauge + URL ?wrist=XX&tryon=1 deep-link support
   ========================================================================== */
(function (window, document) {
    'use strict';

    var studio = {
        eventsBound: false,
        webglReady: false,
        renderer: null,
        scene: null,
        camera: null,
        controls: null,
        envMap: null,
        animId: null,
        camTween: null,
        armGroup: null,
        handMesh: null,
        handGender: 'male',
        handGeometries: { male: null, female: null },
        dorsalMat: null,
        volarMat: null,
        baseSkinImgs: {
            male: { dorsal: null, volar: null, loading: false },
            female: { dorsal: null, volar: null, loading: false }
        },
        gradedSkinCache: {},
        dialTexCache: {},
        bezelTexCache: {},
        sleeveGroup: null,
        watchGroup: null,
        strapGroup: null,
        rulerGroup: null,
        rtHands: null,
        wristCm: 16.5,
        skin: 'medium',
        sleeve: 'none',
        strapMode: 'auto',
        showRuler: true,
        profile: null
    };

    function resolveDefaultHandGender(cfg) {
        var g = cfg && cfg.gender;
        if (g === 2 || g === '2') return 'female';
        return 'male';
    }

    function getActiveHandData(gender) {
        var g = gender || studio.handGender;
        if (g === 'female' && window.KEVLOUIS_HAND3D_FEMALE_B64) {
            return window.KEVLOUIS_HAND3D_FEMALE_B64;
        }
        return window.KEVLOUIS_HAND3D_B64 || { wristTopY: 18.66, wristBotY: -18.91, wristHalfW: 27.14, wristZCenter: 0.15 };
    }

    function getWristRange(gender) {
        var g = gender || studio.handGender;
        if (g === 'female') {
            return {
                min: 12.5,
                max: 18.0,
                def: 14.5,
                hints: ['12.5 cm (Tay nhỏ)', '14.5 cm (Phổ biến Nữ)', '18 cm (Tay lớn)']
            };
        }
        return {
            min: 14.0,
            max: 21.0,
            def: 16.5,
            hints: ['14 cm (Tay nhỏ)', '16.5 cm (TB Châu Á)', '21 cm (Tay lớn)']
        };
    }

    function applyHandGenderUI(resetToDefault) {
        var isFemale = (studio.handGender === 'female');
        var range = getWristRange(studio.handGender);

        if (resetToDefault) {
            studio.wristCm = range.def;
        } else {
            studio.wristCm = Math.min(range.max, Math.max(range.min, studio.wristCm));
        }

        var sl = byId('tryonWristSlider');
        if (sl) {
            sl.min = range.min.toFixed(1);
            sl.max = range.max.toFixed(1);
            sl.value = studio.wristCm.toFixed(1);
        }

        if (byId('tryonHintMin')) byId('tryonHintMin').textContent = range.hints[0];
        if (byId('tryonHintMid')) byId('tryonHintMid').textContent = range.hints[1];
        if (byId('tryonHintMax')) byId('tryonHintMax').textContent = range.hints[2];

        if (byId('tryonModalTitle')) {
            byId('tryonModalTitle').textContent = isFemale
                ? 'Thử Đồng Hồ Trên Cổ Tay Nữ 3D'
                : 'Thử Đồng Hồ Trên Cổ Tay Nam 3D';
        }

        if (byId('tryonLaunchTitle')) {
            byId('tryonLaunchTitle').textContent = isFemale
                ? 'Thử Lên Cổ Tay 3D (Fit Advisor • Cổ Tay Nữ)'
                : 'Thử Lên Cổ Tay 3D (Fit Advisor • Cổ Tay Nam)';
        }
        if (byId('tryonLaunchSub')) {
            byId('tryonLaunchSub').textContent = isFemale
                ? 'Đo chu vi tay Nữ 12.5–18 cm & kiểm tra độ vừa vặn theo tỷ lệ thật'
                : 'Đo chu vi tay Nam 14–21 cm & kiểm tra độ vừa vặn theo tỷ lệ thật';
        }

        syncActiveButtons('.tryon-gender-btn', 'data-hand-gender', studio.handGender);
    }

    function byId(id) {
        return document.getElementById(id);
    }

    function formatMm(val) {
        var r = Math.round(val * 10) / 10;
        return (r % 1 === 0) ? r.toFixed(0) : r.toFixed(1);
    }

    function srgbColor(hex) {
        var c = new THREE.Color(hex);
        if (!THREE.SRGBColorSpace && c.convertSRGBToLinear) c.convertSRGBToLinear();
        return c;
    }

    function setTexSRGB(t) {
        if (!t) return t;
        if (THREE.SRGBColorSpace) t.colorSpace = THREE.SRGBColorSpace;
        else if (THREE.sRGBEncoding) t.encoding = THREE.sRGBEncoding;
        return t;
    }

    function decodeB64ToUint8(b64) {
        var bin = window.atob(b64);
        var arr = new Uint8Array(bin.length);
        for (var i = 0; i < bin.length; i++) arr[i] = bin.charCodeAt(i);
        return arr;
    }

    function getConfig() {
        var cfg = window.KEVLOUIS_TRYON_CONFIG || {};
        var mainImg = byId('imgMainProduct');
        if (!cfg.imageUrl && mainImg) {
            cfg.imageUrl = mainImg.src;
        }
        return cfg;
    }

    function getProductProfile(cfg) {
        var pid = cfg.productId || 8;
        if (typeof window.getWatch3DProfile === 'function') {
            return window.getWatch3DProfile(pid, cfg);
        }
        if (window.KEVLOUIS_WATCH_3D_CATALOG && window.KEVLOUIS_WATCH_3D_CATALOG[pid]) {
            return window.KEVLOUIS_WATCH_3D_CATALOG[pid];
        }
        var dia = parseFloat(cfg.defaultSizeMm) || 40;
        return {
            id: pid,
            caseDia: dia,
            lugToLug: Math.round(dia * 1.18 * 10) / 10,
            thickness: 11.8,
            caseShape: 'round-lug',
            caseMetal: 'steel',
            bezelType: 'smooth-polished',
            bezelMetal: 'steel',
            crownType: 'guarded-3h',
            braceletType: 'oyster-brushed',
            strapLabel: 'Dây chính hãng theo tiêu chuẩn nhà sản xuất',
            movementRate: 'auto-8hz'
        };
    }

    function calcMetrics() {
        var cfg = getConfig();
        var p = studio.profile || getProductProfile(cfg);
        var caseDia = parseFloat(p.caseDia) || parseFloat(cfg.defaultSizeMm) || 40;
        var lugToLug = parseFloat(p.lugToLug) || (caseDia * 1.18);
        var thickness = parseFloat(p.thickness) || 11.8;

        var wristWidthMm = (studio.wristCm * 10) / 3.05;
        var ratio = lugToLug / wristWidthMm;
        var pct = Math.round(ratio * 100);

        // Compatibility score out of 100 (100 at 78.5% sweet spot, >=90 across 72%..85% Golden Ratio)
        var diff = Math.abs(ratio - 0.785);
        var fitScore;
        if (ratio >= 0.72 && ratio <= 0.85) {
            fitScore = Math.round(100 - (diff / 0.065) * 8);
        } else if (ratio > 0.85 && ratio <= 0.95) {
            fitScore = Math.round(89 - ((ratio - 0.85) / 0.10) * 17);
        } else if (ratio >= 0.62 && ratio < 0.72) {
            fitScore = Math.round(88 - ((0.72 - ratio) / 0.10) * 16);
        } else {
            fitScore = Math.max(40, Math.round(68 - Math.abs(ratio - 0.785) * 110));
        }

        return {
            profile: p,
            caseDia: caseDia,
            lugToLugMm: lugToLug,
            thicknessMm: thickness,
            wristWidthMm: wristWidthMm,
            ratio: ratio,
            pct: pct,
            fitScore: Math.min(100, Math.max(35, fitScore)),
            armScale: studio.wristCm / 16.5
        };
    }

    function resolveActiveStrap(p) {
        if (studio.strapMode && studio.strapMode !== 'auto') {
            return studio.strapMode;
        }
        var bt = ((p && p.braceletType) || '').toLowerCase();
        var cm = ((p && p.caseMetal) || '').toLowerCase();
        if (bt.indexOf('leather') !== -1) return 'leather';
        if (bt.indexOf('resin') !== -1 || bt.indexOf('gshock') !== -1) return 'sport';
        if (bt.indexOf('demi') !== -1 || bt.indexOf('two-tone') !== -1) return 'demi';
        if (cm === 'yellowgold') return 'gold';
        if (cm === 'rosegold') return 'rosegold';
        return 'steel';
    }

    // =========================================================================
    // 1. STUDIO PBR HDRI & SKIN / DIAL TEXTURE PIPELINE
    // =========================================================================
    function createStudioEnv(renderer) {
        var c = document.createElement('canvas');
        c.width = 512;
        c.height = 256;
        var ctx = c.getContext('2d');

        var bg = ctx.createLinearGradient(0, 0, 0, 256);
        bg.addColorStop(0.0, '#F5F7FA');
        bg.addColorStop(0.35, '#D3DBE6');
        bg.addColorStop(0.60, '#8A95A5');
        bg.addColorStop(1.0, '#363F4E');
        ctx.fillStyle = bg;
        ctx.fillRect(0, 0, 512, 256);

        ctx.fillStyle = 'rgba(255,255,255,0.96)';
        ctx.fillRect(28, 14, 195, 55);
        ctx.fillStyle = 'rgba(255,248,234,0.94)';
        ctx.fillRect(275, 16, 200, 52);
        ctx.fillStyle = 'rgba(255,255,255,0.82)';
        ctx.fillRect(10, 82, 95, 115);
        ctx.fillStyle = 'rgba(255,243,220,0.82)';
        ctx.fillRect(400, 82, 95, 115);

        var tex = setTexSRGB(new THREE.CanvasTexture(c));
        tex.mapping = THREE.EquirectangularReflectionMapping;

        var pmrem = new THREE.PMREMGenerator(renderer);
        pmrem.compileEquirectangularShader();
        var rt = pmrem.fromEquirectangular(tex);
        tex.dispose();
        pmrem.dispose();
        return rt.texture;
    }

    function makeGradedSkinTexture(img, skinKey) {
        var c = document.createElement('canvas');
        c.width = img.naturalWidth || img.width;
        c.height = img.naturalHeight || img.height;
        var ctx = c.getContext('2d');
        ctx.drawImage(img, 0, 0);

        if (skinKey !== 'medium') {
            try {
                var id = ctx.getImageData(0, 0, c.width, c.height);
                var d = id.data;
                var mulR = 1.0, mulG = 1.0, mulB = 1.0, addR = 0, addG = 0, addB = 0;
                if (skinKey === 'light') {
                    mulR = 1.12; mulG = 1.14; mulB = 1.18; addR = 12; addG = 11; addB = 12;
                } else if (skinKey === 'tan') {
                    mulR = 0.80; mulG = 0.75; mulB = 0.71; addR = -6; addG = -8; addB = -8;
                }
                for (var i = 0; i < d.length; i += 4) {
                    d[i]     = Math.max(0, Math.min(255, d[i] * mulR + addR));
                    d[i + 1] = Math.max(0, Math.min(255, d[i + 1] * mulG + addG));
                    d[i + 2] = Math.max(0, Math.min(255, d[i + 2] * mulB + addB));
                }
                ctx.putImageData(id, 0, 0);
            } catch (e) { /* Ignore if restricted */ }
        }

        var tex = setTexSRGB(new THREE.CanvasTexture(c));
        tex.anisotropy = 8;
        return tex;
    }

    function loadSkinPair(gender) {
        var g = (gender === 'female') ? 'female' : 'male';
        var slot = studio.baseSkinImgs[g];
        if (slot.dorsal && slot.volar) {
            if (studio.handGender === g) applySkinToneTextures();
            return;
        }
        if (slot.loading) return;
        slot.loading = true;

        var ready = 0;
        function onOneReady() {
            ready++;
            if (ready === 2) {
                slot.loading = false;
                if (studio.handGender === g) applySkinToneTextures();
            }
        }

        var dImg = new Image();
        dImg.crossOrigin = 'anonymous';
        dImg.onload = function () { slot.dorsal = dImg; onOneReady(); };
        dImg.onerror = function () { slot.loading = false; };
        dImg.src = (g === 'female')
            ? 'Assets/images/wrist3d/hand_female_dorsal.jpg?v=20261210_v2'
            : 'Assets/images/wrist3d/hand_dorsal.jpg';

        var vImg = new Image();
        vImg.crossOrigin = 'anonymous';
        vImg.onload = function () { slot.volar = vImg; onOneReady(); };
        vImg.onerror = function () { slot.loading = false; };
        vImg.src = (g === 'female')
            ? 'Assets/images/wrist3d/hand_female_volar.jpg?v=20261210_v2'
            : 'Assets/images/wrist3d/hand_volar.jpg';
    }

    function applySkinToneTextures() {
        var g = studio.handGender;
        var slot = studio.baseSkinImgs[g];
        if (!slot || !slot.dorsal || !slot.volar || !studio.dorsalMat || !studio.volarMat) return;
        var dk = g + '_d_' + studio.skin;
        var vk = g + '_v_' + studio.skin;
        if (!studio.gradedSkinCache[dk]) {
            studio.gradedSkinCache[dk] = makeGradedSkinTexture(slot.dorsal, studio.skin);
        }
        if (!studio.gradedSkinCache[vk]) {
            studio.gradedSkinCache[vk] = makeGradedSkinTexture(slot.volar, studio.skin);
        }

        studio.dorsalMat.map = studio.gradedSkinCache[dk];
        studio.dorsalMat.color.setHex(0xffffff);
        studio.dorsalMat.needsUpdate = true;

        studio.volarMat.map = studio.gradedSkinCache[vk];
        studio.volarMat.color.setHex(0xffffff);
        studio.volarMat.needsUpdate = true;
    }

    function loadUrlTexture(cache, url, cb) {
        if (!url) { cb(null); return; }
        if (cache[url]) { cb(cache[url]); return; }
        var img = new Image();
        img.crossOrigin = 'anonymous';
        img.onload = function () {
            var tex = setTexSRGB(new THREE.Texture(img));
            tex.needsUpdate = true;
            tex.anisotropy = 8;
            cache[url] = tex;
            cb(tex);
        };
        img.onerror = function () { cb(null); };
        img.src = url;
    }

    function createMetalMaterial(kind) {
        var pal = {
            steel:         { col: 0xDCE1E8, met: 0.91, rough: 0.21, env: 1.30 },
            titanium:      { col: 0xC9CFD7, met: 0.87, rough: 0.24, env: 1.22 },
            yellowgold:    { col: 0xEDBE4D, met: 0.92, rough: 0.17, env: 1.38 },
            gold:          { col: 0xEDBE4D, met: 0.92, rough: 0.17, env: 1.38 },
            rosegold:      { col: 0xE39B74, met: 0.91, rough: 0.18, env: 1.35 },
            'resin-black': { col: 0x181B22, met: 0.06, rough: 0.72, env: 0.15 },
            'resin-navy':  { col: 0x1A253A, met: 0.06, rough: 0.70, env: 0.15 },
            sport:         { col: 0x1A1E26, met: 0.08, rough: 0.68, env: 0.18 },
            leather:       { col: 0x2B1D16, met: 0.05, rough: 0.62, env: 0.15 }
        };
        var p = pal[kind] || pal.steel;
        return new THREE.MeshStandardMaterial({
            color: srgbColor(p.col),
            metalness: p.met,
            roughness: p.rough,
            envMap: studio.envMap,
            envMapIntensity: p.env
        });
    }

    // =========================================================================
    // 2. WATERTIGHT PHOTOREALISTIC 3D HUMAN HAND GEOMETRY
    // =========================================================================
    function buildPhotoreal3DHandGeometry(gender) {
        var g = gender || studio.handGender;
        if (studio.handGeometries[g]) return studio.handGeometries[g];
        var hd = (g === 'female' && window.KEVLOUIS_HAND3D_FEMALE_B64)
            ? window.KEVLOUIS_HAND3D_FEMALE_B64
            : window.KEVLOUIS_HAND3D_B64;
        if (!hd) {
            // Safe fallback cylinder if mesh script missing
            var fb = new THREE.CylinderGeometry(27, 32, 220, 32);
            fb.rotateZ(Math.PI / 2);
            fb.scale(1, 1 / 1.45, 1);
            return fb;
        }

        var n2D = hd.n2D;
        var topTris = hd.topTris;

        var vU8 = decodeB64ToUint8(hd.vertsB64);
        var vI16 = new Int16Array(vU8.buffer, vU8.byteOffset, vU8.byteLength / 2);
        var eqU8 = decodeB64ToUint8(hd.eqB64);
        var eqU16 = new Uint16Array(eqU8.buffer, eqU8.byteOffset, eqU8.byteLength / 2);
        var tU8 = decodeB64ToUint8(hd.trisB64);
        var tU16 = new Uint16Array(tU8.buffer, tU8.byteOffset, tU8.byteLength / 2);

        var totalV = n2D * 2;
        var pos = new Float32Array(totalV * 3);
        var uvs = new Float32Array(totalV * 2);
        var nrm = new Float32Array(totalV * 3);

        for (var i = 0; i < n2D; i++) {
            var base = i * 6;
            var x = vI16[base] * 0.1;
            var z = vI16[base + 1] * 0.1;
            var yt = vI16[base + 2] * 0.1;
            var yb = vI16[base + 3] * 0.1;
            var u = vI16[base + 4] * 0.0001;
            var v = 1.0 - (vI16[base + 5] * 0.0001);

            pos[i * 3] = x;
            pos[i * 3 + 1] = yt;
            pos[i * 3 + 2] = z;
            uvs[i * 2] = u;
            uvs[i * 2 + 1] = v;

            var bi = n2D + i;
            pos[bi * 3] = x;
            pos[bi * 3 + 1] = yb;
            pos[bi * 3 + 2] = z;
            uvs[bi * 2] = u;
            uvs[bi * 2 + 1] = v;
        }

        var idx = new Uint32Array(topTris * 6);
        for (var t = 0; t < topTris; t++) {
            var i0 = tU16[t * 3];
            var i1 = tU16[t * 3 + 1];
            var i2 = tU16[t * 3 + 2];
            idx[t * 3] = i0;
            idx[t * 3 + 1] = i1;
            idx[t * 3 + 2] = i2;

            var bt = topTris * 3 + t * 3;
            idx[bt] = n2D + i0;
            idx[bt + 1] = n2D + i2;
            idx[bt + 2] = n2D + i1;
        }

        for (var f = 0; f < topTris * 2; f++) {
            var a = idx[f * 3], b = idx[f * 3 + 1], c = idx[f * 3 + 2];
            var ax = pos[a * 3], ay = pos[a * 3 + 1], az = pos[a * 3 + 2];
            var ux = pos[b * 3] - ax, uy = pos[b * 3 + 1] - ay, uz = pos[b * 3 + 2] - az;
            var wx = pos[c * 3] - ax, wy = pos[c * 3 + 1] - ay, wz = pos[c * 3 + 2] - az;
            var nx = uy * wz - uz * wy;
            var ny = uz * wx - ux * wz;
            var nz = ux * wy - uy * wx;
            nrm[a * 3] += nx; nrm[a * 3 + 1] += ny; nrm[a * 3 + 2] += nz;
            nrm[b * 3] += nx; nrm[b * 3 + 1] += ny; nrm[b * 3 + 2] += nz;
            nrm[c * 3] += nx; nrm[c * 3 + 1] += ny; nrm[c * 3 + 2] += nz;
        }

        for (var e = 0; e < eqU16.length; e++) {
            var ei = eqU16[e], ebi = n2D + ei;
            var sx = nrm[ei * 3] + nrm[ebi * 3];
            var sy = nrm[ei * 3 + 1] + nrm[ebi * 3 + 1];
            var sz = nrm[ei * 3 + 2] + nrm[ebi * 3 + 2];
            nrm[ei * 3] = nrm[ebi * 3] = sx;
            nrm[ei * 3 + 1] = nrm[ebi * 3 + 1] = sy;
            nrm[ei * 3 + 2] = nrm[ebi * 3 + 2] = sz;
        }

        for (var vIdx = 0; vIdx < totalV; vIdx++) {
            var lx = nrm[vIdx * 3], ly = nrm[vIdx * 3 + 1], lz = nrm[vIdx * 3 + 2];
            var len = Math.sqrt(lx * lx + ly * ly + lz * lz);
            if (len > 1e-6) {
                nrm[vIdx * 3] /= len;
                nrm[vIdx * 3 + 1] /= len;
                nrm[vIdx * 3 + 2] /= len;
            }
        }

        var geo = new THREE.BufferGeometry();
        geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
        geo.setAttribute('normal', new THREE.BufferAttribute(nrm, 3));
        geo.setAttribute('uv', new THREE.BufferAttribute(uvs, 2));
        geo.setIndex(new THREE.BufferAttribute(idx, 1));
        geo.addGroup(0, topTris * 3, 0);
        geo.addGroup(topTris * 3, topTris * 3, 1);
        studio.handGeometries[g] = geo;
        return geo;
    }

    function rebuildSleeve() {
        if (!studio.armGroup) return;
        if (studio.sleeveGroup) {
            studio.armGroup.remove(studio.sleeveGroup);
            studio.sleeveGroup = null;
        }
        if (studio.sleeve === 'none') return;

        var g = new THREE.Group();
        var shirtGeo = new THREE.CylinderGeometry(31.2, 37.2, 70, 36, 1, false);
        shirtGeo.rotateZ(Math.PI / 2);
        shirtGeo.scale(1, 1 / 1.42, 1);
        var shirtMat = new THREE.MeshStandardMaterial({
            color: srgbColor(studio.sleeve === 'suit' ? 0xF8FAFC : 0xEFF6FF),
            roughness: 0.78,
            metalness: 0.02,
            envMapIntensity: 0.1
        });
        var shirt = new THREE.Mesh(shirtGeo, shirtMat);
        shirt.position.set(-64, 0, 0.2);
        g.add(shirt);

        if (studio.sleeve === 'suit') {
            var suitGeo = new THREE.CylinderGeometry(33.4, 39.5, 62, 36, 1, false);
            suitGeo.rotateZ(Math.PI / 2);
            suitGeo.scale(1, 1 / 1.40, 1);
            var suitMat = new THREE.MeshStandardMaterial({
                color: srgbColor(0x161D2A),
                roughness: 0.85,
                metalness: 0.04,
                envMapIntensity: 0.12
            });
            var suit = new THREE.Mesh(suitGeo, suitMat);
            suit.position.set(-72, 0, 0.2);
            g.add(suit);
        }

        studio.sleeveGroup = g;
        studio.armGroup.add(g);
    }

    function disposeGroup(group) {
        if (!group) return;
        group.traverse(function (obj) {
            if (obj.geometry && typeof obj.geometry.dispose === 'function') {
                obj.geometry.dispose();
            }
            if (obj.material) {
                var mats = Array.isArray(obj.material) ? obj.material : [obj.material];
                for (var i = 0; i < mats.length; i++) {
                    if (mats[i] && typeof mats[i].dispose === 'function') {
                        mats[i].dispose();
                    }
                }
            }
        });
    }

    // =========================================================================
    // 3. FIXED-SPEC 3D WATCH HEAD + 360° WRAPPED BRACELET & BOTTOM CLASP
    // =========================================================================
    function rebuildWatchAndStrap() {
        if (!studio.scene) return;
        if (studio.watchGroup) {
            studio.scene.remove(studio.watchGroup);
            disposeGroup(studio.watchGroup);
            studio.watchGroup = null;
        }
        if (studio.strapGroup) {
            studio.scene.remove(studio.strapGroup);
            disposeGroup(studio.strapGroup);
            studio.strapGroup = null;
        }

        var cfg = getConfig();
        var m = calcMetrics();
        var p = m.profile;
        var hd = getActiveHandData();
        var s = m.armScale;

        if (studio.armGroup) {
            studio.armGroup.scale.set(0.66 + 0.34 * s, s, s);
        }

        var wristTopY = hd.wristTopY * s;
        var wristBotY = hd.wristBotY * s;
        var wristHalfW = hd.wristHalfW * s;
        var wristZC = hd.wristZCenter * s;

        var strapType = resolveActiveStrap(p);
        var caseMetalKey = p.caseMetal || 'steel';
        if (strapType === 'gold') caseMetalKey = 'yellowgold';
        else if (strapType === 'rosegold') caseMetalKey = 'rosegold';

        var caseMat = createMetalMaterial(caseMetalKey);
        var bezelMetalKey = p.bezelMetal || caseMetalKey;
        if (strapType === 'gold') bezelMetalKey = 'yellowgold';
        else if (strapType === 'rosegold') bezelMetalKey = 'rosegold';
        else if (strapType === 'demi') bezelMetalKey = (p.bezelMetal === 'rosegold' ? 'rosegold' : 'yellowgold');
        var accentMat = createMetalMaterial(bezelMetalKey);

        var watchDia = m.caseDia;
        var watchR = watchDia / 2;
        var lugToLug = m.lugToLugMm;
        var caseThick = Math.min(14.5, Math.max(7.2, m.thicknessMm * 0.82));
        var isRect = (p.caseShape === 'tank-rect');
        var isOct = (p.caseShape === 'gshock-octagon');

        var wg = new THREE.Group();
        wg.position.set(0, wristTopY + caseThick * 0.36, wristZC);

        // Case body
        if (isRect) {
            wg.add(new THREE.Mesh(new THREE.BoxGeometry(watchDia, caseThick, lugToLug * 0.86), caseMat));
        } else {
            var segs = isOct ? 8 : 56;
            var bodyGeo = new THREE.CylinderGeometry(watchR, watchR * 0.95, caseThick, segs);
            if (isOct) bodyGeo.rotateY(Math.PI / 8);
            wg.add(new THREE.Mesh(bodyGeo, caseMat));
        }

        // 4 Curved Lugs
        var strapW = isRect ? watchDia * 0.72 : Math.min(25, Math.max(13, watchDia * 0.49));
        var lugZ = lugToLug / 2;
        var lugW = Math.max(2.3, watchDia * 0.095);
        if (!isRect) {
            var lugStart = watchR * 0.68;
            var lugLen = Math.max(3.5, lugZ - lugStart);
            [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (pair) {
                var sx = pair[0], sz = pair[1];
                var lug = new THREE.Mesh(new THREE.BoxGeometry(lugW, caseThick * 0.56, lugLen), caseMat);
                lug.position.set(
                    sx * (strapW / 2 + lugW * 0.42),
                    -caseThick * 0.16,
                    sz * (lugStart + lugLen * 0.48)
                );
                lug.rotation.x = sz * 0.26;
                wg.add(lug);
            });
        }

        // Crown & Chrono Pushers
        var crownAng = (p.crownType && p.crownType.indexOf('4h') !== -1) ? -Math.PI / 6 : 0;
        var crownOut = (isRect ? watchDia * 0.5 : watchR) + 1.2;
        var crownGeo = new THREE.CylinderGeometry(caseThick * 0.23, caseThick * 0.23, 2.8, 20);
        crownGeo.rotateZ(Math.PI / 2);
        var crown = new THREE.Mesh(crownGeo, accentMat);
        crown.position.set(Math.cos(crownAng) * crownOut, 0, -Math.sin(crownAng) * crownOut);
        crown.rotation.y = crownAng;
        wg.add(crown);

        if (p.pushers === 'chrono-2') {
            [-0.48, 0.48].forEach(function (pa) {
                var pGeo = new THREE.CylinderGeometry(caseThick * 0.15, caseThick * 0.15, 2.6, 16);
                pGeo.rotateZ(Math.PI / 2);
                var pm = new THREE.Mesh(pGeo, accentMat);
                pm.position.set(Math.cos(pa) * crownOut, 0, Math.sin(pa) * crownOut);
                pm.rotation.y = -pa;
                wg.add(pm);
            });
        }

        // Bezel (Rainbow Sapphires / Fluted 18K / Photo Bezel / Smooth)
        var dialR = watchR * 0.76;
        var bezelTopY = caseThick * 0.5 + 0.55;
        var pid = cfg.productId || p.id || 8;

        if (isRect) {
            var fTop = new THREE.Mesh(new THREE.BoxGeometry(watchDia * 0.98, 1.3, lugToLug * 0.84), accentMat);
            fTop.position.y = bezelTopY;
            wg.add(fTop);
        } else if (p.bezelType === 'rainbow-gems') {
            var rbBase = new THREE.Mesh(new THREE.CylinderGeometry(watchR * 0.98, watchR, 1.8, 48), accentMat);
            rbBase.position.y = bezelTopY;
            wg.add(rbBase);
            for (var gi = 0; gi < 36; gi++) {
                var ga = (gi / 36) * Math.PI * 2;
                var gemCol = new THREE.Color().setHSL(gi / 36, 0.92, 0.52);
                if (!THREE.SRGBColorSpace && gemCol.convertSRGBToLinear) gemCol.convertSRGBToLinear();
                var gemMat = new THREE.MeshStandardMaterial({
                    color: gemCol, roughness: 0.08, metalness: 0.25, envMap: studio.envMap, envMapIntensity: 1.6
                });
                var gem = new THREE.Mesh(new THREE.BoxGeometry(2.1, 1.95, 1.7), gemMat);
                gem.position.set(Math.cos(ga) * (watchR * 0.87), bezelTopY + 0.2, Math.sin(ga) * (watchR * 0.87));
                gem.rotation.y = -ga;
                wg.add(gem);
            }
        } else if (p.bezelType === 'fluted') {
            var flBase = new THREE.Mesh(new THREE.CylinderGeometry(watchR * 0.95, watchR, 1.8, 48), accentMat);
            flBase.position.y = bezelTopY;
            wg.add(flBase);
            for (var fl = 0; fl < 40; fl++) {
                var fa = (fl / 40) * Math.PI * 2;
                var ridge = new THREE.Mesh(new THREE.BoxGeometry(1.4, 1.9, 1.05), accentMat);
                ridge.position.set(Math.cos(fa) * (watchR * 0.88), bezelTopY + 0.1, Math.sin(fa) * (watchR * 0.88));
                ridge.rotation.y = -fa;
                wg.add(ridge);
            }
        } else {
            var bzSegs = isOct ? 8 : 56;
            var bzBase = new THREE.Mesh(new THREE.CylinderGeometry(watchR * 0.97, watchR, 1.7, bzSegs), accentMat);
            if (isOct) bzBase.rotation.y = Math.PI / 8;
            bzBase.position.y = bezelTopY;
            wg.add(bzBase);

            if (p.bezelType && p.bezelType.indexOf('photo-bezel') === 0) {
                var ringGeo = new THREE.RingGeometry(dialR * 0.98, watchR * 0.97, isOct ? 8 : 56);
                ringGeo.rotateX(-Math.PI / 2);
                var rPos = ringGeo.attributes.position;
                var rUv = ringGeo.attributes.uv;
                var maxR = watchR * 0.97;
                for (var ri = 0; ri < rPos.count; ri++) {
                    rUv.setXY(ri, 0.5 + rPos.getX(ri) / (2 * maxR), 0.5 - rPos.getZ(ri) / (2 * maxR));
                }
                var bzPhotoMat = new THREE.MeshStandardMaterial({ color: 0xffffff, roughness: 0.28, metalness: 0.25 });
                var bzRing = new THREE.Mesh(ringGeo, bzPhotoMat);
                bzRing.position.y = bezelTopY + 0.92;
                wg.add(bzRing);

                var bezelUrl = p.cleanBezelUrl || ('Assets/images/products/clean/bezel_' + pid + '.jpg');
                loadUrlTexture(studio.bezelTexCache, bezelUrl, function (tex) {
                    if (tex) {
                        bzPhotoMat.map = tex;
                        bzPhotoMat.needsUpdate = true;
                    }
                });
            }
        }

        // High-Res 1024px Clean Dial
        var dialY = bezelTopY + 0.96;
        var dialGeo = isRect
            ? new THREE.PlaneGeometry(watchDia * 0.78, lugToLug * 0.66)
            : new THREE.CircleGeometry(dialR, 56);
        dialGeo.rotateX(-Math.PI / 2);

        var dialMat = new THREE.MeshStandardMaterial({ color: 0x1E293B, roughness: 0.38, metalness: 0.12 });
        var dialMesh = new THREE.Mesh(dialGeo, dialMat);
        dialMesh.position.y = dialY;
        wg.add(dialMesh);

        var dialUrl = p.cleanDialUrl || ('Assets/images/products/clean/dial_' + pid + '.jpg');
        loadUrlTexture(studio.dialTexCache, dialUrl, function (tex) {
            if (tex) {
                dialMat.map = tex;
                dialMat.color.setHex(0xffffff);
                dialMat.needsUpdate = true;
            } else if (cfg.imageUrl) {
                loadUrlTexture(studio.dialTexCache, cfg.imageUrl, function (fbTex) {
                    if (fbTex) {
                        dialMat.map = fbTex;
                        dialMat.color.setHex(0xffffff);
                        dialMat.needsUpdate = true;
                    }
                });
            }
        });

        // Live Real-Time Sweeping Hands
        var handsGroup = new THREE.Group();
        handsGroup.position.y = dialY + 0.35;
        var isGoldHand = (caseMetalKey === 'yellowgold' || strapType === 'gold' || strapType === 'demi');
        var isRoseHand = (caseMetalKey === 'rosegold' || strapType === 'rosegold');
        var isDarkHand = (p.handStyle === 'tank-black' || p.handStyle === 'gs-dauphine-blue');
        var handHex = isDarkHand ? 0x1E293B : (isGoldHand ? 0xFFE082 : (isRoseHand ? 0xF5BFA4 : 0xF8FAFC));
        var handMat = new THREE.MeshStandardMaterial({
            color: srgbColor(handHex),
            metalness: isDarkHand ? 0.3 : 0.88,
            roughness: 0.18,
            envMap: studio.envMap
        });

        var hSpan = isRect ? Math.min(watchDia, lugToLug) * 0.36 : dialR;
        var hrPivot = new THREE.Group();
        var hrMesh = new THREE.Mesh(new THREE.BoxGeometry(Math.max(0.9, hSpan * 0.09), 0.28, hSpan * 0.54), handMat);
        hrMesh.position.z = -hSpan * 0.22;
        hrPivot.add(hrMesh);

        var minPivot = new THREE.Group();
        var minMesh = new THREE.Mesh(new THREE.BoxGeometry(Math.max(0.7, hSpan * 0.065), 0.28, hSpan * 0.78), handMat);
        minMesh.position.z = -hSpan * 0.34;
        minPivot.add(minMesh);

        var secPivot = new THREE.Group();
        var secHex = (p.handStyle === 'gs-dauphine-blue') ? 0x1D4ED8 : (p.handStyle === 'sport-red' ? 0xDC2626 : 0xEAB308);
        var secMat = new THREE.MeshStandardMaterial({ color: srgbColor(secHex), metalness: 0.85, roughness: 0.2 });
        var secMesh = new THREE.Mesh(new THREE.BoxGeometry(0.36, 0.25, hSpan * 0.92), secMat);
        secMesh.position.z = -hSpan * 0.32;
        secPivot.add(secMesh);

        var capPin = new THREE.Mesh(new THREE.CylinderGeometry(0.85, 0.85, 0.55, 16), handMat);
        handsGroup.add(hrPivot, minPivot, secPivot, capPin);
        wg.add(handsGroup);
        studio.rtHands = { hr: hrPivot, min: minPivot, sec: secPivot, rate: p.movementRate || 'auto-8hz' };

        // Sapphire Crystal + Soft Contact Shadow on Wrist Skin
        var glassMat = new THREE.MeshPhysicalMaterial({
            color: 0xffffff, transparent: true, opacity: 0.14, roughness: 0.04, metalness: 0.08
        });
        var glassGeo = isRect
            ? new THREE.PlaneGeometry(watchDia * 0.82, lugToLug * 0.70)
            : new THREE.CircleGeometry(dialR * 1.02, 48);
        glassGeo.rotateX(-Math.PI / 2);
        var glass = new THREE.Mesh(glassGeo, glassMat);
        glass.position.y = dialY + 0.75;
        wg.add(glass);

        var shGeo = new THREE.CircleGeometry(Math.max(watchR, lugToLug * 0.45) * 1.06, 40);
        shGeo.rotateX(-Math.PI / 2);
        var shMesh = new THREE.Mesh(shGeo, new THREE.MeshBasicMaterial({ color: 0x140803, transparent: true, opacity: 0.36 }));
        shMesh.position.y = -caseThick * 0.34;
        wg.add(shMesh);

        studio.watchGroup = wg;
        studio.scene.add(wg);

        // 360° Wrapped Bracelet & Bottom Clasp hugging exact wrist contour
        var sg = new THREE.Group();
        var centerY = (wristTopY + wristBotY) * 0.5;
        var ry = (wristTopY - wristBotY) * 0.5 + 1.15;
        var rz = wristHalfW + 1.25;
        sg.position.set(0, centerY, wristZC);

        var startTh = Math.atan2(Math.min(rz * 0.92, lugToLug * 0.44), ry);
        var endTh = Math.PI * 2 - startTh;
        var links = 30;
        var dTh = (endTh - startTh) / links;

        var mainKey = (strapType === 'gold') ? 'yellowgold'
            : (strapType === 'rosegold' ? 'rosegold'
            : (strapType === 'leather' ? 'leather'
            : (strapType === 'sport' ? (p.caseMetal === 'resin-navy' ? 'resin-navy' : 'sport') : (p.caseMetal === 'titanium' ? 'titanium' : 'steel'))));
        var mainStrapMat = createMetalMaterial(mainKey);
        var midStrapMat = (strapType === 'demi')
            ? createMetalMaterial(p.bezelMetal === 'rosegold' ? 'rosegold' : 'yellowgold')
            : mainStrapMat;

        for (var li = 0; li <= links; li++) {
            var th = startTh + li * dTh;
            if (Math.abs(th - Math.PI) < 0.15) continue;
            var py = ry * Math.cos(th);
            var pz = rz * Math.sin(th);
            var rotX = Math.atan2(rz * Math.cos(th), -ry * Math.sin(th));
            var segLen = Math.max(3.3, (2 * Math.PI * ((ry + rz) * 0.5)) / (links + 5));

            if (strapType === 'leather' || strapType === 'sport') {
                var bandSeg = new THREE.Mesh(new THREE.BoxGeometry(strapW, 2.3, segLen * 1.18), mainStrapMat);
                bandSeg.position.set(0, py, pz);
                bandSeg.rotation.x = rotX;
                sg.add(bandSeg);
            } else {
                var oW = strapW * 0.31, mW = strapW * 0.35;
                var l1 = new THREE.Mesh(new THREE.BoxGeometry(oW, 2.3, segLen), mainStrapMat);
                var l2 = new THREE.Mesh(new THREE.BoxGeometry(mW, 2.5, segLen), midStrapMat);
                var l3 = new THREE.Mesh(new THREE.BoxGeometry(oW, 2.3, segLen), mainStrapMat);
                l1.position.x = -(mW * 0.5 + oW * 0.5 + 0.25);
                l3.position.x = (mW * 0.5 + oW * 0.5 + 0.25);
                var lk = new THREE.Group();
                lk.add(l1, l2, l3);
                lk.position.set(0, py, pz);
                lk.rotation.x = rotX;
                sg.add(lk);
            }
        }

        var claspMetalKey = (strapType === 'gold') ? 'yellowgold' : (strapType === 'rosegold' ? 'rosegold' : 'steel');
        var claspMat = createMetalMaterial(claspMetalKey);
        var claspGrp = new THREE.Group();
        claspGrp.position.set(0, -(ry + 0.95), 0);
        if (strapType === 'leather' || strapType === 'sport') {
            claspGrp.add(new THREE.Mesh(new THREE.BoxGeometry(strapW + 2.8, 2.8, 11), claspMat));
            claspGrp.add(new THREE.Mesh(new THREE.BoxGeometry(2.0, 3.3, 12), accentMat));
        } else {
            claspGrp.add(new THREE.Mesh(new THREE.BoxGeometry(strapW + 1.8, 3.0, 22), claspMat));
            var lock = new THREE.Mesh(new THREE.BoxGeometry(strapW + 2.4, 3.5, 7.5), midStrapMat);
            lock.position.set(0, -0.25, 5);
            claspGrp.add(lock);
        }
        sg.add(claspGrp);

        studio.strapGroup = sg;
        studio.scene.add(sg);

        rebuildRulers3D(m, wristTopY, wristZC);
    }

    function rebuildRulers3D(m, wristTopY, wristZC) {
        if (!studio.scene) return;
        if (studio.rulerGroup) {
            studio.scene.remove(studio.rulerGroup);
            disposeGroup(studio.rulerGroup);
            studio.rulerGroup = null;
        }

        var rg = new THREE.Group();
        rg.visible = studio.showRuler;

        var barMatGold = new THREE.MeshBasicMaterial({ color: 0xE5C98B });
        var barMatAmber = new THREE.MeshBasicMaterial({ color: 0xFBBF24 });

        var wx = -Math.max(32, m.caseDia * 0.72);
        var wLine = new THREE.Mesh(new THREE.BoxGeometry(0.75, 0.75, m.wristWidthMm), barMatGold);
        wLine.position.set(wx, wristTopY + 1.8, wristZC);
        var wCap1 = new THREE.Mesh(new THREE.BoxGeometry(4.8, 0.75, 0.75), barMatGold);
        wCap1.position.set(wx, wristTopY + 1.8, wristZC - m.wristWidthMm / 2);
        var wCap2 = wCap1.clone();
        wCap2.position.z = wristZC + m.wristWidthMm / 2;
        rg.add(wLine, wCap1, wCap2);

        var lx = Math.max(25, m.caseDia * 0.62);
        var lLine = new THREE.Mesh(new THREE.BoxGeometry(0.75, 0.75, m.lugToLugMm), barMatAmber);
        lLine.position.set(lx, wristTopY + 4.2, wristZC);
        var lCap1 = new THREE.Mesh(new THREE.BoxGeometry(4.8, 0.75, 0.75), barMatAmber);
        lCap1.position.set(lx, wristTopY + 4.2, wristZC - m.lugToLugMm / 2);
        var lCap2 = lCap1.clone();
        lCap2.position.z = wristZC + m.lugToLugMm / 2;
        rg.add(lLine, lCap1, lCap2);

        studio.rulerGroup = rg;
        studio.scene.add(rg);
    }

    // =========================================================================
    // 4. PROMINENT HIGH-IMPACT FIT ADVISOR & FIXED PRODUCT SPEC SYNC
    // =========================================================================
    function mapRatioToGaugePos(ratio) {
        // Piecewise linear mapping onto 4 visual zones:
        // [0..26%]  -> ratio < 0.72 (Small / Dress)
        // [26..64%] -> ratio 0.72..0.85 (GOLDEN RATIO ZONE!)
        // [64..84%] -> ratio 0.85..0.95 (Sporty / Large)
        // [84..100%] -> ratio > 0.95 (Lug Overhang)
        if (ratio <= 0.72) {
            return Math.max(3, ((ratio - 0.54) / 0.18) * 26);
        }
        if (ratio <= 0.85) {
            return 26 + ((ratio - 0.72) / 0.13) * 38;
        }
        if (ratio <= 0.95) {
            return 64 + ((ratio - 0.85) / 0.10) * 20;
        }
        return Math.min(97, 84 + ((ratio - 0.95) / 0.15) * 14);
    }

    function updateFitAdvisor() {
        var m = calcMetrics();
        var p = m.profile;

        // Read-only fixed manufacturer specs
        if (byId('specFixedDia')) byId('specFixedDia').textContent = formatMm(m.caseDia) + ' mm';
        if (byId('specFixedL2L')) byId('specFixedL2L').textContent = formatMm(m.lugToLugMm) + ' mm';
        if (byId('specFixedThick')) byId('specFixedThick').textContent = formatMm(m.thicknessMm) + ' mm';
        if (byId('specFixedStrap')) byId('specFixedStrap').textContent = 'Dây nguyên bản: ' + (p.strapLabel || 'Chính hãng theo mẫu');

        // HUD & Sliders
        if (byId('tryonWristRulerVal')) byId('tryonWristRulerVal').textContent = formatMm(m.wristWidthMm) + ' mm';
        if (byId('tryonCaseDiaPill')) byId('tryonCaseDiaPill').textContent = formatMm(m.caseDia) + ' mm';
        if (byId('tryonLugRulerVal')) byId('tryonLugRulerVal').textContent = formatMm(m.lugToLugMm) + ' mm';
        if (byId('tryonWristReadout')) byId('tryonWristReadout').textContent = studio.wristCm.toFixed(1) + ' cm (~' + formatMm(m.wristWidthMm) + ' mm)';
        if (byId('tryonScaleText')) byId('tryonScaleText').textContent = '1:1 (mm thật 3D)';
        if (byId('tryonCoverText')) byId('tryonCoverText').textContent = m.pct + '%';

        var box = byId('tryonFitBox');
        var badge = byId('tryonFitBadge');
        var scoreEl = byId('tryonFitScoreVal');
        var coverKpi = byId('tryonFitCoverKpi');
        var pin = byId('tryonFitPin');
        var pinLabel = byId('tryonFitPinLabel');
        var desc = byId('tryonFitDesc');
        var suggest = byId('tryonFitSuggest');
        var finderLink = byId('tryonFinderLink');

        if (scoreEl) scoreEl.textContent = m.fitScore + '/100';
        if (coverKpi) coverKpi.textContent = m.pct + '% bề ngang tay';

        var pinLeft = mapRatioToGaugePos(m.ratio);
        if (pin) pin.style.left = pinLeft.toFixed(1) + '%';
        if (pinLabel) pinLabel.textContent = m.pct + '%';

        if (finderLink) {
            finderLink.href = 'Default.aspx?wrist=' + studio.wristCm.toFixed(1) + '#wristFinderSection';
        }

        if (!badge || !desc || !suggest) return;

        var idealMin = Math.max(22, Math.round((m.wristWidthMm * 0.72) / 1.18));
        var idealMax = Math.min(50, Math.round((m.wristWidthMm * 0.85) / 1.18));
        suggest.textContent = 'Chuẩn Tỷ lệ vàng cho cổ tay ' + studio.wristCm.toFixed(1) + ' cm: mặt từ ' + idealMin + ' mm – ' + idealMax + ' mm.';

        if (m.ratio > 0.95) {
            if (box) box.className = 'tryon-fit-box fit-theme-danger';
            badge.innerHTML = '&#9888; HƠI TO (TRÀN CÀNG)';
            badge.className = 'tryon-fit-badge is-danger';
            desc.innerHTML = 'Mẫu này có đường kính cố định <b>' + formatMm(m.caseDia) + ' mm</b> (càng <b>' + formatMm(m.lugToLugMm) + ' mm</b>), chiếm <b>' + m.pct + '%</b> bề ngang cổ tay (' + formatMm(m.wristWidthMm) + ' mm) nên hai đầu càng hơi nhô khỏi mép cổ tay.';
        } else if (m.ratio > 0.85) {
            if (box) box.className = 'tryon-fit-box fit-theme-warning';
            badge.innerHTML = '&#9889; ĐẬM CHẤT THỂ THAO';
            badge.className = 'tryon-fit-badge is-warning';
            desc.innerHTML = 'Mẫu <b>' + formatMm(m.caseDia) + ' mm</b> chiếm <b>' + m.pct + '%</b> bề ngang cổ tay — lên tay nổi bật, khỏe khoắn và nam tính theo phong cách Sport / Diver.';
        } else if (m.ratio >= 0.72) {
            if (box) box.className = 'tryon-fit-box fit-theme-good';
            badge.innerHTML = '&#10003; VỪA VẶN HOÀN HẢO';
            badge.className = 'tryon-fit-badge is-good';
            desc.innerHTML = '<b>Đạt chuẩn Tỷ lệ vàng Thụy Sĩ (' + m.pct + '% bề ngang cổ tay):</b> hai đầu càng (<b>' + formatMm(m.lugToLugMm) + ' mm</b>) ôm gọn hoàn mỹ trên mặt cổ tay và dây đeo ôm khít 360°.';
        } else {
            if (box) box.className = 'tryon-fit-box fit-theme-small';
            badge.innerHTML = '&#10022; NHỎ GỌN (THANH LỊCH)';
            badge.className = 'tryon-fit-badge is-small';
            desc.innerHTML = 'Mẫu <b>' + formatMm(m.caseDia) + ' mm</b> chiếm <b>' + m.pct + '%</b> bề ngang cổ tay — lên tay tinh tế kiểu Dress Watch cổ điển, rất gọn dưới cổ tay áo sơ mi.';
        }
    }

    // =========================================================================
    // 5. THREE.JS WEBGL INIT, CAMERA PRESETS & RENDER LOOP
    // =========================================================================
    function initWebGL() {
        var canvas = byId('tryonWebGLCanvas');
        var stage = byId('tryonStage3D');
        if (!canvas || !stage || !window.THREE) return;

        var w = stage.clientWidth || 540;
        var h = stage.clientHeight || 375;

        var renderer = new THREE.WebGLRenderer({
            canvas: canvas,
            antialias: true,
            alpha: false,
            preserveDrawingBuffer: true
        });
        renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
        renderer.setSize(w, h, false);
        renderer.outputEncoding = THREE.sRGBEncoding;
        renderer.toneMapping = THREE.ACESFilmicToneMapping;
        renderer.toneMappingExposure = 1.02;

        var scene = new THREE.Scene();
        scene.background = srgbColor(0x0D1118);
        studio.envMap = createStudioEnv(renderer);

        scene.add(new THREE.HemisphereLight(0xFFFBF5, 0x1E2636, 0.72));

        var keyLight = new THREE.DirectionalLight(0xFFF7EB, 0.88);
        keyLight.position.set(50, 155, 85);
        scene.add(keyLight);

        var fillLight = new THREE.DirectionalLight(0xE2E8F0, 0.36);
        fillLight.position.set(-95, 65, -80);
        scene.add(fillLight);

        var underLight = new THREE.DirectionalLight(0xFDE68A, 0.48);
        underLight.position.set(20, -130, 45);
        scene.add(underLight);

        var camera = new THREE.PerspectiveCamera(34, w / h, 1, 1400);
        camera.position.set(42, 148, 112);

        var controls = new THREE.OrbitControls(camera, canvas);
        controls.enableDamping = true;
        controls.dampingFactor = 0.08;
        controls.enablePan = false;
        controls.minDistance = 75;
        controls.maxDistance = 360;
        controls.target.set(26, 0, 2);
        controls.update();

        studio.renderer = renderer;
        studio.scene = scene;
        studio.camera = camera;
        studio.controls = controls;

        // Photorealistic 3D Human Hand (Male or Female depending on product gender)
        var handGeo = buildPhotoreal3DHandGeometry(studio.handGender);
        studio.dorsalMat = new THREE.MeshStandardMaterial({
            color: 0xD29B78, roughness: 0.72, metalness: 0.01, envMap: studio.envMap, envMapIntensity: 0.12
        });
        studio.volarMat = new THREE.MeshStandardMaterial({
            color: 0xD8A484, roughness: 0.74, metalness: 0.01, envMap: studio.envMap, envMapIntensity: 0.10
        });
        studio.handMesh = new THREE.Mesh(handGeo, [studio.dorsalMat, studio.volarMat]);

        studio.armGroup = new THREE.Group();
        studio.armGroup.add(studio.handMesh);
        scene.add(studio.armGroup);

        // Load Real Dorsal & Volar Skin Textures for active gender
        loadSkinPair(studio.handGender);

        studio.webglReady = true;
        var loadBadge = byId('tryonLoadingBadge');
        if (loadBadge) loadBadge.style.display = 'none';

        rebuildSleeve();
        rebuildWatchAndStrap();
        updateFitAdvisor();
        startLoop();
    }

    function updateHands() {
        if (!studio.rtHands) return;
        var now = new Date();
        var sec = (studio.rtHands.rate === 'quartz-1hz')
            ? now.getSeconds()
            : (now.getSeconds() + now.getMilliseconds() / 1000);
        var min = now.getMinutes() + sec / 60;
        var hr = (now.getHours() % 12) + min / 60;

        studio.rtHands.hr.rotation.y = -(hr / 12) * Math.PI * 2;
        studio.rtHands.min.rotation.y = -(min / 60) * Math.PI * 2;
        studio.rtHands.sec.rotation.y = -(sec / 60) * Math.PI * 2;
    }

    function startLoop() {
        if (studio.animId) return;
        function tick() {
            studio.animId = requestAnimationFrame(tick);
            var modal = byId('wristTryOnModal');
            if (!modal || !modal.classList.contains('show')) return;

            if (studio.camTween) {
                var t = Math.min(1, (performance.now() - studio.camTween.start) / 460);
                var ease = 1 - Math.pow(1 - t, 3);
                studio.camera.position.lerpVectors(studio.camTween.fromPos, studio.camTween.toPos, ease);
                studio.controls.target.lerpVectors(studio.camTween.fromTarget, studio.camTween.toTarget, ease);
                if (t >= 1) studio.camTween = null;
            }

            updateHands();
            studio.controls.update();
            studio.renderer.render(studio.scene, studio.camera);
        }
        tick();
    }

    function resizeRenderer() {
        if (!studio.webglReady || !studio.renderer || !studio.camera) return;
        var stage = byId('tryonStage3D');
        if (!stage) return;
        var w = stage.clientWidth;
        var h = stage.clientHeight;
        if (w > 0 && h > 0) {
            studio.camera.aspect = w / h;
            studio.camera.updateProjectionMatrix();
            studio.renderer.setSize(w, h, false);
        }
    }

    function snapAngle(preset, btnEl) {
        if (!studio.webglReady) return;
        var btns = document.querySelectorAll('.tryon-angle-btns .tryon-chip-btn');
        for (var i = 0; i < btns.length; i++) {
            if (btns[i].id !== 'btnTryonRuler') btns[i].classList.remove('active');
        }
        if (btnEl) btnEl.classList.add('active');

        var target = new THREE.Vector3(26, 0, 2);
        var toPos = new THREE.Vector3(42, 148, 112);

        if (preset === 'top') {
            toPos.set(28, 225, 4);
            target.set(28, 0, 2);
        } else if (preset === 'hero') {
            toPos.set(42, 148, 112);
            target.set(26, 0, 2);
        } else if (preset === 'side') {
            toPos.set(55, 28, 185);
            target.set(24, 2, 0);
        } else if (preset === 'clasp') {
            toPos.set(22, -175, 80);
            target.set(16, -8, 0);
        }

        studio.camTween = {
            start: performance.now(),
            fromPos: studio.camera.position.clone(),
            toPos: toPos,
            fromTarget: studio.controls.target.clone(),
            toTarget: target
        };
    }

    function syncActiveButtons(selector, attr, val) {
        var list = document.querySelectorAll(selector);
        for (var i = 0; i < list.length; i++) {
            list[i].classList.toggle('active', list[i].getAttribute(attr) === val);
        }
    }

    function bindEventsOnce() {
        if (studio.eventsBound) return;
        studio.eventsBound = true;

        var wristSlider = byId('tryonWristSlider');
        if (wristSlider) {
            wristSlider.addEventListener('input', function () {
                studio.wristCm = parseFloat(this.value) || 16.5;
                if (studio.webglReady) {
                    rebuildWatchAndStrap();
                }
                updateFitAdvisor();
            });
        }

        window.addEventListener('resize', resizeRenderer);
        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') {
                var modal = byId('wristTryOnModal');
                if (modal && modal.classList.contains('show')) {
                    closeModal();
                }
            }
        });
    }

    function openModal(optionalWristCm) {
        var modal = byId('wristTryOnModal');
        if (!modal) return;

        bindEventsOnce();
        var cfg = getConfig();
        studio.profile = getProductProfile(cfg);

        if (!modal.dataset.userEdited) {
            studio.handGender = resolveDefaultHandGender(cfg);
            studio.strapMode = 'auto';
            syncActiveButtons('.tryon-strap-btn', 'data-strap', 'auto');
            applyHandGenderUI(typeof optionalWristCm !== 'number' || isNaN(optionalWristCm));
            modal.dataset.userEdited = '1';
        }

        if (typeof optionalWristCm === 'number' && !isNaN(optionalWristCm)) {
            var rng = getWristRange(studio.handGender);
            studio.wristCm = Math.min(rng.max, Math.max(rng.min, optionalWristCm));
            if (byId('tryonWristSlider')) byId('tryonWristSlider').value = studio.wristCm.toFixed(1);
        }

        if (byId('tryonProductSubtitle')) {
            byId('tryonProductSubtitle').textContent = (cfg.title || 'Đồng hồ KevLouis') + (cfg.priceText ? ' • ' + cfg.priceText : '');
        }

        var btnCart = byId('btnTryonAddCart');
        if (btnCart && cfg.inStock === false) {
            btnCart.disabled = true;
            btnCart.textContent = 'Tạm hết hàng';
        }

        updateFitAdvisor();
        modal.classList.add('show');
        document.body.style.overflow = 'hidden';

        if (!studio.webglReady) {
            setTimeout(initWebGL, 40);
        } else {
            resizeRenderer();
            rebuildWatchAndStrap();
            updateFitAdvisor();
        }
    }

    function closeModal() {
        var modal = byId('wristTryOnModal');
        if (modal) {
            modal.classList.remove('show');
            document.body.style.overflow = '';
        }
    }

    function toggleRuler() {
        studio.showRuler = !studio.showRuler;
        var btn = byId('btnTryonRuler');
        if (btn) {
            btn.textContent = 'Thước mm: ' + (studio.showRuler ? 'Bật' : 'Tắt');
            btn.classList.toggle('active', studio.showRuler);
        }
        if (studio.rulerGroup) studio.rulerGroup.visible = studio.showRuler;
        var hud = byId('tryonHudRuler');
        if (hud) hud.style.display = studio.showRuler ? 'flex' : 'none';
    }

    function setHandGender(gender, btnEl) {
        var g = (gender === 'female') ? 'female' : 'male';
        studio.handGender = g;
        applyHandGenderUI(true);
        if (btnEl) btnEl.classList.add('active');

        if (studio.webglReady && studio.handMesh) {
            studio.handMesh.geometry = buildPhotoreal3DHandGeometry(g);
            loadSkinPair(g);
            rebuildWatchAndStrap();
        }
        updateFitAdvisor();
    }

    function setSkin(skinKey, btnEl) {
        studio.skin = skinKey;
        syncActiveButtons('.tryon-skin-swatch', 'data-skin', skinKey);
        if (btnEl) btnEl.classList.add('active');
        applySkinToneTextures();
    }

    function setSleeve(sleeveKey, btnEl) {
        studio.sleeve = sleeveKey;
        syncActiveButtons('.tryon-sleeve-btn', 'data-sleeve', sleeveKey);
        if (btnEl) btnEl.classList.add('active');
        rebuildSleeve();
    }

    function setStrap(strapKey, btnEl) {
        studio.strapMode = strapKey;
        syncActiveButtons('.tryon-strap-btn', 'data-strap', strapKey);
        if (btnEl) btnEl.classList.add('active');
        rebuildWatchAndStrap();
    }

    function addToCartFromModal() {
        closeModal();
        var realBtn = document.querySelector('[id$="_btnAddToCart"], #btnAddToCart');
        if (realBtn && !realBtn.disabled) {
            realBtn.click();
        }
    }

    function exportPng() {
        if (!studio.webglReady || !studio.renderer) return;
        var cfg = getConfig();
        var m = calcMetrics();

        studio.renderer.render(studio.scene, studio.camera);
        var glCanvas = studio.renderer.domElement;

        var out = document.createElement('canvas');
        out.width = 880;
        out.height = 550;
        var ctx = out.getContext('2d');

        ctx.fillStyle = '#0b0d10';
        ctx.fillRect(0, 0, out.width, out.height);
        ctx.drawImage(glCanvas, 20, 76, 840, 420);

        ctx.strokeStyle = 'rgba(197, 160, 89, 0.58)';
        ctx.lineWidth = 2;
        ctx.strokeRect(12, 12, out.width - 24, out.height - 24);

        ctx.fillStyle = '#c5a059';
        ctx.font = 'bold 13px Arial, sans-serif';
        ctx.fillText('KEVLOUIS HAUTE HORLOGERIE • 3D WRIST STUDIO 360°', 28, 38);

        ctx.fillStyle = '#f8f6f2';
        ctx.font = 'bold 19px Georgia, serif';
        ctx.fillText(cfg.title || 'Đồng Hồ KevLouis', 28, 62);

        var badge = byId('tryonFitBadge');
        var fitLabel = badge ? badge.textContent : '';
        ctx.fillStyle = '#e5c98b';
        ctx.font = 'bold 13px Arial, sans-serif';
        ctx.fillText(
            'Cổ tay: ' + studio.wristCm.toFixed(1) + ' cm (~' + formatMm(m.wristWidthMm) + ' mm)  |  ' +
            'Mặt cố định: ' + formatMm(m.caseDia) + ' mm (L2L ' + formatMm(m.lugToLugMm) + ' mm)  |  ' +
            'Độ phủ: ' + m.pct + '% — ' + fitLabel,
            28,
            out.height - 24
        );

        try {
            var link = document.createElement('a');
            link.download = 'kevlouis-3d-tryon-' + (cfg.productId || 'watch') + '-' + studio.wristCm.toFixed(1) + 'cm.png';
            link.href = out.toDataURL('image/png');
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        } catch (err) {
            alert('Không thể xuất ảnh trên trình duyệt này: ' + err.message);
        }
    }

    // Initialize gender-aware launch button & check URL query parameters (?wrist=17.5&tryon=1)
    document.addEventListener('DOMContentLoaded', function () {
        var cfg = getConfig();
        studio.handGender = resolveDefaultHandGender(cfg);
        applyHandGenderUI(true);

        try {
            var params = new URLSearchParams(window.location.search || '');
            var wParam = parseFloat(params.get('wrist'));
            if (!isNaN(wParam) && wParam >= 12.0 && wParam <= 22.0) {
                var rng = getWristRange(studio.handGender);
                studio.wristCm = Math.min(rng.max, Math.max(rng.min, wParam));
                var sl = byId('tryonWristSlider');
                if (sl) sl.value = studio.wristCm.toFixed(1);
            }
            if (params.get('tryon') === '1') {
                setTimeout(function () { openModal(studio.wristCm); }, 180);
            }
        } catch (e) { /* Ignore older URLSearchParams absence */ }
    });

    window.WristTryOn = {
        open: openModal,
        close: closeModal,
        snapAngle: snapAngle,
        toggleRuler: toggleRuler,
        setHandGender: setHandGender,
        setSkin: setSkin,
        setSleeve: setSleeve,
        setStrap: setStrap,
        exportPng: exportPng,
        addToCart: addToCartFromModal
    };

    window.openWristTryOnModal = openModal;
    window.closeWristTryOnModal = closeModal;
})(window, document);
