<%@ Page Title="Search Buses - Travel Destination Guide" Language="C#" MasterPageFile="~/Site1.Master" AutoEventWireup="true" CodeBehind="BusSearch.aspx.cs" Inherits="TRAVEL_DESTINATION_GUIDE.BusSearch" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .bus-page {
            max-width: 1180px;
            margin: 30px auto 70px;
            padding: 0 20px;
        }

        /* ================= TOP SEARCH BANNER ================= */
        .search-banner {
            background: linear-gradient(135deg, #142B4A 0%, #1d3f6e 100%);
            border-radius: 18px;
            padding: 30px 32px;
            color: white;
            box-shadow: 0 14px 34px rgba(20, 43, 74, 0.18);
            margin-bottom: 28px;
            border-bottom: 4px solid #D6AD60;
        }

        .search-banner h1 {
            font-family: 'Playfair Display', serif;
            font-size: 32px;
            margin: 0 0 6px;
            color: #ffffff;
        }

        .search-banner h1 span {
            color: #E8C177;
        }

        .search-banner p {
            margin: 0 0 22px;
            font-size: 14px;
            color: #d6e0ea;
        }

        .search-form-grid {
            display: grid;
            grid-template-columns: 1.2fr 1.2fr 1fr 1fr auto;
            gap: 14px;
            align-items: end;
        }

        .search-field label {
            display: block;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            color: #E8C177;
            margin-bottom: 6px;
        }

        .search-control {
            width: 100%;
            height: 44px;
            padding: 0 14px;
            border-radius: 10px;
            border: 1.5px solid rgba(255, 255, 255, 0.25);
            background: #ffffff;
            color: #142B4A;
            font-size: 14px;
            font-weight: 600;
            outline: none;
            font-family: 'Inter', sans-serif;
        }

        .search-control:focus {
            border-color: #D6AD60;
        }

        .btn-search-buses {
            height: 44px;
            padding: 0 26px;
            border-radius: 10px;
            border: none;
            background: #D6AD60;
            color: #142B4A;
            font-size: 15px;
            font-weight: 700;
            cursor: pointer;
            transition: 0.2s;
            white-space: nowrap;
        }

        .btn-search-buses:hover {
            background: #e5be73;
            transform: translateY(-1px);
        }

        /* ================= RESULTS HEADER ================= */
        .results-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 18px;
            flex-wrap: wrap;
            gap: 10px;
        }

        .results-title {
            font-size: 18px;
            font-weight: 700;
            color: #142B4A;
        }

        .results-sub {
            font-size: 13.5px;
            color: #6A7480;
        }

        /* ================= REDBUS-STYLE BUS CARD ================= */
        .bus-list {
            display: flex;
            flex-direction: column;
            gap: 18px;
        }

        .bus-card {
            background: #ffffff;
            border-radius: 16px;
            border: 1.5px solid #E7E3DA;
            padding: 22px 26px;
            box-shadow: 0 6px 22px rgba(20, 43, 74, 0.06);
            transition: 0.25s ease;
        }

        .bus-card:hover {
            border-color: #D6AD60;
            box-shadow: 0 12px 30px rgba(20, 43, 74, 0.12);
            transform: translateY(-2px);
        }

        .bus-card-main {
            display: grid;
            grid-template-columns: 1.6fr 1.8fr 0.9fr 1.1fr;
            gap: 20px;
            align-items: center;
        }

        /* Operator Info */
        .bus-operator-name {
            font-size: 19px;
            font-weight: 700;
            color: #142B4A;
            margin-bottom: 4px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .rating-badge {
            background: #16A34A;
            color: #ffffff;
            font-size: 12px;
            font-weight: 700;
            padding: 3px 8px;
            border-radius: 6px;
        }

        .bus-type-text {
            font-size: 13.5px;
            color: #5A6570;
            margin-bottom: 6px;
        }

        .bus-number-tag {
            display: inline-block;
            font-size: 11.5px;
            font-weight: 600;
            color: #142B4A;
            background: #F3F4F6;
            padding: 3px 9px;
            border-radius: 5px;
        }

        /* Timing & Route */
        .timing-box {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            text-align: center;
        }

        .time-col .time {
            font-size: 19px;
            font-weight: 700;
            color: #142B4A;
        }

        .time-col .city {
            font-size: 12.5px;
            color: #6A7480;
            margin-top: 3px;
            max-width: 140px;
        }

        .duration-col {
            flex: 1;
            display: flex;
            flex-direction: column;
            align-items: center;
        }

        .duration-text {
            font-size: 12px;
            font-weight: 600;
            color: #6A7480;
            margin-bottom: 5px;
        }

        .duration-line {
            width: 100%;
            height: 2px;
            background: #D6AD60;
            position: relative;
        }

        /* Seats Available */
        .seats-col {
            text-align: center;
        }

        .seats-count {
            font-size: 16px;
            font-weight: 700;
            color: #16A34A;
        }

        .seats-count.low {
            color: #DC2626;
        }

        .seats-label {
            font-size: 12px;
            color: #6A7480;
            margin-top: 2px;
        }

        /* Fare & Action */
        .fare-col {
            text-align: right;
        }

        .fare-label {
            font-size: 11.5px;
            color: #6A7480;
        }

        .fare-amount {
            font-size: 24px;
            font-weight: 700;
            color: #142B4A;
            margin: 2px 0 10px;
        }

        .btn-select-seats {
            display: inline-block;
            background: #D6AD60;
            color: #142B4A;
            text-decoration: none;
            font-size: 13.5px;
            font-weight: 700;
            padding: 10px 18px;
            border-radius: 8px;
            transition: 0.2s;
        }

        .btn-select-seats:hover {
            background: #142B4A;
            color: #ffffff;
        }

        .btn-sold-out {
            display: inline-block;
            background: #E5E7EB;
            color: #6B7280;
            font-size: 13.5px;
            font-weight: 700;
            padding: 10px 18px;
            border-radius: 8px;
            cursor: not-allowed;
        }

        /* Card Footer: Amenities & Boarding/Dropping */
        .bus-card-footer {
            margin-top: 16px;
            padding-top: 12px;
            border-top: 1px dashed #E5E7EB;
            display: flex;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
            font-size: 12.5px;
            color: #5A6570;
        }

        .amenities-pill {
            color: #142B4A;
            font-weight: 600;
        }

        .empty-box {
            background: #ffffff;
            border-radius: 16px;
            padding: 50px 25px;
            text-align: center;
            border: 1.5px solid #E7E3DA;
        }

        .empty-box h3 {
            font-family: 'Playfair Display', serif;
            font-size: 24px;
            color: #142B4A;
            margin-bottom: 8px;
        }

        @media (max-width: 920px) {
            .search-form-grid {
                grid-template-columns: 1fr 1fr;
            }
            .bus-card-main {
                grid-template-columns: 1fr;
                text-align: left;
            }
            .fare-col, .seats-col {
                text-align: left;
            }
        }

        @media (max-width: 550px) {
            .search-form-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="bus-page">

        <!-- SEARCH BAR -->
        <div class="search-banner">
            <h1>Book Your <span>Gujarat</span> Bus Journey</h1>
            <p>Select your boarding city, tourist destination, and travel date to check live seat availability</p>

            <div class="search-form-grid">
                <div class="search-field">
                    <label>From (Boarding City)</label>
                    <asp:DropDownList ID="ddlSourceCity" runat="server" CssClass="search-control"></asp:DropDownList>
                </div>

                <div class="search-field">
                    <label>To (Destination)</label>
                    <asp:DropDownList ID="ddlDestination" runat="server" CssClass="search-control"></asp:DropDownList>
                </div>

                <div class="search-field">
                    <label>Journey Date</label>
                    <asp:TextBox ID="txtJourneyDate" runat="server" CssClass="search-control" TextMode="Date"></asp:TextBox>
                </div>

                <div class="search-field">
                    <label>Bus Type</label>
                    <asp:DropDownList ID="ddlBusType" runat="server" CssClass="search-control">
                        <asp:ListItem Text="All Bus Types" Value="ALL"></asp:ListItem>
                        <asp:ListItem Text="Volvo" Value="Volvo"></asp:ListItem>
                        <asp:ListItem Text="AC Sleeper" Value="AC Sleeper"></asp:ListItem>
                        <asp:ListItem Text="AC Seater" Value="AC Seater"></asp:ListItem>
                        <asp:ListItem Text="Non-AC" Value="Non-AC"></asp:ListItem>
                    </asp:DropDownList>
                </div>

                <div>
                    <asp:Button ID="btnSearchBuses" runat="server" Text="Search Buses" CssClass="btn-search-buses" OnClick="btnSearchBuses_Click" />
                </div>
            </div>
        </div>

        <!-- RESULTS HEADER -->
        <div class="results-header">
            <div class="results-title">
                <asp:Label ID="lblRouteHeading" runat="server"></asp:Label>
            </div>
            <div class="results-sub">
                <asp:Label ID="lblBusCount" runat="server"></asp:Label>
            </div>
        </div>

        <!-- BUS RESULTS LIST -->
        <div class="bus-list">
            <asp:Repeater ID="rptBuses" runat="server">
                <ItemTemplate>
                    <div class="bus-card">
                        <div class="bus-card-main">
                            <!-- 1. Operator & Bus Type -->
                            <div>
                                <div class="bus-operator-name">
                                    <%# Eval("BusName") %>
                                    <span class="rating-badge">&#9733; <%# Eval("Rating") %></span>
                                </div>
                                <div class="bus-type-text"><%# Eval("BusType") %></div>
                                <span class="bus-number-tag"><%# Eval("BusNumber") %></span>
                            </div>

                            <!-- 2. Timings & Duration -->
                            <div class="timing-box">
                                <div class="time-col">
                                    <div class="time"><%# Eval("DepartureTime") %></div>
                                    <div class="city"><%# Eval("SourceCity") %></div>
                                </div>

                                <div class="duration-col">
                                    <span class="duration-text"><%# Eval("Duration") %></span>
                                    <div class="duration-line"></div>
                                </div>

                                <div class="time-col">
                                    <div class="time"><%# Eval("ArrivalTime") %></div>
                                    <div class="city"><%# Eval("DestinationName") %></div>
                                </div>
                            </div>

                            <!-- 3. Available Seats -->
                            <div class="seats-col">
                                <div class='<%# Convert.ToInt32(Eval("AvailableSeats")) <= 8 ? "seats-count low" : "seats-count" %>'>
                                    <%# Eval("AvailableSeats") %> Seats
                                </div>
                                <div class="seats-label">Available</div>
                            </div>

                            <!-- 4. Fare & Book Button -->
                            <div class="fare-col">
                                <div class="fare-label">Starts from</div>
                                <div class="fare-amount">&#8377;<%# Eval("Fare", "{0:0}") %></div>
                                <asp:PlaceHolder ID="phAvailable" runat="server" Visible='<%# Convert.ToInt32(Eval("AvailableSeats")) > 0 %>'>
                                    <a href='SeatSelection.aspx?routeId=<%# Eval("RouteId") %>&date=<%# Server.UrlEncode(txtJourneyDate.Text) %>' class="btn-select-seats">
                                        Select Seats &rarr;
                                    </a>
                                </asp:PlaceHolder>
                                <asp:PlaceHolder ID="phSoldOut" runat="server" Visible='<%# Convert.ToInt32(Eval("AvailableSeats")) <= 0 %>'>
                                    <span class="btn-sold-out">Sold Out</span>
                                </asp:PlaceHolder>
                            </div>
                        </div>

                        <!-- Card Footer -->
                        <div class="bus-card-footer">
                            <div>
                                <strong>Boarding:</strong> <%# Eval("BoardingPoint") %> &nbsp;|&nbsp;
                                <strong>Dropping:</strong> <%# Eval("DroppingPoint") %>
                            </div>
                            <div class="amenities-pill">
                                &#10003; <%# Eval("Amenities") %>
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <asp:Panel ID="pnlNoBuses" runat="server" Visible="false" CssClass="empty-box">
                <h3>No Buses Found for This Filter</h3>
                <p>Try selecting "All Bus Types" or another boarding city to view available buses.</p>
            </asp:Panel>
        </div>

    </div>
</asp:Content>