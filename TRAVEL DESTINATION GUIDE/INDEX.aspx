<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="INDEX.aspx.cs" Inherits="TRAVEL_DESTINATION_GUIDE.INDEX" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">

<head runat="server">

    <title>Travel Destination Guide</title>

    <!-- Google Fonts -->
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:ital,wght@0,500;0,600;0,700;1,500&family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet" />

    <style>

        /* ================= GENERAL ================= */

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        html {
            scroll-behavior: smooth;
        }

        body {
            font-family: 'Inter', sans-serif;
            background: #FAFAF7;
            color: #16232E;
        }

        img {
            display: block;
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        button,
        input {
            font-family: inherit;
        }


        /* ================= NAVBAR ================= */

        .navbar {
            position: sticky;
            top: 0;
            z-index: 40;
            background: #14324A;
            padding: 16px 32px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            box-shadow: 0 2px 14px rgba(0,0,0,0.12);
        }

        .brand {
            font-family: 'Playfair Display', serif;
            font-weight: 700;
            font-size: 23px;
            color: white;
            letter-spacing: .01em;
        }

        .brand span {
            color: #C99A3B;
        }

        .nav-right {
            display: flex;
            align-items: center;
            gap: 12px;
        }


        /* ================= HERO ================= */

        .hero {
            position: relative;
            height: 56vh;
            min-height: 400px;

            display: flex;
            align-items: center;
            justify-content: center;

            text-align: center;
            overflow: hidden;
        }

        /* VIDEO */

        .hero video {
            position: absolute;
            inset: 0;

            width: 100%;
            height: 100%;

            object-fit: cover;

            filter: brightness(0.52) saturate(1.05);

            z-index: 0;
        }

        /* Dark overlay */

        .hero::after {
            content: "";
            position: absolute;
            inset: 0;

            background: rgba(0,0,0,0.18);

            z-index: 1;
        }

        /* HERO TEXT */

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


        /* SEARCH */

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


        /* ALL BUTTON */

        .category-button.active {
            background: #14324A;

            border-color: #14324A;

            color: white;
        }


        /* ================= LOGIN / SIGNUP ================= */

        .nav-button {
            border: none;

            border-radius: 8px;

            padding: 9px 18px;

            font-size: 13.5px;

            font-weight: 600;

            cursor: pointer;

            transition: all .15s ease;
        }

        .login-button {
            background: transparent;

            color: white;

            border: 1.5px solid rgba(255,255,255,0.35);
        }

        .login-button:hover {
            border-color: white;
        }

        .signup-button {
            background: #C99A3B;

            color: #1a1305;
        }

        .signup-button:hover {
            background: #E8C177;
        }


        /* ================= RESULT COUNT ================= */

        .result-count {
            max-width: 1180px;

            margin: 26px auto 4px;

            padding: 0 32px;

            font-size: 13px;

            color: #6A7480;

            font-weight: 500;
        }


        /* ================= DESTINATION GRID ================= */

        .grid {
            max-width: 1180px;

            margin: 0 auto;

            padding: 10px 32px 90px;

            display: grid;

            grid-template-columns: repeat(auto-fill,minmax(280px,1fr));

            gap: 26px;
        }


        /* ================= CARD ================= */

        .card {
            background: white;

            border-radius: 16px;

            overflow: hidden;

            box-shadow: 0 4px 18px rgba(20,50,74,0.08);

            cursor: pointer;

            transition:
                transform .2s ease,
                box-shadow .2s ease;

            display: flex;

            flex-direction: column;
        }

        .card:hover {
            transform: translateY(-6px);

            box-shadow: 0 18px 34px rgba(20,50,74,0.18);
        }


        /* CARD IMAGE */

        .card-photo {
            position: relative;

            height: 190px;

            background: #DCE3E8;
        }

        .card-photo img {
            width: 100%;
            height: 100%;

            object-fit: cover;
        }


        /* CATEGORY BADGE */

        .cat-badge {
            position: absolute;

            top: 12px;
            left: 12px;

            background: rgba(20,50,74,0.85);

            color: white;

            font-size: 11px;

            font-weight: 700;

            letter-spacing: .04em;

            padding: 5px 12px;

            border-radius: 999px;
        }


        /* HEART */

        .heart {
            position: absolute;

            top: 10px;
            right: 10px;

            width: 34px;
            height: 34px;

            background: rgba(255,255,255,0.92);

            border-radius: 50%;

            display: flex;

            align-items: center;
            justify-content: center;

            font-size: 16px;

            border: none;

            cursor: pointer;

            transition: transform .15s ease;

            text-decoration: none;
        }

        .heart:hover {
            transform: scale(1.1);
        }


        /* CARD BODY */

        .card-body {
            padding: 18px 18px 20px;

            flex: 1;

            display: flex;

            flex-direction: column;
        }

        .card-body h3 {
            font-family: 'Playfair Display', serif;

            font-size: 21px;

            font-weight: 600;

            margin-bottom: 2px;
        }

        .card-body .loc {
            font-size: 12.5px;

            color: #6A7480;

            margin-bottom: 10px;

            font-weight: 500;
        }

        .card-body p.desc {
            font-size: 13.3px;

            color: #454E58;

            line-height: 1.55;

            margin-bottom: 14px;

            flex: 1;
        }


        /* CARD FOOT */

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
        }


        /* ================= FOOTER ================= */

        footer {
            text-align: center;

            padding: 34px 20px 54px;

            font-size: 12px;

            color: #6A7480;

            border-top: 1px solid #E7E3DA;

            background: #FAFAF7;
        }


        /* ================= MOBILE ================= */

        @media (max-width:640px) {

            .navbar {
                padding: 14px 18px;
            }

            .hero {
                height: 64vh;
            }

            .filterbar {
                margin-left: 15px;
                margin-right: 15px;

                padding: 16px;
            }

            .grid {
                padding: 10px 18px 60px;
            }

            .nav-right {
                gap: 6px;
            }

            .nav-button {
                padding: 8px 12px;
            }

        }

    </style>

</head>


<body>

<form id="form1" runat="server">


    <!-- ================= NAVBAR ================= -->

    <nav class="navbar">

        <div class="brand">
            Travel Destination Guide<span>.</span>
        </div>

        <div class="nav-right">

            <asp:Button
                ID="btnlogin"
                runat="server"
                Text="Log in"
                CssClass="nav-button login-button" />

            <asp:Button
                ID="btnsignup"
                runat="server"
                Text="Sign up"
                CssClass="nav-button signup-button" />

        </div>

    </nav>


    <!-- ================= HERO VIDEO ================= -->

    <div class="hero">

        <video autoplay muted loop playsinline>

            <source src="video/nature.mp4" type="video/mp4" />

            Your browser does not support the video tag.

        </video>


        <div class="hero-content">

            <span class="eyebrow">
                A curated destination guide
            </span>

            <h1>
                Discover where to go <em>next.</em>
            </h1>

            <p>
                Explore beautiful destinations across India and the world.
                Find beaches, mountains, cities, history, adventure and wildlife.
            </p>

        </div>

    </div>


    <!-- ================= SEARCH + CATEGORY BAR ================= -->

    <div class="filterbar">


        <!-- SEARCH -->

        <asp:TextBox
            ID="txtsearch"
            runat="server"
            CssClass="searchbox"
            placeholder="Search by destination or country...">
        </asp:TextBox>


        <!-- CATEGORY BUTTONS -->

        <div class="tabs">

            <asp:Button
                ID="btnall"
                runat="server"
                Text="All"
                CssClass="category-button active" />

            <asp:Button
                ID="btnbeach"
                runat="server"
                Text="Beach"
                CssClass="category-button" />

            <asp:Button
                ID="btnmountain"
                runat="server"
                Text="Mountain"
                CssClass="category-button" />

            <asp:Button
                ID="btnhistorical"
                runat="server"
                Text="Historical"
                CssClass="category-button" />

            <asp:Button
                ID="btncity"
                runat="server"
                Text="City"
                CssClass="category-button" />

            <asp:Button
                ID="btnadventure"
                runat="server"
                Text="Adventure"
                CssClass="category-button" />

            <asp:Button
                ID="btnwildlife"
                runat="server"
                Text="Wildlife"
                CssClass="category-button" />

        </div>

    </div>


    <!-- ================= RESULT COUNT ================= -->

    <div class="result-count">

        Destinations found

    </div>


    <!-- ================= DESTINATION CARDS ================= -->

    <div class="grid">


        <asp:Repeater
            ID="repeter"
            runat="server">


            <ItemTemplate>


                <div class="card">


                    <!-- CARD IMAGE -->

                    <div class="card-photo">

                        <img
                            src='<%# Eval("PhotoUrl") %>'
                            alt='<%# Eval("Name") %>' />


                        <!-- CATEGORY -->

                        <span class="cat-badge">

                            <%# Eval("Category") %>

                        </span>


                        <!-- HEART -->

                        <asp:LinkButton
                            ID="btnHeart"
                            runat="server"
                            CssClass="heart"
                            Text="♡"
                            CommandArgument='<%# Eval("Id") %>' />

                    </div>


                    <!-- CARD CONTENT -->

                    <div class="card-body">


                        <h3>

                            <%# Eval("Name") %>

                        </h3>


                        <div class="loc">

                            <%# Eval("Country") %>
                            ·
                            <%# Eval("Tagline") %>

                        </div>


                        <p class="desc">

                            <%# Eval("Desc") %>

                        </p>


                        <div class="card-foot">

                            <span class="label">

                                Best time

                            </span>

                            <span class="val">

                                <%# Eval("BestTime") %>

                            </span>

                        </div>


                    </div>


                </div>


            </ItemTemplate>


        </asp:Repeater>


    </div>


    <!-- ================= FOOTER ================= -->

    <footer>

        TRAVEL DESTINATION GUIDE
        <br />
        Discover beautiful places. Explore unforgettable journeys.

    </footer>


</form>

</body>

</html>