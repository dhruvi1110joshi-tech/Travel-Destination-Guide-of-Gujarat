<%@ Page Title="Home - Travel Destination Guide" Language="C#" MasterPageFile="~/Site1.Master" AutoEventWireup="true" CodeBehind="INDEX.aspx.cs" Inherits="TRAVEL_DESTINATION_GUIDE.INDEX" ValidateRequest="false" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        /* ================= HERO ================= */
        .hero {
            position: relative;
            width: 100%;
            height: 55vh;

            min-height: 420px;
            margin: 0;
            padding: 0;
            display: flex;
            align-items: center;
            justify-content: center;
            text-align: center;
            overflow: hidden;
        }

        .hero video {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
            filter: brightness(0.52) saturate(1.05);
            z-index: 0;
        }

        .hero::after {
            content: "";
            position: absolute;
            inset: 0;
            background: rgba(0,0,0,0.18);
            z-index: 1;
        }

        .hero-content {
            position: relative;
            z-index: 2;
            color: white;
            padding: 0 20px;
            max-width: 720px;
        }

        .hero-content .eyebrow {
            font-size: 12.5px;
            letter-spacing: .22em;
            text-transform: uppercase;
            color: #E8C177;
            font-weight: 600;
            margin-bottom: 16px;
            display: block;
        }

        .hero-content h1 {
            font-family: 'Playfair Display', serif;
            font-weight: 600;
            font-size: clamp(34px, 5.4vw, 56px);
            line-height: 1.12;
            margin-bottom: 16px;
        }

        .hero-content h1 em {
            font-style: italic;
            color: #E8C177;
        }

        .hero-content p {
            font-size: 16px;
            opacity: .92;
            max-width: 480px;
            margin: 0 auto;
            line-height: 1.6;
        }

        /* ================= FILTER BAR ================= */
        .filterbar {
            max-width: 1180px;
            margin: -28px auto 0;
            background: white;
            border-radius: 16px;
            box-shadow: 0 14px 34px rgba(20,50,74,0.14);
            padding: 20px 24px;
            position: relative;
            z-index: 5;
            display: flex;
            flex-wrap: wrap;
            gap: 14px;
            align-items: center;
        }

        /* ================= SEARCH ================= */
        .searchbox {
            flex: 1 1 220px;
            border: 1.5px solid #E7E3DA;
            border-radius: 10px;
            padding: 10px 14px;
            font-size: 14px;
            outline: none;
            font-family: 'Inter', sans-serif;
            height: 42px;
        }

        .searchbox:focus {
            border-color: #14324A;
        }

        /* ================= CATEGORY BUTTONS ================= */
        .tabs {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
        }

        .category-button {
            border: 1.5px solid #E7E3DA;
            background: #FAFAF7;
            color: #16232E;
            padding: 8px 16px;
            border-radius: 999px;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            transition: all .15s ease;
            height: 38px;
        }

        .category-button:hover {
            border-color: #14324A;
        }

        .category-button.active {
            background: #14324A;
            border-color: #14324A;
            color: white;
        }

        /* ================= TOAST NOTIFICATION ================= */
        .wish-toast {
            max-width: 1180px;
            margin: 22px auto -16px;
            padding: 12px 20px;
            background: #142B4A;
            color: #E8C177;
            border-radius: 12px;
            font-size: 14px;
            font-weight: 600;
            text-align: center;
            box-shadow: 0 8px 20px rgba(20, 43, 74, 0.16);
        }

        /* ================= DESTINATION GRID ================= */
        .grid {
            max-width: 1180px;
            margin: 0 auto;
            padding: 40px 32px 90px;
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 34px;
        }

        /* ================= COMPLETE CARD ================= */
        .card {
            position: relative;
            background: #ffffff;
            border-radius: 18px;
            border: 1.5px solid transparent;
            background:
                linear-gradient(#ffffff, #ffffff) padding-box,
                linear-gradient(
                    135deg,
                    #2563EB 0%,
                    #4F46E5 35%,
                    #6366F1 55%,
                    #7C3AED 78%,
                    #8B5CF6 100%
                ) border-box;
            overflow: hidden;
            display: flex;
            flex-direction: column;
            box-shadow: 0 5px 18px rgba(30,41,59,0.09);
            transition:
                transform .35s cubic-bezier(.2,.8,.2,1),
                box-shadow .45s ease;
        }

        .card::before {
            content: "";
            position: absolute;
            top: -4px;
            right: -4px;
            bottom: -4px;
            left: -4px;
            border-radius: 22px;
            background:
                linear-gradient(
                    135deg,
                    #2563EB,
                    #4F46E5,
                    #6366F1,
                    #7C3AED,
                    #8B5CF6
                );
            filter: blur(15px);
            opacity: 0;
            z-index: -1;
            pointer-events: none;
            transition:
                opacity .45s ease,
                filter .45s ease,
                transform .45s ease;
        }

        .card:hover {
            transform: translateY(-7px);
            box-shadow:
                0 18px 38px rgba(30,41,59,0.16),
                0 0 14px rgba(37,99,235,0.22),
                0 0 30px rgba(79,70,229,0.20),
                0 0 52px rgba(124,58,237,0.16);
        }

        .card:hover::before {
            opacity: .55;
            filter: blur(16px);
            transform: scale(1.012);
        }

        /* ================= PHOTO AREA ================= */
        .card-photo {
            position: relative;
            height: 210px;
            background: #F0F1F5;
            overflow: hidden;
            z-index: 2;
            border-radius: 16px 16px 0 0;
        }

        .card-photo img {
            position: relative;
            z-index: 1;
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition:
                transform .65s cubic-bezier(.2,.8,.2,1),
                filter .45s ease;
        }

        .card:hover .card-photo img {
            transform: scale(1.055);
            filter:
                brightness(1.035)
                contrast(1.035)
                saturate(1.05);
        }

        .destination-image-link {
            display: block;
            width: 100%;
            height: 100%;
            text-decoration: none;
            position: relative;
            z-index: 1;
        }

        .card-photo::after {
            content: "";
            position: absolute;
            inset: 0;
            pointer-events: none;
            background:
                linear-gradient(
                    to bottom,
                    rgba(255,255,255,0),
                    rgba(20,50,74,0.035)
                );
            z-index: 2;
        }

        /* ================= CATEGORY BADGE ================= */
        .cat-badge {
            position: absolute;
            top: 12px;
            left: 12px;
            background: rgba(20,50,74,0.90);
            color: white;
            font-size: 11px;
            font-weight: 700;
            letter-spacing: .04em;
            padding: 5px 12px;
            border-radius: 999px;
            z-index: 8;
            pointer-events: none;
            box-shadow: 0 3px 10px rgba(0,0,0,0.16);
        }

        /* ================= HEART BUTTON ================= */
        .heart {
            position: absolute;
            top: 10px;
            right: 10px;
            width: 36px;
            height: 36px;
            background: rgba(255,255,255,0.96);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
            line-height: 1;
            color: #16232E;
            border: none;
            cursor: pointer;
            transition:
                transform .2s ease,
                background .2s ease,
                box-shadow .2s ease;
            text-decoration: none;
            z-index: 20;
            box-shadow: 0 3px 10px rgba(0,0,0,0.18);
        }

        .heart.liked {
            color: #E11D48;
            background: #FFF1F2;
        }

        .heart:hover {
            transform: scale(1.14);
            background: white;
            box-shadow: 0 5px 14px rgba(225,29,72,0.28);
        }

        /* ================= CARD BODY ================= */
        .card-body {
            padding: 18px 18px 20px;
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            background: #ffffff;
            border-radius: 0 0 16px 16px;
            position: relative;
            z-index: 3;
        }

        .card-title-link {
            text-decoration: none;
        }

        .card-body h3 {
            font-family: 'Playfair Display', serif;
            font-size: 21px;
            font-weight: 600;
            margin-bottom: 12px;
            color: #16232E;
            transition: color .3s ease;
        }

        .card:hover .card-body h3 {
            color: #4338CA;
        }

        /* ================= CARD FOOT ================= */
        .card-foot {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-top: 1px solid #E7E3DA;
            padding-top: 12px;
            font-size: 12px;
        }

        .card-foot .label {
            color: #6A7480;
            font-weight: 500;
        }

        .card-foot .val {
            color: #14324A;
            font-weight: 700;
            transition: color .3s ease;
        }

        .card:hover .card-foot .val {
            color: #5B21B6;
        }

        /* ================= MERGED SIDE-BY-SIDE SIGNUP & LOGIN MODAL ================= */
        .auth-modal-overlay {
            display: none;
            position: fixed;
            inset: 0;
            background: rgba(20, 43, 74, 0.80);
            backdrop-filter: blur(6px);
            z-index: 9999;
            align-items: flex-start;
            justify-content: center;
            padding: 28px 16px;
            overflow-y: auto;
        }

        .auth-modal-overlay.show {
            display: flex;
            animation: fadeInModal 0.3s ease;
        }

        @keyframes fadeInModal {
            from { opacity: 0; transform: translateY(-10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .auth-modal-box {
            position: relative;
            background: #ffffff;
            width: 100%;
            max-width: 920px;
            border-radius: 20px;
            padding: 26px 32px 28px;
            text-align: left;
            box-shadow: 0 24px 60px rgba(0, 0, 0, 0.38);
            border-top: 5px solid #D6AD60;
            margin: auto;
        }

        .auth-modal-header {
            text-align: center;
            margin-bottom: 20px;
            padding-bottom: 12px;
            border-bottom: 1px solid #E2E8F0;
        }

        .auth-modal-header h2 {
            font-family: 'Playfair Display', serif;
            font-size: 26px;
            color: #142B4A;
            margin: 0 0 4px;
        }

        .auth-modal-header p {
            font-size: 13px;
            color: #64748B;
            margin: 0;
        }

        .auth-split-grid {
            display: grid;
            grid-template-columns: 1.15fr 1px 0.85fr;
            gap: 28px;
            align-items: start;
        }

        .auth-divider {
            background: #E2E8F0;
            height: 100%;
            min-height: 430px;
        }

        .auth-col-title {
            font-family: 'Playfair Display', serif;
            font-size: 21px;
            font-weight: 600;
            color: #142B4A;
            margin: 0 0 3px;
        }

        .auth-col-sub {
            font-size: 12.5px;
            color: #6A7480;
            margin: 0 0 14px;
        }

        .modal-row-2 {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 10px;
        }

        .modal-form-group {
            margin-bottom: 11px;
        }

        .modal-form-group label {
            display: block;
            font-size: 12px;
            font-weight: 600;
            color: #142B4A;
            margin-bottom: 4px;
        }

        .modal-input {
            width: 100%;
            padding: 9px 12px;
            border: 1.5px solid #E2E5E9;
            border-radius: 9px;
            font-size: 13.5px;
            outline: none;
            font-family: 'Inter', sans-serif;
            transition: 0.2s;
            box-sizing: border-box;
        }

        .modal-input:focus {
            border-color: #D6AD60;
            box-shadow: 0 0 0 3px rgba(214, 173, 96, 0.15);
        }

        .pwd-hint {
            display: block;
            margin-top: 4px;
            font-size: 11px;
            color: #6A7480;
            line-height: 1.35;
        }

        .captcha-row {
            display: flex;
            gap: 8px;
            align-items: center;
            margin-bottom: 8px;
        }

        .captcha-image {
            height: 40px;
            border: 1px solid #ddd;
            border-radius: 7px;
            background: #f5f5f5;
        }

        .refresh-btn {
            padding: 9px 12px;
            border: none;
            border-radius: 7px;
            background: #142B4A;
            color: white;
            cursor: pointer;
            font-size: 12px;
            font-weight: 600;
        }

        .refresh-btn:hover {
            background: #1e4270;
        }

        .modal-submit-btn {
            width: 100%;
            padding: 12px;
            border: none;
            border-radius: 10px;
            background: #142B4A;
            color: #ffffff;
            font-size: 14.5px;
            font-weight: 700;
            cursor: pointer;
            margin-top: 6px;
            transition: 0.2s;
        }

        .modal-submit-btn:hover {
            background: #D6AD60;
            color: #142B4A;
        }

        .modal-submit-btn.gold {
            background: #D6AD60;
            color: #142B4A;
        }

        .modal-submit-btn.gold:hover {
            background: #C99A3B;
            color: #ffffff;
        }

        .forgot-link-row {
            display: flex;
            justify-content: flex-end;
            margin-top: 5px;
        }

        .forgot-link-btn {
            font-size: 12px;
            font-weight: 600;
            color: #142B4A;
            text-decoration: underline;
            cursor: pointer;
            background: none;
            border: none;
            padding: 0;
        }

        .forgot-link-btn:hover {
            color: #C99A3B;
        }

        .otp-info-box {
            background: #F8FAFC;
            border: 1px solid #E2E8F0;
            border-left: 3.5px solid #D6AD60;
            border-radius: 8px;
            padding: 9px 12px;
            font-size: 12px;
            color: #1E293B;
            margin-bottom: 10px;
            line-height: 1.45;
        }

        .modal-msg-label {
            display: block;
            text-align: center;
            color: #DC2626;
            font-size: 14px;
            font-weight: 600;
            margin-top: 14px;
        }

        @media (max-width: 820px) {
            .auth-split-grid {
                grid-template-columns: 1fr;
                gap: 20px;
            }
            .auth-divider {
                height: 1px;
                min-height: 1px;
                width: 100%;
            }
            .modal-row-2 {
                grid-template-columns: 1fr;
            }
            .auth-modal-box {
                padding: 22px 18px;
            }
        }

        @media (max-width:640px) {
            .hero {
                height: 55vh;
            }

            .filterbar {
                margin-left: 15px;
                margin-right: 15px;
                padding: 16px;
            }

            .grid {
                padding: 30px 18px 60px;
                gap: 28px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <asp:HiddenField ID="hfIsLoggedIn" runat="server" Value="false" />
    <asp:HiddenField ID="hfShowModal" runat="server" Value="false" />
    <asp:HiddenField ID="hfIsPostBack" runat="server" Value="false" />

    <!-- ================= HERO ================= -->
    <div class="hero">
        <video autoplay muted loop playsinline>
            <source src="video/nature.mp4" type="video/mp4" />
            Your browser does not support the video tag.
        </video>

        <div class="hero-content">
            <span class="eyebrow">A curated destination guide</span>
            <h1>Discover where to go <em>next.</em></h1>
            <p>
                Explore beautiful destinations across Gujarat.
                Find religious places, historical monuments, and scenic hills.
            </p>
        </div>
    </div>

    <!-- ================= SEARCH + CATEGORY ================= -->
    <div class="filterbar">
        <asp:TextBox
            ID="txtsearch"
            runat="server"
            CssClass="searchbox"
            AutoPostBack="true"
            AutoCompleteType="Disabled"
            autocomplete="off"
            data-lpignore="true"
            OnTextChanged="txtsearch_TextChanged"
            placeholder="Search by destination or category...">
        </asp:TextBox>

        <div class="tabs">
            <asp:Button ID="btnall" runat="server" Text="All" CssClass="category-button active" OnClick="btnall_Click" CausesValidation="false" />
            <asp:Button ID="btnreligious" runat="server" Text="Religious" CssClass="category-button" OnClick="btnreligious_Click" CausesValidation="false" />
            <asp:Button ID="btnhistorical" runat="server" Text="Historical" CssClass="category-button" OnClick="btnhistorical_Click" CausesValidation="false" />
            <asp:Button ID="btnmountain" runat="server" Text="Mountain" CssClass="category-button" OnClick="btnmountain_Click" CausesValidation="false" />
        </div>
    </div>

    <!-- ================= WISHLIST FEEDBACK BANNER ================= -->
    <asp:Panel ID="pnlWishToast" runat="server" Visible="false" CssClass="wish-toast">
        <asp:Label ID="lblWishToast" runat="server"></asp:Label>
    </asp:Panel>

    <!-- ================= DESTINATION CARDS ================= -->
    <div class="grid">
        <asp:Repeater ID="repeter" runat="server" OnItemCommand="repeter_ItemCommand">
            <ItemTemplate>
                <div class="card">
                    <!-- PHOTO -->
                    <div class="card-photo">
                        <a href='DestinationDetails.aspx?id=<%# Eval("DestinationId") %>' class="destination-image-link">
                            <img src='<%# Eval("ImagePath") %>' alt='<%# Eval("DestinationName") %>' />
                        </a>

                        <!-- CATEGORY -->
                        <span class="cat-badge"><%# Eval("CategoryName") %></span>

                        <!-- HEART (WISHLIST TOGGLE) -->
                        <asp:LinkButton
                            ID="btnHeart"
                            runat="server"
                            CssClass='<%# Convert.ToBoolean(Eval("IsWishlisted")) ? "heart liked" : "heart" %>'
                            Text='<%# Convert.ToBoolean(Eval("IsWishlisted")) ? "&#9829;" : "&#9825;" %>'
                            ToolTip='<%# Convert.ToBoolean(Eval("IsWishlisted")) ? "Remove from Wishlist" : "Add to Wishlist" %>'
                            CommandName="ToggleWishlist"
                            CommandArgument='<%# Eval("DestinationId") %>'
                            CausesValidation="false" />
                    </div>

                    <!-- CARD BODY -->
                    <div class="card-body">
                        <a href='DestinationDetails.aspx?id=<%# Eval("DestinationId") %>' class="card-title-link">
                            <h3><%# Eval("DestinationName") %></h3>
                        </a>

                        <div class="card-foot">
                            <span class="label">Best time to visit</span>
                            <span class="val"><%# Eval("BestTimeToVisit") %></span>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <!-- ================= MERGED CREATE ACCOUNT + LOGIN + FORGOT PASSWORD MODAL ================= -->
    <div id="authPopupOverlay" class="auth-modal-overlay">

        <div class="auth-modal-box">
            <div class="auth-modal-header">
                <h2>Welcome to Gujarat Guide</h2>
                <p>Create an account first, then login to explore Gujarat &amp; book buses</p>
            </div>

            <div class="auth-split-grid">
                <!-- LEFT COLUMN: CREATE ACCOUNT -->
                <div>
                    <h3 class="auth-col-title">1. Create Account</h3>
                    <p class="auth-col-sub">New here? Register first, then login on the right side</p>

                    <div class="modal-row-2">
                        <div class="modal-form-group">
                            <label>Full Name</label>
                            <asp:TextBox ID="txtSignupName" runat="server" CssClass="modal-input" autocomplete="off" placeholder="Enter your full name"></asp:TextBox>
                        </div>

                        <div class="modal-form-group">
                            <label>Mobile Number</label>
                            <asp:TextBox ID="txtSignupMobile" runat="server" CssClass="modal-input" MaxLength="10" autocomplete="off" placeholder="10-digit mobile number"></asp:TextBox>
                        </div>
                    </div>

                    <div class="modal-form-group">
                        <label>Email Address</label>
                        <asp:TextBox ID="txtSignupEmail" runat="server" CssClass="modal-input" TextMode="Email"
                            autocomplete="new-password" onfocus="this.removeAttribute('readonly');"
                            placeholder="Enter email address"></asp:TextBox>
                    </div>

                    <div class="modal-row-2">
                        <div class="modal-form-group">
                            <label>Password</label>
                            <asp:TextBox ID="txtSignupPassword" runat="server" CssClass="modal-input" TextMode="Password"
                                autocomplete="new-password" onfocus="this.removeAttribute('readonly');"
                                placeholder="Create strong password"></asp:TextBox>
                        </div>

                        <div class="modal-form-group">
                            <label>Confirm Password</label>
                            <asp:TextBox ID="txtSignupConfirmPassword" runat="server" CssClass="modal-input" TextMode="Password"
                                autocomplete="new-password" onfocus="this.removeAttribute('readonly');"
                                placeholder="Confirm password"></asp:TextBox>
                        </div>
                    </div>
                    <span class="pwd-hint" style="margin-bottom:10px;">
                        Min 8 chars with 1 Capital (A-Z), 1 Small (a-z), 1 Number (0-9), and 1 Special Symbol (@, #, $, !).
                    </span>

                    <div class="modal-form-group">
                        <label>Enter Captcha</label>
                        <div class="captcha-row">
                            <asp:Image ID="imgSignupCaptcha" runat="server" CssClass="captcha-image" ImageUrl="captcha.aspx" />
                            <asp:Button ID="btnRefreshSignupCaptcha" runat="server" Text="&#8635; Refresh" CssClass="refresh-btn" OnClick="btnRefreshCaptcha_Click" CausesValidation="false" />
                            <asp:TextBox ID="txtSignupCaptcha" runat="server" CssClass="modal-input" autocomplete="off" placeholder="Enter captcha"></asp:TextBox>
                        </div>
                    </div>

                    <asp:Button ID="btnSignup" runat="server" Text="Create Account" CssClass="modal-submit-btn gold" OnClick="btnSignup_Click" />
                </div>

                <!-- CENTER DIVIDER -->
                <div class="auth-divider"></div>

                <!-- RIGHT COLUMN: LOGIN OR FORGOT PASSWORD (OTP) -->
                <div>
                    <!-- PANEL A: LOGIN -->
                    <asp:Panel ID="pnlLoginBox" runat="server" Visible="true">
                        <h3 class="auth-col-title">2. Login to Continue</h3>
                        <p class="auth-col-sub">Login with your registered email &amp; password</p>

                        <div class="modal-form-group">
                            <label>Email Address or Admin ID</label>
                            <asp:TextBox ID="txtLoginEmail" runat="server" CssClass="modal-input"
                                autocomplete="off" onfocus="this.removeAttribute('readonly');"
                                placeholder="Enter registered email or Admin ID"></asp:TextBox>
                        </div>

                        <div class="modal-form-group">
                            <label>Password</label>
                            <asp:TextBox ID="txtLoginPassword" runat="server" CssClass="modal-input" TextMode="Password"
                                autocomplete="new-password" onfocus="this.removeAttribute('readonly');"
                                placeholder="Enter your password"></asp:TextBox>
                            <div class="forgot-link-row">
                                <asp:LinkButton ID="lnkForgotPassword" runat="server" CssClass="forgot-link-btn" OnClick="lnkForgotPassword_Click" CausesValidation="false">
                                    Forgot Password?
                                </asp:LinkButton>
                            </div>
                        </div>

                        <div class="modal-form-group">
                            <label>Enter Captcha</label>
                            <div class="captcha-row">
                                <asp:Image ID="imgLoginCaptcha" runat="server" CssClass="captcha-image" ImageUrl="captcha.aspx" />
                                <asp:Button ID="btnRefreshLoginCaptcha" runat="server" Text="&#8635; Refresh" CssClass="refresh-btn" OnClick="btnRefreshCaptcha_Click" CausesValidation="false" />
                            </div>
                            <asp:TextBox ID="txtLoginCaptcha" runat="server" CssClass="modal-input" autocomplete="off" placeholder="Enter captcha code"></asp:TextBox>
                        </div>

                        <asp:Button ID="btnLogin" runat="server" Text="Login" CssClass="modal-submit-btn" OnClick="btnLogin_Click" />
                    </asp:Panel>

                    <!-- PANEL B: FORGOT PASSWORD (OTP AUTHENTICATION) -->
                    <asp:Panel ID="pnlForgotBox" runat="server" Visible="false">
                        <h3 class="auth-col-title">Reset Password (OTP)</h3>
                        <p class="auth-col-sub">Verify your registered email using a 6-digit OTP</p>

                        <div class="modal-form-group">
                            <label>Registered Email Address</label>
                            <asp:TextBox ID="txtForgotEmail" runat="server" CssClass="modal-input" TextMode="Email"
                                autocomplete="off" placeholder="Enter your registered email"></asp:TextBox>
                        </div>

                        <asp:Button ID="btnSendOtp" runat="server" Text="Send 6-Digit OTP" CssClass="modal-submit-btn gold" OnClick="btnSendOtp_Click" CausesValidation="false" />

                        <asp:Panel ID="pnlOtpVerifyStep" runat="server" Visible="false" style="margin-top:12px;">
                            <asp:Panel ID="pnlOtpHint" runat="server" Visible="false" CssClass="otp-info-box">
                                <asp:Label ID="lblOtpHint" runat="server"></asp:Label>
                            </asp:Panel>

                            <div class="modal-form-group">
                                <label>Enter 6-Digit OTP</label>
                                <asp:TextBox ID="txtResetOtp" runat="server" CssClass="modal-input" MaxLength="6"
                                    autocomplete="off" placeholder="Enter 6-digit OTP"></asp:TextBox>
                            </div>

                            <div class="modal-form-group">
                                <label>New Password</label>
                                <asp:TextBox ID="txtNewPassword" runat="server" CssClass="modal-input" TextMode="Password"
                                    autocomplete="new-password" placeholder="Enter new strong password"></asp:TextBox>
                            </div>

                            <div class="modal-form-group">
                                <label>Confirm New Password</label>
                                <asp:TextBox ID="txtConfirmNewPassword" runat="server" CssClass="modal-input" TextMode="Password"
                                    autocomplete="new-password" placeholder="Confirm new password"></asp:TextBox>
                            </div>

                            <asp:Button ID="btnResetPassword" runat="server" Text="Verify OTP & Update Password" CssClass="modal-submit-btn" OnClick="btnResetPassword_Click" CausesValidation="false" />
                        </asp:Panel>

                        <div class="forgot-link-row" style="margin-top:10px; justify-content:center;">
                            <asp:LinkButton ID="lnkBackToLogin" runat="server" CssClass="forgot-link-btn" OnClick="lnkBackToLogin_Click" CausesValidation="false">
                                &larr; Back to Login
                            </asp:LinkButton>
                        </div>
                    </asp:Panel>
                </div>
            </div>

            <asp:Label ID="lblModalMessage" runat="server" CssClass="modal-msg-label"></asp:Label>
        </div>
    </div>

    <script type="text/javascript">
        function openAuthModalNow() {
            var popup = document.getElementById("authPopupOverlay");
            if (popup) {
                popup.classList.add("show");
            }
        }

        window.addEventListener("load", function () {
            var hfPostBack = document.getElementById("<%= hfIsPostBack.ClientID %>");
            var hfLogged = document.getElementById("<%= hfIsLoggedIn.ClientID %>");
            var hfModal = document.getElementById("<%= hfShowModal.ClientID %>");

            var isPostBack = hfPostBack && hfPostBack.value === "true";

            var authIds = [
                "<%= txtSignupEmail.ClientID %>",
                "<%= txtSignupPassword.ClientID %>",
                "<%= txtSignupConfirmPassword.ClientID %>",
                "<%= txtLoginEmail.ClientID %>",
                "<%= txtLoginPassword.ClientID %>"
            ];

            authIds.forEach(function (id) {
                var el = document.getElementById(id);
                if (el) {
                    el.setAttribute("readonly", "readonly");
                    if (!isPostBack) {
                        el.value = "";
                    }
                }
            });

            if (!isPostBack) {
                var searchEl = document.getElementById("<%= txtsearch.ClientID %>");
                if (searchEl) searchEl.value = "";
            }

            var popup = document.getElementById("authPopupOverlay");
            if (!popup) return;

            var isUserLoggedIn = hfLogged && hfLogged.value === "true";
            var forceShowModal = hfModal && hfModal.value === "true";
            var urlParams = new URLSearchParams(window.location.search);
            var openImmediately = urlParams.get("auth") === "open" || urlParams.get("returnUrl") !== null;

            if (!isUserLoggedIn && (forceShowModal || openImmediately)) {
                popup.classList.add("show");
                return;
            }

            if (!isUserLoggedIn) {
                setTimeout(function () {
                    popup.classList.add("show");
                }, 5000);
            }
        });
    </script>

</asp:Content>