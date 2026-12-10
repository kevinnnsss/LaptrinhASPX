/* ==========================================================================
   KEVLOUIS 3D WATCH PRODUCT VIEWER (THREE.JS WEBGL - 100% OFFLINE)
   - Sketchfab-grade 360 interactive 3D models tailored to all 19 watches
   - Manufacturer-accurate bracelets, clasps, casebacks & real-time movements
   - Seamless switching between Live Real-Time 3D, 10:10 Studio 3D & Real Photos
   ========================================================================== */
(function (window, document) {
    'use strict';

    var viewer = {
        initialized: false,
        activeMode: '3d',       // '3d' | 'photo'
        faceMode: 'realtime',   // 'realtime' | 'photo'
        autoRotate: false,
        isFullscreen: false,
        renderer: null,
        scene: null,
        camera: null,
        controls: null,
        watchRoot: null,
        camTween: null,
        animHandle: null,
        rotorPivot: null,
        balancePivot: null,
        gear1: null,
        gear2: null,
        rtHands: null,
        lcdObj: null,
        dialMat: null,
        photoBezelMat: null,
        texCache: {},
        studioEnv: null,
        profile: null,
        baseDist: 108,
        clock: null,
        lastSecStr: ''
    };

    function byId(id) {
        return document.getElementById(id);
    }

    function hasWebGL() {
        try {
            var c = document.createElement('canvas');
            return !!(window.WebGLRenderingContext && (c.getContext('webgl') || c.getContext('experimental-webgl')));
        } catch (e) {
            return false;
        }
    }

    // =========================================================================
    // 1. STUDIO HDRI ENVIRONMENT & PROCEDURAL SURFACE MAPS
    // =========================================================================
    function createStudioEnv(renderer) {
        var c = document.createElement('canvas');
        c.width = 1024;
        c.height = 512;
        var ctx = c.getContext('2d');

        var bg = ctx.createLinearGradient(0, 0, 0, 512);
        bg.addColorStop(0.0, '#F5F7FA');
        bg.addColorStop(0.32, '#D3DBE6');
        bg.addColorStop(0.55, '#8A95A5');
        bg.addColorStop(0.80, '#5A6475');
        bg.addColorStop(1.0, '#384150');
        ctx.fillStyle = bg;
        ctx.fillRect(0, 0, 1024, 512);

        function softbox(x, y, w, h, col, blurPx) {
            ctx.save();
            ctx.filter = 'blur(' + blurPx + 'px)';
            ctx.fillStyle = col;
            ctx.fillRect(x, y, w, h);
            ctx.restore();
        }

        softbox(40, 18, 420, 110, 'rgba(255,255,255,0.98)', 16);
        softbox(540, 22, 420, 105, 'rgba(255,250,240,0.96)', 16);
        softbox(15, 135, 190, 240, 'rgba(255,255,255,0.88)', 20);
        softbox(815, 130, 190, 240, 'rgba(255,244,224,0.86)', 20);
        softbox(380, 165, 260, 190, 'rgba(255,252,245,0.72)', 22);
        softbox(240, 320, 120, 90, 'rgba(40,48,62,0.55)', 14);
        softbox(680, 320, 120, 90, 'rgba(40,48,62,0.55)', 14);

        var tex = new THREE.CanvasTexture(c);
        tex.mapping = THREE.EquirectangularReflectionMapping;
        tex.encoding = THREE.sRGBEncoding;

        var pmrem = new THREE.PMREMGenerator(renderer);
        pmrem.compileEquirectangularShader();
        var rt = pmrem.fromEquirectangular(tex);
        tex.dispose();
        pmrem.dispose();
        return rt.texture;
    }

    function createBrushedMap() {
        var c = document.createElement('canvas');
        c.width = 512;
        c.height = 512;
        var ctx = c.getContext('2d');
        ctx.fillStyle = '#808080';
        ctx.fillRect(0, 0, 512, 512);
        for (var i = 0; i < 3000; i++) {
            var v = Math.floor(105 + Math.random() * 50);
            ctx.fillStyle = 'rgb(' + v + ',' + v + ',' + v + ')';
            ctx.fillRect(Math.random() * 512, Math.random() * 512, 1, 30 + Math.random() * 140);
        }
        var tex = new THREE.CanvasTexture(c);
        tex.wrapS = THREE.RepeatWrapping;
        tex.wrapT = THREE.RepeatWrapping;
        tex.repeat.set(0.08, 0.08);
        return tex;
    }

    function createLeatherCrocoMap() {
        var c = document.createElement('canvas');
        c.width = 256;
        c.height = 256;
        var ctx = c.getContext('2d');
        ctx.fillStyle = '#B0B0B0';
        ctx.fillRect(0, 0, 256, 256);
        var cw = 256 / 6, ch = 256 / 8;
        for (var r = 0; r < 8; r++) {
            for (var col = 0; col < 6; col++) {
                ctx.fillStyle = '#DCDCDC';
                ctx.fillRect(col * cw + 3, r * ch + 3, cw - 6, ch - 6);
                ctx.strokeStyle = '#383838';
                ctx.lineWidth = 3;
                ctx.strokeRect(col * cw + 1.5, r * ch + 1.5, cw - 3, ch - 3);
            }
        }
        var tex = new THREE.CanvasTexture(c);
        tex.wrapS = THREE.RepeatWrapping;
        tex.wrapT = THREE.RepeatWrapping;
        tex.repeat.set(1, 3);
        return tex;
    }

    function createResinRibMap() {
        var c = document.createElement('canvas');
        c.width = 256;
        c.height = 256;
        var ctx = c.getContext('2d');
        ctx.fillStyle = '#808080';
        ctx.fillRect(0, 0, 256, 256);
        for (var y = 0; y < 256; y += 22) {
            ctx.fillStyle = '#C8C8C8';
            ctx.fillRect(10, y + 4, 236, 10);
            ctx.fillStyle = '#404040';
            ctx.fillRect(10, y + 14, 236, 5);
        }
        var tex = new THREE.CanvasTexture(c);
        tex.wrapS = THREE.RepeatWrapping;
        tex.wrapT = THREE.RepeatWrapping;
        tex.repeat.set(1, 1.4);
        return tex;
    }

    function createCasebackTextTexture(brandName) {
        var c = document.createElement('canvas');
        c.width = 1024;
        c.height = 1024;
        var ctx = c.getContext('2d');
        ctx.fillStyle = '#CFD6DF';
        ctx.fillRect(0, 0, 1024, 1024);

        ctx.save();
        ctx.translate(512, 512);
        var label = '• ' + (brandName || 'KEVLOUIS').toUpperCase() + ' • SAPPHIRE CRYSTAL • STAINLESS STEEL 316L • WATER RESISTANT ';
        ctx.font = '700 26px "Segoe UI", Arial, sans-serif';
        ctx.fillStyle = '#334155';
        ctx.textAlign = 'center';
        ctx.textBaseline = 'middle';
        for (var i = 0; i < label.length; i++) {
            var a = (i / label.length) * Math.PI * 2 - Math.PI / 2;
            ctx.save();
            ctx.rotate(a);
            ctx.translate(0, -440);
            ctx.fillText(label[i], 0, 0);
            ctx.restore();
        }
        ctx.restore();

        var tex = new THREE.CanvasTexture(c);
        tex.encoding = THREE.sRGBEncoding;
        return tex;
    }

    function createSolidCasebackCenterTexture(p) {
        var c = document.createElement('canvas');
        c.width = 512;
        c.height = 512;
        var ctx = c.getContext('2d');
        var isGold = (p.caseMetal === 'yellowgold'), isRose = (p.caseMetal === 'rosegold');
        var g = ctx.createRadialGradient(256, 256, 10, 256, 256, 256);
        if (isGold) {
            g.addColorStop(0, '#FBE69E'); g.addColorStop(0.7, '#D9B45A'); g.addColorStop(1, '#B38C36');
        } else if (isRose) {
            g.addColorStop(0, '#FAD4C0'); g.addColorStop(0.7, '#D9A084'); g.addColorStop(1, '#B57B60');
        } else {
            g.addColorStop(0, '#E2E8F0'); g.addColorStop(0.7, '#B8C1CE'); g.addColorStop(1, '#94A3B8');
        }
        ctx.fillStyle = g;
        ctx.fillRect(0, 0, 512, 512);

        ctx.strokeStyle = 'rgba(15,23,42,0.22)';
        ctx.lineWidth = 3;
        ctx.beginPath();
        ctx.arc(256, 256, 206, 0, Math.PI * 2);
        ctx.stroke();

        ctx.fillStyle = '#1E293B';
        ctx.textAlign = 'center';
        ctx.font = '700 30px Georgia, serif';
        ctx.fillText((p.brand || 'KEVLOUIS').toUpperCase(), 256, 198, 300);
        ctx.font = '700 18px "Segoe UI", Arial, sans-serif';
        ctx.fillText(p.caseDia + ' MM', 256, 236);
        ctx.font = '600 15px "Segoe UI", Arial, sans-serif';
        ctx.fillText(p.casebackLabel || 'STAINLESS STEEL', 256, 272, 330);
        ctx.font = '700 14px "Segoe UI", Arial, sans-serif';
        ctx.fillText('KEVLOUIS AUTHENTIC', 256, 314);

        var tex = new THREE.CanvasTexture(c);
        tex.encoding = THREE.sRGBEncoding;
        return tex;
    }

    function setTexSRGB(t) {
        if (!t) return t;
        if (THREE.SRGBColorSpace) t.colorSpace = THREE.SRGBColorSpace;
        else if (THREE.sRGBEncoding) t.encoding = THREE.sRGBEncoding;
        return t;
    }

    function srgbColor(val) {
        var c = new THREE.Color(val);
        if (!THREE.SRGBColorSpace && c.convertSRGBToLinear) c.convertSRGBToLinear();
        return c;
    }

    // =========================================================================
    // 2. DIAL & BEZEL TEXTURE LOADER (1024PX REALTIME CLEANED vs 10:10 STUDIO)
    // =========================================================================
    function loadCroppedDialFromPhoto(img, p) {
        var iw = img.naturalWidth || img.width, ih = img.naturalHeight || img.height;
        var crop = p.photoCrop || { cx: 0.5, cy: 0.5, dialR: 0.21, bezelR: 0.26 };
        var dc = document.createElement('canvas');
        dc.width = 1024; dc.height = 1024;
        var dctx = dc.getContext('2d');
        var cx = crop.cx * iw, cy = crop.cy * ih;
        var dr = (crop.dialR || 0.20) * iw;
        dctx.drawImage(img, cx - dr, cy - dr, dr * 2, dr * 2, 0, 0, 1024, 1024);
        var tex = setTexSRGB(new THREE.CanvasTexture(dc));
        tex.anisotropy = 8;
        return tex;
    }

    function buildBezelTextureFromPhoto(img, p) {
        var crop = p.photoCrop || {};
        if (!crop.bezelR) return null;
        var iw = img.naturalWidth || img.width, ih = img.naturalHeight || img.height;
        var bc = document.createElement('canvas');
        bc.width = 1024; bc.height = 1024;
        var bctx = bc.getContext('2d');
        var br = crop.bezelR * iw;
        bctx.drawImage(img, crop.cx * iw - br, crop.cy * ih - br, br * 2, br * 2, 0, 0, 1024, 1024);

        if (p.bezelType === 'photo-bezel-octagon') {
            try {
                var imgD = bctx.getImageData(0, 0, 1024, 1024), dd = imgD.data;
                for (var py = 0; py < 1024; py++) {
                    for (var px = 0; px < 1024; px++) {
                        var dx = px - 512, dy = py - 512;
                        if (dx * dx + dy * dy > 436 * 436) {
                            var ii = (py * 1024 + px) * 4;
                            if (dd[ii] > 185 && dd[ii + 1] > 185 && dd[ii + 2] > 185) {
                                dd[ii] = 20; dd[ii + 1] = 24; dd[ii + 2] = 30;
                            }
                        }
                    }
                }
                bctx.putImageData(imgD, 0, 0);
            } catch (e) { /* Ignore if canvas tainted on unexpected remote image */ }
        }

        var bezTex = setTexSRGB(new THREE.CanvasTexture(bc));
        bezTex.anisotropy = 8;
        return bezTex;
    }

    function makeImgTexture(imgEl) {
        var t = new THREE.Texture(imgEl);
        t.needsUpdate = true;
        setTexSRGB(t);
        t.anisotropy = 8;
        return t;
    }

    function loadWatchTextures(p, faceMode, onReady) {
        var key = (p.id || 0) + '_' + faceMode;
        if (viewer.texCache[key]) {
            onReady(viewer.texCache[key].dial, viewer.texCache[key].bezel);
            return;
        }

        var refSrc = p.studioPhotoUrl || p.imageUrl;
        function finishWithRefPhoto(photoImg) {
            var resolveBezel = function (cb) {
                if (p.cleanBezelUrl) {
                    var bImg = new Image();
                    bImg.crossOrigin = 'anonymous';
                    bImg.onload = function () { cb(makeImgTexture(bImg)); };
                    bImg.onerror = function () { cb(photoImg ? buildBezelTextureFromPhoto(photoImg, p) : null); };
                    bImg.src = p.cleanBezelUrl;
                } else {
                    cb(photoImg ? buildBezelTextureFromPhoto(photoImg, p) : null);
                }
            };

            resolveBezel(function (bezelTex) {
                if (faceMode === 'realtime' && p.cleanDialUrl) {
                    var cleanImg = new Image();
                    cleanImg.crossOrigin = 'anonymous';
                    cleanImg.onload = function () {
                        var dialTex = makeImgTexture(cleanImg);
                        viewer.texCache[key] = { dial: dialTex, bezel: bezelTex };
                        onReady(dialTex, bezelTex);
                    };
                    cleanImg.onerror = function () {
                        var fallbackDial = photoImg ? loadCroppedDialFromPhoto(photoImg, p) : null;
                        viewer.texCache[key] = { dial: fallbackDial, bezel: bezelTex };
                        onReady(fallbackDial, bezelTex);
                    };
                    cleanImg.src = p.cleanDialUrl;
                } else {
                    var photoDial = photoImg ? loadCroppedDialFromPhoto(photoImg, p) : null;
                    viewer.texCache[key] = { dial: photoDial, bezel: bezelTex };
                    onReady(photoDial, bezelTex);
                }
            });
        }

        var photoImg = new Image();
        photoImg.crossOrigin = 'anonymous';
        photoImg.onload = function () { finishWithRefPhoto(photoImg); };
        photoImg.onerror = function () {
            if (p.studioPhotoUrl && p.imageUrl && refSrc !== p.imageUrl) {
                var fbImg = new Image();
                fbImg.crossOrigin = 'anonymous';
                fbImg.onload = function () { finishWithRefPhoto(fbImg); };
                fbImg.onerror = function () { finishWithRefPhoto(null); };
                fbImg.src = p.imageUrl;
            } else {
                finishWithRefPhoto(null);
            }
        };
        photoImg.src = refSrc;
    }

    // =========================================================================
    // 3. MATERIAL FACTORY (TRUE SRGB + METALLIC-ONLY HDRI ENVMAP)
    // =========================================================================
    function createMaterialSet(p, brushedMap, envMap) {
        var palette = {
            steel:        { base: 0xD8DDE4, polish: 0xEEF2F7, metalness: 0.90, rough: 0.24 },
            titanium:     { base: 0xC6CCD3, polish: 0xE4E8EE, metalness: 0.86, rough: 0.24 },
            yellowgold:   { base: 0xEDBE4D, polish: 0xFFE07D, metalness: 0.90, rough: 0.18 },
            rosegold:     { base: 0xE39B74, polish: 0xF7C6AB, metalness: 0.90, rough: 0.18 },
            'resin-black':{ base: 0x15181E, polish: 0x1B1F27, metalness: 0.04, rough: 0.76 },
            'resin-navy': { base: 0x162032, polish: 0x1D2940, metalness: 0.04, rough: 0.74 }
        };

        var cs = palette[p.caseMetal] || palette.steel;
        var bs = palette[p.bezelMetal] || cs;
        var crs = palette[p.crownMetal] || bs;
        var isRes = (p.caseMetal === 'resin-black' || p.caseMetal === 'resin-navy');
        var bRes = (p.bezelMetal && p.bezelMetal.indexOf('resin') === 0);
        var mEnv = envMap || null;

        return {
            envMap: mEnv,
            caseBrushed: new THREE.MeshStandardMaterial({
                color: srgbColor(cs.base), metalness: cs.metalness, roughness: cs.rough,
                bumpMap: isRes ? null : brushedMap, bumpScale: isRes ? 0 : 0.04,
                envMap: isRes ? null : mEnv, envMapIntensity: isRes ? 0.0 : 1.25
            }),
            casePolish: new THREE.MeshStandardMaterial({
                color: srgbColor(cs.polish), metalness: isRes ? 0.05 : 0.92, roughness: isRes ? 0.70 : 0.15,
                envMap: isRes ? null : mEnv, envMapIntensity: isRes ? 0.0 : 1.35
            }),
            bezelPolish: new THREE.MeshStandardMaterial({
                color: srgbColor(bs.polish), metalness: bRes ? 0.05 : 0.92, roughness: bRes ? 0.72 : 0.14,
                envMap: bRes ? null : mEnv, envMapIntensity: bRes ? 0.0 : 1.35
            }),
            bezelBrushed: new THREE.MeshStandardMaterial({
                color: srgbColor(bs.base), metalness: bRes ? 0.04 : 0.88, roughness: bRes ? 0.78 : 0.25,
                envMap: bRes ? null : mEnv, envMapIntensity: bRes ? 0.0 : 1.20
            }),
            crownMat: new THREE.MeshStandardMaterial({
                color: srgbColor(crs.polish), metalness: 0.92, roughness: 0.15,
                envMap: mEnv, envMapIntensity: 1.35
            }),
            roseAccent: new THREE.MeshStandardMaterial({
                color: srgbColor(0xE8A37E), metalness: 0.92, roughness: 0.15,
                envMap: mEnv, envMapIntensity: 1.35
            }),
            steelBuckle: new THREE.MeshStandardMaterial({
                color: srgbColor(0xDCE2EA), metalness: 0.90, roughness: 0.18,
                envMap: mEnv, envMapIntensity: 1.30
            })
        };
    }

    // =========================================================================
    // 4. SCULPTED FACETED 3D HANDS & DIGITAL LCD OVERLAY
    // =========================================================================
    function makeFacetedDauphineGeo(len, tailLen, maxW, height) {
        var verts = [];
        var addTri = function (a, b, c) {
            verts.push(a[0], a[1], a[2], b[0], b[1], b[2], c[0], c[1], c[2]);
        };
        var btL = [-maxW * 0.36, -tailLen, 0], btR = [maxW * 0.36, -tailLen, 0];
        var mL  = [-maxW * 0.60, len * 0.10, 0], mR  = [maxW * 0.60, len * 0.10, 0];
        var tip = [0, len, 0.02];
        var spT = [0, -tailLen * 0.90, height], spM = [0, len * 0.12, height];
        addTri(btL, mL, spM);
        addTri(btL, spM, spT);
        addTri(mL, tip, spM);
        addTri(btR, spT, spM);
        addTri(btR, spM, mR);
        addTri(mR, spM, tip);
        addTri(btR, mR, mL);
        addTri(btR, mL, btL);
        addTri(mR, tip, mL);
        addTri(btL, spT, btR);

        var geo = new THREE.BufferGeometry();
        geo.setAttribute('position', new THREE.Float32BufferAttribute(verts, 3));
        geo.computeVertexNormals();
        return geo;
    }

    function extrudeHandShape(shape, depth) {
        return new THREE.ExtrudeGeometry(shape, {
            depth: depth,
            bevelEnabled: true,
            bevelThickness: Math.min(0.06, depth * 0.32),
            bevelSize: 0.05,
            bevelSegments: 2,
            curveSegments: 24
        });
    }

    function buildRealTimeHands(p, dialRadius, dialZ, mats) {
        var grp = new THREE.Group();
        var pin = p.pinion || [0.5, 0.5];
        var offX = (pin[0] - 0.5) * dialRadius * 2;
        var offY = (0.5 - pin[1]) * dialRadius * 2;
        grp.position.set(offX, offY, dialZ + 0.42);

        var arch = p.handArchetype || 'dauphine-silver';
        var style = p.handStyle || 'dauphine';
        var isBlue  = (arch === 'dauphine-blue' || style === 'presage-dauphine');
        var isRose  = (arch === 'dauphine-rose' || arch === 'rolex-baton-rose' || arch === 'rolex-gmt' || arch === 'rolex-daytona' || style.indexOf('rosegold') === 0);
        var isGold  = (arch === 'rolex-baton-gold' || arch === 'alpinist-cathedral' || style.indexOf('gold') === 0 || style === 'cathedral-gold');
        var isBlack = (arch === 'tank-black' || style === 'tank-black');

        var handColor = 0xECEFF5, handMetal = 0.94, handRough = 0.14;
        if (isBlue)  { handColor = 0x103B7C; handRough = 0.15; }
        else if (isRose)  { handColor = 0xE8A17A; }
        else if (isGold)  { handColor = 0xF0C250; }
        else if (isBlack) { handColor = 0x161B24; handMetal = 0.32; handRough = 0.22; }
        else if (arch === 'gshock-sport') { handColor = 0xDCE2EC; handMetal = 0.55; handRough = 0.32; }

        var mEnv = (mats && mats.envMap) ? mats.envMap : null;
        var hMat = new THREE.MeshStandardMaterial({
            color: srgbColor(handColor),
            metalness: handMetal,
            roughness: handRough,
            envMap: isBlack ? null : mEnv,
            envMapIntensity: isBlack ? 0.0 : 1.45
        });
        var lumeMat = new THREE.MeshStandardMaterial({
            color: srgbColor(0xF4F9EE),
            emissive: srgbColor(0xD4EBD5),
            emissiveIntensity: 0.10,
            roughness: 0.38,
            metalness: 0.02
        });

        var baseMax = (p.caseShape === 'tank-rect' || p.caseShape === 'tonneau-lady') ? (p.caseDia * 0.42) : (dialRadius * 0.88);
        var maxLen  = baseMax;
        var hourLen = maxLen * 0.64;
        var minLen  = maxLen * 0.93;
        var secLen  = maxLen * 0.97;

        var hourPivot = new THREE.Group();
        var minPivot  = new THREE.Group();
        var secPivot  = new THREE.Group();
        var gmtPivot  = null;

        hourPivot.position.z = 0.0;
        minPivot.position.z  = 0.34;
        secPivot.position.z  = 0.66;

        if (arch === 'dauphine-blue' || arch === 'dauphine-silver' || arch === 'dauphine-rose' || arch === 'gs-dauphine') {
            hourPivot.add(new THREE.Mesh(makeFacetedDauphineGeo(hourLen, maxLen * 0.18, maxLen * 0.074, 0.25), hMat));
            minPivot.add(new THREE.Mesh(makeFacetedDauphineGeo(minLen, maxLen * 0.20, maxLen * 0.058, 0.22), hMat));
        } else if (arch === 'rolex-mercedes' || arch === 'rolex-gmt') {
            var mercR = maxLen * 0.132, mercY = hourLen * 0.65, hw = maxLen * 0.048;
            var hShape = new THREE.Shape();
            hShape.moveTo(-hw * 0.9, -maxLen * 0.17);
            hShape.lineTo( hw * 0.9, -maxLen * 0.17);
            hShape.lineTo( hw, mercY - mercR * 0.4);
            hShape.lineTo( hw * 0.5, mercY + mercR * 0.7);
            hShape.lineTo( 0, hourLen);
            hShape.lineTo(-hw * 0.5, mercY + mercR * 0.7);
            hShape.lineTo(-hw, mercY - mercR * 0.4);
            hShape.closePath();
            hourPivot.add(new THREE.Mesh(extrudeHandShape(hShape, 0.16), hMat));
            var ringMesh = new THREE.Mesh(new THREE.RingGeometry(mercR * 0.78, mercR * 1.12, 28), hMat);
            ringMesh.position.set(0, mercY, 0.22);
            hourPivot.add(ringMesh);
            var ringBacking = new THREE.Mesh(new THREE.CircleGeometry(mercR * 0.88, 24), lumeMat);
            ringBacking.position.set(0, mercY, 0.14);
            hourPivot.add(ringBacking);
            [0, 120, 240].forEach(function (deg) {
                var sp = new THREE.Mesh(new THREE.BoxGeometry(mercR * 0.18, mercR * 0.92, 0.08), hMat);
                sp.position.set(
                    Math.sin(deg * Math.PI / 180) * mercR * 0.45,
                    mercY + Math.cos(deg * Math.PI / 180) * mercR * 0.45,
                    0.20
                );
                sp.rotation.z = -deg * Math.PI / 180;
                hourPivot.add(sp);
            });
            minPivot.add(new THREE.Mesh(makeFacetedDauphineGeo(minLen, maxLen * 0.18, maxLen * 0.058, 0.20), hMat));
            var mlume = new THREE.Mesh(new THREE.BoxGeometry(maxLen * 0.036, minLen * 0.65, 0.06), lumeMat);
            mlume.position.set(0, minLen * 0.46, 0.18);
            minPivot.add(mlume);

            if (arch === 'rolex-gmt') {
                gmtPivot = new THREE.Group();
                gmtPivot.position.z = -0.15;
                var gStem = new THREE.Mesh(new THREE.BoxGeometry(maxLen * 0.026, maxLen * 0.78, 0.10), hMat);
                gStem.position.y = maxLen * 0.36;
                gmtPivot.add(gStem);
                var gTriShape = new THREE.Shape();
                gTriShape.moveTo(-maxLen * 0.09, maxLen * 0.72);
                gTriShape.lineTo( maxLen * 0.09, maxLen * 0.72);
                gTriShape.lineTo(0, maxLen * 0.92);
                gTriShape.closePath();
                gmtPivot.add(new THREE.Mesh(extrudeHandShape(gTriShape, 0.12), hMat));
                var gLume = new THREE.Mesh(new THREE.CircleGeometry(maxLen * 0.042, 3), lumeMat);
                gLume.position.set(0, maxLen * 0.79, 0.16);
                gmtPivot.add(gLume);
                grp.add(gmtPivot);
            }
        } else if (arch === 'alpinist-cathedral') {
            var chW = maxLen * 0.062, headR = maxLen * 0.125, headY = hourLen * 0.64;
            hourPivot.add(new THREE.Mesh(makeFacetedDauphineGeo(hourLen, maxLen * 0.15, chW, 0.18), hMat));
            var cRing = new THREE.Mesh(new THREE.RingGeometry(headR * 0.72, headR * 1.08, 24), hMat);
            cRing.position.set(0, headY, 0.20);
            hourPivot.add(cRing);
            var cLume = new THREE.Mesh(new THREE.CircleGeometry(headR * 0.80, 20), lumeMat);
            cLume.position.set(0, headY, 0.14);
            hourPivot.add(cLume);
            minPivot.add(new THREE.Mesh(makeFacetedDauphineGeo(minLen, maxLen * 0.16, maxLen * 0.052, 0.18), hMat));
            var alLume = new THREE.Mesh(new THREE.BoxGeometry(maxLen * 0.028, minLen * 0.56, 0.06), lumeMat);
            alLume.position.set(0, minLen * 0.44, 0.16);
            minPivot.add(alLume);
        } else if (arch === 'seiko-diver') {
            var ashape = new THREE.Shape(), sw = maxLen * 0.052;
            ashape.moveTo(-sw * 0.7, -maxLen * 0.15);
            ashape.lineTo( sw * 0.7, -maxLen * 0.15);
            ashape.lineTo( sw * 0.8, hourLen * 0.52);
            ashape.lineTo( sw * 2.1, hourLen * 0.52);
            ashape.lineTo(0, hourLen);
            ashape.lineTo(-sw * 2.1, hourLen * 0.52);
            ashape.lineTo(-sw * 0.8, hourLen * 0.52);
            ashape.closePath();
            hourPivot.add(new THREE.Mesh(extrudeHandShape(ashape, 0.18), hMat));
            var aTri = new THREE.Shape();
            aTri.moveTo(-sw * 1.35, hourLen * 0.58);
            aTri.lineTo( sw * 1.35, hourLen * 0.58);
            aTri.lineTo(0, hourLen * 0.89);
            aTri.closePath();
            var aTriMesh = new THREE.Mesh(new THREE.ShapeGeometry(aTri), lumeMat);
            aTriMesh.position.z = 0.22;
            hourPivot.add(aTriMesh);
            var ms = new THREE.Shape(), mw = maxLen * 0.055;
            ms.moveTo(-mw * 0.8, -maxLen * 0.17);
            ms.lineTo( mw * 0.8, -maxLen * 0.17);
            ms.lineTo( mw * 0.9, minLen * 0.80);
            ms.lineTo(0, minLen);
            ms.lineTo(-mw * 0.9, minLen * 0.80);
            ms.closePath();
            minPivot.add(new THREE.Mesh(extrudeHandShape(ms, 0.16), hMat));
            var mBar = new THREE.Mesh(new THREE.BoxGeometry(mw * 0.95, minLen * 0.66, 0.06), lumeMat);
            mBar.position.set(0, minLen * 0.48, 0.19);
            minPivot.add(mBar);
        } else {
            var bwH = isBlack ? maxLen * 0.038 : maxLen * 0.060;
            var bwM = isBlack ? maxLen * 0.032 : maxLen * 0.048;
            hourPivot.add(new THREE.Mesh(makeFacetedDauphineGeo(hourLen, maxLen * 0.18, bwH, 0.20), hMat));
            minPivot.add(new THREE.Mesh(makeFacetedDauphineGeo(minLen, maxLen * 0.19, bwM, 0.19), hMat));
            if (!isBlack && arch !== 'rolex-baton-gold') {
                var hl = new THREE.Mesh(new THREE.BoxGeometry(bwH * 0.46, hourLen * 0.62, 0.06), lumeMat);
                hl.position.set(0, hourLen * 0.45, 0.16);
                hourPivot.add(hl);
                var ml = new THREE.Mesh(new THREE.BoxGeometry(bwM * 0.44, minLen * 0.68, 0.06), lumeMat);
                ml.position.set(0, minLen * 0.47, 0.16);
                minPivot.add(ml);
            }
        }

        // Second Hand
        var hasSecond = (p.movementRate !== 'anadigi' && !isBlack);
        if (hasSecond) {
            var sCol = (p.id === 1 || p.id === 12 || p.id === 20 || style === 'sport-red') ? 0xD93030 :
                       (p.id === 5 || p.id === 16 || style === 'gs-dauphine-blue') ? 0x104088 : handColor;
            var sMat = new THREE.MeshStandardMaterial({
                color: srgbColor(sCol),
                metalness: 0.86,
                roughness: 0.18,
                envMap: mEnv,
                envMapIntensity: 1.35
            });
            var tailS = maxLen * 0.25;
            var sNeedle = new THREE.Mesh(new THREE.BoxGeometry(Math.max(0.18, maxLen * 0.015), secLen + tailS, 0.09), sMat);
            sNeedle.position.y = (secLen - tailS) * 0.5;
            secPivot.add(sNeedle);

            if (arch === 'rolex-mercedes' || arch === 'rolex-gmt' || arch === 'seiko-diver') {
                var lolli = new THREE.Mesh(new THREE.CylinderGeometry(maxLen * 0.042, maxLen * 0.042, 0.10, 20), sMat);
                lolli.rotation.x = Math.PI / 2;
                lolli.position.y = (arch === 'seiko-diver') ? -tailS * 0.65 : secLen * 0.68;
                secPivot.add(lolli);
                var lolliLume = new THREE.Mesh(new THREE.CircleGeometry(maxLen * 0.030, 18), lumeMat);
                lolliLume.position.set(0, lolli.position.y, 0.06);
                secPivot.add(lolliLume);
            } else if (p.id === 5) {
                var dm = new THREE.Mesh(new THREE.BoxGeometry(maxLen * 0.055, maxLen * 0.055, 0.08), sMat);
                dm.rotation.z = Math.PI / 4;
                dm.position.y = -tailS * 0.72;
                secPivot.add(dm);
            } else {
                var cw = new THREE.Mesh(new THREE.BoxGeometry(maxLen * 0.036, tailS * 0.55, 0.10), sMat);
                cw.position.y = -tailS * 0.68;
                secPivot.add(cw);
            }
            grp.add(secPivot);
        } else {
            secPivot = null;
        }

        // Multi-Tier Precision Center Pinion Stack
        var cMat = (mats && mats.crownMat) ? mats.crownMat : hMat;
        var pRing1 = new THREE.Mesh(new THREE.CylinderGeometry(maxLen * 0.072, maxLen * 0.078, 0.42, 24), hMat);
        pRing1.rotation.x = Math.PI / 2;
        pRing1.position.z = 0.06;
        var pRing2 = new THREE.Mesh(new THREE.CylinderGeometry(maxLen * 0.050, maxLen * 0.055, 0.44, 24), cMat);
        pRing2.rotation.x = Math.PI / 2;
        pRing2.position.z = 0.36;
        var pCap = new THREE.Mesh(new THREE.CylinderGeometry(maxLen * 0.028, maxLen * 0.032, 0.34, 20), cMat);
        pCap.rotation.x = Math.PI / 2;
        pCap.position.z = hasSecond ? 0.68 : 0.48;
        grp.add(hourPivot, minPivot, pRing1, pRing2, pCap);

        return { group: grp, hourPivot: hourPivot, minPivot: minPivot, secPivot: secPivot, gmtPivot: gmtPivot };
    }

    function createLcdOverlay(p, dialRadius, dialZ) {
        if (!p.lcdRect) return null;
        var c = document.createElement('canvas');
        c.width = 256; c.height = 128;
        var ctx = c.getContext('2d');
        var tex = new THREE.CanvasTexture(c);
        tex.encoding = THREE.sRGBEncoding;
        var w = dialRadius * 2 * p.lcdRect.w;
        var h = dialRadius * 2 * p.lcdRect.h;
        var mesh = new THREE.Mesh(
            new THREE.PlaneGeometry(w, h),
            new THREE.MeshBasicMaterial({ map: tex, transparent: true })
        );
        mesh.position.set(
            (p.lcdRect.x - 0.5) * dialRadius * 2,
            (0.5 - p.lcdRect.y) * dialRadius * 2,
            dialZ + 0.12
        );
        return { mesh: mesh, canvas: c, ctx: ctx, tex: tex };
    }

    // =========================================================================
    // 5. SWEPT STRAPS & MANUFACTURER-VERIFIED BRACELETS / CLASPS
    // =========================================================================
    var CURVE_CENTER_Z = 24;
    function createSweptStrap(curve, slices, wStart, wEnd, thStart, thEnd) {
        var prof = [[-1, -0.32], [-1, 0.32], [-0.9, 0.5], [0, 0.5], [0.9, 0.5], [1, 0.32], [1, -0.32], [0.9, -0.5], [0, -0.5], [-0.9, -0.5]];
        var rc = prof.length, pos = [], uvs = [], idx = [];
        var center = new THREE.Vector3(0, 0, -CURVE_CENTER_Z);
        var flip = false;
        for (var i = 0; i <= slices; i++) {
            var t = i / slices, pt = curve.getPoint(t), tan = curve.getTangent(t).normalize();
            var side = new THREE.Vector3(1, 0, 0);
            var norm = new THREE.Vector3().crossVectors(side, tan).normalize();
            if (norm.dot(pt.clone().sub(center)) < 0) norm.negate();
            if (i === 0) flip = (new THREE.Vector3().crossVectors(side, tan).dot(norm) > 0);
            var hw = (wStart + (wEnd - wStart) * t) * 0.5, th = thStart + (thEnd - thStart) * t;
            for (var j = 0; j <= rc; j++) {
                var pr = prof[j % rc];
                pos.push(
                    pt.x + side.x * pr[0] * hw + norm.x * pr[1] * th,
                    pt.y + side.y * pr[0] * hw + norm.y * pr[1] * th,
                    pt.z + side.z * pr[0] * hw + norm.z * pr[1] * th
                );
                uvs.push(pr[0] * 0.5 + 0.5, t * 2.4);
            }
        }
        var st = rc + 1;
        for (var i2 = 0; i2 < slices; i2++) {
            for (var j2 = 0; j2 < rc; j2++) {
                var a = i2 * st + j2, b = (i2 + 1) * st + j2, c = (i2 + 1) * st + j2 + 1, d = i2 * st + j2 + 1;
                if (flip) idx.push(a, d, b, d, c, b);
                else idx.push(a, b, d, b, c, d);
            }
        }
        var geo = new THREE.BufferGeometry();
        geo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
        geo.setAttribute('uv', new THREE.Float32BufferAttribute(uvs, 2));
        geo.setIndex(idx);
        geo.computeVertexNormals();
        return geo;
    }

    function buildAccurateStrapAndClasp(p, mats, R, L, H, strapSlotW, crocoMap, resinRibMap) {
        var grp = new THREE.Group();
        var loopZ = Math.max(36, R * 2.20);
        CURVE_CENTER_Z = loopZ * 0.52;

        var startW = (p.caseShape === 'integrated-barrel') ? 22.0 : (p.braceletType === 'edifice-3link' ? 24.5 : Math.max(12.0, strapSlotW * 1.10));
        var endW = startW * 0.78;

        function makeCurve(sy) {
            var isL = (p.braceletType === 'leather-deployant' || p.braceletType === 'leather-buckle' || p.braceletType === 'leather-croco' || p.braceletType === 'leather-stitch');
            var yBase = isL ? L * 0.84 : L * 0.90;
            return new THREE.CatmullRomCurve3([
                new THREE.Vector3(0, sy * yBase, -H * 0.14),
                new THREE.Vector3(0, sy * (L * 0.90 + 2.8), -loopZ * 0.12),
                new THREE.Vector3(0, sy * (L * 0.90 + 4.4), -loopZ * 0.35),
                new THREE.Vector3(0, sy * (L * 0.90 * 0.94), -loopZ * 0.64),
                new THREE.Vector3(0, sy * (L * 0.90 * 0.55), -loopZ * 0.89),
                new THREE.Vector3(0, sy * 2.4, -loopZ)
            ]);
        }

        var isLeather = (p.braceletType === 'leather-deployant' || p.braceletType === 'leather-buckle' || p.braceletType === 'leather-croco' || p.braceletType === 'leather-stitch');
        var isResin = (p.braceletType === 'gshock-resin' || p.braceletType === 'resin-gshock');

        if (isLeather || isResin) {
            var sMat = new THREE.MeshStandardMaterial({
                color: srgbColor(p.strapColor),
                roughness: isResin ? 0.78 : (p.id === 5 ? 0.42 : 0.68),
                metalness: 0.03,
                bumpMap: isResin ? resinRibMap : crocoMap,
                bumpScale: isResin ? 0.34 : (p.id === 5 ? 0.10 : 0.32),
                side: THREE.DoubleSide,
                envMap: null,
                envMapIntensity: 0.0
            });

            [1, -1].forEach(function (sy) {
                var c = makeCurve(sy);
                grp.add(new THREE.Mesh(createSweptStrap(c, 44, startW, endW, 3.2, 2.2), sMat));

                if (isResin) {
                    [-1, 1].forEach(function (sx) {
                        var dimple = new THREE.Mesh(new THREE.BoxGeometry(2.4, 2.6, 0.8), new THREE.MeshStandardMaterial({ color: 0x090B0E, roughness: 0.9 }));
                        dimple.position.set(sx * startW * 0.28, sy * (L * 1.01), -H * 0.04);
                        grp.add(dimple);
                    });
                }

                if (sy === -1) {
                    [-0.54, -0.66].forEach(function (tz) {
                        var keeper = new THREE.Mesh(new THREE.BoxGeometry(endW * 1.14, 3.2, 4.4), sMat);
                        keeper.position.set(0, -L * 0.92, loopZ * tz);
                        keeper.rotation.x = tz < -0.6 ? -0.52 : -0.28;
                        grp.add(keeper);
                    });
                }
            });

            if (p.claspType === 'pin-buckle') {
                var buckleFrame = new THREE.Group();
                buckleFrame.position.set(0, 0, -loopZ - 0.6);
                var bW = endW * 1.12, bH = 6.2;
                var bTop = new THREE.Mesh(new THREE.BoxGeometry(bW, 1.4, 1.8), mats.steelBuckle); bTop.position.y = bH / 2;
                var bBot = bTop.clone(); bBot.position.y = -bH / 2;
                var bL = new THREE.Mesh(new THREE.BoxGeometry(1.5, bH, 1.8), mats.steelBuckle); bL.position.x = -bW / 2;
                var bR = bL.clone(); bR.position.x = bW / 2;
                var tongue = new THREE.Mesh(new THREE.BoxGeometry(1.1, bH * 0.9, 1.0), mats.steelBuckle);
                buckleFrame.add(bTop, bBot, bL, bR, tongue);
                grp.add(buckleFrame);
            } else {
                var dep = new THREE.Mesh(new THREE.BoxGeometry(endW * 1.04, 13.0, 2.2), mats.steelBuckle);
                dep.position.set(0, 0, -loopZ - 0.6);
                grp.add(dep);
                [-1, 1].forEach(function (sx) {
                    var btn = new THREE.Mesh(new THREE.BoxGeometry(1.4, 3.6, 1.4), mats.steelBuckle);
                    btn.position.set(sx * (endW * 0.54), 0, -loopZ - 0.4);
                    grp.add(btn);
                });
            }
        } else {
            var bt = p.braceletType;
            var isJub = (bt === 'jubilee' || bt === 'jubilee-steel' || bt === 'jubilee-demi-rose');
            var linkCount = isJub ? 20 : 16;

            [1, -1].forEach(function (sy) {
                var endLink = new THREE.Mesh(new THREE.BoxGeometry(strapSlotW * 0.98, 4.2, 3.6), mats.caseBrushed);
                endLink.position.set(0, sy * L * 0.89, -H * 0.14);
                grp.add(endLink);

                var c = makeCurve(sy);
                for (var i = 0; i <= linkCount; i++) {
                    var t = i / (linkCount + 0.6);
                    var pos = c.getPoint(t), tan = c.getTangent(t).normalize();
                    var w = startW + (endW - startW) * t;
                    var segL = (loopZ * 1.65) / linkCount;
                    var row = new THREE.Group();
                    row.position.copy(pos);
                    row.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), tan);

                    if (isJub) {
                        var sw = w / 5;
                        var cMat = (bt === 'jubilee-demi-rose') ? mats.roseAccent : mats.casePolish;
                        for (var k = -2; k <= 2; k++) {
                            var jm = new THREE.Mesh(new THREE.CylinderGeometry(segL * 0.44, segL * 0.44, sw * 0.88, 12), Math.abs(k) <= 1 ? cMat : mats.caseBrushed);
                            jm.rotation.z = Math.PI / 2; jm.position.x = k * sw; row.add(jm);
                        }
                    } else if (bt === 'president' || bt === 'president-crownclasp' || bt === 'president-tsuyosa') {
                        var cw = w * 0.42, lw = (w - cw - 0.5) * 0.5;
                        var mc = new THREE.Mesh(new THREE.CylinderGeometry(1.9, 1.9, cw, 16), mats.casePolish); mc.rotation.z = Math.PI / 2; mc.scale.set(1, 1, 0.78);
                        var ml = new THREE.Mesh(new THREE.CylinderGeometry(1.85, 1.85, lw, 16), mats.caseBrushed); ml.rotation.z = Math.PI / 2; ml.scale.set(1, 1, 0.76); ml.position.x = -(cw / 2 + lw / 2 + 0.2);
                        var mr = ml.clone(); mr.position.x = (cw / 2 + lw / 2 + 0.2);
                        row.add(ml, mc, mr);
                    } else if (bt === 'edifice-3link' || bt === 'gs-5row') {
                        var sW = w * 0.26, midW = w * 0.30, pinW = w * 0.08;
                        var pL = new THREE.Mesh(new THREE.BoxGeometry(pinW, segL * 0.88, 3.05), mats.casePolish); pL.position.x = -(midW / 2 + pinW / 2);
                        var pR = pL.clone(); pR.position.x = (midW / 2 + pinW / 2);
                        var oL = new THREE.Mesh(new THREE.BoxGeometry(sW, segL * 0.88, 2.85), mats.caseBrushed); oL.position.x = -(midW / 2 + pinW + sW / 2);
                        var oR = oL.clone(); oR.position.x = (midW / 2 + pinW + sW / 2);
                        var cM = new THREE.Mesh(new THREE.BoxGeometry(midW, segL * 0.88, 2.95), mats.caseBrushed);
                        row.add(oL, pL, cM, pR, oR);
                    } else if (bt === 'hlink-steel') {
                        var stud = new THREE.Mesh(new THREE.BoxGeometry(w * 0.46, segL * 0.82, 3.0), mats.casePolish);
                        var bL = new THREE.Mesh(new THREE.BoxGeometry(w * 0.25, segL * 0.90, 2.7), mats.caseBrushed); bL.position.x = -w * 0.36;
                        var bR = bL.clone(); bR.position.x = w * 0.36;
                        row.add(bL, stud, bR);
                    } else if (bt === 'seiko-lukia-3link' || bt === 'oyster-lady') {
                        var lkMid = new THREE.Mesh(new THREE.BoxGeometry(w * 0.56, segL * 0.88, 2.7), mats.caseBrushed);
                        var lkL = new THREE.Mesh(new THREE.BoxGeometry(w * 0.20, segL * 0.88, 2.9), mats.casePolish); lkL.position.x = -w * 0.39;
                        var lkR = lkL.clone(); lkR.position.x = w * 0.39;
                        row.add(lkL, lkMid, lkR);
                    } else {
                        var oSide = w * 0.32, oMid = w * 0.34;
                        var cMat2 = (bt === 'oyster-polished') ? mats.casePolish : mats.caseBrushed;
                        var om = new THREE.Mesh(new THREE.BoxGeometry(oMid, segL * 0.88, 3.1), cMat2);
                        var ol = new THREE.Mesh(new THREE.BoxGeometry(oSide, segL * 0.88, 2.9), mats.caseBrushed); ol.position.x = -(oMid / 2 + oSide / 2 + 0.15);
                        var or = ol.clone(); or.position.x = (oMid / 2 + oSide / 2 + 0.15);
                        row.add(ol, om, or);
                    }
                    grp.add(row);
                }
            });

            if (p.claspType === 'crownclasp') {
                var cGroup = new THREE.Group();
                cGroup.position.set(0, 0, -loopZ);
                if (bt === 'jubilee-demi-rose') {
                    var jw = endW / 5;
                    for (var jk = -2; jk <= 2; jk++) {
                        var jLink = new THREE.Mesh(new THREE.CylinderGeometry(1.75, 1.75, jw * 0.88, 12), Math.abs(jk) <= 1 ? mats.roseAccent : mats.caseBrushed);
                        jLink.rotation.z = Math.PI / 2; jLink.position.x = jk * jw; cGroup.add(jLink);
                    }
                    var crownTab = new THREE.Mesh(new THREE.BoxGeometry(jw * 2.1, 4.4, 1.2), mats.roseAccent);
                    crownTab.position.set(0, 0, -1.6); cGroup.add(crownTab);
                } else {
                    var pcw = endW * 0.42, plw = (endW - pcw - 0.5) * 0.5;
                    var pmc = new THREE.Mesh(new THREE.CylinderGeometry(1.9, 1.9, pcw, 16), mats.casePolish); pmc.rotation.z = Math.PI / 2; pmc.scale.set(1, 1, 0.78);
                    var pml = new THREE.Mesh(new THREE.CylinderGeometry(1.85, 1.85, plw, 16), mats.caseBrushed); pml.rotation.z = Math.PI / 2; pml.scale.set(1, 1, 0.76); pml.position.x = -(pcw / 2 + plw / 2 + 0.2);
                    var pmr = pml.clone(); pmr.position.x = (pcw / 2 + plw / 2 + 0.2);
                    cGroup.add(pml, pmc, pmr);
                    var pTab = new THREE.Mesh(new THREE.BoxGeometry(pcw * 0.88, 4.2, 1.15), mats.casePolish);
                    pTab.position.set(0, 0, -1.65); cGroup.add(pTab);
                }
                grp.add(cGroup);
            } else {
                var clasp = new THREE.Mesh(new THREE.BoxGeometry(endW * 1.05, 14.0, 2.3), mats.caseBrushed);
                clasp.position.set(0, 0, -loopZ - 0.5);
                grp.add(clasp);
                if (p.claspType === 'oysterlock' || p.claspType === 'fold-safety') {
                    var safetyFlip = new THREE.Mesh(new THREE.BoxGeometry(endW * 1.08, 4.6, 2.9), mats.casePolish);
                    safetyFlip.position.set(0, 5.2, -loopZ - 0.6);
                    grp.add(safetyFlip);
                } else {
                    [-1, 1].forEach(function (sx) {
                        var pb = new THREE.Mesh(new THREE.BoxGeometry(1.3, 3.2, 1.4), mats.casePolish);
                        pb.position.set(sx * (endW * 0.55), 0, -loopZ - 0.4);
                        grp.add(pb);
                    });
                }
            }
        }
        return grp;
    }

    // =========================================================================
    // 6. FULL 3D WATCH MODEL BUILDER
    // =========================================================================
    function buildWatchModel(p, mats, brushedMap, crocoMap, resinRibMap) {
        var root = new THREE.Group();
        var R = p.caseDia / 2, L = p.lugToLug / 2, H = p.thickness;
        var isRect = (p.caseShape === 'tank-rect');
        var isTonneau = (p.caseShape === 'tonneau-lady');
        var isBarrel = (p.caseShape === 'integrated-barrel');
        var isOct = (p.caseShape === 'gshock-octagon');

        var dialRadius = R * 0.78, bezelOuterR = R * 0.96;
        if (p.bezelType === 'smooth-polished' || p.bezelType === 'fluted' || p.bezelType === 'tonneau-polished') {
            dialRadius = R * 0.83;
        } else if (p.bezelType === 'photo-bezel-octagon') {
            dialRadius = R * 0.69; bezelOuterR = R * 0.99;
        } else if (p.bezelType === 'photo-bezel' || p.bezelType === 'photo-bezel-notched' || p.bezelType === 'rainbow-gems') {
            dialRadius = R * 0.72;
        }

        var strapSlotW = isRect ? R * 1.48 : Math.min(R * 1.12, 11.4);

        // A. CASE & LUGS
        if (isRect) {
            var rectW = R * 1.96, rectH = L * 1.60;
            var ts = new THREE.Shape(); ts.moveTo(-rectW / 2, rectH / 2); ts.lineTo(rectW / 2, rectH / 2); ts.lineTo(rectW / 2, -rectH / 2); ts.lineTo(-rectW / 2, -rectH / 2); ts.closePath();
            var th = new THREE.Path(); th.moveTo(-R * 0.72, -L * 0.60); th.lineTo(R * 0.72, -L * 0.60); th.lineTo(R * 0.72, L * 0.60); th.lineTo(-R * 0.72, L * 0.60); th.closePath();
            ts.holes.push(th);
            var tg = new THREE.ExtrudeGeometry(ts, { depth: H * 0.66, bevelEnabled: true, bevelThickness: 0.7, bevelSize: 0.55, bevelSegments: 3 });
            tg.translate(0, 0, -H * 0.33);
            root.add(new THREE.Mesh(tg, [mats.caseBrushed, mats.casePolish]));
            [1, -1].forEach(function (sy) {
                [-1, 1].forEach(function (sx) {
                    var ls = new THREE.Shape();
                    ls.moveTo(sx * strapSlotW * 0.5, sy * rectH * 0.46); ls.lineTo(sx * rectW * 0.52, sy * rectH * 0.44);
                    ls.lineTo(sx * (strapSlotW * 0.5 + 2.2), sy * L * 1.02); ls.lineTo(sx * strapSlotW * 0.5, sy * L * 1.02); ls.closePath();
                    var lg = new THREE.ExtrudeGeometry(ls, { depth: H * 0.5, bevelEnabled: true, bevelThickness: 0.45, bevelSize: 0.35, bevelSegments: 2 });
                    lg.translate(0, 0, -H * 0.28);
                    root.add(new THREE.Mesh(lg, mats.casePolish));
                });
            });
        } else if (isTonneau) {
            var tnW = R * 0.96, tnH = L * 0.88;
            var tns = new THREE.Shape();
            tns.moveTo(-tnW * 0.68, tnH); tns.lineTo(tnW * 0.68, tnH); tns.quadraticCurveTo(tnW * 1.18, 0, tnW * 0.68, -tnH);
            tns.lineTo(-tnW * 0.68, -tnH); tns.quadraticCurveTo(-tnW * 1.18, 0, -tnW * 0.68, tnH);
            var tnh = new THREE.Path();
            tnh.moveTo(-tnW * 0.52, -tnH * 0.72); tnh.lineTo(tnW * 0.52, -tnH * 0.72); tnh.quadraticCurveTo(tnW * 0.86, 0, tnW * 0.52, tnH * 0.72);
            tnh.lineTo(-tnW * 0.52, tnH * 0.72); tnh.quadraticCurveTo(-tnW * 0.86, 0, -tnW * 0.52, -tnH * 0.72);
            tns.holes.push(tnh);
            var tng = new THREE.ExtrudeGeometry(tns, { depth: H * 0.64, bevelEnabled: true, bevelThickness: 0.65, bevelSize: 0.55, bevelSegments: 4, curveSegments: 36 });
            tng.translate(0, 0, -H * 0.32);
            root.add(new THREE.Mesh(tng, [mats.caseBrushed, mats.casePolish]));
            [1, -1].forEach(function (sy) {
                [-1, 1].forEach(function (sx) {
                    var ls = new THREE.Shape();
                    ls.moveTo(sx * strapSlotW * 0.48, sy * tnH * 0.85); ls.lineTo(sx * tnW * 0.72, sy * tnH * 0.82);
                    ls.lineTo(sx * (strapSlotW * 0.48 + 2.0), sy * L * 1.02); ls.lineTo(sx * strapSlotW * 0.48, sy * L * 1.02); ls.closePath();
                    var lg = new THREE.ExtrudeGeometry(ls, { depth: H * 0.48, bevelEnabled: true, bevelThickness: 0.4, bevelSize: 0.3, bevelSegments: 2 });
                    lg.translate(0, 0, -H * 0.28);
                    root.add(new THREE.Mesh(lg, mats.casePolish));
                });
            });
        } else if (isBarrel) {
            var hw = 11.2, hh = L, nw = 6.85, ny = L - 2.2, w0 = R;
            var bs = new THREE.Shape();
            bs.moveTo(-hw, hh); bs.lineTo(-nw, hh); bs.lineTo(-nw, ny); bs.lineTo(nw, ny); bs.lineTo(nw, hh); bs.lineTo(hw, hh);
            bs.bezierCurveTo(w0 * 0.89, hh * 0.78, w0, hh * 0.42, w0, 0); bs.bezierCurveTo(w0, -hh * 0.42, w0 * 0.89, -hh * 0.78, hw, -hh);
            bs.lineTo(nw, -hh); bs.lineTo(nw, -ny); bs.lineTo(-nw, -ny); bs.lineTo(-nw, -hh); bs.lineTo(-hw, -hh);
            bs.bezierCurveTo(-w0 * 0.89, -hh * 0.78, -w0, -hh * 0.42, -w0, 0); bs.bezierCurveTo(-w0, hh * 0.42, -w0 * 0.89, hh * 0.78, -hw, hh);
            var bh = new THREE.Path(); bh.absarc(0, 0, dialRadius + 0.3, 0, Math.PI * 2, true); bs.holes.push(bh);
            var bg = new THREE.ExtrudeGeometry(bs, { depth: H * 0.54, bevelEnabled: true, bevelThickness: 0.92, bevelSize: 0.78, bevelSegments: 5, curveSegments: 56 });
            bg.translate(0, 0, -H * 0.27);
            root.add(new THREE.Mesh(bg, [mats.caseBrushed, mats.casePolish]));
        } else {
            var oR = isOct ? R * 1.03 : R * 0.97;
            var cs = new THREE.Shape();
            if (isOct) {
                for (var oi = 0; oi < 8; oi++) {
                    var oa = (oi / 8) * Math.PI * 2 + Math.PI / 8;
                    if (oi === 0) cs.moveTo(Math.cos(oa) * oR, Math.sin(oa) * oR);
                    else cs.lineTo(Math.cos(oa) * oR, Math.sin(oa) * oR);
                }
                cs.closePath();
            } else {
                cs.absarc(0, 0, oR, 0, Math.PI * 2, false);
            }
            var ch = new THREE.Path(); ch.absarc(0, 0, dialRadius * 0.97, 0, Math.PI * 2, true); cs.holes.push(ch);
            var cg = new THREE.ExtrudeGeometry(cs, { depth: H * 0.52, bevelEnabled: true, bevelThickness: 0.85, bevelSize: isOct ? 0.55 : 0.65, bevelSegments: 4, curveSegments: 64 });
            cg.translate(0, 0, -H * 0.26);
            root.add(new THREE.Mesh(cg, [mats.caseBrushed, mats.casePolish]));

            var xIn = strapSlotW * 0.5, xOutS = Math.min(R * 0.76, xIn + R * 0.26), xOutT = xIn + (isOct ? R * 0.14 : R * 0.11);
            var rRim = bezelOuterR * 0.95;
            var yRI = Math.sqrt(Math.max(10, rRim * rRim - xIn * xIn));
            var yRO = Math.sqrt(Math.max(10, rRim * rRim - xOutS * xOutS)) * 0.94;
            var yTip = L * 0.98;
            [1, -1].forEach(function (sy) {
                [-1, 1].forEach(function (sx) {
                    var ls = new THREE.Shape();
                    ls.moveTo(sx * xIn, sy * yRI); ls.lineTo(sx * xOutS, sy * yRO);
                    ls.quadraticCurveTo(sx * (xOutS * 0.6 + xOutT * 0.4), sy * ((yRO + yTip) * 0.5), sx * xOutT, sy * yTip);
                    ls.lineTo(sx * xIn, sy * yTip); ls.closePath();
                    var lg = new THREE.ExtrudeGeometry(ls, { depth: H * 0.34, bevelEnabled: true, bevelThickness: 0.45, bevelSize: 0.32, bevelSegments: 3 });
                    lg.translate(0, 0, -H * 0.28);
                    var lm = new THREE.Mesh(lg, [mats.caseBrushed, mats.casePolish]);
                    lm.rotation.x = -sy * 0.11;
                    root.add(lm);
                    if (p.caseShape === 'daytona-gem') {
                        for (var d = 0; d < 3; d++) {
                            var td = (d + 0.5) / 3.2;
                            var gm = new THREE.Mesh(new THREE.OctahedronGeometry(0.76, 0), new THREE.MeshPhysicalMaterial({ color: 0xFFFFFF, metalness: 0.1, roughness: 0.02, clearcoat: 1 }));
                            gm.position.set(sx * ((xIn + xOutS) * 0.52 - td * 0.8), sy * (yRO + td * (yTip - yRO) * 0.85), H * 0.11 - td * 0.85);
                            root.add(gm);
                        }
                    }
                });
            });
        }

        // B. BEZEL
        var bezelZ = H * 0.31, photoBezelMat = null;
        if (isRect) {
            var rfW = R * 1.72, rfH = L * 1.48, ft = 1.65;
            var fT = new THREE.Mesh(new THREE.BoxGeometry(rfW, ft, 1.35), mats.bezelPolish); fT.position.set(0, rfH / 2 - ft / 2, bezelZ + 0.4);
            var fB = fT.clone(); fB.position.y = -rfH / 2 + ft / 2;
            var fL = new THREE.Mesh(new THREE.BoxGeometry(ft, rfH, 1.35), mats.bezelPolish); fL.position.set(-rfW / 2 + ft / 2, 0, bezelZ + 0.4);
            var fR = fL.clone(); fR.position.x = rfW / 2 - ft / 2;
            root.add(fT, fB, fL, fR);
        } else if (p.bezelType === 'tonneau-polished') {
            var rPts = [];
            for (var k = 0; k <= 40; k++) {
                var a = (k / 40) * Math.PI * 2;
                rPts.push(new THREE.Vector3(Math.cos(a) * R * 0.90, Math.sin(a) * L * 0.82, bezelZ + 0.45));
            }
            root.add(new THREE.Mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(rPts, true), 64, 1.35, 16, true), mats.bezelPolish));
        } else if (p.bezelType === 'fluted') {
            var flInner = new THREE.LatheGeometry([
                new THREE.Vector2(dialRadius * 0.99, bezelZ - 0.6),
                new THREE.Vector2(dialRadius * 0.99, bezelZ + 0.95),
                new THREE.Vector2(bezelOuterR * 0.97, bezelZ + 0.35),
                new THREE.Vector2(bezelOuterR * 0.99, bezelZ - 0.55)
            ], 72);
            flInner.rotateX(Math.PI / 2);
            root.add(new THREE.Mesh(flInner, mats.bezelBrushed));
            for (var f = 0; f < 72; f++) {
                var fa = (f / 72) * Math.PI * 2;
                var rd = new THREE.Mesh(new THREE.CylinderGeometry(0.48, 0.48, (bezelOuterR - dialRadius) * 0.96, 3), mats.bezelPolish);
                rd.position.set(Math.cos(fa) * (dialRadius + bezelOuterR) * 0.5, Math.sin(fa) * (dialRadius + bezelOuterR) * 0.5, bezelZ + 0.68);
                rd.rotation.z = fa + Math.PI / 2;
                rd.scale.set(1, 1, 1.35);
                root.add(rd);
            }
        } else if (p.bezelType === 'rainbow-gems' || p.bezelType === 'photo-bezel' || p.bezelType === 'photo-bezel-notched' || p.bezelType === 'photo-bezel-octagon') {
            var bSegs = (p.bezelType === 'photo-bezel-octagon') ? 8 : 72;
            var bGeo = new THREE.RingGeometry(dialRadius * 0.985, bezelOuterR, bSegs, 1);
            if (p.bezelType === 'photo-bezel-octagon') bGeo.rotateZ(Math.PI / 8);
            var pa = bGeo.attributes.position, ua = bGeo.attributes.uv;
            for (var i = 0; i < pa.count; i++) ua.setXY(i, pa.getX(i) / (bezelOuterR * 2.02) + 0.5, pa.getY(i) / (bezelOuterR * 2.02) + 0.5);
            ua.needsUpdate = true;
            var isResBez = (p.caseMetal === 'resin-black' || p.caseMetal === 'resin-navy');
            photoBezelMat = new THREE.MeshStandardMaterial({
                color: 0xFFFFFF,
                roughness: isResBez ? 0.72 : (p.bezelType === 'rainbow-gems' ? 0.24 : 0.42),
                metalness: isResBez ? 0.03 : (p.bezelType === 'rainbow-gems' ? 0.20 : 0.10),
                envMap: (isResBez || p.id === 4 || p.id === 8) ? null : mats.envMap,
                envMapIntensity: (isResBez || p.id === 4 || p.id === 8) ? 0.0 : 0.32,
                side: THREE.DoubleSide
            });
            var bd = new THREE.Mesh(bGeo, photoBezelMat); bd.position.z = bezelZ + 0.65; root.add(bd);
            if (p.bezelType === 'rainbow-gems') {
                var ol = new THREE.Mesh(new THREE.TorusGeometry(bezelOuterR + 0.10, 0.34, 12, 72), mats.bezelPolish); ol.position.z = bezelZ + 0.52;
                var il = new THREE.Mesh(new THREE.TorusGeometry(dialRadius * 0.985, 0.26, 12, 72), mats.bezelPolish); il.position.z = bezelZ + 0.52;
                root.add(ol, il);
            }
            if (p.bezelType === 'photo-bezel-notched') {
                var ng = new THREE.BoxGeometry(0.45, 0.55, H * 0.24);
                for (var n = 0; n < 72; n++) {
                    var na = (n / 72) * Math.PI * 2, nt = new THREE.Mesh(ng, mats.bezelPolish);
                    nt.position.set(Math.cos(na) * bezelOuterR * 1.02, Math.sin(na) * bezelOuterR * 1.02, bezelZ + 0.2);
                    nt.rotation.z = na; root.add(nt);
                }
            }
        } else {
            var pts = [new THREE.Vector2(dialRadius * 0.99, bezelZ - 0.8), new THREE.Vector2(dialRadius * 0.99, bezelZ + 0.95), new THREE.Vector2(dialRadius * 1.03, bezelZ + 1.15), new THREE.Vector2(bezelOuterR * 0.98, bezelZ + 0.35), new THREE.Vector2(bezelOuterR, bezelZ - 0.6), new THREE.Vector2(dialRadius * 0.99, bezelZ - 0.8)];
            var sm = new THREE.LatheGeometry(pts, 72); sm.rotateX(Math.PI / 2); root.add(new THREE.Mesh(sm, mats.bezelPolish));
        }

        // C. DIAL, ANTI-REFLECTIVE SAPPHIRE CRYSTAL & SCULPTED REAL-TIME HANDS
        var dialMat = new THREE.MeshStandardMaterial({ color: 0xFFFFFF, roughness: 0.90, metalness: 0.02, envMap: null });
        var crystalMat = new THREE.MeshBasicMaterial({ color: 0xFFFFFF, transparent: true, opacity: 0.03, depthWrite: false });
        var dialZ = (isRect || isTonneau) ? (bezelZ + 0.50) : (bezelZ - 0.55);
        if (isRect) {
            var rd2 = new THREE.Mesh(new THREE.PlaneGeometry(R * 1.48, L * 1.26), dialMat); rd2.position.z = dialZ; root.add(rd2);
            var rg = new THREE.Mesh(new THREE.BoxGeometry(R * 1.50, L * 1.28, 0.35), crystalMat);
            rg.position.z = bezelZ + 1.1; root.add(rg);
        } else if (isTonneau) {
            var td = new THREE.Mesh(new THREE.PlaneGeometry(R * 1.54, L * 1.36), dialMat); td.position.z = dialZ; root.add(td);
            var tg2 = new THREE.Mesh(new THREE.BoxGeometry(R * 1.56, L * 1.38, 0.35), crystalMat);
            tg2.position.z = bezelZ + 1.1; root.add(tg2);
        } else {
            var cd = new THREE.Mesh(new THREE.CircleGeometry(dialRadius * 1.02, 72), dialMat); cd.position.z = dialZ; root.add(cd);
            var cg2 = new THREE.Mesh(new THREE.CircleGeometry(dialRadius * 1.02, 64), crystalMat);
            cg2.position.z = bezelZ + 1.05; root.add(cg2);
            if (p.cyclops) {
                var cyc = new THREE.Mesh(new THREE.SphereGeometry(dialRadius * 0.14, 24, 16, 0, Math.PI * 2, 0, Math.PI * 0.36), new THREE.MeshBasicMaterial({ color: 0xFFFFFF, transparent: true, opacity: 0.10, depthWrite: false }));
                cyc.rotation.x = Math.PI / 2; cyc.scale.set(1.15, 0.9, 0.55); cyc.position.set(dialRadius * 0.62, 0, bezelZ + 1.00); root.add(cyc);
            }
        }

        var rtHands = buildRealTimeHands(p, dialRadius, dialZ, mats);
        rtHands.group.visible = (viewer.faceMode === 'realtime');
        root.add(rtHands.group);

        var lcdObj = createLcdOverlay(p, dialRadius, dialZ);
        if (lcdObj) {
            lcdObj.mesh.visible = (viewer.faceMode === 'realtime');
            root.add(lcdObj.mesh);
        }

        // D. CROWN & CHRONOGRAPH PUSHERS
        function addCrown(ang, mul) {
            var pv = new THREE.Group(); pv.rotation.z = ang;
            var rE = isRect ? (R * 0.98 + 0.55) : R * 0.99;
            var cR = Math.max(1.4, Math.min(2.8, R * 0.135)) * (mul || 1), cL = Math.max(1.6, cR * 1.05);
            var tb = new THREE.Mesh(new THREE.CylinderGeometry(cR * 0.55, cR * 0.55, 1.8, 16), mats.crownMat); tb.rotation.z = -Math.PI / 2; tb.position.x = rE - 0.3; pv.add(tb);
            var bd2 = new THREE.Mesh(new THREE.CylinderGeometry(cR, cR * 0.9, cL, 24), mats.crownMat); bd2.rotation.z = -Math.PI / 2; bd2.position.x = rE + cL * 0.55; pv.add(bd2);
            root.add(pv);
        }
        if (p.crownType === 'gshock-4btn') {
            [0.48, -0.48, Math.PI - 0.48, Math.PI + 0.48].forEach(function (ang) {
                var btn = new THREE.Mesh(new THREE.CylinderGeometry(1.3, 1.3, 2.2, 16), mats.crownMat);
                btn.rotation.z = -Math.PI / 2 + ang; btn.position.set(Math.cos(ang) * R, Math.sin(ang) * R, -H * 0.04); root.add(btn);
            });
        } else if (p.crownType === 'guarded-4h' || p.crownType === 'classic-4h') addCrown(-Math.PI / 6, 0.95);
        else if (p.crownType === 'alpinist-dual') { addCrown(0, 1.0); addCrown(-Math.PI / 6, 0.88); }
        else addCrown(0, 0.95);

        if (p.pushers === 'chrono-2') {
            [-0.42, 0.42].forEach(function (ang) {
                var st = new THREE.Mesh(new THREE.CylinderGeometry(1.1, 1.1, 2.2, 16), mats.crownMat); st.rotation.z = -Math.PI / 2 + ang; st.position.set(Math.cos(ang) * R * 0.99, Math.sin(ang) * R * 0.99, -H * 0.04); root.add(st);
                var cp = new THREE.Mesh(new THREE.CylinderGeometry(1.75, 1.75, 1.4, 20), mats.crownMat); cp.rotation.z = -Math.PI / 2 + ang; cp.position.set(Math.cos(ang) * R * 1.06, Math.sin(ang) * R * 1.06, -H * 0.04); root.add(cp);
            });
        }

        // E. CASEBACK (EXHIBITION / 4-SCREW G-SHOCK / SOLID)
        var backZ = -H * 0.34, rotor = null, balance = null, gear1 = null, gear2 = null;
        if (p.casebackType === 'exhibition') {
            var rp = [new THREE.Vector2(dialRadius * 0.80, backZ + 0.4), new THREE.Vector2(dialRadius * 0.80, backZ - 1.1), new THREE.Vector2(R * 0.88, backZ - 1.1), new THREE.Vector2(R * 0.94, backZ + 0.3), new THREE.Vector2(dialRadius * 0.80, backZ + 0.4)];
            var bg2 = new THREE.LatheGeometry(rp, 64); bg2.rotateX(Math.PI / 2); root.add(new THREE.Mesh(bg2, mats.caseBrushed));

            var textRing = new THREE.Mesh(new THREE.RingGeometry(dialRadius * 0.80, R * 0.89, 64), new THREE.MeshStandardMaterial({ map: createCasebackTextTexture(p.brand), metalness: 0.72, roughness: 0.28, side: THREE.DoubleSide }));
            textRing.rotation.y = Math.PI; textRing.position.z = backZ - 1.14; root.add(textRing);

            var bp = new THREE.Mesh(new THREE.CylinderGeometry(dialRadius * 0.86, dialRadius * 0.86, 0.5, 48), new THREE.MeshStandardMaterial({ color: 0xCBD5E1, metalness: 0.88, roughness: 0.24 }));
            bp.rotation.x = Math.PI / 2; bp.position.z = backZ + 1.4; root.add(bp);

            gear1 = new THREE.Mesh(new THREE.CylinderGeometry(dialRadius * 0.22, dialRadius * 0.22, 0.3, 18), new THREE.MeshStandardMaterial({ color: 0xD9B45A, metalness: 0.9, roughness: 0.2 }));
            gear1.rotation.x = Math.PI / 2; gear1.position.set(-dialRadius * 0.28, dialRadius * 0.24, backZ + 0.85); root.add(gear1);

            gear2 = new THREE.Mesh(new THREE.CylinderGeometry(dialRadius * 0.16, dialRadius * 0.16, 0.3, 14), new THREE.MeshStandardMaterial({ color: 0xE2E8F0, metalness: 0.9, roughness: 0.2 }));
            gear2.rotation.x = Math.PI / 2; gear2.position.set(dialRadius * 0.28, dialRadius * 0.18, backZ + 0.85); root.add(gear2);

            balance = new THREE.Group(); balance.position.set(0, -dialRadius * 0.36, backZ + 0.62);
            var bMat = new THREE.MeshStandardMaterial({ color: 0xEAB308, metalness: 0.9, roughness: 0.18 });
            balance.add(new THREE.Mesh(new THREE.TorusGeometry(dialRadius * 0.22, 0.28, 10, 32), bMat), new THREE.Mesh(new THREE.BoxGeometry(dialRadius * 0.42, 0.36, 0.2), bMat));
            root.add(balance);

            rotor = new THREE.Group(); rotor.position.z = backZ - 0.15;
            var rSh = new THREE.Shape(); rSh.absarc(0, 0, dialRadius * 0.75, 0, Math.PI, false); rSh.lineTo(-dialRadius * 0.18, 0); rSh.absarc(0, 0, dialRadius * 0.18, Math.PI, 0, true); rSh.closePath();
            var rMe = new THREE.Mesh(new THREE.ExtrudeGeometry(rSh, { depth: 0.45, bevelEnabled: true, bevelThickness: 0.1, bevelSize: 0.1, bevelSegments: 2 }), new THREE.MeshStandardMaterial({ color: 0xE5C168, metalness: 0.92, roughness: 0.16 }));
            rMe.position.z = -0.25; rotor.add(rMe); root.add(rotor);

            var bkG = new THREE.Mesh(new THREE.CylinderGeometry(dialRadius * 0.80, dialRadius * 0.80, 0.3, 48), new THREE.MeshPhysicalMaterial({ color: 0xFFFFFF, transparent: true, opacity: 0.1, roughness: 0.02, clearcoat: 1 }));
            bkG.rotation.x = Math.PI / 2; bkG.position.z = backZ - 0.95; root.add(bkG);
        } else if (p.casebackType === 'solid-rect') {
            var rb2 = new THREE.Mesh(new THREE.BoxGeometry(R * 1.66, L * 1.44, 0.7), mats.caseBrushed); rb2.position.z = backZ - 0.4; root.add(rb2);
        } else {
            var sb = new THREE.Mesh(new THREE.CylinderGeometry(R * 0.86, R * 0.78, 1.3, 48), mats.caseBrushed); sb.rotation.x = Math.PI / 2; sb.position.z = backZ - 0.6; root.add(sb);
            var cd2 = new THREE.Mesh(new THREE.CircleGeometry(R * 0.76, 48), new THREE.MeshStandardMaterial({ map: createSolidCasebackCenterTexture(p), metalness: 0.86, roughness: 0.26 }));
            cd2.rotation.y = Math.PI; cd2.position.z = backZ - 1.28; root.add(cd2);
            if (p.casebackType === 'solid-gshock-4screw' || p.casebackType === 'solid-gshock') {
                [Math.PI * 0.25, Math.PI * 0.75, Math.PI * 1.25, Math.PI * 1.75].forEach(function (sa) {
                    var sc = new THREE.Mesh(new THREE.CylinderGeometry(1.1, 1.1, 0.5, 12), mats.steelBuckle);
                    sc.rotation.x = Math.PI / 2; sc.position.set(Math.cos(sa) * R * 0.74, Math.sin(sa) * R * 0.74, backZ - 1.32); root.add(sc);
                });
            }
        }

        // F. ACCURATE STRAP & CLASP
        root.add(buildAccurateStrapAndClasp(p, mats, R, L, H, strapSlotW, crocoMap, resinRibMap));

        return {
            root: root,
            dialMat: dialMat,
            photoBezelMat: photoBezelMat,
            rtHands: rtHands,
            lcdObj: lcdObj,
            animParts: { rotor: rotor, balance: balance, gear1: gear1, gear2: gear2 }
        };
    }

    // =========================================================================
    // 7. VIEWER INITIALIZATION, ANIMATION LOOP & PUBLIC API
    // =========================================================================
    function updateLiveClockBadge(hh, mm, ss, now) {
        var timeStr = hh + ':' + mm + ':' + ss;
        if (timeStr === viewer.lastSecStr) return;
        viewer.lastSecStr = timeStr;
        var el = byId('w3dLiveClock');
        if (el) {
            el.textContent = '⏱ ' + timeStr;
            el.title = 'Giờ thực tế: ' + timeStr + ' (' + now.getDate() + '/' + (now.getMonth() + 1) + ')';
        }
    }

    function initViewer() {
        if (viewer.initialized) return true;
        var canvas = byId('watch3dProductCanvas');
        var stageBox = byId('watch3dStageBox');
        if (!canvas || !stageBox || typeof THREE === 'undefined' || typeof THREE.OrbitControls === 'undefined') {
            return false;
        }
        if (!hasWebGL()) return false;

        var cfg = window.KEVLOUIS_TRYON_CONFIG || {};
        var profile = window.getWatch3DProfile ? window.getWatch3DProfile(cfg) : null;
        if (!profile) return false;

        viewer.initialized = true;
        viewer.profile = profile;
        viewer.clock = new THREE.Clock();

        var w = stageBox.clientWidth || 460;
        var h = stageBox.clientHeight || 400;

        var renderer = new THREE.WebGLRenderer({ canvas: canvas, antialias: true, alpha: true, powerPreference: 'high-performance' });
        renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
        renderer.setSize(w, h);
        renderer.toneMapping = THREE.ACESFilmicToneMapping;
        renderer.toneMappingExposure = 0.98;
        if (THREE.SRGBColorSpace) renderer.outputColorSpace = THREE.SRGBColorSpace;
        else if (THREE.sRGBEncoding) renderer.outputEncoding = THREE.sRGBEncoding;

        var scene = new THREE.Scene();
        var studioEnv = createStudioEnv(renderer);
        viewer.studioEnv = studioEnv;

        scene.add(new THREE.AmbientLight(0xFFFFFF, 0.54));
        var keyL = new THREE.DirectionalLight(0xFFFDF6, 0.58);
        keyL.position.set(45, 70, 85);
        scene.add(keyL);
        var fillL = new THREE.DirectionalLight(0xE4EEFF, 0.24);
        fillL.position.set(-55, -20, 48);
        scene.add(fillL);
        var rimL = new THREE.DirectionalLight(0xE0F2FE, 0.36);
        rimL.position.set(-65, 40, -70);
        scene.add(rimL);

        var maxSpan = Math.max(profile.caseDia, profile.lugToLug);
        var baseDist = maxSpan * 2.95;
        viewer.baseDist = baseDist;

        var camera = new THREE.PerspectiveCamera(34, w / h, 1, 800);
        camera.position.set(-baseDist * 0.24, baseDist * 0.12, baseDist * 0.96);

        var controls = new THREE.OrbitControls(camera, renderer.domElement);
        controls.enableDamping = true;
        controls.dampingFactor = 0.08;
        controls.minDistance = maxSpan * 1.15;
        controls.maxDistance = maxSpan * 5.0;
        controls.target.set(0, -maxSpan * 0.05, -maxSpan * 0.16);
        controls.update();

        var brushedMap = createBrushedMap();
        var crocoMap = createLeatherCrocoMap();
        var resinRibMap = createResinRibMap();
        var mats = createMaterialSet(profile, brushedMap, studioEnv);
        var built = buildWatchModel(profile, mats, brushedMap, crocoMap, resinRibMap);

        scene.add(built.root);

        viewer.renderer = renderer;
        viewer.scene = scene;
        viewer.camera = camera;
        viewer.controls = controls;
        viewer.watchRoot = built.root;
        viewer.dialMat = built.dialMat;
        viewer.photoBezelMat = built.photoBezelMat;
        viewer.rtHands = built.rtHands;
        viewer.lcdObj = built.lcdObj;
        viewer.rotorPivot = built.animParts.rotor;
        viewer.balancePivot = built.animParts.balance;
        viewer.gear1 = built.animParts.gear1;
        viewer.gear2 = built.animParts.gear2;

        loadWatchTextures(profile, viewer.faceMode, function (dialTex, bezelTex) {
            if (dialTex) {
                built.dialMat.map = dialTex;
                built.dialMat.needsUpdate = true;
            }
            if (built.photoBezelMat && bezelTex) {
                built.photoBezelMat.map = bezelTex;
                built.photoBezelMat.needsUpdate = true;
            }
            var loaderEl = byId('watch3dLoadingBadge');
            if (loaderEl) loaderEl.style.display = 'none';
        });

        window.addEventListener('resize', resizeViewer);
        document.addEventListener('fullscreenchange', resizeViewer);

        animateViewer();
        return true;
    }

    function resizeViewer() {
        if (!viewer.initialized || !viewer.renderer || !viewer.camera) return;
        var stageBox = byId('watch3dStageBox');
        if (!stageBox) return;
        var w = stageBox.clientWidth, h = stageBox.clientHeight;
        if (w <= 0 || h <= 0) return;
        viewer.camera.aspect = w / h;
        viewer.camera.updateProjectionMatrix();
        viewer.renderer.setSize(w, h);
    }

    function animateViewer() {
        viewer.animHandle = requestAnimationFrame(animateViewer);
        if (viewer.activeMode !== '3d') return;

        var t = viewer.clock.getElapsedTime();
        if (viewer.camTween) {
            viewer.camTween.t += 0.05;
            var k = 1 - Math.pow(1 - Math.min(viewer.camTween.t, 1), 3);
            viewer.camera.position.lerpVectors(viewer.camTween.startPos, viewer.camTween.endPos, k);
            viewer.controls.target.lerpVectors(viewer.camTween.startTarget, viewer.camTween.endTarget, k);
            if (viewer.camTween.t >= 1) viewer.camTween = null;
        }

        // Update real-time 3D watch hands & G-Shock digital LCD
        var now = new Date();
        var sInt = now.getSeconds(), ms = now.getMilliseconds();
        var hh = String(now.getHours()).padStart(2, '0');
        var mm = String(now.getMinutes()).padStart(2, '0');
        var ss = String(sInt).padStart(2, '0');
        updateLiveClockBadge(hh, mm, ss, now);

        if (viewer.rtHands && viewer.profile && viewer.faceMode === 'realtime') {
            var rate = viewer.profile.movementRate || 'auto-6hz';
            var sVal = sInt;
            if (rate === 'spring-drive') sVal = sInt + ms / 1000;
            else if (rate === 'auto-8hz') sVal = sInt + Math.floor((ms / 1000) * 8) / 8;
            else if (rate === 'auto-6hz') sVal = sInt + Math.floor((ms / 1000) * 6) / 6;

            var mVal = now.getMinutes() + sVal / 60;
            var hVal = (now.getHours() % 12) + mVal / 60;
            var h24Val = now.getHours() + mVal / 60;

            if (viewer.rtHands.secPivot) {
                viewer.rtHands.secPivot.rotation.z = -(sVal / 60) * Math.PI * 2;
            }
            viewer.rtHands.minPivot.rotation.z = -(mVal / 60) * Math.PI * 2;
            viewer.rtHands.hourPivot.rotation.z = -(hVal / 12) * Math.PI * 2;
            if (viewer.rtHands.gmtPivot) {
                viewer.rtHands.gmtPivot.rotation.z = -(h24Val / 24) * Math.PI * 2;
            }
        }

        if (viewer.lcdObj && viewer.faceMode === 'realtime') {
            var lo = viewer.lcdObj;
            lo.ctx.fillStyle = '#12151B';
            lo.ctx.fillRect(0, 0, 256, 128);
            lo.ctx.fillStyle = '#D1D5DB';
            lo.ctx.font = '700 44px monospace';
            lo.ctx.textAlign = 'center';
            lo.ctx.fillText(hh + ':' + mm, 128, 52);
            lo.ctx.font = '700 48px monospace';
            lo.ctx.fillText(ss, 128, 108);
            lo.tex.needsUpdate = true;
        }

        if (viewer.balancePivot) viewer.balancePivot.rotation.z = Math.sin(t * 28.0) * 0.65;
        if (viewer.rotorPivot) viewer.rotorPivot.rotation.z = Math.sin(t * 0.75) * 1.35 + t * 0.18;
        if (viewer.gear1) viewer.gear1.rotation.z = t * 0.35;
        if (viewer.gear2) viewer.gear2.rotation.z = -t * 0.52;

        viewer.controls.update();
        viewer.renderer.render(viewer.scene, viewer.camera);
    }

    function setFaceMode(mode, btnEl) {
        if (mode !== 'realtime' && mode !== 'photo') return;
        viewer.faceMode = mode;

        var btns = document.querySelectorAll('.w3d-face-btn');
        for (var i = 0; i < btns.length; i++) {
            btns[i].classList.toggle('active', btns[i].getAttribute('data-facemode') === mode);
        }
        if (btnEl) btnEl.classList.add('active');

        if (!viewer.initialized || !viewer.profile) return;
        if (viewer.rtHands) viewer.rtHands.group.visible = (mode === 'realtime');
        if (viewer.lcdObj) viewer.lcdObj.mesh.visible = (mode === 'realtime');

        loadWatchTextures(viewer.profile, mode, function (dialTex) {
            if (dialTex && viewer.dialMat) {
                viewer.dialMat.map = dialTex;
                viewer.dialMat.needsUpdate = true;
            }
        });
    }

    function setViewMode(mode) {
        var box3d = byId('watch3dStageBox');
        var dock3d = byId('w3dControlDock');
        var imgEl = byId('imgMainProduct');
        var btn3d = byId('btnMode3D');
        var btnPhoto = byId('btnModePhoto');
        var thumb3d = byId('thumb3dItem');

        if (mode === '3d') {
            var ok = initViewer();
            if (!ok) mode = 'photo';
        }

        viewer.activeMode = mode;

        if (box3d) box3d.style.display = (mode === '3d') ? 'block' : 'none';
        if (dock3d) dock3d.style.display = (mode === '3d') ? 'block' : 'none';
        if (imgEl) imgEl.style.display = (mode === 'photo') ? 'block' : 'none';

        if (btn3d) btn3d.classList.toggle('active', mode === '3d');
        if (btnPhoto) btnPhoto.classList.toggle('active', mode === 'photo');

        if (mode === '3d') {
            var allThumbs = document.querySelectorAll('#detailGalleryThumbs .thumb-item');
            for (var i = 0; i < allThumbs.length; i++) allThumbs[i].classList.remove('active');
            if (thumb3d) thumb3d.classList.add('active');
            resizeViewer();
        } else {
            if (thumb3d) thumb3d.classList.remove('active');
            var thumbs = document.querySelectorAll('#detailGalleryThumbs .thumb-item:not(#thumb3dItem)');
            var anyActive = false;
            for (var j = 0; j < thumbs.length; j++) {
                if (thumbs[j].classList.contains('active')) { anyActive = true; break; }
            }
            if (!anyActive && thumbs.length > 0) {
                thumbs[0].classList.add('active');
            }
        }
    }

    function snapCamera(presetKey, btnEl) {
        if (!viewer.initialized) return;
        var d = viewer.baseDist;
        var span = viewer.profile ? Math.max(viewer.profile.caseDia, viewer.profile.lugToLug) : 45;
        var tz = -span * 0.16;
        var map = {
            front: { pos: new THREE.Vector3(0, 1, d * 0.98), target: new THREE.Vector3(0, -span * 0.05, tz) },
            hero:  { pos: new THREE.Vector3(-d * 0.24, d * 0.12, d * 0.96), target: new THREE.Vector3(0, -span * 0.05, tz) },
            side:  { pos: new THREE.Vector3(d * 0.88, d * 0.12, d * 0.34), target: new THREE.Vector3(0, 0, -span * 0.08) },
            back:  { pos: new THREE.Vector3(-d * 0.56, d * 0.42, -d * 0.68), target: new THREE.Vector3(0, 0, -span * 0.05) },
            clasp: { pos: new THREE.Vector3(-d * 0.35, -d * 0.22, -d * 1.05), target: new THREE.Vector3(0, -2, -span * 0.52) }
        };
        var p = map[presetKey];
        if (!p) return;

        viewer.camTween = {
            t: 0,
            startPos: viewer.camera.position.clone(),
            endPos: p.pos,
            startTarget: viewer.controls.target.clone(),
            endTarget: p.target
        };

        var btns = document.querySelectorAll('.w3d-cam-btn');
        for (var i = 0; i < btns.length; i++) btns[i].classList.remove('active');
        if (btnEl) btnEl.classList.add('active');
    }

    function toggleAutoRotate(btnEl) {
        if (!viewer.controls) return;
        viewer.autoRotate = !viewer.autoRotate;
        viewer.controls.autoRotate = viewer.autoRotate;
        viewer.controls.autoRotateSpeed = 2.4;
        if (btnEl) btnEl.classList.toggle('active', viewer.autoRotate);
    }

    function toggleFullscreen() {
        var box3d = byId('watch3dStageBox');
        if (!box3d) return;
        if (!document.fullscreenElement) {
            if (box3d.requestFullscreen) box3d.requestFullscreen();
        } else {
            if (document.exitFullscreen) document.exitFullscreen();
        }
    }

    document.addEventListener('DOMContentLoaded', function () {
        if (byId('watch3dStageBox')) {
            setViewMode('3d');
        }
    });

    window.Watch3DViewer = {
        setMode: setViewMode,
        setFaceMode: setFaceMode,
        snap: snapCamera,
        toggleRotate: toggleAutoRotate,
        toggleFullscreen: toggleFullscreen
    };
})(window, document);
