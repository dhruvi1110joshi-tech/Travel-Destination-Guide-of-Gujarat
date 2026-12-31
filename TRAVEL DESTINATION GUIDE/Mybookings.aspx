<%@ Page Title="My Bus Bookings - Travel Destination Guide" Language="C#" MasterPageFile="~/Site1.Master" AutoEventWireup="true" CodeBehind="MyBookings.aspx.cs" Inherits="TRAVEL_DESTINATION_GUIDE.MyBookings" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-banner {
            background: linear-gradient(135deg, #142B4A 0%, #1d3f6e 100%);
            color: #ffffff;
            padding: 42px 20px;
            text-align: center;
            border-bottom: 4px solid #D6AD60;
        }

        .page-banner span {
            color: #D6AD60;
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 0.2em;
            text-transform: uppercase;
            display: block;
            margin-bottom: 8px;
        }

        .page-banner h1 {
            font-family: 'Playfair Display', serif;
            font-size: 36px;
            margin: 0 0 8px;
        }

        .page-banner p {
            color: #DDE5EA;
            font-size: 14px;
            margin: 0;
        }

        .bookings-container {
            max-width: 1080px;
            margin: 0 auto;
            padding: 36px 24px 80px;
        }

        .alert-banner {
            padding: 14px 20px;
            border-radius: 12px;
            font-weight: 600;
            margin-bottom: 24px;
            text-align: center;
            font-size: 14px;
        }

        .alert-success {
            background: #DCFCE7;
            border: 1.5px solid #86EFAC;
            color: #166534;
        }

        .alert-error {
            background: #FEE2E2;
            border: 1.5px solid #FCA5A5;
            color: #991B1B;
        }

        .booking-item {
            background: #ffffff;
            border-radius: 16px;
            padding: 22px 26px;
            margin-bottom: 18px;
            box-shadow: 0 8px 24px rgba(20, 43, 74, 0.08);
            border: 1px solid #E7E3DA;
            border-left: 5px solid #D6AD60;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 18px;
        }

        .booking-item.cancelled-card {
            border-left-color: #DC2626;
            background: #FFFBFB;
        }

        .route-title {
            font-family: 'Playfair Display', serif;
            font-size: 22px;
            color: #142B4A;
            margin: 0 0 8px;
        }

        .booking-meta {
            font-size: 13.5px;
            color: #475569;
            line-height: 1.7;
        }

        .booking-right {
            text-align: right;
            display: flex;
            flex-direction: column;
            align-items: flex-end;
            gap: 8px;
        }

        .fare-tag {
            font-family: 'Playfair Display', serif;
            font-size: 24px;
            font-weight: 700;
            color: #142B4A;
        }

        .status-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 700;
            background: #DCFCE7;
            color: #15803D;
        }

        .status-badge.cancelled {
            background: #FEE2E2;
            color: #B91C1C;
        }

        .action-row {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
            justify-content: flex-end;
            margin-top: 4px;
        }

        .ticket-btn {
            padding: 8px 14px;
            border-radius: 8px;
            background: #142B4A;
            color: #ffffff;
            text-decoration: none;
            font-size: 12.5px;
            font-weight: 600;
            transition: 0.2s;
        }

        .ticket-btn:hover {
            background: #D6AD60;
            color: #142B4A;
        }

        .cancel-btn {
            padding: 8px 14px;
            border: 1.5px solid #FCA5A5;
            background: #FEF2F2;
            color: #DC2626;
            border-radius: 8px;
            font-size: 12.5px;
            font-weight: 600;
            cursor: pointer;
            transition: 0.2s;
        }

        .cancel-btn:hover {
            background: #DC2626;
            color: #ffffff;
        }

        .empty-state {
            text-align: center;
            background: #ffffff;
            padding: 60px 24px;
            border-radius: 16px;
            border: 1.5px dashed #CBD5E1;
        }

        .empty-state h3 {
            font-family: 'Playfair Display', serif;
            font-size: 24px;
            color: #142B4A;
            margin-bottom: 10px;
        }

        .empty-state a {
            display: inline-block;
            margin-top: 14px;
            padding: 11px 22px;
            background: #D6AD60;
            color: #142B4A;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 700;
        }

        @media (max-width: 700px) {
            .booking-right {
                align-items: flex-start;
                text-align: left;
            }
            .action-row {
                justify-content: flex-start;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <div class="page-banner">
        <span>Travel History &amp; E-Tickets</span>
        <h1>My Bus Bookings</h1>
        <p>View, print, or manage all bus tickets booked with your registered email ID</p>
    </div>

    <div class="bookings-container">
        <asp:Panel ID="pnlStatus" runat="server" Visible="false" CssClass="alert-banner alert-success">
            <asp:Label ID="lblStatusMsg" runat="server"></asp:Label>
        </asp:Panel>

        <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="empty-state">
            <h3>No Bus Bookings Found</h3>
            <p>You haven't booked any tourist bus yet.</p>
            <a href="DestinationDetails.aspx">Explore &amp; Book Bus</a>
        </asp:Panel>

        <asp:Repeater ID="rptBookings" runat="server" OnItemCommand="rptBookings_ItemCommand">
            <ItemTemplate>
                <div class='<%# Eval("Status").ToString().Equals("Cancelled", StringComparison.OrdinalIgnoreCase) ? "booking-item cancelled-card" : "booking-item" %>'>
                    <div>
                        <h3 class="route-title"><%# Eval("SourceCity") %> &rarr; <%# Eval("DestinationName") %></h3>
                        <div class="booking-meta">
                            <strong>PNR / Ticket No:</strong> #TDG-<%# Eval("BookingId") %> &nbsp;|&nbsp;
                            <strong>Journey Date:</strong> <%# Convert.ToDateTime(Eval("JourneyDate")).ToString("dd MMM yyyy") %><br />
                            <strong>Bus:</strong> <%# Eval("BusInfo") %> &nbsp;|&nbsp;
                            <strong>Seats:</strong> <%# Eval("SelectedSeats") %> (<%# Eval("TotalSeatsCount") %>)<br />
                            <strong>Passengers:</strong> <%# Eval("PassengerName") %>
                        </div>
                    </div>

                    <div class="booking-right">
                        <span class="fare-tag">&#8377; <%# Convert.ToDecimal(Eval("TotalAmount")).ToString("N2") %></span>
                        <span class='<%# Eval("Status").ToString().Equals("Cancelled", StringComparison.OrdinalIgnoreCase) ? "status-badge cancelled" : "status-badge" %>'>
                            <%# Eval("Status").ToString().ToUpper() %>
                        </span>
                        <div class="action-row">
                            <a href='Ticket.aspx?bookingId=<%# Eval("BookingId") %>' class="ticket-btn"
                               style='<%# Eval("SourceTable").ToString() == "Bookings" ? "" : "display:none;" %>'>
                                &#127915; View Ticket
                            </a>
                            <asp:Button ID="btnCancel" runat="server" Text="Cancel Ticket"
                                CssClass="cancel-btn"
                                CommandName="CancelBooking"
                                CommandArgument='<%# Eval("SourceTable") + "|" + Eval("BookingId") %>'
                                CausesValidation="false"
                                Visible='<%# !Eval("Status").ToString().Equals("Cancelled", StringComparison.OrdinalIgnoreCase) %>' />
                        </div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>

</asp:Content>