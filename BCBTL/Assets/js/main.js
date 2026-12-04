// =========================================================================
// KEVLOUIS HAUTE HORLOGERIE - CLIENT JAVASCRIPT & 3D MECHANICAL WATCH ENGINE
// Môn: Lập trình Web ASP.NET Web Forms (.NET Framework 4.8)
// =========================================================================

// Global 3D Watch State (for inline button handlers on Default.aspx)
var kevWatchFlipped = false;
var kevWatchTargetRotX = 10;
var kevWatchTargetRotY = -16;
var kevWatchCurrRotX = 10;
var kevWatchCurrRotY = -16;
var kevWatchPointerInside = false;
var kevWatchDragging = false;
var kevDragStartX = 0;
var kevDragStartY = 0;

function toggleWatchFlip() {
    kevWatchFlipped = !kevWatchFlipped;
    var rig = document.getElementById('watch3dRig');
    var btn = document.getElementById('btnFlipWatch3d');
    if (rig) {
        rig.classList.add('flipping');
        setTimeout(function () {
            rig.classList.remove('flipping');
        }, 880);
    }
    if (btn) {
        btn.innerHTML = kevWatchFlipped
            ? '&#8635; Lật Về Mặt Số Chính'
            : '&#8635; Lật 180&deg; Xem Máy Cơ Lộ Đáy';
    }
}

function setWatch3dDial(preset, btnEl) {
    var dial = document.getElementById('watch3dDialCircle');
    if (!dial) return;
    dial.setAttribute('fill', 'url(#dialGrad' + preset + ')');
    if (kevWatchFlipped) {
        toggleWatchFlip();
    }
    var dots = document.querySelectorAll('.dial-swatch-btn');
    for (var i = 0; i < dots.length; i++) {
        dots[i].classList.remove('active');
    }
    if (btnEl) {
        btnEl.classList.add('active');
    }
}

document.addEventListener('DOMContentLoaded', function () {
    // 1. Back to top button
    var btnBackToTop = document.getElementById('btnBackToTop');
    if (btnBackToTop) {
        window.addEventListener('scroll', function () {
            if (window.pageYOffset > 320) {
                btnBackToTop.style.display = 'flex';
            } else {
                btnBackToTop.style.display = 'none';
            }
        });

        btnBackToTop.addEventListener('click', function () {
            window.scrollTo({
                top: 0,
                behavior: 'smooth'
            });
        });
    }

    // 2. Tabs in ProductDetail.aspx
    var tabBtns = document.querySelectorAll('.tab-nav-btn');
    var tabPanels = document.querySelectorAll('.tab-panel');

    tabBtns.forEach(function (btn) {
        btn.addEventListener('click', function () {
            var targetTab = this.getAttribute('data-tab');

            tabBtns.forEach(function (b) { b.classList.remove('active'); });
            tabPanels.forEach(function (p) { p.classList.remove('active'); });

            this.classList.add('active');
            var activePanel = document.getElementById(targetTab);
            if (activePanel) {
                activePanel.classList.add('active');
            }
        });
    });

    // 3. Quantity changer helper in ProductDetail.aspx (also re-bind after UpdatePanel AJAX)
    function bindDetailQuantityButtons() {
        var btnMinus = document.getElementById('btnQtyMinus');
        var btnPlus = document.getElementById('btnQtyPlus');
        var txtQty = document.getElementById('txtQuantity');

        if (btnMinus && btnPlus && txtQty && !btnMinus.getAttribute('data-bound')) {
            btnMinus.setAttribute('data-bound', '1');
            btnMinus.addEventListener('click', function (e) {
                e.preventDefault();
                var val = parseInt(txtQty.value, 10) || 1;
                if (val > 1) {
                    txtQty.value = val - 1;
                }
            });

            btnPlus.addEventListener('click', function (e) {
                e.preventDefault();
                var val = parseInt(txtQty.value, 10) || 1;
                var max = parseInt(txtQty.getAttribute('max'), 10) || 99;
                if (val < max) {
                    txtQty.value = val + 1;
                }
            });
        }
    }
    bindDetailQuantityButtons();
    if (window.Sys && Sys.WebForms && Sys.WebForms.PageRequestManager) {
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
            bindDetailQuantityButtons();
        });
    }

    // 4. Smooth Scroll for Explore button on Hero
    var btnScrollExplore = document.getElementById('btnScrollExplore');
    if (btnScrollExplore) {
        btnScrollExplore.addEventListener('click', function (e) {
            e.preventDefault();
            var target = document.getElementById('section-brands');
            if (target) {
                target.scrollIntoView({ behavior: 'smooth', block: 'start' });
            }
        });
    }

    // 5. Interactive 3D Mechanical Watch Showcase on Default.aspx
    var watchStage = document.getElementById('watch3dStage');
    var dateNumEl = document.getElementById('watch3dDateNum');
    if (dateNumEl) {
        dateNumEl.textContent = new Date().getDate();
    }

    if (watchStage) {
        watchStage.addEventListener('pointerenter', function () {
            kevWatchPointerInside = true;
        });

        watchStage.addEventListener('pointerleave', function () {
            kevWatchPointerInside = false;
            kevWatchDragging = false;
        });

        watchStage.addEventListener('pointerdown', function (e) {
            kevWatchDragging = true;
            kevDragStartX = e.clientX;
            kevDragStartY = e.clientY;
        });

        window.addEventListener('pointerup', function () {
            kevWatchDragging = false;
        });

        watchStage.addEventListener('pointermove', function (e) {
            var rect = watchStage.getBoundingClientRect();
            var nx = ((e.clientX - rect.left) / rect.width) * 2 - 1;
            var ny = ((e.clientY - rect.top) / rect.height) * 2 - 1;

            if (kevWatchDragging) {
                var dx = e.clientX - kevDragStartX;
                var dy = e.clientY - kevDragStartY;
                kevDragStartX = e.clientX;
                kevDragStartY = e.clientY;
                kevWatchTargetRotY = Math.max(-55, Math.min(55, kevWatchTargetRotY + dx * 0.45));
                kevWatchTargetRotX = Math.max(-42, Math.min(42, kevWatchTargetRotX - dy * 0.45));
            } else {
                kevWatchTargetRotY = nx * 26;
                kevWatchTargetRotX = -ny * 22;
            }
        });

        function animate3dHorology(ts) {
            var now = new Date();
            var ms = now.getMilliseconds();
            var sec = now.getSeconds() + ms / 1000;
            var min = now.getMinutes() + sec / 60;
            var hr = (now.getHours() % 12) + min / 60;

            var hEl = document.getElementById('heroHourHand');
            var mEl = document.getElementById('heroMinHand');
            var sEl = document.getElementById('heroSecHand');
            if (hEl && mEl && sEl) {
                hEl.setAttribute('transform', 'rotate(' + (hr * 30) + ' 130 130)');
                mEl.setAttribute('transform', 'rotate(' + (min * 6) + ' 130 130)');
                sEl.setAttribute('transform', 'rotate(' + (sec * 6) + ' 130 130)');
            }

            if (!kevWatchPointerInside && !kevWatchDragging) {
                var t = (ts || 0) * 0.0012;
                kevWatchTargetRotY = Math.sin(t) * 18 - 6;
                kevWatchTargetRotX = Math.cos(t * 0.85) * 10 + 6;
            }

            kevWatchCurrRotX += (kevWatchTargetRotX - kevWatchCurrRotX) * 0.12;
            kevWatchCurrRotY += (kevWatchTargetRotY - kevWatchCurrRotY) * 0.12;

            var rig = document.getElementById('watch3dRig');
            if (rig) {
                var flipOffset = kevWatchFlipped ? 180 : 0;
                rig.style.transform = 'rotateX(' + kevWatchCurrRotX.toFixed(2) + 'deg) rotateY(' + (flipOffset + kevWatchCurrRotY).toFixed(2) + 'deg)';
            }

            var glare = document.getElementById('watch3dGlare');
            if (glare) {
                glare.setAttribute('transform', 'translate(' + (-kevWatchCurrRotY * 0.45).toFixed(1) + ', ' + (kevWatchCurrRotX * 0.45).toFixed(1) + ')');
            }

            requestAnimationFrame(animate3dHorology);
        }

        requestAnimationFrame(animate3dHorology);
    }
});
