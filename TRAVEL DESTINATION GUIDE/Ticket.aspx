<%@ Page Title="Bus E-Ticket - Travel Destination Guide" Language="C#" MasterPageFile="~/Site1.Master" AutoEventWireup="true" CodeBehind="Ticket.aspx.cs" Inherits="TRAVEL_DESTINATION_GUIDE.Ticket" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .ticket-wrapper {
            max-width: 820px;
            margin: 35px auto 70px;
            padding: 0 20px;
        }

        .status-banner {
            background: #ECFDF5;
            border: 1.5px solid #A7F3D0;
            color: #065F46;
            padding: 15px 22px;
            border-radius: 12px;
            font-size: 14.5px;
            font-weight: 600;
            margin-bottom: 22px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
        }

        .status-banner.cancelled-banner {
            background: #FEF2F2;
            border: 1.5px solid #FCA5A5;
            color: #991B1B;
        }

        .ticket-card {
            position: relative;
            background: #ffffff;
            border-radius: 20px;
            overflow: hidden;
            box-shadow: 0 18px 45px rgba(20, 43, 74, 0.14);
            border: 1.5px solid #E7E3DA;
        }

        .ticket-card.cancelled-ticket {
            border: 2px solid #FCA5A5;
        }

        .ticket-header {
            background: linear-gradient(135deg, #142B4A 0%, #1d3f6e 100%);
            color: #ffffff;
            padding: 26px 32px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 4px solid #D6AD60;
        }

        .ticket-card.cancelled-ticket .ticket-header {
            background: linear-gradient(135deg, #7F1D1D 0%, #991B1B 100%);
            border-bottom-color: #FCA5A5;
        }

        .ticket-brand h1 {
            font-family: 'Playfair Display', serif;
            font-size: 26px;
            margin: 0 0 4px;
            color: #E8C177;
        }

        .ticket-brand p {
            margin: 0;
            font-size: 12.5px;
            color: #dce5ee;
        }

        .pnr-box {
            text-align: right;
        }

        .pnr-box small {
            display: block;
            font-size: 11px;
            letter-spacing: 0.08em;
            color: #E8C177;
        }

        .pnr-box strong {
            font-size: 22px;
            letter-spacing: 0.04em;
        }

        .ticket-status-pill {
            display: inline-block;
            margin-top: 6px;
            padding: 3px 11px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 0.06em;
            background: #DCFCE7;
            color: #166534;
        }

        .ticket-status-pill.cancelled {
            background: #FEE2E2;
            color: #991B1B;
        }

        .ticket-body {
            padding: 30px 32px;
        }

        .route-strip {
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: #FAFAF7;
            border: 1.5px solid #E7E3DA;
            border-radius: 14px;
            padding: 20px 24px;
            margin-bottom: 24px;
            gap: 15px;
        }

        .city-block small {
            display: block;
            font-size: 11.5px;
            color: #6A7480;
            text-transform: uppercase;
            margin-bottom: 4px;
        }

        .city-block strong {
            font-size: 21px;
            color: #142B4A;
        }

        .city-block span {
            display: block;
            font-size: 13px;
            color: #C99A3B;
            font-weight: 700;
            margin-top: 3px;
        }

        .arrow-center {
            font-size: 24px;
            color: #D6AD60;
            font-weight: 700;
        }

        /* Multi-Passenger Box */
        .passenger-list-box {
            background: #F8FAFC;
            border: 1.5px solid #E2E8F0;
            border-radius: 14px;
            padding: 16px 20px;
            margin-bottom: 22px;
        }

        .passenger-list-box small {
            display: block;
            font-size: 11.5px;
            color: #6A7480;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            font-weight: 700;
            margin-bottom: 10px;
        }

        .passenger-pill-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 8px 12px;
            background: #ffffff;
            border: 1px solid #E7E3DA;
            border-radius: 8px;
            margin-bottom: 8px;
            font-size: 14px;
            color: #142B4A;
            font-weight: 600;
        }

        .passenger-pill-row:last-child {
            margin-bottom: 0;
        }

        .details-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 18px 26px;
            padding-bottom: 22px;
            border-bottom: 2px dashed #E2E8F0;
        }

        .detail-item small {
            display: block;
            font-size: 11.5px;
            color: #6A7480;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            margin-bottom: 4px;
        }

        .detail-item strong {
            font-size: 15px;
            color: #142B4A;
        }

        .seat-highlight {
            display: inline-block;
            background: #16A34A;
            color: #ffffff;
            padding: 4px 12px;
            border-radius: 6px;
            font-size: 14px;
        }

        .seat-highlight.cancelled {
            background: #DC2626;
            text-decoration: line-through;
        }

        .ticket-footer-bar {
            padding-top: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 14px;
        }

        .total-paid small {
            display: block;
            font-size: 12px;
            color: #6A7480;
        }

        .total-paid strong {
            font-size: 26px;
            color: #142B4A;
        }

        .ticket-actions {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        .btn-print {
            padding: 12px 22px;
            border: none;
            border-radius: 9px;
            background: #D6AD60;
            color: #142B4A;
            font-size: 14px;
            font-weight: 700;
            cursor: pointer;
        }

        .btn-print:hover {
            background: #c59b4b;
            color: #ffffff;
        }

        .btn-my-bookings {
            padding: 12px 22px;
            border-radius: 9px;
            background: #142B4A;
            color: #ffffff;
            text-decoration: none;
            font-size: 14px;
            font-weight: 700;
        }

        @media print {
            .header, .footer, .status-banner, .ticket-actions { display: none !important; }
            .ticket-wrapper { margin: 0; max-width: 100%; }
            .ticket-card { box-shadow: none; border: 1px solid #ccc; }
        }

        @media (max-width: 600px) {
            .route-strip { flex-direction: column; text-align: center; }
            .details-grid { grid-template-columns: 1fr; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="ticket-wrapper">

        <asp:Panel ID="pnlStatusBanner" runat="server" CssClass="status-banner">
            <asp:Literal ID="litBannerMessage" runat="server"></asp:Literal>
            <span>Status: <strong><asp:Label ID="lblBannerStatus" runat="server"></asp:Label></strong></span>
        </asp:Panel>

        <asp:Panel ID="pnlTicketCard" runat="server" CssClass="ticket-card">
            <div class="ticket-header">
                <div class="ticket-brand">
                    <h1>Travel Destination Guide</h1>
                    <p>Official Bus E-Ticket &amp; Boarding Pass</p>
                </div>
                <div class="pnr-box">
                    <small>TICKET / PNR NO.</small>
                    <strong>TDG-<asp:Label ID="lblBookingId" runat="server"></asp:Label></strong><br />
                    <asp:Label ID="lblHeaderStatusPill" runat="server" CssClass="ticket-status-pill" Text="CONFIRMED"></asp:Label>
                </div>
            </div>

            <div class="ticket-body">
                <div class="route-strip">
                    <div class="city-block">
                        <small>From (Boarding)</small>
                        <strong><asp:Label ID="lblSource" runat="server"></asp:Label></strong>
                        <span><asp:Label ID="lblDeparture" runat="server"></asp:Label></span>
                    </div>

                    <div class="arrow-center">&#10230;</div>

                    <div class="city-block" style="text-align:right;">
                        <small>To (Destination)</small>
                        <strong><asp:Label ID="lblDestination" runat="server"></asp:Label></strong>
                        <span><asp:Label ID="lblArrival" runat="server"></asp:Label></span>
                    </div>
                </div>

                <!-- ALL PASSENGERS LIST -->
                <div class="passenger-list-box">
                    <small>Passenger Details (<asp:Label ID="lblTotalPassengersCount" runat="server"></asp:Label>)</small>
                    <asp:Literal ID="litPassengersList" runat="server"></asp:Literal>
                </div>

                <div class="details-grid">
                    <div class="detail-item">
                        <small>Bus Operator &amp; Number</small>
                        <strong><asp:Label ID="lblBusDetails" runat="server"></asp:Label></strong>
                    </div>

                    <div class="detail-item">
                        <small>Journey Date</small>
                        <strong><asp:Label ID="lblJourneyDate" runat="server"></asp:Label></strong>
                    </div>

                    <div class="detail-item">
                        <small>Boarding Point</small>
                        <strong><asp:Label ID="lblBoardingPoint" runat="server"></asp:Label></strong>
                    </div>

                    <div class="detail-item">
                        <small>Dropping Point</small>
                        <strong><asp:Label ID="lblDroppingPoint" runat="server"></asp:Label></strong>
                    </div>

                    <div class="detail-item">
                        <small>Seat Status</small>
                        <asp:Label ID="lblSeats" runat="server" CssClass="seat-highlight"></asp:Label>
                    </div>

                    <div class="detail-item">
                        <small>Contact Mobile &amp; Ticket Email</small>
                        <strong><asp:Label ID="lblContactInfo" runat="server"></asp:Label></strong>
                    </div>
                </div>

                <div class="ticket-footer-bar">
                    <div class="total-paid">
                        <small><asp:Label ID="lblFareCaption" runat="server" Text="Total Fare Paid"></asp:Label></small>
                        <strong>&#8377;<asp:Label ID="lblTotalAmount" runat="server"></asp:Label></strong>
                    </div>

                    <div class="ticket-actions">
                        <asp:PlaceHolder ID="phPrintButton" runat="server">
                            <button type="button" class="btn-print" onclick="window.print()">&#128424; Print / Save Ticket</button>
                        </asp:PlaceHolder>
                        <a href="MyBookings.aspx" class="btn-my-bookings">&larr; Back to My Bookings</a>
                    </div>
                </div>
            </div>
        </asp:Panel>

    </div>
</asp:Content>