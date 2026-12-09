<%@ Page Title="Trang Chủ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="BCBTL.Default" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <!-- 1. HERO 3D HAUTE HORLOGERIE STAGE (THUẦN HTML5 + CSS3 3D + SVG/JS) -->
    <section class="hero-horology-stage">
        <div class="container hero-horology-grid">
            <!-- Cột trái: Thông điệp Chế tác -->
            <div class="hero-horology-left">
                <div class="hero-eyebrow-pill">
                    <span class="live-dot"></span>
                    <span>3D Superlative Chronometer &bull; Haute Horlogerie 2026</span>
                </div>

                <h1 class="hero-horology-title">
                    Nghệ Thuật Chế Tác<br />
                    <span class="gold-gradient-text">Vượt Thời Gian</span>
                </h1>

                <p class="hero-horology-desc">
                    Đại lý ủy quyền chính thức các thương hiệu đồng hồ danh giá Thụy Sĩ &amp; Nhật Bản. Mỗi tuyệt tác tại <b>KevLouis</b> đi kèm chứng nhận xuất xứ quốc tế và đặc quyền bảo hành <b>Red Guarantee 05 Năm</b>.
                </p>

                <div class="hero-cta-row">
                    <a href="ProductList.aspx" class="btn-gold-cta">Khám Phá Bộ Sưu Tập</a>
                    <a href="#section-brands" id="btnScrollExplore" class="btn-ghost-gold">Thương Hiệu Ủy Quyền &darr;</a>
                </div>

                <div class="hero-stats-row">
                    <div class="hero-stat-item">
                        <strong>1950</strong>
                        <span>Di sản uy tín</span>
                    </div>
                    <div class="hero-stat-divider"></div>
                    <div class="hero-stat-item">
                        <strong>100%</strong>
                        <span>Chính hãng quốc tế</span>
                    </div>
                    <div class="hero-stat-divider"></div>
                    <div class="hero-stat-item">
                        <strong>05 Năm</strong>
                        <span>Bảo hành chuẩn Thụy Sĩ</span>
                    </div>
                </div>
            </div>

            <!-- Cột phải: Đồng hồ Cơ 3D Đa Tầng Tương Tác -->
            <div class="hero-horology-right">
                <div id="watch3dStage" class="watch3d-scene">
                    <div class="watch3d-orbit-outer"></div>
                    <div class="watch3d-orbit-inner"></div>

                    <div id="watch3dRig" class="watch3d-rig" style="transform: rotateX(10deg) rotateY(-16deg);">

                        <!-- Dây đeo Oyster Demi Vàng 18K & Núm vặn 3D (Z = -10px) -->
                        <div class="watch3d-layer" style="transform: translateZ(-10px);">
                            <svg viewBox="0 0 260 260">
                                <defs>
                                    <linearGradient id="steel3d" x1="0" y1="0" x2="1" y2="0">
                                        <stop offset="0%" stop-color="#6B7280" />
                                        <stop offset="35%" stop-color="#E5E7EB" />
                                        <stop offset="70%" stop-color="#9CA3AF" />
                                        <stop offset="100%" stop-color="#4B5563" />
                                    </linearGradient>
                                    <linearGradient id="gold3d" x1="0" y1="0" x2="1" y2="1">
                                        <stop offset="0%" stop-color="#FCEBB6" />
                                        <stop offset="45%" stop-color="#C5A059" />
                                        <stop offset="85%" stop-color="#7A5A1E" />
                                        <stop offset="100%" stop-color="#D4B26A" />
                                    </linearGradient>
                                </defs>
                                <rect x="90" y="2" width="80" height="44" rx="8" fill="url(#steel3d)" />
                                <rect x="111" y="2" width="38" height="44" rx="3" fill="url(#gold3d)" />
                                <line x1="90" y1="18" x2="170" y2="18" stroke="#1F2937" stroke-width="1.2" opacity="0.45" />
                                <rect x="90" y="214" width="80" height="44" rx="8" fill="url(#steel3d)" />
                                <rect x="111" y="214" width="38" height="44" rx="3" fill="url(#gold3d)" />
                                <line x1="90" y1="242" x2="170" y2="242" stroke="#1F2937" stroke-width="1.2" opacity="0.45" />
                                <rect x="231" y="115" width="16" height="30" rx="4" fill="url(#gold3d)" stroke="#5C4314" stroke-width="0.8" />
                                <g stroke="#5C4314" stroke-width="1" opacity="0.65">
                                    <line x1="234" y1="119" x2="245" y2="119" />
                                    <line x1="234" y1="124" x2="245" y2="124" />
                                    <line x1="234" y1="130" x2="245" y2="130" />
                                    <line x1="234" y1="136" x2="245" y2="136" />
                                    <line x1="234" y1="141" x2="245" y2="141" />
                                </g>
                            </svg>
                        </div>

                        <!-- Thân vỏ vàng khối 3D dày đa lớp (Z = -18px .. -2px) -->
                        <div class="watch3d-case-slice" style="transform: translateZ(-18px);"></div>
                        <div class="watch3d-case-slice" style="transform: translateZ(-14px);"></div>
                        <div class="watch3d-case-slice" style="transform: translateZ(-10px);"></div>
                        <div class="watch3d-case-slice" style="transform: translateZ(-6px);"></div>
                        <div class="watch3d-case-slice" style="transform: translateZ(-2px);"></div>

                        <!-- TẦNG MẶT TRƯỚC 1 (Z = +2px): Mặt số Sunburst & Lộ cơ Tourbillon góc 6h -->
                        <div class="watch3d-layer watch3d-backface" style="transform: translateZ(2px);">
                            <svg viewBox="0 0 260 260">
                                <defs>
                                    <radialGradient id="dialGradObsidian" cx="45%" cy="40%" r="60%">
                                        <stop offset="0%" stop-color="#1A2736" />
                                        <stop offset="65%" stop-color="#0B1017" />
                                        <stop offset="100%" stop-color="#05070A" />
                                    </radialGradient>
                                    <radialGradient id="dialGradEmerald" cx="45%" cy="40%" r="60%">
                                        <stop offset="0%" stop-color="#14533C" />
                                        <stop offset="65%" stop-color="#08281D" />
                                        <stop offset="100%" stop-color="#04140E" />
                                    </radialGradient>
                                    <radialGradient id="dialGradIce" cx="45%" cy="40%" r="60%">
                                        <stop offset="0%" stop-color="#29527A" />
                                        <stop offset="65%" stop-color="#11263C" />
                                        <stop offset="100%" stop-color="#081320" />
                                    </radialGradient>
                                    <radialGradient id="dialGradCustom" cx="45%" cy="40%" r="60%">
                                        <stop id="dialGradStop0" offset="0%" stop-color="#1A2736" />
                                        <stop id="dialGradStop1" offset="65%" stop-color="#0B1017" />
                                        <stop id="dialGradStop2" offset="100%" stop-color="#05070A" />
                                    </radialGradient>
                                </defs>
                                <circle cx="130" cy="130" r="106" fill="url(#gold3d)" />
                                <circle cx="130" cy="130" r="84" fill="#06080B" stroke="#C5A059" stroke-width="1.5" />
                                <circle id="watch3dDialCircle" cx="130" cy="130" r="80" fill="url(#dialGradObsidian)" />
                                <circle cx="130" cy="130" r="76" fill="none" stroke="#F5E1A4" stroke-width="0.6" stroke-dasharray="1 3.97" opacity="0.55" />

                                <!-- Lồng lộ cơ Tourbillon chuyển động góc 6 giờ -->
                                <circle cx="130" cy="162" r="16" fill="#050608" stroke="#C5A059" stroke-width="1.3" />
                                <g class="gear-spin" stroke="#D4AF37" stroke-width="1.2" fill="none">
                                    <circle cx="130" cy="162" r="10" />
                                    <line x1="130" y1="149" x2="130" y2="175" />
                                    <line x1="117" y1="162" x2="143" y2="162" />
                                    <line x1="121" y1="153" x2="139" y2="171" />
                                    <line x1="139" y1="153" x2="121" y2="171" />
                                </g>
                                <g class="balance-wheel">
                                    <circle cx="130" cy="162" r="6.5" fill="none" stroke="#FCEBB6" stroke-width="1.3" stroke-dasharray="6 3" />
                                </g>
                                <line x1="112" y1="162" x2="148" y2="162" stroke="#E5E7EB" stroke-width="1.6" />
                                <circle cx="130" cy="162" r="2.3" fill="#E11D48" stroke="#FCEBB6" stroke-width="0.7" />
                            </svg>
                        </div>

                        <!-- TẦNG MẶT TRƯỚC 2 (Z = +8px): Cọc số vàng nổi 3D & Ô lịch ngày -->
                        <div class="watch3d-layer watch3d-backface" style="transform: translateZ(8px);">
                            <svg viewBox="0 0 260 260" style="filter: drop-shadow(0 2px 2px rgba(0,0,0,0.7));">
                                <polygon id="watch3dDialTriangle" points="130,57 124,68 136,68" fill="#FCEBB6" stroke="#9B7832" stroke-width="0.6" />
                                <g id="watch3dDialMarkers" stroke="#FCEBB6" stroke-width="3" stroke-linecap="round">
                                    <line x1="130" y1="193" x2="130" y2="202" />
                                    <line x1="58" y1="130" x2="69" y2="130" />
                                    <line x1="166" y1="68" x2="160" y2="77" />
                                    <line x1="192" y1="94" x2="183" y2="99" />
                                    <line x1="192" y1="166" x2="183" y2="161" />
                                    <line x1="166" y1="192" x2="160" y2="183" />
                                    <line x1="94" y1="192" x2="100" y2="183" />
                                    <line x1="68" y1="166" x2="77" y2="161" />
                                    <line x1="68" y1="94" x2="77" y2="99" />
                                    <line x1="94" y1="68" x2="100" y2="77" />
                                </g>
                                <rect x="171" y="120" width="25" height="20" rx="4" fill="#FAF8F5" stroke="#C5A059" stroke-width="1.6" />
                                <text id="watch3dDateNum" x="183.5" y="134" text-anchor="middle" fill="#0B0D10" font-size="11.5" font-weight="bold">28</text>
                                <text id="watch3dTextBrand" x="130" y="92" text-anchor="middle" fill="#FCEBB6" font-size="9.5" font-weight="bold" letter-spacing="2.6">KEVLOUIS</text>
                                <text id="watch3dTextSub" x="130" y="102" text-anchor="middle" fill="#D1D5DB" font-size="6.2" letter-spacing="1.4">OYSTER PERPETUAL</text>
                                <text id="watch3dTextBottom" x="130" y="186" text-anchor="middle" fill="#C5A059" font-size="5.3" font-weight="bold" letter-spacing="1.1">SUPERLATIVE CHRONOMETER</text>
                            </svg>
                        </div>

                        <!-- TẦNG MẶT TRƯỚC 3 (Z = +14px): Bộ kim cơ học trôi thời gian thực -->
                        <div class="watch3d-layer watch3d-backface" style="transform: translateZ(14px);">
                            <svg viewBox="0 0 260 260" style="filter: drop-shadow(0 4px 4px rgba(0,0,0,0.75));">
                                <line id="heroHourHand" x1="130" y1="136" x2="130" y2="85" stroke="#F8F6F2" stroke-width="4.4" stroke-linecap="round" />
                                <line id="heroMinHand" x1="130" y1="138" x2="130" y2="66" stroke="#F8F6F2" stroke-width="3" stroke-linecap="round" />
                                <line id="heroSecHand" x1="130" y1="148" x2="130" y2="60" stroke="#E5C98B" stroke-width="1.5" stroke-linecap="round" />
                                <circle cx="130" cy="130" r="5" fill="#D4AF37" />
                                <circle cx="130" cy="130" r="2" fill="#0B0D10" />
                            </svg>
                        </div>

                        <!-- TẦNG MẶT TRƯỚC 4 (Z = +18px): Vành Bezel Gốm Cerachrom & Vàng 18K -->
                        <div class="watch3d-layer watch3d-backface" style="transform: translateZ(18px);">
                            <svg viewBox="0 0 260 260" style="filter: drop-shadow(0 3px 6px rgba(0,0,0,0.55));">
                                <circle cx="130" cy="130" r="99" fill="none" stroke="url(#gold3d)" stroke-width="12" />
                                <circle cx="130" cy="130" r="93" fill="none" stroke="#0D1015" stroke-width="13" />
                                <circle cx="130" cy="130" r="93" fill="none" stroke="#F5E1A4" stroke-width="3" stroke-dasharray="1.5 14.73" opacity="0.65" />
                                <polygon points="130,31 123,42 137,42" fill="#FCEBB6" />
                                <circle cx="130" cy="38" r="2.2" fill="#FFFFFF" />
                            </svg>
                        </div>

                        <!-- TẦNG MẶT TRƯỚC 5 (Z = +24px): Kính Sapphire lồi, Lúp Cyclops & Phản quang -->
                        <div class="watch3d-layer watch3d-backface" style="transform: translateZ(24px);">
                            <svg viewBox="0 0 260 260">
                                <defs>
                                    <linearGradient id="sapphireSheen" x1="0" y1="0" x2="1" y2="1">
                                        <stop offset="0%" stop-color="#FFFFFF" stop-opacity="0.24" />
                                        <stop offset="38%" stop-color="#FFFFFF" stop-opacity="0.03" />
                                        <stop offset="55%" stop-color="#FFFFFF" stop-opacity="0" />
                                        <stop offset="100%" stop-color="#C5A059" stop-opacity="0.08" />
                                    </linearGradient>
                                </defs>
                                <rect x="168" y="117" width="31" height="26" rx="7" fill="rgba(255,255,255,0.12)" stroke="rgba(255,255,255,0.38)" stroke-width="1" />
                                <g id="watch3dGlare">
                                    <circle cx="130" cy="130" r="85" fill="url(#sapphireSheen)" />
                                    <ellipse cx="102" cy="92" rx="46" ry="18" transform="rotate(-32 102 92)" fill="#FFFFFF" opacity="0.09" />
                                </g>
                            </svg>
                        </div>

                        <!-- MẶT ĐÁY LỘ CƠ SAPPHIRE (rotateY 180deg, Z = -20px) -->
                        <div class="watch3d-layer watch3d-backface" style="transform: rotateY(180deg) translateZ(20px);">
                            <svg viewBox="0 0 260 260">
                                <circle cx="130" cy="130" r="105" fill="url(#gold3d)" />
                                <circle cx="130" cy="130" r="97" fill="#D1D5DB" stroke="#6B7280" stroke-width="2" />
                                <circle cx="130" cy="130" r="80" fill="#11151C" stroke="#C5A059" stroke-width="2.5" />
                                <text x="130" y="45" text-anchor="middle" fill="#1F2937" font-size="6.8" font-weight="bold" letter-spacing="2">KEVLOUIS GENÈVE &bull; CALIBRE KL-3235</text>
                                <text x="130" y="220" text-anchor="middle" fill="#1F2937" font-size="6.5" font-weight="bold" letter-spacing="1.8">SAPPHIRE CRYSTAL &bull; 100M / 330FT</text>
                                <circle cx="130" cy="130" r="68" fill="#1E2430" stroke="#4B5563" stroke-width="1" />
                                <g class="gear-spin" style="transform-origin: 112px 115px;">
                                    <circle cx="112" cy="115" r="22" fill="none" stroke="#D4AF37" stroke-width="3" stroke-dasharray="4 3" />
                                    <circle cx="112" cy="115" r="14" fill="none" stroke="#D4AF37" stroke-width="1.5" />
                                </g>
                                <g class="gear-spin" style="transform-origin: 152px 142px; animation-direction: reverse;">
                                    <circle cx="152" cy="142" r="18" fill="none" stroke="#E5C98B" stroke-width="2.5" stroke-dasharray="3.5 2.5" />
                                </g>
                                <circle cx="112" cy="115" r="3.5" fill="#E11D48" stroke="#FDE68A" stroke-width="1" />
                                <circle cx="152" cy="142" r="3" fill="#E11D48" stroke="#FDE68A" stroke-width="1" />
                                <circle cx="96" cy="148" r="2.5" fill="#2563EB" />
                                <circle cx="162" cy="105" r="2.5" fill="#2563EB" />
                                <g class="caseback-rotor">
                                    <path d="M 64 130 A 66 66 0 0 1 196 130 L 166 130 A 36 36 0 0 0 94 130 Z" fill="url(#gold3d)" opacity="0.92" stroke="#7A5A1E" stroke-width="1" />
                                    <path d="M 130 64 L 130 130" stroke="#7A5A1E" stroke-width="2" />
                                    <text x="130" y="84" text-anchor="middle" fill="#1F1605" font-size="6.2" font-weight="bold" letter-spacing="1.5">KEVLOUIS 31 JEWELS</text>
                                    <circle cx="130" cy="130" r="11" fill="#E5E7EB" stroke="#9CA3AF" stroke-width="1.5" />
                                    <circle cx="130" cy="130" r="3.5" fill="#C5A059" />
                                </g>
                                <circle cx="130" cy="130" r="78" fill="url(#sapphireSheen)" />
                            </svg>
                        </div>

                    </div>
                </div>

                <!-- Thanh điều khiển tương tác 3D -->
                <div class="watch3d-controls">
                    <button type="button" id="btnFlipWatch3d" class="btn-flip-3d" onclick="toggleWatchFlip()">
                        &#8635; Lật 180&deg; Xem Máy Cơ Lộ Đáy
                    </button>
                    <div class="dial-swatch-group">
                        <span>Mặt số:</span>
                        <button type="button" class="dial-swatch-btn active" data-dial-hex="#0F172A" style="background:#0F172A;" title="Đen Obsidian" onclick="setWatch3dDial('Obsidian', this)"></button>
                        <button type="button" class="dial-swatch-btn" data-dial-hex="#0E4D36" style="background:#0E4D36;" title="Xanh Lục Hoàng Gia" onclick="setWatch3dDial('Emerald', this)"></button>
                        <button type="button" class="dial-swatch-btn" data-dial-hex="#244E78" style="background:#244E78;" title="Xanh Băng Presage" onclick="setWatch3dDial('Ice', this)"></button>
                        <button type="button" class="dial-swatch-btn" data-dial-hex="#6B1829" style="background:#6B1829;" title="Đỏ Rượu Bordeaux" onclick="setWatch3dDialColor('#6B1829', 'Đỏ Rượu Bordeaux', this)"></button>
                        <button type="button" class="dial-swatch-btn" data-dial-hex="#8C6A2B" style="background:#8C6A2B;" title="Vàng Champagne" onclick="setWatch3dDialColor('#8C6A2B', 'Vàng Champagne', this)"></button>
                        <button type="button" id="btnDialPaletteToggle" class="dial-palette-trigger" title="Mở bảng màu mặt số" aria-expanded="false" aria-controls="dialPalettePopover" onclick="toggleDialPalette(event)">
                            <span class="dial-palette-wheel"></span>
                            <span>Bảng màu</span>
                        </button>

                        <div id="dialPalettePopover" class="dial-palette-popover" role="dialog" aria-label="Bảng màu mặt số đồng hồ" onclick="event.stopPropagation()">
                            <div class="dial-palette-header">
                                <span class="dial-palette-title">Bảng Màu Mặt Số</span>
                                <span id="dialActiveColorName" class="dial-palette-current">Đen Obsidian</span>
                            </div>
                            <div class="dial-palette-grid">
                                <button type="button" class="dial-swatch-btn dial-palette-chip active" data-dial-hex="#0F172A" style="background:#0F172A;" title="Đen Obsidian" onclick="setWatch3dDialColor('#0F172A', 'Đen Obsidian', this)"></button>
                                <button type="button" class="dial-swatch-btn dial-palette-chip" data-dial-hex="#334155" style="background:#334155;" title="Xám Slate" onclick="setWatch3dDialColor('#334155', 'Xám Slate', this)"></button>
                                <button type="button" class="dial-swatch-btn dial-palette-chip" data-dial-hex="#0E4D36" style="background:#0E4D36;" title="Xanh Lục Hoàng Gia" onclick="setWatch3dDialColor('#0E4D36', 'Xanh Lục Hoàng Gia', this)"></button>
                                <button type="button" class="dial-swatch-btn dial-palette-chip" data-dial-hex="#364829" style="background:#364829;" title="Xanh Olive" onclick="setWatch3dDialColor('#364829', 'Xanh Olive', this)"></button>
                                <button type="button" class="dial-swatch-btn dial-palette-chip" data-dial-hex="#1E3A5F" style="background:#1E3A5F;" title="Xanh Hải Quân" onclick="setWatch3dDialColor('#1E3A5F', 'Xanh Hải Quân', this)"></button>
                                <button type="button" class="dial-swatch-btn dial-palette-chip" data-dial-hex="#244E78" style="background:#244E78;" title="Xanh Băng Presage" onclick="setWatch3dDialColor('#244E78', 'Xanh Băng Presage', this)"></button>
                                <button type="button" class="dial-swatch-btn dial-palette-chip" data-dial-hex="#1B7F79" style="background:#1B7F79;" title="Xanh Ngọc Tiffany" onclick="setWatch3dDialColor('#1B7F79', 'Xanh Ngọc Tiffany', this)"></button>
                                <button type="button" class="dial-swatch-btn dial-palette-chip" data-dial-hex="#6B1829" style="background:#6B1829;" title="Đỏ Rượu Bordeaux" onclick="setWatch3dDialColor('#6B1829', 'Đỏ Rượu Bordeaux', this)"></button>
                                <button type="button" class="dial-swatch-btn dial-palette-chip" data-dial-hex="#3B1F4E" style="background:#3B1F4E;" title="Tím Thạch Anh" onclick="setWatch3dDialColor('#3B1F4E', 'Tím Thạch Anh', this)"></button>
                                <button type="button" class="dial-swatch-btn dial-palette-chip" data-dial-hex="#4A2A1B" style="background:#4A2A1B;" title="Nâu Havana" onclick="setWatch3dDialColor('#4A2A1B', 'Nâu Havana', this)"></button>
                                <button type="button" class="dial-swatch-btn dial-palette-chip" data-dial-hex="#8C6A2B" style="background:#8C6A2B;" title="Vàng Champagne" onclick="setWatch3dDialColor('#8C6A2B', 'Vàng Champagne', this)"></button>
                                <button type="button" class="dial-swatch-btn dial-palette-chip" data-dial-hex="#CBD5E1" style="background:#CBD5E1;" title="Bạc Ánh Trai" onclick="setWatch3dDialColor('#CBD5E1', 'Bạc Ánh Trai', this)"></button>
                            </div>
                            <label class="dial-palette-custom" for="dialCustomColorInput">
                                <span>Tùy chọn màu:</span>
                                <span class="dial-custom-picker-wrap">
                                    <input type="color" id="dialCustomColorInput" value="#0F172A" oninput="onCustomDialColorInput(this.value)" onchange="onCustomDialColorInput(this.value)" />
                                    <span id="dialCustomHexLabel" class="dial-custom-hex">#0F172A</span>
                                </span>
                            </label>
                        </div>
                    </div>
                </div>
                <div class="watch3d-hint">Di chuột hoặc nhấn giữ kéo trên mặt đồng hồ để xoay góc nhìn 3D đa tầng</div>
            </div>
        </div>
    </section>

    <!-- 2. BỐN TRỤ CỘT BẢO CHỨNG CHÍNH HÃNG -->
    <div class="trust-strip">
        <div class="container">
            <div class="trust-grid">
                <div class="trust-item">
                    <div class="trust-icon">01</div>
                    <div class="trust-text">
                        <h4>100% Chính Hãng</h4>
                        <p>Đại lý ủy quyền &bull; Đền gấp 10 nếu giả</p>
                    </div>
                </div>
                <div class="trust-item">
                    <div class="trust-icon">02</div>
                    <div class="trust-text">
                        <h4>Red Guarantee 5 Năm</h4>
                        <p>Bảo dưỡng chuẩn Thụy Sĩ độc quyền</p>
                    </div>
                </div>
                <div class="trust-item">
                    <div class="trust-icon">03</div>
                    <div class="trust-text">
                        <h4>Vận Chuyển Bảo Hiểm</h4>
                        <p>Miễn phí toàn quốc &bull; Đồng kiểm hàng</p>
                    </div>
                </div>
                <div class="trust-item">
                    <div class="trust-icon">04</div>
                    <div class="trust-text">
                        <h4>1 Đổi 1 Trong 7 Ngày</h4>
                        <p>Đổi mới nếu có lỗi từ nhà sản xuất</p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="container">

        <!-- 3. THƯƠNG HIỆU ỦY QUYỀN CHÍNH HÃNG -->
        <div class="brand-bar" id="section-brands">
            <div class="brand-bar-title">
                <div>
                    <span class="section-eyebrow">Authorized Maisons</span>
                    <span>Thương Hiệu Phân Phối Ủy Quyền</span>
                </div>
                <a href="ProductList.aspx" class="section-view-all">Xem toàn bộ bộ sưu tập &rarr;</a>
            </div>
            <div class="brand-bar-grid">
                <a href="ProductList.aspx?idmn=10" class="brand-bar-item">
                    <span class="brand-origin">Genève &bull; Swiss</span>
                    <strong class="brand-name">ROLEX</strong>
                    <span class="brand-tagline">Biểu tượng xa xỉ thượng lưu</span>
                </a>
                <a href="ProductList.aspx?idmn=8" class="brand-bar-item">
                    <span class="brand-origin">Tokyo &bull; Since 1881</span>
                    <strong class="brand-name">SEIKO</strong>
                    <span class="brand-tagline">Nghệ thuật cơ khí Nhật Bản</span>
                </a>
                <a href="ProductList.aspx?idmn=9" class="brand-bar-item">
                    <span class="brand-origin">Eco-Drive &bull; Sapphire</span>
                    <strong class="brand-name">CITIZEN</strong>
                    <span class="brand-tagline">Năng lượng ánh sáng tiên phong</span>
                </a>
                <a href="ProductList.aspx?idmn=7" class="brand-bar-item">
                    <span class="brand-origin">Carbon &bull; Chronograph</span>
                    <strong class="brand-name">CASIO</strong>
                    <span class="brand-tagline">Edifice, G-Shock &amp; Baby-G</span>
                </a>
            </div>
        </div>

        <!-- 3.5. KIỂM TRA ĐỘ VỪA CỔ TAY (FIT ADVISOR) - THANH CHỌN NHANH -->
        <section class="wf-atelier-bar" id="wfLauncherSection" aria-label="Kiểm Tra Độ Vừa Cổ Tay (Fit Advisor)">
            <div class="wf-atelier-info">
                <span class="section-eyebrow">Bespoke Wrist Sizing Atelier</span>
                <h2 class="wf-atelier-title">Kiểm Tra Độ Vừa Cổ Tay (Fit Advisor)</h2>
                <p class="wf-atelier-desc">Chọn nhanh chu vi cổ tay của bạn (hoặc tự kéo thước đo) để lọc mẫu vừa vặn và thử 3D.</p>
            </div>

            <div class="wf-atelier-controls">
                <div class="wf-quick-pills">
                    <button type="button" class="wf-quick-pill wf-open-trigger" data-cm="15.2">
                        <strong>15.2 cm</strong>
                        <span>Tay nhỏ / Nữ</span>
                    </button>
                    <button type="button" class="wf-quick-pill wf-open-trigger" data-cm="16.5">
                        <strong>16.5 cm</strong>
                        <span>Nam TB Châu Á</span>
                    </button>
                    <button type="button" class="wf-quick-pill wf-open-trigger" data-cm="17.8">
                        <strong>17.8 cm</strong>
                        <span>Cổ tay đầm</span>
                    </button>
                </div>

                <button type="button" class="wf-primary-btn wf-open-trigger" data-cm="16.5">
                    &#9711; Đo Cổ Tay &amp; Thử 3D &rarr;
                </button>
            </div>
        </section>

        <!-- MODAL KIỂM TRA ĐỘ VỪA CỔ TAY (FIT ADVISOR) -->
        <div class="wf-modal-backdrop" id="wfModalBackdrop" role="dialog" aria-modal="true" aria-labelledby="wfModalTitle">
            <div class="wf-modal-dialog">
                <section class="wrist-finder-section" id="wristFinderSection">
                    <button type="button" class="wf-modal-close" id="wfCloseModalBtn" aria-label="Đóng bảng đo cổ tay">&#10005; Đóng</button>
                    <div class="wrist-finder-top">
                        <div>
                            <span class="wf-eyebrow">&#8982; Bespoke Wrist Sizing Atelier &bull; Tư Vấn Size Chuẩn Thụy Sĩ</span>
                            <h2 class="wf-title" id="wfModalTitle">Kiểm Tra Độ Vừa Cổ Tay (Fit Advisor)</h2>
                            <p class="wf-desc">
                                Mỗi mẫu đồng hồ chính hãng sở hữu một đường kính mặt cố định. Hãy kéo thanh đo theo chu vi cổ tay thật của bạn để hệ thống quy đổi bề ngang cổ tay (mm) và gợi ý những tuyệt tác vừa vặn nhất.
                            </p>

                            <div class="wf-slider-card">
                                <div class="wf-slider-header">
                                    <label for="wfWristRange" class="wf-slider-label">Chu vi cổ tay của bạn (đo sát mắt cá cổ tay):</label>
                                    <span class="wf-cm-readout" id="wfCmReadout">16.5 cm</span>
                                </div>
                                <input type="range" id="wfWristRange" class="wf-range-input" min="13.5" max="21.5" step="0.1" value="16.5" />
                                <div class="wf-quick-presets" id="wfPresetChips">
                                    <button type="button" class="wf-preset-chip" data-cm="14.2">14.2 cm (Nữ nhỏ)</button>
                                    <button type="button" class="wf-preset-chip" data-cm="15.2">15.2 cm (Nữ TB / Nam nhỏ)</button>
                                    <button type="button" class="wf-preset-chip active" data-cm="16.5">16.5 cm (Nam TB Châu Á)</button>
                                    <button type="button" class="wf-preset-chip" data-cm="17.8">17.8 cm (Nam cổ tay đầm)</button>
                                    <button type="button" class="wf-preset-chip" data-cm="19.2">19.2 cm (Cổ tay lớn)</button>
                                </div>
                            </div>
                        </div>

                        <div class="wf-metrics-box">
                            <div class="wf-kpi-grid">
                                <div class="wf-kpi-item">
                                    <span>Bề ngang mặt cổ tay quy đổi</span>
                                    <strong id="wfWristWidthMm">~54.1 mm</strong>
                                </div>
                                <div class="wf-kpi-item">
                                    <span>Đường kính mặt lý tưởng</span>
                                    <strong id="wfIdealDiaRange">33 – 40 mm</strong>
                                </div>
                                <div class="wf-kpi-item">
                                    <span>Chiều dài càng (Lug-to-Lug) đẹp</span>
                                    <strong id="wfIdealLugRange">39 – 46 mm</strong>
                                </div>
                                <div class="wf-kpi-item">
                                    <span>Kết quả khớp tại KevLouis</span>
                                    <strong id="wfMatchCountKpi">0 mẫu</strong>
                                </div>
                            </div>
                            <div class="wf-guide-tip">
                                <b>Mẹo tự đo cổ tay 15 giây:</b> Quấn thước dây hoặc một dải giấy nhỏ ôm vừa khít vị trí đeo đồng hồ, đánh dấu điểm giao nhau rồi đo chiều dài bằng thước kẻ (cm).
                            </div>
                        </div>
                    </div>

                    <div class="wf-filter-bar">
                        <div class="wf-filter-group" id="wfGenderGroup">
                            <span class="wf-filter-label">Đối tượng:</span>
                            <button type="button" class="wf-filter-btn active" data-gender="all">Tất cả</button>
                            <button type="button" class="wf-filter-btn" data-gender="1">Đồng hồ Nam</button>
                            <button type="button" class="wf-filter-btn" data-gender="2">Đồng hồ Nữ</button>
                            <button type="button" class="wf-filter-btn" data-gender="0">Unisex</button>
                        </div>
                        <div class="wf-filter-group" id="wfFitModeGroup">
                            <span class="wf-filter-label">Độ ôm cổ tay:</span>
                            <button type="button" class="wf-filter-btn active" data-fitmode="recommended">Phù hợp nhất (Chuẩn + Thể thao gọn)</button>
                            <button type="button" class="wf-filter-btn" data-fitmode="golden">Chỉ Tỷ lệ vàng (72% – 85%)</button>
                        </div>
                        <div class="wf-result-count">
                            Đang gợi ý <b id="wfResultCountText">0</b> đồng hồ hợp cổ tay <b id="wfResultCmText">16.5 cm</b>
                        </div>
                    </div>

                    <div class="product-grid" id="wfRecommendedGrid"></div>
                </section>
            </div>
        </div>

        <!-- 4. ĐỒNG HỒ NAM BÁN CHẠY NHẤT (GENDER = 1) -->
        <section class="section-wrap">
            <div class="section-header">
                <div>
                    <span class="section-eyebrow">Gentlemen's Timepieces</span>
                    <h2 class="section-title">Đồng Hồ Nam Tuyển Chọn</h2>
                </div>
                <a href="ProductList.aspx?gender=1" class="section-view-all">Xem tất cả đồng hồ nam &rarr;</a>
            </div>

            <div class="product-grid">
                <asp:Repeater ID="rptMenWatches" runat="server" OnItemCommand="rptProducts_ItemCommand">
                    <ItemTemplate>
                        <div class="product-card">
                            <div class="product-thumb-wrap">
                                <%# Convert.ToInt32(Eval("DiscountPercent")) > 0 ? "<span class='badge-discount'>-" + Eval("DiscountPercent") + "%</span>" : "" %>
                                <span class="badge-auth-tag">Chính Hãng</span>
                                <a href='<%# "ProductDetail.aspx?id=" + Eval("ID_P") %>'>
                                    <img src='<%# ResolveUrl("~/Assets/images/products/" + (string.IsNullOrEmpty(Eval("Image") as string) ? "default-watch.jpg" : Eval("Image"))) %>'
                                         alt='<%# Eval("Title") %>' class="product-thumb" />
                                </a>
                            </div>

                            <div class="product-info">
                                <span class="product-brand"><%# Eval("BrandName") %></span>
                                <h3 class="product-title">
                                    <a href='<%# "ProductDetail.aspx?id=" + Eval("ID_P") %>' title='<%# Eval("Title") %>'>
                                        <%# Eval("Title") %>
                                    </a>
                                </h3>

                                <div class="product-spec-meta">
                                    <span class="spec-chip-diameter" title="Đường kính mặt đồng hồ">&#8960; Đường kính mặt: <b><%# Eval("DiameterText") %></b></span>
                                </div>

                                <div class="product-price-box">
                                    <span class="price-current"><%# string.Format("{0:N0} đ", Eval("Price")) %></span>
                                    <%# Convert.ToDecimal(Eval("OriginalPrice")) > Convert.ToDecimal(Eval("Price")) ? "<span class='price-original'>" + string.Format("{0:N0} đ", Eval("OriginalPrice")) + "</span>" : "" %>
                                </div>

                                <div class='<%# "stock-status " + (Convert.ToInt32(Eval("StockQuantity")) > 0 ? "in-stock" : "out-of-stock") %>'>
                                    <%# Convert.ToInt32(Eval("StockQuantity")) > 0 ? "● Sẵn hàng (" + Eval("StockQuantity") + " chiếc)" : "○ Tạm hết hàng" %>
                                </div>

                                <div class="product-actions">
                                    <a href='<%# "ProductDetail.aspx?id=" + Eval("ID_P") %>' class="btn-view-detail">Chi tiết</a>
                                    <asp:Button ID="btnAddToCart" runat="server" Text="+ Giỏ hàng" CssClass="btn-add-cart"
                                        CommandName="AddToCart" CommandArgument='<%# Eval("ID_P") %>'
                                        Enabled='<%# Convert.ToInt32(Eval("StockQuantity")) > 0 %>' />
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </section>

        <!-- 5. BỘ SƯU TẬP MỚI NHẤT (ITEMTYPE = 1) -->
        <section class="section-wrap">
            <div class="section-header">
                <div>
                    <span class="section-eyebrow">New Arrivals 2026</span>
                    <h2 class="section-title">Tuyệt Tác Mới Về Boutique</h2>
                </div>
                <a href="ProductList.aspx" class="section-view-all">Xem toàn bộ bộ sưu tập &rarr;</a>
            </div>

            <div class="product-grid">
                <asp:Repeater ID="rptNewWatches" runat="server" OnItemCommand="rptProducts_ItemCommand">
                    <ItemTemplate>
                        <div class="product-card">
                            <div class="product-thumb-wrap">
                                <%# Convert.ToInt32(Eval("DiscountPercent")) > 0 ? "<span class='badge-discount'>-" + Eval("DiscountPercent") + "%</span>" : "" %>
                                <span class="badge-auth-tag">New 2026</span>
                                <a href='<%# "ProductDetail.aspx?id=" + Eval("ID_P") %>'>
                                    <img src='<%# ResolveUrl("~/Assets/images/products/" + (string.IsNullOrEmpty(Eval("Image") as string) ? "default-watch.jpg" : Eval("Image"))) %>'
                                         alt='<%# Eval("Title") %>' class="product-thumb" />
                                </a>
                            </div>

                            <div class="product-info">
                                <span class="product-brand"><%# Eval("BrandName") %></span>
                                <h3 class="product-title">
                                    <a href='<%# "ProductDetail.aspx?id=" + Eval("ID_P") %>' title='<%# Eval("Title") %>'>
                                        <%# Eval("Title") %>
                                    </a>
                                </h3>

                                <div class="product-spec-meta">
                                    <span class="spec-chip-diameter" title="Đường kính mặt đồng hồ">&#8960; Đường kính mặt: <b><%# Eval("DiameterText") %></b></span>
                                </div>

                                <div class="product-price-box">
                                    <span class="price-current"><%# string.Format("{0:N0} đ", Eval("Price")) %></span>
                                    <%# Convert.ToDecimal(Eval("OriginalPrice")) > Convert.ToDecimal(Eval("Price")) ? "<span class='price-original'>" + string.Format("{0:N0} đ", Eval("OriginalPrice")) + "</span>" : "" %>
                                </div>

                                <div class='<%# "stock-status " + (Convert.ToInt32(Eval("StockQuantity")) > 0 ? "in-stock" : "out-of-stock") %>'>
                                    <%# Convert.ToInt32(Eval("StockQuantity")) > 0 ? "● Sẵn hàng (" + Eval("StockQuantity") + " chiếc)" : "○ Tạm hết hàng" %>
                                </div>

                                <div class="product-actions">
                                    <a href='<%# "ProductDetail.aspx?id=" + Eval("ID_P") %>' class="btn-view-detail">Chi tiết</a>
                                    <asp:Button ID="btnAddToCart" runat="server" Text="+ Giỏ hàng" CssClass="btn-add-cart"
                                        CommandName="AddToCart" CommandArgument='<%# Eval("ID_P") %>'
                                        Enabled='<%# Convert.ToInt32(Eval("StockQuantity")) > 0 %>' />
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </section>

        <!-- 6. ĐỒNG HỒ NỮ THANH LỊCH (GENDER = 2) -->
        <section class="section-wrap">
            <div class="section-header">
                <div>
                    <span class="section-eyebrow">Ladies' Haute Elegance</span>
                    <h2 class="section-title">Đồng Hồ Nữ Cao Cấp &amp; Tinh Xảo</h2>
                </div>
                <a href="ProductList.aspx?gender=2" class="section-view-all">Xem tất cả đồng hồ nữ &rarr;</a>
            </div>

            <div class="product-grid">
                <asp:Repeater ID="rptWomenWatches" runat="server" OnItemCommand="rptProducts_ItemCommand">
                    <ItemTemplate>
                        <div class="product-card">
                            <div class="product-thumb-wrap">
                                <%# Convert.ToInt32(Eval("DiscountPercent")) > 0 ? "<span class='badge-discount'>-" + Eval("DiscountPercent") + "%</span>" : "" %>
                                <span class="badge-auth-tag">Chính Hãng</span>
                                <a href='<%# "ProductDetail.aspx?id=" + Eval("ID_P") %>'>
                                    <img src='<%# ResolveUrl("~/Assets/images/products/" + (string.IsNullOrEmpty(Eval("Image") as string) ? "default-watch.jpg" : Eval("Image"))) %>'
                                         alt='<%# Eval("Title") %>' class="product-thumb" />
                                </a>
                            </div>

                            <div class="product-info">
                                <span class="product-brand"><%# Eval("BrandName") %></span>
                                <h3 class="product-title">
                                    <a href='<%# "ProductDetail.aspx?id=" + Eval("ID_P") %>' title='<%# Eval("Title") %>'>
                                        <%# Eval("Title") %>
                                    </a>
                                </h3>

                                <div class="product-spec-meta">
                                    <span class="spec-chip-diameter" title="Đường kính mặt đồng hồ">&#8960; Đường kính mặt: <b><%# Eval("DiameterText") %></b></span>
                                </div>

                                <div class="product-price-box">
                                    <span class="price-current"><%# string.Format("{0:N0} đ", Eval("Price")) %></span>
                                    <%# Convert.ToDecimal(Eval("OriginalPrice")) > Convert.ToDecimal(Eval("Price")) ? "<span class='price-original'>" + string.Format("{0:N0} đ", Eval("OriginalPrice")) + "</span>" : "" %>
                                </div>

                                <div class='<%# "stock-status " + (Convert.ToInt32(Eval("StockQuantity")) > 0 ? "in-stock" : "out-of-stock") %>'>
                                    <%# Convert.ToInt32(Eval("StockQuantity")) > 0 ? "● Sẵn hàng (" + Eval("StockQuantity") + " chiếc)" : "○ Tạm hết hàng" %>
                                </div>

                                <div class="product-actions">
                                    <a href='<%# "ProductDetail.aspx?id=" + Eval("ID_P") %>' class="btn-view-detail">Chi tiết</a>
                                    <asp:Button ID="btnAddToCart" runat="server" Text="+ Giỏ hàng" CssClass="btn-add-cart"
                                        CommandName="AddToCart" CommandArgument='<%# Eval("ID_P") %>'
                                        Enabled='<%# Convert.ToInt32(Eval("StockQuantity")) > 0 %>' />
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </section>

        <!-- 7. TẠP CHÍ & KIẾN THỨC CỖ MÁY THỜI GIAN (ITEMTYPE = 2 + LIÊN KẾT BÁO CHÍ) -->
        <section class="section-wrap">
            <div class="section-header">
                <div>
                    <span class="section-eyebrow">Horology Journal &amp; Global Press</span>
                    <h2 class="section-title">Tạp Chí &amp; Tin Tức Đồng Hồ</h2>
                </div>
                <a href="NewsList.aspx" class="section-view-all">Xem tất cả &amp; Báo chí thế giới &rarr;</a>
            </div>

            <div class="journal-featured-list" style="margin-bottom:18px;">
                <asp:Repeater ID="rptNews" runat="server">
                    <ItemTemplate>
                        <div class="journal-featured-card">
                            <a href='<%# "NewsDetail.aspx?id=" + Eval("ID_P") %>' class="journal-thumb-poster">
                                <img src='<%# ResolveUrl("~/Assets/images/products/" + (string.IsNullOrEmpty(Eval("Image") as string) ? "news_phanbiet.jpg" : Eval("Image"))) %>'
                                     alt='<%# Eval("Title") %>' />
                            </a>
                            <div style="padding:24px 26px; display:flex; flex-direction:column; justify-content:center;">
                                <span style="font-size:11px; color:var(--gold-dark); font-weight:800; text-transform:uppercase; letter-spacing:0.12em; margin-bottom:6px;">
                                    <%# string.Format("{0:dd/MM/yyyy}", Eval("CreaDate")) %> &bull; <%# Eval("UserAdd") ?? "Ban Biên Tập KevLouis" %>
                                </span>
                                <h3 style="font-family:var(--font-serif); font-size:24px; font-weight:700; margin-bottom:8px; line-height:1.25;">
                                    <a href='<%# "NewsDetail.aspx?id=" + Eval("ID_P") %>' style="color:var(--obsidian);">
                                        <%# Eval("Title") %>
                                    </a>
                                </h3>
                                <p style="font-size:13.5px; color:var(--gray-text); line-height:1.65; margin-bottom:16px;">
                                    <%# Eval("Sumary") %>
                                </p>
                                <div>
                                    <a href='<%# "NewsDetail.aspx?id=" + Eval("ID_P") %>' style="color:var(--obsidian); font-weight:800; font-size:12px; text-transform:uppercase; letter-spacing:0.08em;">
                                        Đọc bài phân tích &rarr;
                                    </a>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

            <!-- Cổng liên kết nhanh tới các trang tin tức đồng hồ uy tín -->
            <div class="quick-news-strip">
                <div style="font-size:12px; font-weight:800; color:var(--obsidian); text-transform:uppercase; letter-spacing:0.08em;">
                    &#127760; Đọc thêm tin tức đồng hồ thế giới &amp; chính hãng:
                </div>
                <div class="quick-news-links">
                    <a href="https://www.hodinkee.com/" target="_blank" rel="noopener noreferrer" class="quick-news-pill">Hodinkee &#8599;</a>
                    <a href="https://monochrome-watches.com/" target="_blank" rel="noopener noreferrer" class="quick-news-pill">Monochrome &#8599;</a>
                    <a href="https://www.fratellowatches.com/" target="_blank" rel="noopener noreferrer" class="quick-news-pill">Fratello &#8599;</a>
                    <a href="https://donghohaitrieu.com/tin-tuc" target="_blank" rel="noopener noreferrer" class="quick-news-pill">Hải Triều News &#8599;</a>
                    <a href="https://galle.vn/tin-tuc.html" target="_blank" rel="noopener noreferrer" class="quick-news-pill">Galle Watch &#8599;</a>
                    <a href="https://www.rolex.com/vi" target="_blank" rel="noopener noreferrer" class="quick-news-pill">Rolex Official &#8599;</a>
                    <a href="https://www.seikowatches.com/global-en/news" target="_blank" rel="noopener noreferrer" class="quick-news-pill">Seiko News &#8599;</a>
                    <a href="https://www.watchesandwonders.com/" target="_blank" rel="noopener noreferrer" class="quick-news-pill">Watches &amp; Wonders &#8599;</a>
                </div>
            </div>
        </section>
    </div>

    <asp:Literal ID="litWristFinderData" runat="server"></asp:Literal>
    <script type="text/javascript" src="<%= ResolveUrl("~/Assets/js/watch-3d-catalog.js?v=20261209_v3") %>"></script>
    <script type="text/javascript" src="<%= ResolveUrl("~/Assets/js/wrist-watch-finder.js?v=20261209_v4") %>"></script>
</asp:Content>
