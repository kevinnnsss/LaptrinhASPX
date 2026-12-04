<%@ Page Title="Tra Cứu Đơn Hàng" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="TrackOrder.aspx.cs" Inherits="BCBTL.TrackOrder" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .track-container { max-width: 860px; margin: 30px auto; }
        .track-card { background: #fff; border-radius: 10px; border: 1px solid var(--border-color); padding: 30px; box-shadow: var(--shadow-sm); margin-bottom: 24px; }
        .track-header { text-align: center; margin-bottom: 24px; }
        .track-header h1 { font-family: var(--font-serif); font-size: 30px; color: var(--obsidian); font-weight: 700; margin-bottom: 8px; }
        .track-header p { color: var(--gray-text); font-size: 13.5px; }

        .search-box-wrap { display: flex; gap: 10px; max-width: 560px; margin: 0 auto 10px; }
        .track-input { flex-grow: 1; padding: 12px 16px; border: 1px solid var(--border-strong); border-radius: 6px; font-size: 14px; outline: none; transition: border-color 0.2s; }
        .track-input:focus { border-color: var(--gold-color); box-shadow: 0 0 0 3px rgba(197, 160, 89, 0.14); }
        .btn-track { background: var(--obsidian); color: var(--gold-light); padding: 12px 24px; border: 1px solid var(--obsidian); border-radius: 6px; font-weight: 700; font-size: 12.5px; letter-spacing: 0.1em; text-transform: uppercase; cursor: pointer; transition: var(--transition); }
        .btn-track:hover { background: var(--gold-color); border-color: var(--gold-color); color: var(--obsidian); }

        /* STEPPER TIMELINE */
        .stepper-wrap { display: flex; justify-content: space-between; position: relative; margin: 40px 20px 30px; }
        .stepper-wrap::before { content: ''; position: absolute; top: 18px; left: 40px; right: 40px; height: 3px; background: #E6E0D4; z-index: 1; }
        .stepper-progress { position: absolute; top: 18px; left: 40px; height: 3px; background: var(--gold-color); z-index: 1; transition: width 0.4s ease; }
        .step-item { position: relative; z-index: 2; text-align: center; width: 110px; }
        .step-circle { width: 40px; height: 40px; border-radius: 50%; background: #EFECE4; color: var(--gray-text); display: flex; align-items: center; justify-content: center; margin: 0 auto 10px; font-weight: 700; font-size: 14px; transition: all 0.3s; }
        .step-item.active .step-circle { background: var(--gold-color); color: var(--obsidian); box-shadow: 0 0 0 5px rgba(197, 160, 89, 0.22); }
        .step-item.completed .step-circle { background: var(--obsidian); color: var(--gold-light); }
        .step-title { font-size: 12.5px; font-weight: 600; color: var(--gray-text); }
        .step-item.active .step-title { color: var(--obsidian); font-weight: 800; }

        .order-info-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 16px; background: var(--ivory-bg); padding: 18px; border-radius: 8px; margin: 20px 0; border: 1px solid var(--border-color); }
        .order-info-item small { display: block; color: var(--gray-text); font-size: 11px; margin-bottom: 4px; text-transform: uppercase; letter-spacing: 0.08em; }
        .order-info-item strong { color: var(--obsidian); font-size: 14px; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container track-container">
        <asp:UpdatePanel ID="upTrackOrder" runat="server">
            <ContentTemplate>
                <div class="track-card">
                    <div class="track-header">
                        <h1>TRA CỨU TIẾN ĐỘ ĐƠN HÀNG</h1>
                        <p>Nhập số điện thoại người nhận hoặc mã số đơn hàng để kiểm tra lộ trình vận chuyển</p>
                    </div>

                    <div class="search-box-wrap">
                        <asp:TextBox ID="txtTrackQuery" runat="server" CssClass="track-input" placeholder="Ví dụ: 0912345678 hoặc Mã đơn..."></asp:TextBox>
                        <asp:Button ID="btnSearchTrack" runat="server" Text="Tra Cứu" CssClass="btn-track" OnClick="btnSearchTrack_Click" />
                    </div>

                    <asp:Label ID="lblTrackMsg" runat="server" Visible="false" style="display:block; text-align:center; margin-top:12px; font-weight:600; color:#e53e3e;"></asp:Label>
                </div>

                <!-- ORDER TRACKING RESULT -->
                <asp:Panel ID="pnlResult" runat="server" Visible="false" CssClass="track-card">
                    <div style="display:flex; justify-content:space-between; align-items:center; border-bottom:1px solid #e2e8f0; padding-bottom:12px; margin-bottom:20px;">
                        <div>
                            <h2 style="font-size:18px; color:var(--primary-color);">Đơn Hàng #<asp:Literal ID="litOrderId" runat="server"></asp:Literal></h2>
                            <small style="color:#718096;">Đặt lúc: <asp:Literal ID="litOrderDate" runat="server"></asp:Literal></small>
                        </div>
                        <div>
                            <span class="badge-auth-tag" style="position:static; font-size:13px; padding:6px 12px;">
                                <asp:Literal ID="litOrderStatus" runat="server"></asp:Literal>
                            </span>
                        </div>
                    </div>

                    <!-- STEPPER -->
                    <div class="stepper-wrap">
                        <div class="stepper-progress" id="stepperProgress" runat="server" style="width: 0%;"></div>

                        <div class="step-item" id="step1" runat="server">
                            <div class="step-circle">1</div>
                            <div class="step-title">Chờ Xử Lý</div>
                        </div>

                        <div class="step-item" id="step2" runat="server">
                            <div class="step-circle">2</div>
                            <div class="step-title">Đã Xác Nhận</div>
                        </div>

                        <div class="step-item" id="step3" runat="server">
                            <div class="step-circle">3</div>
                            <div class="step-title">Đang Giao</div>
                        </div>

                        <div class="step-item" id="step4" runat="server">
                            <div class="step-circle">4</div>
                            <div class="step-title">Đã Hoàn Tất</div>
                        </div>
                    </div>

                    <!-- RECIPIENT INFO -->
                    <div class="order-info-grid">
                        <div class="order-info-item">
                            <small>Người nhận hàng</small>
                            <strong><asp:Literal ID="litCustomerName" runat="server"></asp:Literal></strong>
                        </div>
                        <div class="order-info-item">
                            <small>Số điện thoại</small>
                            <strong><asp:Literal ID="litCustomerPhone" runat="server"></asp:Literal></strong>
                        </div>
                        <div class="order-info-item">
                            <small>Địa chỉ nhận</small>
                            <strong><asp:Literal ID="litDeliveryAddress" runat="server"></asp:Literal></strong>
                        </div>
                        <div class="order-info-item">
                            <small>Tổng thanh toán</small>
                            <strong style="color:var(--primary-color); font-size:16px;"><asp:Literal ID="litTotalAmount" runat="server"></asp:Literal></strong>
                        </div>
                    </div>

                    <!-- PRODUCT ITEMS -->
                    <h3 style="font-size:15px; margin: 20px 0 10px; color:#1a202c;">Sản Phẩm Trong Đơn Hàng:</h3>
                    <asp:Repeater ID="rptTrackItems" runat="server">
                        <HeaderTemplate>
                            <table style="width:100%; border-collapse:collapse;">
                        </HeaderTemplate>
                        <ItemTemplate>
                            <tr style="border-bottom:1px solid #edf2f7;">
                                <td style="padding:10px 0; width:60px;">
                                    <img src='<%# ResolveUrl("~/Assets/images/products/" + (string.IsNullOrEmpty(Eval("Image") as string) ? "default-watch.jpg" : Eval("Image"))) %>' 
                                         style="width:50px; height:50px; border-radius:4px; object-fit:cover; border:1px solid #e2e8f0;" />
                                </td>
                                <td style="padding:10px 15px;">
                                    <div style="font-weight:600; color:#2d3748;"><%# Eval("Title") %></div>
                                    <small style="color:#718096;">Số lượng: <%# Eval("Quantity") %> chiếc</small>
                                </td>
                                <td style="padding:10px 0; text-align:right; font-weight:700; color:var(--primary-color);">
                                    <%# string.Format("{0:N0} đ", Eval("TotalPrice")) %>
                                </td>
                            </tr>
                        </ItemTemplate>
                        <FooterTemplate>
                            </table>
                        </FooterTemplate>
                    </asp:Repeater>
                </asp:Panel>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
</asp:Content>
