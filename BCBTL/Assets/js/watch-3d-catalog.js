/* ==========================================================================
   KEVLOUIS 3D WATCH CATALOG PROFILES (ALL 19 STORE PRODUCTS)
   - Manufacturer-verified dimensions, bracelets, clasps, casebacks,
     real-time hand styles/rates, pinion coordinates & photo crops
   ========================================================================== */
(function (window) {
    'use strict';

    var PROFILES = {
        1: {
            id: 1,
            name: 'Casio Edifice EFR-539D',
            caseDia: 49.5, lugToLug: 54.0, thickness: 11.7,
            caseShape: 'sport-round', caseMetal: 'steel',
            bezelType: 'photo-bezel', bezelMetal: 'steel',
            crownType: 'guarded-3h', pushers: 'chrono-2',
            braceletType: 'edifice-3link', claspType: 'fold-safety', strapColor: '#C9CDD3',
            strapLabel: 'Thép đúc 3 mắt sọc bóng, khóa gập 3 nấc có khóa gài (ngàm 27mm)',
            casebackType: 'solid-steel', casebackLabel: 'Đáy thép vặn ren kín',
            handStyle: 'sport-red', movementRate: 'quartz-1hz', movementLabel: 'Quartz Chronograph 1/10s (1 nhịp/s)',
            pinion: [0.456, 0.438],
            cyclops: false, crystalDome: false,
            photoCrop: { cx: 0.490, cy: 0.506, dialR: 0.246, bezelR: 0.312 }
        },
        2: {
            id: 2,
            name: 'Casio G-Shock GA-2100-1A1',
            caseDia: 45.4, lugToLug: 48.5, thickness: 11.8,
            caseShape: 'gshock-octagon', caseMetal: 'resin-black',
            bezelType: 'photo-bezel-octagon', bezelMetal: 'resin-black',
            crownType: 'gshock-4btn', pushers: 'none',
            braceletType: 'gshock-resin', claspType: 'pin-buckle', strapColor: '#16181C',
            strapLabel: 'Dây nhựa dẻo khấc ngang + đỉa cài, khóa kim thép không gỉ',
            casebackType: 'solid-gshock-4screw', casebackLabel: 'Đáy thép 4 vít Carbon Core Guard',
            handStyle: 'gshock-sport', movementRate: 'anadigi', movementLabel: 'Ana-Digi Quartz + LCD giờ thực',
            pinion: [0.490, 0.470],
            lcdRect: { x: 0.645, y: 0.610, w: 0.19, h: 0.21 },
            cyclops: false, crystalDome: false,
            photoCrop: { cx: 0.498, cy: 0.498, dialR: 0.205, bezelR: 0.288 }
        },
        3: {
            id: 3,
            name: 'Casio Baby-G BGA-280',
            caseDia: 43.4, lugToLug: 47.4, thickness: 14.8,
            caseShape: 'babyg-round', caseMetal: 'resin-navy',
            bezelType: 'photo-bezel', bezelMetal: 'resin-navy',
            crownType: 'gshock-4btn', pushers: 'none',
            braceletType: 'gshock-resin', claspType: 'pin-buckle', strapColor: '#1B202A',
            strapLabel: 'Dây nhựa nhám thể thao, đỉa giữ & khóa kim thép (ngàm 23mm)',
            casebackType: 'solid-gshock-4screw', casebackLabel: 'Đáy thép 4 vít chống sốc',
            handStyle: 'gshock-sport', movementRate: 'anadigi', movementLabel: 'Ana-Digi Quartz + LCD giờ thực',
            pinion: [0.498, 0.472],
            lcdRect: { x: 0.645, y: 0.675, w: 0.22, h: 0.11 },
            cyclops: false, crystalDome: false,
            photoCrop: { cx: 0.494, cy: 0.492, dialR: 0.214, bezelR: 0.305 }
        },
        4: {
            id: 4,
            name: 'Seiko 5 Sports SRPD55K1',
            caseDia: 42.5, lugToLug: 46.0, thickness: 13.4,
            caseShape: 'round-lug', caseMetal: 'steel',
            bezelType: 'photo-bezel-notched', bezelMetal: 'steel',
            crownType: 'guarded-4h', pushers: 'none',
            braceletType: 'oyster-brushed', claspType: 'fold-safety', strapColor: '#CBD0D6',
            strapLabel: 'Dây thép 22mm 3 mắt phay xước, khóa gập 3 nấc có nút bấm an toàn',
            casebackType: 'exhibition', casebackLabel: 'Đáy kính lộ cơ Cal. 4R36',
            handStyle: 'seiko-diver', movementRate: 'auto-6hz', movementLabel: 'Automatic Cal. 4R36 (21.600 vph)',
            pinion: [0.495, 0.478],
            cyclops: false, crystalDome: false,
            photoCrop: { cx: 0.483, cy: 0.478, dialR: 0.210, bezelR: 0.278 }
        },
        5: {
            id: 5,
            name: 'Seiko Presage Cocktail Time',
            caseDia: 40.5, lugToLug: 47.5, thickness: 14.0,
            caseShape: 'dress-round', caseMetal: 'steel',
            bezelType: 'smooth-polished', bezelMetal: 'steel',
            crownType: 'onion-3h', pushers: 'none',
            braceletType: 'leather-deployant', claspType: 'deployant-push', strapColor: '#111824',
            strapLabel: 'Dây da bê bóng xanh đen 20mm khâu chỉ, khóa bướm gập bấm nút',
            casebackType: 'exhibition', casebackLabel: 'Đáy kính lộ cơ Cal. 4R57',
            handStyle: 'presage-dauphine', movementRate: 'auto-6hz', movementLabel: 'Automatic Cal. 4R57 (21.600 vph)',
            pinion: [0.498, 0.484],
            cyclops: false, crystalDome: true,
            photoCrop: { cx: 0.482, cy: 0.484, dialR: 0.236, bezelR: 0.268 }
        },
        6: {
            id: 6,
            name: 'Citizen Eco-Drive BM7100-59E',
            caseDia: 40.0, lugToLug: 46.5, thickness: 10.2,
            caseShape: 'round-lug', caseMetal: 'steel',
            bezelType: 'smooth-polished', bezelMetal: 'steel',
            crownType: 'guarded-3h', pushers: 'none',
            braceletType: 'hlink-steel', claspType: 'fold-push', strapColor: '#CCD1D7',
            strapLabel: 'Dây thép mắt H-Link 20mm phay xen bóng, khóa gập nút bấm',
            casebackType: 'solid-steel', casebackLabel: 'Đáy thép vặn ren Eco-Drive',
            handStyle: 'dauphine', movementRate: 'quartz-1hz', movementLabel: 'Eco-Drive Quang Năng (1 nhịp/s)',
            pinion: [0.502, 0.496],
            cyclops: false, crystalDome: false,
            photoCrop: { cx: 0.485, cy: 0.498, dialR: 0.194, bezelR: 0.232 }
        },
        7: {
            id: 7,
            name: 'Citizen Eco-Drive EM0500',
            caseDia: 32.0, lugToLug: 38.0, thickness: 7.5,
            caseShape: 'dress-round', caseMetal: 'steel',
            bezelType: 'smooth-polished', bezelMetal: 'steel',
            crownType: 'classic-3h', pushers: 'none',
            braceletType: 'hlink-steel', claspType: 'fold-push', strapColor: '#D2D6DC',
            strapLabel: 'Dây thép mắt H-Link mảnh nữ, khóa gập nút bấm',
            casebackType: 'solid-steel', casebackLabel: 'Đáy thép ép kín Eco-Drive',
            handStyle: 'dauphine', movementRate: 'quartz-1hz', movementLabel: 'Eco-Drive Quang Năng (1 nhịp/s)',
            pinion: [0.492, 0.435],
            cyclops: false, crystalDome: false,
            photoCrop: { cx: 0.492, cy: 0.468, dialR: 0.172, bezelR: 0.208 }
        },
        8: {
            id: 8,
            name: 'Rolex Submariner Date 126610LN',
            caseDia: 41.0, lugToLug: 48.0, thickness: 12.5,
            caseShape: 'oyster', caseMetal: 'steel',
            bezelType: 'photo-bezel-notched', bezelMetal: 'steel',
            crownType: 'guarded-3h', pushers: 'none',
            braceletType: 'oyster-brushed', claspType: 'oysterlock', strapColor: '#CFD4DA',
            strapLabel: 'Dây Oyster 3 mắt phay xước toàn phần, khóa gập Oysterlock Glidelock',
            casebackType: 'solid-rolex', casebackLabel: 'Đáy vặn Oystersteel kín (Rolex)',
            handStyle: 'rolex-mercedes', movementRate: 'auto-8hz', movementLabel: 'Calibre 3235 Chronometer (8 nhịp/s)',
            pinion: [0.500, 0.388],
            cyclops: true, crystalDome: false,
            photoCrop: { cx: 0.478, cy: 0.470, dialR: 0.152, bezelR: 0.224 }
        },
        9: {
            id: 9,
            name: 'Rolex Datejust 36mm M126234',
            caseDia: 36.0, lugToLug: 43.0, thickness: 11.7,
            caseShape: 'oyster-dress', caseMetal: 'steel',
            bezelType: 'fluted', bezelMetal: 'steel',
            crownType: 'classic-3h', pushers: 'none',
            braceletType: 'jubilee-steel', claspType: 'oysterclasp', strapColor: '#D4D8DE',
            strapLabel: 'Dây Jubilee 5 mắt (3 mắt giữa bóng), khóa Oysterclasp Easylink',
            casebackType: 'solid-rolex', casebackLabel: 'Đáy vặn Oystersteel kín (Rolex)',
            handStyle: 'rolex-baton', movementRate: 'auto-8hz', movementLabel: 'Calibre 3235 Chronometer (8 nhịp/s)',
            pinion: [0.478, 0.372],
            cyclops: true, crystalDome: false,
            photoCrop: { cx: 0.505, cy: 0.488, dialR: 0.168, bezelR: 0.216 }
        },
        11: {
            id: 11,
            name: 'Casio LTP-V007L-7B1 Tank',
            caseDia: 22.0, lugToLug: 31.0, thickness: 7.5,
            caseShape: 'tank-rect', caseMetal: 'steel',
            bezelType: 'tank-rect', bezelMetal: 'steel',
            crownType: 'classic-3h', pushers: 'none',
            braceletType: 'leather-buckle', claspType: 'pin-buckle', strapColor: '#17191E',
            strapLabel: 'Dây da đen vân cá sấu khâu viền, khóa kim thép không gỉ',
            casebackType: 'solid-rect', casebackLabel: 'Đáy thép ép kín chữ nhật',
            handStyle: 'tank-black', movementRate: 'quartz-1hz', movementLabel: 'Quartz Nhật Bản (1 nhịp/s)',
            pinion: [0.498, 0.482],
            cyclops: false, crystalDome: false,
            photoCrop: { cx: 0.499, cy: 0.498, dialR: 0.110, rectW: 0.214, rectH: 0.258 }
        },
        12: {
            id: 12,
            name: 'Casio MTP-1374D-1AV 6 Kim',
            caseDia: 43.5, lugToLug: 47.0, thickness: 10.4,
            caseShape: 'sport-round', caseMetal: 'steel',
            bezelType: 'photo-bezel', bezelMetal: 'steel',
            crownType: 'guarded-3h', pushers: 'chrono-2',
            braceletType: 'oyster-brushed', claspType: 'fold-push', strapColor: '#C9CDD3',
            strapLabel: 'Dây thép đúc 3 mắt phay xước, khóa gập 3 nấc bấm 1 chạm',
            casebackType: 'solid-steel', casebackLabel: 'Đáy thép ép kín Stainless Steel',
            handStyle: 'sport-silver', movementRate: 'quartz-1hz', movementLabel: 'Quartz 6 kim Lịch Thứ/Ngày (1 nhịp/s)',
            pinion: [0.500, 0.496],
            cyclops: false, crystalDome: false,
            photoCrop: { cx: 0.498, cy: 0.498, dialR: 0.200, bezelR: 0.242 }
        },
        13: {
            id: 13,
            name: 'Citizen Tsuyosa Automatic NJ0150-81Z',
            caseDia: 40.0, lugToLug: 45.0, thickness: 11.7,
            caseShape: 'integrated-barrel', caseMetal: 'steel',
            bezelType: 'smooth-polished', bezelMetal: 'steel',
            crownType: 'classic-4h', pushers: 'none',
            braceletType: 'president-tsuyosa', claspType: 'fold-push', strapColor: '#CFD4DA',
            strapLabel: 'Dây President 3 mắt bán nguyệt tích hợp (ngàm 9mm), khóa gập liền',
            casebackType: 'exhibition', casebackLabel: 'Đáy kính Sapphire lộ cơ Cal. 8210',
            handStyle: 'rolex-baton', movementRate: 'auto-6hz', movementLabel: 'Automatic Cal. 8210 (21.600 vph)',
            pinion: [0.498, 0.494],
            cyclops: true, crystalDome: false,
            photoCrop: { cx: 0.501, cy: 0.494, dialR: 0.206, bezelR: 0.248 }
        },
        14: {
            id: 14,
            name: 'Seiko Lukia Solar SSVR131',
            caseDia: 28.0, lugToLug: 35.5, thickness: 7.4,
            caseShape: 'tonneau-lady', caseMetal: 'steel',
            bezelType: 'tonneau-polished', bezelMetal: 'steel',
            crownType: 'classic-3h', pushers: 'none',
            braceletType: 'seiko-lukia-3link', claspType: 'fold-push', strapColor: '#D6DAE0',
            strapLabel: 'Dây thép DiaShield 3 mắt nữ thanh mảnh, khóa gập nút bấm',
            casebackType: 'solid-steel', casebackLabel: 'Đáy thép kín chống từ',
            handStyle: 'rosegold-dauphine', movementRate: 'quartz-1hz', movementLabel: 'Solar Quang Năng (1 nhịp/s)',
            pinion: [0.500, 0.488],
            cyclops: false, crystalDome: false,
            photoCrop: { cx: 0.497, cy: 0.497, dialR: 0.145, rectW: 0.252, rectH: 0.304 }
        },
        15: {
            id: 15,
            name: 'Seiko Prospex Alpinist SPB121J1',
            caseDia: 39.5, lugToLug: 46.4, thickness: 13.2,
            caseShape: 'round-lug', caseMetal: 'steel',
            bezelType: 'smooth-polished', bezelMetal: 'steel',
            crownType: 'alpinist-dual', pushers: 'none',
            braceletType: 'leather-deployant', claspType: 'deployant-push', strapColor: '#4A2B1B',
            strapLabel: 'Dây da bê nâu 20mm dập vân cá sấu, khóa bướm gập bấm nút',
            casebackType: 'exhibition', casebackLabel: 'Đáy kính lộ cơ Cal. 6R35 (70h)',
            handStyle: 'cathedral-gold', movementRate: 'auto-6hz', movementLabel: 'Automatic Cal. 6R35 (21.600 vph)',
            pinion: [0.496, 0.488],
            cyclops: true, crystalDome: false,
            photoCrop: { cx: 0.495, cy: 0.498, dialR: 0.202, bezelR: 0.244 }
        },
        16: {
            id: 16,
            name: 'Grand Seiko Snowflake SBGA211',
            caseDia: 41.0, lugToLug: 49.0, thickness: 12.5,
            caseShape: 'grand-seiko-zaratsu', caseMetal: 'titanium',
            bezelType: 'smooth-polished', bezelMetal: 'titanium',
            crownType: 'classic-3h', pushers: 'none',
            braceletType: 'gs-5row', claspType: 'fold-push', strapColor: '#D5D8DC',
            strapLabel: 'Dây Titanium 5 hàng mắt phay xước xen sọc bóng Zaratsu, khóa gập 20mm',
            casebackType: 'exhibition', casebackLabel: 'Đáy kính Sapphire lộ cơ Cal. 9R65',
            handStyle: 'gs-dauphine-blue', movementRate: 'spring-drive', movementLabel: 'Spring Drive 9R65 (Trôi mượt tuyệt đối)',
            pinion: [0.496, 0.452],
            cyclops: false, crystalDome: false,
            photoCrop: { cx: 0.497, cy: 0.496, dialR: 0.224, bezelR: 0.266 }
        },
        17: {
            id: 17,
            name: 'Rolex Lady-Datejust 28mm M279171',
            caseDia: 28.0, lugToLug: 34.5, thickness: 10.5,
            caseShape: 'oyster-dress', caseMetal: 'steel',
            bezelType: 'fluted', bezelMetal: 'rosegold',
            crownType: 'classic-3h', crownMetal: 'rosegold', pushers: 'none',
            braceletType: 'jubilee-demi-rose', claspType: 'crownclasp', strapColor: '#D4D8DE',
            strapLabel: 'Dây Jubilee Demi Thép & Vàng Hồng 18K, khóa ẩn Crownclasp liền mạch',
            casebackType: 'solid-rolex', casebackLabel: 'Đáy vặn Oystersteel kín (Rolex)',
            handStyle: 'rosegold-baton', movementRate: 'auto-8hz', movementLabel: 'Calibre 2236 Chronometer (8 nhịp/s)',
            pinion: [0.496, 0.482],
            cyclops: true, crystalDome: false,
            photoCrop: { cx: 0.501, cy: 0.492, dialR: 0.172, bezelR: 0.232 }
        },
        18: {
            id: 18,
            name: 'Rolex GMT-Master II 126715CHNR Root Beer',
            caseDia: 40.0, lugToLug: 47.5, thickness: 12.1,
            caseShape: 'oyster', caseMetal: 'rosegold',
            bezelType: 'photo-bezel-notched', bezelMetal: 'rosegold',
            crownType: 'guarded-3h', pushers: 'none',
            braceletType: 'oyster-polished', claspType: 'oysterlock', strapColor: '#E8B397',
            strapLabel: 'Dây Oyster Vàng Hồng 18K nguyên khối (mắt giữa bóng), khóa Oysterlock',
            casebackType: 'solid-rolex', casebackLabel: 'Đáy vặn Vàng Hồng 18K kín (Rolex)',
            handStyle: 'rosegold-gmt', movementRate: 'auto-8hz', movementLabel: 'Calibre 3285 GMT (8 nhịp/s)',
            pinion: [0.496, 0.460],
            cyclops: true, crystalDome: false,
            photoCrop: { cx: 0.496, cy: 0.495, dialR: 0.165, bezelR: 0.234 }
        },
        19: {
            id: 19,
            name: 'Rolex Day-Date 40mm 228238 Vàng 18K',
            caseDia: 40.0, lugToLug: 47.0, thickness: 12.0,
            caseShape: 'oyster-dress', caseMetal: 'yellowgold',
            bezelType: 'fluted', bezelMetal: 'yellowgold',
            crownType: 'classic-3h', pushers: 'none',
            braceletType: 'president-crownclasp', claspType: 'crownclasp', strapColor: '#ECCD78',
            strapLabel: 'Dây President 3 mắt bán nguyệt Vàng 18K, khóa ẩn Crownclasp liền mạch',
            casebackType: 'solid-rolex', casebackLabel: 'Đáy vặn Vàng 18K kín (Rolex)',
            handStyle: 'gold-baton', movementRate: 'auto-8hz', movementLabel: 'Calibre 3255 Chronometer (8 nhịp/s)',
            pinion: [0.496, 0.476],
            cyclops: true, crystalDome: false,
            photoCrop: { cx: 0.498, cy: 0.495, dialR: 0.194, bezelR: 0.242 }
        },
        20: {
            id: 20,
            name: 'Rolex Daytona Rainbow 116595RBOW',
            caseDia: 40.0, lugToLug: 47.0, thickness: 12.4,
            caseShape: 'daytona-gem', caseMetal: 'rosegold',
            bezelType: 'rainbow-gems', bezelMetal: 'rosegold',
            crownType: 'guarded-3h', pushers: 'chrono-2',
            braceletType: 'oyster-polished', claspType: 'oysterlock', strapColor: '#E8B397',
            strapLabel: 'Dây Oyster Vàng Hồng 18K nguyên khối (mắt giữa bóng), khóa Oysterlock',
            casebackType: 'solid-rolex', casebackLabel: 'Đáy vặn Vàng Hồng 18K kín (Rolex)',
            handStyle: 'rosegold-chrono', movementRate: 'auto-8hz', movementLabel: 'Chronograph Cal. 4130 (8 nhịp/s)',
            pinion: [0.500, 0.494],
            cyclops: false, crystalDome: false,
            photoCrop: { cx: 0.500, cy: 0.496, dialR: 0.212, bezelR: 0.282 }
        }
    };

    function resolveCleanDialUrl(id, imageUrl) {
        if (!id) return '';
        if (imageUrl && imageUrl.indexOf('/products/') !== -1) {
            return imageUrl.replace(/\/products\/.*$/, '/products/clean/dial_' + id + '.jpg');
        }
        return '/Assets/images/products/clean/dial_' + id + '.jpg';
    }

    function getWatch3DProfile(cfg) {
        cfg = cfg || {};
        var id = parseInt(cfg.productId, 10);
        if (PROFILES[id]) {
            var p = PROFILES[id];
            return Object.assign({}, p, {
                imageUrl: cfg.imageUrl || '',
                cleanDialUrl: resolveCleanDialUrl(id, cfg.imageUrl),
                title: cfg.title || p.name,
                brand: cfg.brand || '',
                caseDia: parseFloat(cfg.defaultSizeMm) || p.caseDia
            });
        }

        // Smart fallback for any new watch added via Admin
        var dia = parseFloat(cfg.defaultSizeMm) || 40.0;
        var strap = cfg.defaultStrap || 'steel';
        var lower = ((cfg.title || '') + ' ' + (cfg.brand || '')).toLowerCase();
        var metal = 'steel';
        if (lower.indexOf('vàng hồng') !== -1 || lower.indexOf('everose') !== -1) metal = 'rosegold';
        else if (lower.indexOf('vàng') !== -1 || lower.indexOf('18k') !== -1) metal = 'yellowgold';

        return {
            id: id || 0,
            name: cfg.title || 'Đồng hồ KevLouis',
            title: cfg.title || 'Đồng hồ KevLouis',
            brand: cfg.brand || '',
            imageUrl: cfg.imageUrl || '',
            cleanDialUrl: '',
            caseDia: dia,
            lugToLug: Math.round(dia * 1.16 * 10) / 10,
            thickness: dia < 34 ? 8.5 : 11.8,
            caseShape: lower.indexOf('tank') !== -1 ? 'tank-rect' : (lower.indexOf('g-shock') !== -1 ? 'gshock-octagon' : 'round-lug'),
            caseMetal: strap === 'sport' ? 'resin-black' : metal,
            bezelType: lower.indexOf('tank') !== -1 ? 'tank-rect' : 'smooth-polished',
            bezelMetal: metal,
            crownType: 'classic-3h',
            pushers: 'none',
            braceletType: strap === 'leather' ? 'leather-deployant' : (strap === 'sport' ? 'gshock-resin' : 'oyster-brushed'),
            claspType: strap === 'sport' ? 'pin-buckle' : (strap === 'leather' ? 'deployant-push' : 'fold-push'),
            strapColor: strap === 'leather' ? '#2A1D17' : (strap === 'sport' ? '#16181C' : '#CFD4DA'),
            casebackType: lower.indexOf('automatic') !== -1 ? 'exhibition' : 'solid-steel',
            casebackLabel: lower.indexOf('automatic') !== -1 ? 'Đáy kính lộ cơ Automatic' : 'Đáy thép không gỉ',
            handStyle: metal === 'yellowgold' ? 'gold-baton' : (metal === 'rosegold' ? 'rosegold-baton' : 'dauphine'),
            movementRate: lower.indexOf('quartz') !== -1 ? 'quartz-1hz' : 'auto-6hz',
            movementLabel: lower.indexOf('quartz') !== -1 ? 'Quartz (1 nhịp/s)' : 'Automatic (6 nhịp/s)',
            pinion: [0.5, 0.5],
            cyclops: false,
            crystalDome: false,
            photoCrop: { cx: 0.50, cy: 0.50, dialR: 0.21, bezelR: 0.25 }
        };
    }

    window.KEVLOUIS_WATCH_3D_CATALOG = PROFILES;
    window.getWatch3DProfile = getWatch3DProfile;
})(window);
