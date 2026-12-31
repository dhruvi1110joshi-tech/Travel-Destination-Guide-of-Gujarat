<%@ Page Title="Book Bus - Travel Destination Guide" Language="C#" MasterPageFile="~/Site1.Master" AutoEventWireup="true" CodeBehind="BookBus.aspx.cs" Inherits="TRAVEL_DESTINATION_GUIDE.BookBus" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .bus-hero {
            background: linear-gradient(135deg, #142B4A 0%, #1E4270 100%);
            color: #ffffff;
            padding: 44px 20px 64px;
            text-align: center;
        }

        .bus-hero span {
            font-size: 12px;
            letter-spacing: 0.2em;
            text-transform: uppercase;
            color: #D6AD60;
            font-weight: 700;
            display: block;
            margin-bottom: 10px;
        }

        .bus-hero h1 {
            font-family: 'Playfair Display', serif;
            font-size: clamp(28px, 4vw, 42px);
            margin: 0 0 10px;
        }

        .bus-hero p {
            color: #DDE5EA;
            font-size: 15px;
            max-width: 560px;
            margin: 0 auto;
        }

        .booking-card {
            max-width: 840px;
            margin: -38px auto 60px;
            background: #ffffff;
            border-radius: 18px;
            padding: 32px 36px;
            box-shadow: 0 16px 40px rgba(20, 43, 74, 0.14);
            border-top: 5px solid #D6AD60;
        }

        .form-grid-2 {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 18px;
            margin-bottom: 16px;
        }

        .form-group {
            display: flex;
            flex-direction: column;
        }

        .form-group label {
            font-size: 13px;
            font-weight: 600;
            color: #142B4A;
            margin-bottom: 6px;
        }

        .form-control {
            padding: 11px 14px;
            border: 1.5px solid #E2E5E9;
            border-radius: 10px;
            font-size: 14px;
            font-family: 'Inter', sans-serif;
            outline: none;
            transition: 0.2s;
            background: #ffffff;
        }

        .form-control:focus {
            border-color: #D6AD60;
            box-shadow: 0 0 0 3px rgba(214, 173, 96, 0.16);
        }

        .form-control.duplicate-error {
            border-color: #DC2626 !important;
            background: #FEF2F2 !important;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.14) !important;
        }

        .passengers-section {
            background: #F8FAFC;
            border: 1.5px solid #E2E8F0;
            border-radius: 14px;
            padding: 18px 20px;
            margin: 18px 0;
        }

        .passengers-section h3 {
            font-family: 'Playfair Display', serif;
            font-size: 18px;
            color: #142B4A;
            margin: 0 0 4px;
        }

        .passengers-section p {
            font-size: 12.5px;
            color: #64748B;
            margin: 0 0 14px;
        }

        .passenger-row-grid {
            display: grid;
            grid-template-columns: 1.4fr 0.7fr 0.9fr;
            gap: 12px;
            margin-bottom: 12px;
            padding: 12px;
            background: #ffffff;
            border: 1px solid #E7E3DA;
            border-radius: 10px;
        }

        .passenger-row-grid:last-child {
            margin-bottom: 0;
        }

        .live-dup-alert {
            display: none;
            margin-top: 12px;
            padding: 10px 14px;
            background: #FEE2E2;
            border: 1.5px solid #FCA5A5;
            color: #991B1B;
            border-radius: 9px;
            font-size: 13px;
            font-weight: 600;
        }

        .live-dup-alert.show {
            display: block;
        }

        .fare-box {
            background: #FAFAF7;
            border: 1.5px solid #E7E3DA;
            border-radius: 12px;
            padding: 16px 20px;
            margin: 18px 0 22px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
        }

        .fare-box .fare-label {
            font-size: 14px;
            color: #64748B;
            font-weight: 600;
        }

        .fare-box .fare-amount {
            font-family: 'Playfair Display', serif;
            font-size: 26px;
            font-weight: 700;
            color: #142B4A;
        }

        .book-submit-btn {
            width: 100%;
            padding: 14px;
            border: none;
            border-radius: 10px;
            background: #142B4A;
            color: #ffffff;
            font-size: 15px;
            font-weight: 700;
            cursor: pointer;
            transition: 0.2s;
        }

        .book-submit-btn:hover {
            background: #D6AD60;
            color: #142B4A;
        }

        .status-msg {
            display: block;
            text-align: center;
            margin-top: 16px;
            font-size: 14px;
            font-weight: 600;
        }

        @media (max-width: 720px) {
            .form-grid-2, .passenger-row-grid {
                grid-template-columns: 1fr;
            }
            .booking-card {
                margin-left: 16px;
                margin-right: 16px;
                padding: 24px 20px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <div class="bus-hero">
        <span>Gujarat Tourist Bus Service</span>
        <h1>Book Your Journey Across Gujarat</h1>
        <p>Enter a unique name for each passenger — E-Ticket will be sent directly to your registered Email ID.</p>
    </div>

    <div class="booking-card">
        <div class="form-grid-2">
            <div class="form-group">
                <label>Boarding City (From)</label>
                <asp:DropDownList ID="ddlFromCity" runat="server" CssClass="form-control">
                    <asp:ListItem Text="Ahmedabad" Value="Ahmedabad" />
                    <asp:ListItem Text="Gandhinagar" Value="Gandhinagar" />
                    <asp:ListItem Text="Surat" Value="Surat" />
                    <asp:ListItem Text="Vadodara" Value="Vadodara" />
                    <asp:ListItem Text="Rajkot" Value="Rajkot" />
                    <asp:ListItem Text="Bhavnagar" Value="Bhavnagar" />
                    <asp:ListItem Text="Junagadh" Value="Junagadh" />
                </asp:DropDownList>
            </div>

            <div class="form-group">
                <label>Destination Place (To)</label>
                <asp:DropDownList ID="ddlDestination" runat="server" CssClass="form-control" DataTextField="DestinationName" DataValueField="DestinationId">
                </asp:DropDownList>
            </div>
        </div>

        <div class="form-grid-2">
            <div class="form-group">
                <label>Travel Date</label>
                <asp:TextBox ID="txtTravelDate" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
            </div>

            <div class="form-group">
                <label>Bus Type</label>
                <asp:DropDownList ID="ddlBusType" runat="server" CssClass="form-control" AutoPostBack="true" OnSelectedIndexChanged="UpdateSeatsOrFare_Changed">
                    <asp:ListItem Text="Volvo AC Sleeper (₹850 / seat)" Value="Volvo AC Sleeper|850" />
                    <asp:ListItem Text="Luxury AC Seater (₹600 / seat)" Value="Luxury AC Seater|600" />
                    <asp:ListItem Text="GSRTC Express Non-AC (₹350 / seat)" Value="GSRTC Express Non-AC|350" />
                </asp:DropDownList>
            </div>
        </div>

        <div class="form-grid-2">
            <div class="form-group">
                <label>Number of Seats / Passengers</label>
                <asp:DropDownList ID="ddlSeats" runat="server" CssClass="form-control" AutoPostBack="true" OnSelectedIndexChanged="UpdateSeatsOrFare_Changed">
                    <asp:ListItem Text="1 Passenger" Value="1" />
                    <asp:ListItem Text="2 Passengers" Value="2" />
                    <asp:ListItem Text="3 Passengers" Value="3" />
                    <asp:ListItem Text="4 Passengers" Value="4" />
                    <asp:ListItem Text="5 Passengers" Value="5" />
                    <asp:ListItem Text="6 Passengers" Value="6" />
                </asp:DropDownList>
            </div>

            <div class="form-group">
                <label>Contact Mobile Number</label>
                <asp:TextBox ID="txtMobile" runat="server" CssClass="form-control" MaxLength="10" placeholder="10-digit mobile number"></asp:TextBox>
            </div>
        </div>

        <div class="form-group" style="margin-bottom: 14px;">
            <label>Ticket Delivery Email (Registered Account Email)</label>
            <asp:TextBox ID="txtAccountEmail" runat="server" CssClass="form-control" ReadOnly="true"></asp:TextBox>
        </div>

        <!-- INDIVIDUAL PASSENGER DETAILS (UNIQUE NAMES REQUIRED) -->
        <div class="passengers-section">
            <h3>Passenger Details</h3>
            <p>Each seat requires a separate, unique passenger name (Passenger 1 and Passenger 2 cannot have the same name).</p>

            <asp:Repeater ID="rptPassengers" runat="server">
                <ItemTemplate>
                    <div class="passenger-row-grid">
                        <div class="form-group">
                            <label>Passenger <%# Container.ItemIndex + 1 %> Full Name</label>
                            <asp:TextBox ID="txtPName" runat="server" CssClass="form-control passenger-name-input"
                                oninput="checkDuplicatePassengerNames()"
                                onblur="checkDuplicatePassengerNames()"
                                placeholder='<%# "Enter Passenger " + (Container.ItemIndex + 1) + " full name" %>'></asp:TextBox>
                        </div>

                        <div class="form-group">
                            <label>Age</label>
                            <asp:TextBox ID="txtPAge" runat="server" CssClass="form-control" TextMode="Number" min="1" max="110" placeholder="Age"></asp:TextBox>
                        </div>

                        <div class="form-group">
                            <label>Gender</label>
                            <asp:DropDownList ID="ddlPGender" runat="server" CssClass="form-control">
                                <asp:ListItem Text="Female" Value="Female" />
                                <asp:ListItem Text="Male" Value="Male" />
                                <asp:ListItem Text="Other" Value="Other" />
                            </asp:DropDownList>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <div id="liveDupAlert" class="live-dup-alert">
                &#9888; Duplicate passenger name detected! Passenger 1, Passenger 2, etc. must each have a different name.
            </div>
        </div>

        <div class="fare-box">
            <span class="fare-label">Estimated Total Ticket Fare:</span>
            <asp:Label ID="lblTotalFare" runat="server" CssClass="fare-amount" Text="₹ 850.00"></asp:Label>
        </div>

        <asp:Button ID="btnConfirmBooking" runat="server" Text="Confirm Bus Booking &amp; Email Ticket"
            CssClass="book-submit-btn"
            OnClientClick="return validateUniquePassengersBeforeSubmit();"
            OnClick="btnConfirmBooking_Click" />

        <asp:Label ID="lblMessage" runat="server" CssClass="status-msg"></asp:Label>
    </div>

    <script type="text/javascript">
function normalizePassengerName(val) {
    return val.trim().replace(/\s+/g, " ").toLowerCase();
}

function checkDuplicatePassengerNames() {
    var inputs = document.querySelectorAll(".passenger-name-input");
    var alertBox = document.getElementById("liveDupAlert");
    var seen = {};
    var hasDuplicate = false;

    inputs.forEach(function (inp) {
        inp.classList.remove("duplicate-error");
    });

    inputs.forEach(function (inp) {
        var norm = normalizePassengerName(inp.value);
        if (norm.length > 0) {
            if (seen[norm]) {
                seen[norm].classList.add("duplicate-error");
                inp.classList.add("duplicate-error");
                hasDuplicate = true;
            } else {
                seen[norm] = inp;
            }
        }
    });

    if (alertBox) {
        if (hasDuplicate) {
            alertBox.classList.add("show");
        } else {
            alertBox.classList.remove("show");
        }
    }

    return hasDuplicate;
}

function validateUniquePassengersBeforeSubmit() {
    if (checkDuplicatePassengerNames()) {
        var firstErr = document.querySelector(".passenger-name-input.duplicate-error");
        if (firstErr) {
            firstErr.focus();
        }
        return false;
    }
    return true;
}
</script>

</asp:Content>