<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="AdminDashboard.aspx.cs" Inherits="TRAVEL_DESTINATION_GUIDE.AdminDashboard" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Admin Control Center - Travel Destination Guide</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet" />
    <style>
        :root {
            --navy: #0F2342;
            --navy-mid: #193764;
            --gold: #D6AD60;
            --gold-soft: #F7E8C3;
            --bg: #F1F5F9;
            --surface: #FFFFFF;
            --text: #0F172A;
            --muted: #64748B;
            --border: #E2E8F0;
            --green: #16A34A;
            --red: #DC2626;
        }
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Plus Jakarta Sans', sans-serif; }
        body { background: var(--bg); color: var(--text); min-height: 100vh; }

        /* TOP HEADER BAR */
        .admin-header {
            background: linear-gradient(135deg, var(--navy) 0%, #0B192E 100%);
            color: #fff;
            padding: 16px 32px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            border-bottom: 3px solid var(--gold);
        }
        .brand-box { display: flex; align-items: center; gap: 12px; }
        .brand-badge {
            background: var(--gold);
            color: var(--navy);
            font-size: 11px;
            font-weight: 800;
            padding: 4px 10px;
            border-radius: 6px;
            letter-spacing: 0.8px;
        }
        .brand-box h1 { font-size: 19px; font-weight: 800; }

        .header-right { display: flex; align-items: center; gap: 14px; }
        .admin-pill {
            background: rgba(255,255,255,0.1);
            border: 1px solid rgba(214,173,96,0.45);
            color: var(--gold-soft);
            padding: 6px 14px;
            border-radius: 999px;
            font-size: 13px;
            font-weight: 700;
        }
        .site-btn {
            background: rgba(255,255,255,0.12);
            color: #fff;
            text-decoration: none;
            padding: 8px 14px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 700;
        }
        .site-btn:hover { background: rgba(255,255,255,0.2); }
        .logout-btn {
            background: var(--red);
            color: #fff;
            border: none;
            padding: 8px 16px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
        }
        .logout-btn:hover { background: #B91C1C; }

        /* TOP NAVIGATION TABS (ALL 5 BUTTONS) */
        .tab-bar {
            background: var(--surface);
            padding: 12px 32px;
            border-bottom: 1px solid var(--border);
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            box-shadow: 0 2px 8px rgba(15, 35, 66, 0.04);
        }
        .tab-btn {
            background: #F8FAFC;
            color: #334155;
            border: 1.5px solid var(--border);
            padding: 10px 18px;
            border-radius: 10px;
            font-size: 13.5px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s ease;
        }
        .tab-btn:hover { border-color: var(--navy); color: var(--navy); }
        .tab-btn.active {
            background: linear-gradient(135deg, var(--navy) 0%, var(--navy-mid) 100%);
            color: var(--gold-soft);
            border-color: var(--gold);
        }

        /* CONTAINER */
        .container { max-width: 1320px; margin: 26px auto; padding: 0 24px 50px; }

        .alert-msg {
            display: block;
            padding: 13px 18px;
            border-radius: 10px;
            font-size: 14px;
            font-weight: 700;
            margin-bottom: 20px;
        }
        .alert-success { background: #DCFCE7; color: #166534; border: 1px solid #86EFAC; }
        .alert-error { background: #FEE2E2; color: #991B1B; border: 1px solid #FCA5A5; }

        /* KPI CARDS */
        .kpi-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
            gap: 18px;
            margin-bottom: 24px;
        }
        .kpi-card {
            background: var(--surface);
            padding: 20px;
            border-radius: 14px;
            border: 1px solid var(--border);
            border-left: 5px solid var(--navy);
            box-shadow: 0 4px 12px rgba(15, 35, 66, 0.04);
        }
        .kpi-card.gold { border-left-color: var(--gold); }
        .kpi-card.green { border-left-color: var(--green); }
        .kpi-label { font-size: 12px; font-weight: 700; color: var(--muted); text-transform: uppercase; }
        .kpi-val { font-size: 28px; font-weight: 800; color: var(--navy); margin-top: 6px; }

        /* CARDS & FORMS */
        .panel-card {
            background: var(--surface);
            border-radius: 15px;
            padding: 24px;
            border: 1px solid var(--border);
            box-shadow: 0 5px 18px rgba(15, 35, 66, 0.04);
            margin-bottom: 24px;
        }
        .panel-head {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            padding-bottom: 14px;
            margin-bottom: 18px;
            border-bottom: 1px solid var(--border);
        }
        .panel-head h2 { font-size: 18px; font-weight: 800; color: var(--navy); }

        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 14px;
            margin-bottom: 16px;
        }
        .field label {
            display: block;
            font-size: 12px;
            font-weight: 700;
            color: var(--navy);
            margin-bottom: 5px;
        }
        .ctrl {
            width: 100%;
            padding: 10px 12px;
            border: 1.5px solid var(--border);
            border-radius: 9px;
            font-size: 13.5px;
            background: #fff;
        }
        .ctrl:focus { outline: none; border-color: var(--navy); }

        .primary-btn {
            background: linear-gradient(135deg, var(--navy) 0%, var(--navy-mid) 100%);
            color: var(--gold-soft);
            border: 1px solid var(--gold);
            padding: 11px 22px;
            border-radius: 9px;
            font-size: 13.5px;
            font-weight: 800;
            cursor: pointer;
        }
        .primary-btn:hover { opacity: 0.93; }
        .cancel-edit-btn {
            background: #E2E8F0;
            color: #334155;
            border: none;
            padding: 11px 18px;
            border-radius: 9px;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            margin-left: 8px;
        }

        /* TABLE */
        .table-wrap { overflow-x: auto; }
        table.data-table { width: 100%; border-collapse: collapse; font-size: 13.5px; }
        table.data-table th {
            background: #F8FAFC;
            color: var(--navy);
            font-weight: 800;
            text-align: left;
            padding: 12px 14px;
            border-bottom: 2px solid var(--border);
            white-space: nowrap;
        }
        table.data-table td {
            padding: 11px 14px;
            border-bottom: 1px solid var(--border);
            vertical-align: middle;
        }
        table.data-table tr:hover { background: #F8FAFC; }

        .badge {
            display: inline-block;
            padding: 4px 10px;
            border-radius: 999px;
            font-size: 11.5px;
            font-weight: 700;
        }
        .badge-green { background: #DCFCE7; color: #166534; }
        .badge-red { background: #FEE2E2; color: #991B1B; }
        .badge-gold { background: #FEF3C7; color: #92400E; }
        .badge-blue { background: #DBEAFE; color: #1E40AF; }

        .grid-btn {
            padding: 5px 10px;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 700;
            border: none;
            cursor: pointer;
            margin-right: 4px;
        }
        .btn-edit { background: #DBEAFE; color: #1E40AF; }
        .btn-toggle { background: #FEF3C7; color: #92400E; }
        .btn-del { background: #FEE2E2; color: #991B1B; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <!-- HEADER -->
        <header class="admin-header">
            <div class="brand-box">
                <span class="brand-badge">ADMIN PANEL</span>
                <h1>Travel Destination Guide — Control Center</h1>
            </div>
            <div class="header-right">
                <div class="admin-pill">Welcome, <asp:Label ID="lblAdminName" runat="server" Text="Admin_781012" /></div>
                <a href="INDEX.aspx" target="_blank" class="site-btn">View Website</a>
                <asp:Button ID="btnLogout" runat="server" Text="Logout" CssClass="logout-btn" OnClick="btnLogout_Click" CausesValidation="false" />
            </div>
        </header>

        <!-- TOP NAVIGATION BUTTONS -->
        <nav class="tab-bar">
            <asp:Button ID="btnTabOverview" runat="server" Text="Dashboard Overview" CssClass="tab-btn active" CommandArgument="Overview" OnClick="SwitchTab_Click" CausesValidation="false" />
            <asp:Button ID="btnTabDestinations" runat="server" Text="Manage Destinations" CssClass="tab-btn" CommandArgument="Destinations" OnClick="SwitchTab_Click" CausesValidation="false" />
            <asp:Button ID="btnTabBuses" runat="server" Text="Manage Buses & Routes" CssClass="tab-btn" CommandArgument="Buses" OnClick="SwitchTab_Click" CausesValidation="false" />
            <asp:Button ID="btnTabBookings" runat="server" Text="All Ticket Bookings" CssClass="tab-btn" CommandArgument="Bookings" OnClick="SwitchTab_Click" CausesValidation="false" />
            <asp:Button ID="btnTabUsers" runat="server" Text="Users & Login History" CssClass="tab-btn" CommandArgument="Users" OnClick="SwitchTab_Click" CausesValidation="false" />
        </nav>

        <div class="container">
            <asp:Panel ID="pnlAlert" runat="server" Visible="false">
                <asp:Label ID="lblAlert" runat="server" CssClass="alert-msg alert-success" />
            </asp:Panel>

            <!-- ==================== 1. DASHBOARD OVERVIEW ==================== -->
            <asp:Panel ID="pnlOverview" runat="server" Visible="true">
                <div class="kpi-grid">
                    <div class="kpi-card">
                        <div class="kpi-label">Registered Users</div>
                        <div class="kpi-val"><asp:Label ID="lblTotalUsers" runat="server" Text="0" /></div>
                    </div>
                    <div class="kpi-card gold">
                        <div class="kpi-label">Active Destinations</div>
                        <div class="kpi-val"><asp:Label ID="lblTotalDestinations" runat="server" Text="0" /></div>
                    </div>
                    <div class="kpi-card">
                        <div class="kpi-label">Active Bus Routes</div>
                        <div class="kpi-val"><asp:Label ID="lblTotalRoutes" runat="server" Text="0" /></div>
                    </div>
                    <div class="kpi-card green">
                        <div class="kpi-label">Confirmed Tickets</div>
                        <div class="kpi-val"><asp:Label ID="lblConfirmedBookings" runat="server" Text="0" /></div>
                    </div>
                    <div class="kpi-card gold">
                        <div class="kpi-label">Total Revenue</div>
                        <div class="kpi-val">₹ <asp:Label ID="lblTotalRevenue" runat="server" Text="0" /></div>
                    </div>
                </div>

                <div class="panel-card">
                    <div class="panel-head">
                        <h2>Recent Bus Ticket Bookings</h2>
                    </div>
                    <div class="table-wrap">
                        <asp:GridView ID="gvRecentBookings" runat="server" AutoGenerateColumns="False" CssClass="data-table" GridLines="None" EmptyDataText="No bookings found.">
                            <Columns>
                                <asp:BoundField DataField="BookingId" HeaderText="PNR" DataFormatString="TDG-{0}" />
                                <asp:BoundField DataField="Email" HeaderText="User Email" />
                                <asp:BoundField DataField="RouteInfo" HeaderText="Route" />
                                <asp:BoundField DataField="JourneyDate" HeaderText="Journey Date" DataFormatString="{0:dd MMM yyyy}" />
                                <asp:BoundField DataField="SelectedSeats" HeaderText="Seats" />
                                <asp:BoundField DataField="TotalAmount" HeaderText="Fare" DataFormatString="₹ {0:0.00}" />
                                <asp:TemplateField HeaderText="Status">
                                    <ItemTemplate>
                                        <span class='<%# Eval("Status").ToString() == "Confirmed" ? "badge badge-green" : "badge badge-red" %>'>
                                            <%# Eval("Status") %>
                                        </span>
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>

                <div class="panel-card">
                    <div class="panel-head">
                        <h2>Recent Login History</h2>
                    </div>
                    <div class="table-wrap">
                        <asp:GridView ID="gvRecentLogins" runat="server" AutoGenerateColumns="False" CssClass="data-table" GridLines="None" EmptyDataText="No login records found.">
                            <Columns>
                                <asp:BoundField DataField="Email" HeaderText="Email / Admin ID" />
                                <asp:BoundField DataField="LoginTime" HeaderText="Login Time" DataFormatString="{0:dd MMM yyyy, hh:mm:ss tt}" />
                                <asp:BoundField DataField="IpAddress" HeaderText="IP Address" />
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </asp:Panel>

            <!-- ==================== 2. MANAGE DESTINATIONS ==================== -->
            <asp:Panel ID="pnlDestinations" runat="server" Visible="false">
                <div class="panel-card">
                    <div class="panel-head">
                        <h2><asp:Label ID="lblDestFormTitle" runat="server" Text="Add New Gujarat Destination" /></h2>
                    </div>
                    <asp:HiddenField ID="hfEditDestinationId" runat="server" Value="" />
                    <div class="form-grid">
                        <div class="field">
                            <label>Destination Name *</label>
                            <asp:TextBox ID="txtDestName" runat="server" CssClass="ctrl" placeholder="e.g., Somnath Temple" />
                        </div>
                        <div class="field">
                            <label>Category *</label>
                            <asp:DropDownList ID="ddlDestCategory" runat="server" CssClass="ctrl" />
                        </div>
                        <div class="field">
                            <label>Best Time to Visit *</label>
                            <asp:TextBox ID="txtBestTime" runat="server" CssClass="ctrl" placeholder="e.g., October to March" />
                        </div>
                        <div class="field">
                            <label>Image Path *</label>
                            <asp:TextBox ID="txtDestImage" runat="server" CssClass="ctrl" placeholder="e.g., images/somnath.jpg" />
                        </div>
                    </div>
                    <asp:Button ID="btnAddDestination" runat="server" Text="Save Destination" CssClass="primary-btn" OnClick="btnAddDestination_Click" CausesValidation="false" />
                    <asp:Button ID="btnCancelEdit" runat="server" Text="Cancel Edit" CssClass="cancel-edit-btn" Visible="false" OnClick="btnCancelEdit_Click" CausesValidation="false" />
                </div>

                <div class="panel-card">
                    <div class="panel-head">
                        <h2>All Gujarat Destinations</h2>
                    </div>
                    <div class="table-wrap">
                        <asp:GridView ID="gvDestinations" runat="server" AutoGenerateColumns="False" CssClass="data-table" GridLines="None" OnRowCommand="gvDestinations_RowCommand" EmptyDataText="No destinations found.">
                            <Columns>
                                <asp:BoundField DataField="DestinationId" HeaderText="ID" />
                                <asp:BoundField DataField="DestinationName" HeaderText="Destination Name" />
                                <asp:BoundField DataField="CategoryName" HeaderText="Category" />
                                <asp:BoundField DataField="BestTimeToVisit" HeaderText="Best Time to Visit" />
                                <asp:BoundField DataField="ImagePath" HeaderText="Image Path" />
                                <asp:TemplateField HeaderText="Status">
                                    <ItemTemplate>
                                        <span class='<%# Convert.ToBoolean(Eval("IsActive")) ? "badge badge-green" : "badge badge-red" %>'>
                                            <%# Convert.ToBoolean(Eval("IsActive")) ? "Active" : "Hidden" %>
                                        </span>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField HeaderText="Actions">
                                    <ItemTemplate>
                                        <asp:Button ID="btnEditDest" runat="server" Text="Edit" CommandName="EditDest" CommandArgument='<%# Eval("DestinationId") %>' CssClass="grid-btn btn-edit" CausesValidation="false" />
                                        <asp:Button ID="btnToggleDest" runat="server" Text="Toggle Active" CommandName="ToggleDest" CommandArgument='<%# Eval("DestinationId") %>' CssClass="grid-btn btn-toggle" CausesValidation="false" />
                                        <asp:Button ID="btnDeleteDest" runat="server" Text="Delete" CommandName="DeleteDest" CommandArgument='<%# Eval("DestinationId") %>' CssClass="grid-btn btn-del" CausesValidation="false" OnClientClick="return confirm('Delete this destination permanently?');" />
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </asp:Panel>

            <!-- ==================== 3. MANAGE BUSES & ROUTES ==================== -->
            <asp:Panel ID="pnlBuses" runat="server" Visible="false">
                <div class="panel-card">
                    <div class="panel-head">
                        <h2>Add New Bus &amp; Route</h2>
                    </div>
                    <div class="form-grid">
                        <div class="field">
                            <label>Bus Operator Name *</label>
                            <asp:TextBox ID="txtBusName" runat="server" CssClass="ctrl" placeholder="e.g., Patel Tours & Travels" />
                        </div>
                        <div class="field">
                            <label>Bus Number *</label>
                            <asp:TextBox ID="txtBusNumber" runat="server" CssClass="ctrl" placeholder="e.g., GJ-01-XX-7810" />
                        </div>
                        <div class="field">
                            <label>Bus Type *</label>
                            <asp:DropDownList ID="ddlBusType" runat="server" CssClass="ctrl">
                                <asp:ListItem Text="AC Sleeper (2+1)" Value="AC Sleeper (2+1)" />
                                <asp:ListItem Text="AC Seater (2+2)" Value="AC Seater (2+2)" />
                                <asp:ListItem Text="Non-AC Sleeper" Value="Non-AC Sleeper" />
                                <asp:ListItem Text="GSRTC Volvo AC" Value="GSRTC Volvo AC" />
                            </asp:DropDownList>
                        </div>
                        <div class="field">
                            <label>Source City (From) *</label>
                            <asp:TextBox ID="txtSourceCity" runat="server" CssClass="ctrl" placeholder="e.g., Ahmedabad" />
                        </div>
                        <div class="field">
                            <label>Destination (To) *</label>
                            <asp:DropDownList ID="ddlRouteDestination" runat="server" CssClass="ctrl" />
                        </div>
                        <div class="field">
                            <label>Boarding Point *</label>
                            <asp:TextBox ID="txtBoardingPoint" runat="server" CssClass="ctrl" placeholder="e.g., Geeta Mandir / Paldi" />
                        </div>
                        <div class="field">
                            <label>Dropping Point *</label>
                            <asp:TextBox ID="txtDroppingPoint" runat="server" CssClass="ctrl" placeholder="e.g., Main Bus Stand" />
                        </div>
                        <div class="field">
                            <label>Departure Time *</label>
                            <asp:TextBox ID="txtDepartureTime" runat="server" CssClass="ctrl" placeholder="e.g., 10:30 PM" />
                        </div>
                        <div class="field">
                            <label>Arrival Time *</label>
                            <asp:TextBox ID="txtArrivalTime" runat="server" CssClass="ctrl" placeholder="e.g., 06:00 AM" />
                        </div>
                        <div class="field">
                            <label>Ticket Fare (₹) *</label>
                            <asp:TextBox ID="txtFare" runat="server" CssClass="ctrl" placeholder="e.g., 650" />
                        </div>
                    </div>
                    <asp:Button ID="btnAddBusRoute" runat="server" Text="Add Bus & Route" CssClass="primary-btn" OnClick="btnAddBusRoute_Click" CausesValidation="false" />
                </div>

                <div class="panel-card">
                    <div class="panel-head">
                        <h2>Active Bus Routes</h2>
                    </div>
                    <div class="table-wrap">
                        <asp:GridView ID="gvRoutes" runat="server" AutoGenerateColumns="False" CssClass="data-table" GridLines="None" OnRowCommand="gvRoutes_RowCommand" EmptyDataText="No active routes found.">
                            <Columns>
                                <asp:BoundField DataField="RouteId" HeaderText="Route ID" />
                                <asp:BoundField DataField="BusName" HeaderText="Bus Name" />
                                <asp:BoundField DataField="BusNumber" HeaderText="Bus Number" />
                                <asp:BoundField DataField="BusType" HeaderText="Bus Type" />
                                <asp:BoundField DataField="SourceCity" HeaderText="From" />
                                <asp:BoundField DataField="DestinationName" HeaderText="To" />
                                <asp:BoundField DataField="DepartureTime" HeaderText="Departure" />
                                <asp:BoundField DataField="Fare" HeaderText="Fare" DataFormatString="₹ {0:0}" />
                                <asp:TemplateField HeaderText="Action">
                                    <ItemTemplate>
                                        <asp:Button ID="btnDelRoute" runat="server" Text="Deactivate" CommandName="DeleteRoute" CommandArgument='<%# Eval("RouteId") %>' CssClass="grid-btn btn-del" CausesValidation="false" OnClientClick="return confirm('Deactivate this route?');" />
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </asp:Panel>

            <!-- ==================== 4. ALL TICKET BOOKINGS ==================== -->
            <asp:Panel ID="pnlBookings" runat="server" Visible="false">
                <div class="panel-card">
                    <div class="panel-head">
                        <h2>All Ticket Bookings</h2>
                        <asp:DropDownList ID="ddlBookingFilter" runat="server" CssClass="ctrl" style="width:190px;" AutoPostBack="true" OnSelectedIndexChanged="ddlBookingFilter_SelectedIndexChanged">
                            <asp:ListItem Text="All Bookings" Value="ALL" />
                            <asp:ListItem Text="Confirmed Only" Value="Confirmed" />
                            <asp:ListItem Text="Cancelled Only" Value="Cancelled" />
                        </asp:DropDownList>
                    </div>
                    <div class="table-wrap">
                        <asp:GridView ID="gvAllBookings" runat="server" AutoGenerateColumns="False" CssClass="data-table" GridLines="None" OnRowCommand="gvAllBookings_RowCommand" EmptyDataText="No bookings found.">
                            <Columns>
                                <asp:BoundField DataField="BookingId" HeaderText="PNR" DataFormatString="TDG-{0}" />
                                <asp:BoundField DataField="Email" HeaderText="Account Email" />
                                <asp:BoundField DataField="PassengerName" HeaderText="Passengers" />
                                <asp:BoundField DataField="RouteInfo" HeaderText="Route" />
                                <asp:BoundField DataField="JourneyDate" HeaderText="Journey Date" DataFormatString="{0:dd MMM yyyy}" />
                                <asp:BoundField DataField="SelectedSeats" HeaderText="Seats" />
                                <asp:BoundField DataField="TotalAmount" HeaderText="Amount" DataFormatString="₹ {0:0.00}" />
                                <asp:TemplateField HeaderText="Status">
                                    <ItemTemplate>
                                        <span class='<%# Eval("Status").ToString() == "Confirmed" ? "badge badge-green" : "badge badge-red" %>'>
                                            <%# Eval("Status") %>
                                        </span>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField HeaderText="Action">
                                    <ItemTemplate>
                                        <asp:Button ID="btnAdminCancel" runat="server" Text="Cancel Ticket" CommandName="AdminCancel" CommandArgument='<%# Eval("BookingId") %>' CssClass="grid-btn btn-del" CausesValidation="false" Visible='<%# Eval("Status").ToString() == "Confirmed" %>' OnClientClick="return confirm('Cancel this ticket and send Red Cancelled Boarding Pass email to user?');" />
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </asp:Panel>

            <!-- ==================== 5. USERS & LOGIN HISTORY ==================== -->
            <asp:Panel ID="pnlUsers" runat="server" Visible="false">
                <div class="panel-card">
                    <div class="panel-head">
                        <h2>Registered Users &amp; Admin</h2>
                    </div>
                    <div class="table-wrap">
                        <asp:GridView ID="gvUsers" runat="server" AutoGenerateColumns="False" CssClass="data-table" GridLines="None" EmptyDataText="No users found.">
                            <Columns>
                                <asp:BoundField DataField="FullName" HeaderText="Full Name" />
                                <asp:BoundField DataField="Email" HeaderText="Email / Admin ID" />
                                <asp:BoundField DataField="Mobile" HeaderText="Mobile" />
                                <asp:TemplateField HeaderText="Role">
                                    <ItemTemplate>
                                        <span class='<%# Eval("Role").ToString() == "Admin" ? "badge badge-gold" : "badge badge-blue" %>'>
                                            <%# Eval("Role") %>
                                        </span>
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>

                <div class="panel-card">
                    <div class="panel-head">
                        <h2>Login History (Admin_781012 + All Users)</h2>
                    </div>
                    <div class="table-wrap">
                        <asp:GridView ID="gvFullLoginHistory" runat="server" AutoGenerateColumns="False" CssClass="data-table" GridLines="None" EmptyDataText="No login logs found.">
                            <Columns>
                                <asp:BoundField DataField="Email" HeaderText="Email / Admin ID" />
                                <asp:BoundField DataField="LoginTime" HeaderText="Login Date & Time" DataFormatString="{0:dd MMM yyyy, hh:mm:ss tt}" />
                                <asp:BoundField DataField="IpAddress" HeaderText="IP Address" />
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </asp:Panel>
        </div>
    </form>
</body>
</html>