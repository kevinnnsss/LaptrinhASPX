/* ==========================================================================
   KEVLOUIS HOMEPAGE WRIST SIZE WATCH FINDER ("ĐO CỔ TAY CHỌN ĐỒNG HỒ PHÙ HỢP")
   - Live wrist circumference measurement (13.5 - 21.5 cm) -> wrist width (mm)
   - Filters real SQL Server store watches by Swiss Horological Fit Ratio
   - Deep-links directly into ProductDetail.aspx?id=X&wrist=YY.Y&tryon=1
   ========================================================================== */
(function (window, document) {
    'use strict';

    var state = {
        wristCm: 16.5,
        gender: 'all',
        fitMode: 'recommended' // 'recommended' | 'golden'
    };

    function byId(id) {
        return document.getElementById(id);
    }

    function formatVnd(n) {
        var val = Math.round(parseFloat(n) || 0);
        return val.toString().replace(/\B(?=(\d{3})+(?!\d))/g, '.') + ' đ';
    }

    function formatMm(v) {
        var r = Math.round(v * 10) / 10;
        return (r % 1 === 0) ? r.toFixed(0) : r.toFixed(1);
    }

    function escapeHtml(str) {
        return String(str || '')
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;');
    }

    function shortBrand(raw) {
        var s = String(raw || '').toUpperCase();
        if (s.indexOf('ROLEX') !== -1) return 'ROLEX';
        if (s.indexOf('GRAND SEIKO') !== -1) return 'GRAND SEIKO';
        if (s.indexOf('SEIKO') !== -1) return 'SEIKO';
        if (s.indexOf('CITIZEN') !== -1) return 'CITIZEN';
        if (s.indexOf('CASIO') !== -1) return 'CASIO';
        return raw || 'KEVLOUIS';
    }

    function evaluateWatchFit(w, wristWidthMm) {
        var cat = (window.Watch3DCatalog && window.Watch3DCatalog.PROFILES && window.Watch3DCatalog.PROFILES[w.id]) || null;
        var dia = (cat && cat.caseDia) || parseFloat(w.dia) || 40;
        var l2l = (cat && cat.lugToLug) || (dia * 1.18);
        var ratio = l2l / wristWidthMm;
        var pct = Math.round(ratio * 100);
        var dist = Math.abs(ratio - 0.785);

        var score;
        if (ratio >= 0.72 && ratio <= 0.85) {
            score = Math.round(100 - (dist / 0.065) * 8);
        } else if (ratio > 0.85 && ratio <= 0.93) {
            score = Math.round(89 - ((ratio - 0.85) / 0.08) * 14);
        } else if (ratio >= 0.64 && ratio < 0.72) {
            score = Math.round(88 - ((0.72 - ratio) / 0.08) * 14);
        } else {
            score = Math.max(40, Math.round(68 - dist * 110));
        }

        var tier = 'out';
        var badgeText = '';
        var badgeClass = '';
        var noteText = '';

        if (ratio >= 0.72 && ratio <= 0.85) {
            tier = 'golden';
            badgeText = '✓ Vừa vặn hoàn hảo (' + score + '/100)';
            badgeClass = 'perfect';
            noteText = '★ Chuẩn Tỷ lệ vàng (' + pct + '% cổ tay) — càng ' + formatMm(l2l) + ' mm ôm gọn đẹp nhất';
        } else if (ratio > 0.85 && ratio <= 0.93) {
            tier = 'sport';
            badgeText = '⚡ Đậm chất thể thao (' + pct + '%)';
            badgeClass = 'sport';
            noteText = '● Phong cách Sport nổi bật, khỏe khoắn (' + formatMm(l2l) + ' mm / ' + formatMm(wristWidthMm) + ' mm)';
        } else if (ratio >= 0.64 && ratio < 0.72) {
            tier = 'dress';
            badgeText = '✦ Thanh lịch gọn tay (' + pct + '%)';
            badgeClass = 'dress';
            noteText = '● Dáng Dress Watch tinh tế (' + pct + '% cổ tay), gọn dưới tay áo sơ mi';
        }

        return {
            watch: w,
            dia: dia,
            l2l: l2l,
            ratio: ratio,
            pct: pct,
            score: score,
            dist: dist,
            tier: tier,
            badgeText: badgeText,
            badgeClass: badgeClass,
            noteText: noteText
        };
    }

    function renderRecommendations() {
        var list = window.KEVLOUIS_HOME_WATCHES || [];
        var grid = byId('wfRecommendedGrid');
        if (!grid) return;

        var wristWidthMm = (state.wristCm * 10) / 3.05;
        var idealLugMin = Math.round(wristWidthMm * 0.72);
        var idealLugMax = Math.round(wristWidthMm * 0.85);
        var idealDiaMin = Math.max(22, Math.round(idealLugMin / 1.17));
        var idealDiaMax = Math.min(50, Math.round(idealLugMax / 1.17));

        if (byId('wfCmReadout')) byId('wfCmReadout').textContent = state.wristCm.toFixed(1) + ' cm';
        if (byId('wfWristWidthMm')) byId('wfWristWidthMm').textContent = '~' + formatMm(wristWidthMm) + ' mm';
        if (byId('wfIdealDiaRange')) byId('wfIdealDiaRange').textContent = idealDiaMin + ' – ' + idealDiaMax + ' mm';
        if (byId('wfIdealLugRange')) byId('wfIdealLugRange').textContent = idealLugMin + ' – ' + idealLugMax + ' mm';
        if (byId('wfResultCmText')) byId('wfResultCmText').textContent = state.wristCm.toFixed(1) + ' cm';

        var matches = [];
        for (var i = 0; i < list.length; i++) {
            var w = list[i];
            if (state.gender !== 'all' && String(w.gender) !== state.gender) continue;
            var ev = evaluateWatchFit(w, wristWidthMm);
            if (state.fitMode === 'golden') {
                if (ev.tier === 'golden') matches.push(ev);
            } else {
                if (ev.tier === 'golden' || ev.tier === 'sport' || ev.tier === 'dress') matches.push(ev);
            }
        }

        matches.sort(function (a, b) {
            var rA = (a.tier === 'golden') ? 0 : 1;
            var rB = (b.tier === 'golden') ? 0 : 1;
            if (rA !== rB) return rA - rB;
            return a.dist - b.dist;
        });

        if (byId('wfMatchCountKpi')) byId('wfMatchCountKpi').textContent = matches.length + ' mẫu';
        if (byId('wfResultCountText')) byId('wfResultCountText').textContent = matches.length;

        if (matches.length === 0) {
            grid.innerHTML = '<div class="wf-empty-box">Chưa có mẫu nào trong bộ lọc hẹp này khớp với cổ tay <b>' +
                state.wristCm.toFixed(1) + ' cm</b>. Hãy chọn đối tượng <b>"Tất cả"</b> hoặc chế độ <b>"Phù hợp nhất"</b> để xem gợi ý mở rộng!</div>';
            return;
        }

        var cmParam = state.wristCm.toFixed(1);
        var html = '';
        for (var k = 0; k < matches.length; k++) {
            var m = matches[k];
            var item = m.watch;
            var detailUrl = 'ProductDetail.aspx?id=' + item.id + '&wrist=' + cmParam;
            var tryOnUrl = detailUrl + '&tryon=1';
            var stockClass = item.stock > 0 ? 'in-stock' : 'out-of-stock';
            var stockLabel = item.stock > 0 ? ('● Sẵn hàng (' + item.stock + ' chiếc)') : '○ Tạm hết hàng';

            html += '<div class="product-card wf-product-card">' +
                '<div class="product-thumb-wrap">' +
                    (item.disc > 0 ? '<span class="badge-discount">-' + item.disc + '%</span>' : '') +
                    '<span class="wf-badge-fit ' + m.badgeClass + '">' + escapeHtml(m.badgeText) + '</span>' +
                    '<a href="' + detailUrl + '">' +
                        '<img src="' + escapeHtml(item.img) + '" alt="' + escapeHtml(item.title) + '" class="product-thumb" loading="lazy" />' +
                    '</a>' +
                '</div>' +
                '<div class="product-info">' +
                    '<span class="product-brand">' + escapeHtml(shortBrand(item.brand)) + '</span>' +
                    '<h3 class="product-title"><a href="' + detailUrl + '" title="' + escapeHtml(item.title) + '">' + escapeHtml(item.title) + '</a></h3>' +
                    '<div class="product-spec-meta">' +
                        '<span class="spec-chip-diameter">&#8960; Mặt: <b>' + formatMm(m.dia) + ' mm</b> &bull; Càng: <b>' + formatMm(m.l2l) + ' mm</b></span>' +
                    '</div>' +
                    '<div class="wf-card-fit-highlight ' + m.badgeClass + '">' + escapeHtml(m.noteText) + '</div>' +
                    '<div class="product-price-box">' +
                        '<span class="price-current">' + formatVnd(item.price) + '</span>' +
                        (item.orig > item.price ? '<span class="price-original">' + formatVnd(item.orig) + '</span>' : '') +
                    '</div>' +
                    '<div class="stock-status ' + stockClass + '">' + stockLabel + '</div>' +
                    '<div class="product-actions wf-card-actions">' +
                        '<a href="' + tryOnUrl + '" class="wf-btn-tryon3d">&#9711; Thử Cổ Tay 3D</a>' +
                        '<a href="' + detailUrl + '" class="btn-view-detail">Chi tiết</a>' +
                    '</div>' +
                '</div>' +
            '</div>';
        }
        grid.innerHTML = html;
    }

    function syncPresetChips(cm) {
        var chips = document.querySelectorAll('#wfPresetChips .wf-preset-chip');
        for (var i = 0; i < chips.length; i++) {
            var c = parseFloat(chips[i].getAttribute('data-cm'));
            chips[i].classList.toggle('active', Math.abs(c - cm) < 0.16);
        }
    }

    function openModal(presetCm) {
        var backdrop = byId('wfModalBackdrop');
        var range = byId('wfWristRange');
        if (typeof presetCm === 'number' && !isNaN(presetCm)) {
            state.wristCm = Math.min(21.5, Math.max(13.5, presetCm));
            if (range) range.value = state.wristCm.toFixed(1);
            syncPresetChips(state.wristCm);
            renderRecommendations();
        }
        if (backdrop) {
            backdrop.classList.add('open');
            document.body.style.overflow = 'hidden';
        }
    }

    function closeModal() {
        var backdrop = byId('wfModalBackdrop');
        if (backdrop) {
            backdrop.classList.remove('open');
            document.body.style.overflow = '';
        }
    }

    function init() {
        var range = byId('wfWristRange');
        if (!range) return;

        var shouldAutoOpen = false;
        // Check if navigated from ProductDetail Fit Advisor (?wrist=21.0#wristFinderSection)
        try {
            var params = new URLSearchParams(window.location.search || '');
            var wQuery = parseFloat(params.get('wrist'));
            if (!isNaN(wQuery) && wQuery >= 13.0 && wQuery <= 22.0) {
                state.wristCm = Math.min(21.5, Math.max(13.5, wQuery));
                range.value = state.wristCm.toFixed(1);
                shouldAutoOpen = true;
            }
        } catch (e) { /* Ignore */ }

        syncPresetChips(state.wristCm);

        var openTriggers = document.querySelectorAll('.wf-open-trigger');
        for (var t = 0; t < openTriggers.length; t++) {
            openTriggers[t].addEventListener('click', function () {
                var cmAttr = parseFloat(this.getAttribute('data-cm'));
                openModal(isNaN(cmAttr) ? undefined : cmAttr);
            });
        }

        var closeBtn = byId('wfCloseModalBtn');
        if (closeBtn) {
            closeBtn.addEventListener('click', closeModal);
        }

        var backdrop = byId('wfModalBackdrop');
        if (backdrop) {
            backdrop.addEventListener('click', function (e) {
                if (e.target === backdrop) closeModal();
            });
        }

        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') closeModal();
        });

        range.addEventListener('input', function () {
            state.wristCm = parseFloat(this.value) || 16.5;
            syncPresetChips(state.wristCm);
            renderRecommendations();
        });

        var chips = document.querySelectorAll('#wfPresetChips .wf-preset-chip');
        for (var i = 0; i < chips.length; i++) {
            chips[i].addEventListener('click', function () {
                state.wristCm = parseFloat(this.getAttribute('data-cm')) || 16.5;
                range.value = state.wristCm.toFixed(1);
                syncPresetChips(state.wristCm);
                renderRecommendations();
            });
        }

        var gBtns = document.querySelectorAll('#wfGenderGroup .wf-filter-btn');
        for (var g = 0; g < gBtns.length; g++) {
            gBtns[g].addEventListener('click', function () {
                for (var k = 0; k < gBtns.length; k++) gBtns[k].classList.remove('active');
                this.classList.add('active');
                state.gender = this.getAttribute('data-gender');
                renderRecommendations();
            });
        }

        var fBtns = document.querySelectorAll('#wfFitModeGroup .wf-filter-btn');
        for (var f = 0; f < fBtns.length; f++) {
            fBtns[f].addEventListener('click', function () {
                for (var k = 0; k < fBtns.length; k++) fBtns[k].classList.remove('active');
                this.classList.add('active');
                state.fitMode = this.getAttribute('data-fitmode');
                renderRecommendations();
            });
        }

        renderRecommendations();
        if (shouldAutoOpen) openModal();
    }

    document.addEventListener('DOMContentLoaded', init);
})(window, document);
