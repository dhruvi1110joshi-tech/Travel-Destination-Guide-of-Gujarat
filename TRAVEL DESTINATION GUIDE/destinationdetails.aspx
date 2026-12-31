<%@ Page Title="Destination Details - Travel Destination Guide" Language="C#" MasterPageFile="~/Site1.Master" AutoEventWireup="true" CodeBehind="DestinationDetails.aspx.cs" Inherits="TRAVEL_DESTINATION_GUIDE.DestinationDetails" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        /* ==============================
           MAIN CONTAINER
           ============================== */
        .details-container {
            width: 90%;
            max-width: 1200px;
            margin: 35px auto 70px;
        }

        .top-bar-nav {
            margin-bottom: 20px;
        }

        .back-link {
            display: inline-block;
            color: #14324A;
            text-decoration: none;
            font-size: 14px;
            font-weight: 700;
            padding: 8px 14px;
            border-radius: 8px;
            background: #ffffff;
            border: 1px solid #E7E3DA;
            transition: 0.2s;
        }

        .back-link:hover {
            background: #14324A;
            color: #ffffff;
        }

        /* ==============================
           DETAILS CARD
           ============================== */
        .details-card {
            background: white;
            border-radius: 18px;
            overflow: hidden;
            box-shadow: 0 10px 35px rgba(20,50,74,0.10);
        }

        .details-top {
            display: grid;
            grid-template-columns: 1fr 1fr;
            min-height: 480px;
        }

        /* ==============================
           IMAGE
           ============================== */
        .destination-image {
            width: 100%;
            height: 100%;
            min-height: 480px;
            object-fit: cover;
            display: block;
        }

        /* ==============================
           INFORMATION
           ============================== */
        .details-info {
            padding: 50px 45px;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        .category {
            display: inline-block;
            width: fit-content;
            background: #C99A3B;
            color: white;
            padding: 7px 15px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 700;
            margin-bottom: 16px;
            letter-spacing: 0.04em;
        }

        .details-info h1 {
            margin: 0 0 12px;
            font-family: 'Playfair Display', serif;
            font-size: 42px;
            line-height: 1.15;
            color: #14324A;
        }

        .location {
            color: #C99A3B;
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 22px;
        }

        .description {
            color: #555f66;
            font-size: 15px;
            line-height: 1.8;
            margin-bottom: 24px;
        }

        /* ==============================
           BEST TIME
           ============================== */
        .best-time {
            border-top: 1px solid #eee;
            border-bottom: 1px solid #eee;
            padding: 16px 0;
            margin-bottom: 25px;
        }

        .best-time-title {
            color: #888;
            font-size: 12px;
            font-weight: 600;
            letter-spacing: 0.06em;
            margin-bottom: 5px;
        }

        .best-time-value {
            color: #14324A;
            font-size: 15px;
            font-weight: 700;
        }

        /* ==============================
           ACTION BUTTONS
           ============================== */
        .action-buttons {
            display: flex;
            flex-wrap: wrap;
            gap: 14px;
        }

        .map-button {
            display: inline-block;
            background: #14324A;
            color: white;
            text-decoration: none;
            padding: 13px 22px;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 600;
            transition: 0.2s;
        }

        .map-button:hover {
            background: #1e4666;
        }

        .book-bus-button {
            display: inline-block;
            background: #C99A3B;
            color: #142B4A;
            text-decoration: none;
            padding: 13px 22px;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 700;
            transition: 0.2s;
        }

        .book-bus-button:hover {
            background: #b5872e;
            color: white;
        }

        /* ==============================
           MAP SECTION
           ============================== */
        .map-section {
            margin-top: 30px;
            background: white;
            padding: 30px;
            border-radius: 18px;
            box-shadow: 0 8px 28px rgba(20,50,74,0.08);
        }

        .map-section h2 {
            margin: 0 0 20px;
            color: #14324A;
            font-family: 'Playfair Display', serif;
            font-size: 28px;
        }

        .map-frame {
            display: block;
            width: 100%;
            height: 420px;
            border: 0;
            border-radius: 12px;
            background: #eeeeee;
        }

        /* ==============================
           RESPONSIVE
           ============================== */
        @media (max-width: 850px) {
            .details-top {
                grid-template-columns: 1fr;
            }

            .destination-image {
                min-height: 340px;
                max-height: 420px;
            }

            .details-info {
                padding: 36px 28px;
            }

            .details-info h1 {
                font-size: 34px;
            }
        }

        @media (max-width: 550px) {
            .details-container {
                width: 94%;
                margin-top: 20px;
            }

            .details-info {
                padding: 26px 20px;
            }

            .details-info h1 {
                font-size: 28px;
            }

            .map-section {
                padding: 18px;
            }

            .map-frame {
                height: 320px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <main class="details-container">

        <div class="top-bar-nav">
            <a href="INDEX.aspx" class="back-link">&larr; Back to Destinations</a>
        </div>

        <!-- ==============================
             DESTINATION DETAILS CARD
             ============================== -->
        <div class="details-card">
            <div class="details-top">

                <!-- BIG DESTINATION IMAGE -->
                <div>
                    <asp:Image
                        ID="imgDestination"
                        runat="server"
                        CssClass="destination-image" />
                </div>

                <!-- DESTINATION INFORMATION -->
                <div class="details-info">
                    <asp:Label
                        ID="lblCategory"
                        runat="server"
                        CssClass="category">
                    </asp:Label>

                    <h1>
                        <asp:Label
                            ID="lblName"
                            runat="server">
                        </asp:Label>
                    </h1>

                    <div class="location">
                        <asp:Label
                            ID="lblLocation"
                            runat="server">
                        </asp:Label>
                    </div>

                    <div class="description">
                        <asp:Label
                            ID="lblDescription"
                            runat="server">
                        </asp:Label>
                    </div>

                    <div class="best-time">
                        <div class="best-time-title">
                            BEST TIME TO VISIT
                        </div>
                        <div class="best-time-value">
                            <asp:Label
                                ID="lblBestTime"
                                runat="server">
                            </asp:Label>
                        </div>
                    </div>

                    <!-- BUTTONS: GOOGLE MAPS + BOOK BUS -->
                    <div class="action-buttons">
                        <a id="googleMapLink"
                           runat="server"
                           class="map-button"
                           target="_blank">
                            Open in Google Maps &#8599;
                        </a>

                        <a id="btnBookBus"
                           runat="server"
                           class="book-bus-button">
                            Book Bus Now &rarr;
                        </a>
                    </div>
                </div>

            </div>
        </div>

        <!-- ==============================
             GOOGLE MAP SECTION
             ============================== -->
        <section class="map-section">
            <h2>Location on Map</h2>
            <iframe
                id="mapFrame"
                runat="server"
                class="map-frame"
                width="100%"
                height="420"
                frameborder="0"
                allowfullscreen="true"
                referrerpolicy="strict-origin-when-cross-origin">
            </iframe>
        </section>

    </main>
</asp:Content>