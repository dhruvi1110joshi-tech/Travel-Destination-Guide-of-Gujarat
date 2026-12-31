<%@ Page Title="Select Seats - Travel Destination Guide" Language="C#" MasterPageFile="~/Site1.Master" AutoEventWireup="true" CodeBehind="SeatSelection.aspx.cs" Inherits="TRAVEL_DESTINATION_GUIDE.SeatSelection" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .seat-page {
            max-width: 1200px;
            margin: 30px auto 70px;
            padding: 0 20px;
        }

        .top-nav-row {
            margin-bottom: 18px;
        }

        .back-btn {
            display: inline-block;
            padding: 8px 15px;
            border-radius: 8px;
            background: #ffffff;
            border: 1.5px solid #E7E3DA;
            color: #142B4A;
            font-size: 13.5px;
            font-weight: 700;
            text-decoration: none;
            transition: 0.2s;
        }

        .back-btn:hover {
            background: #142B4A;
            color: #ffffff;
        }

        .route-summary-card {
            background: linear-gradient(135deg, #142B4A 0%, #1d3f6e 100%);
            color: #ffffff;
            border-radius: 16px;
            padding: 22px 28px;
            margin-bottom: 26px;
            border-bottom: 4px solid #D6AD60;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
        }

        .route-summary-card h1 {
            font-family: 'Playfair Display', serif;
            font-size: 26px;
            margin: 0 0 5px;
        }

        .route-summary-card h1 span {
            color: #E8C177;
        }

        .route-meta {
            font-size: 13.5px;
            color: #dce5ee;
        }

        .fare-pill {
            background: rgba(255, 255, 255, 0.12);
            border: 1px solid rgba(214, 173, 96, 0.5);
            padding: 10px 18px;
            border-radius: 12px;
            text-align: right;
        }

        .fare-pill small {
            display: block;
            font-size: 11px;
            color: #E8C177;
            text-transform: uppercase;
            letter-spacing: 0.05em;
        }

        .fare-pill strong {
            font-size: 22px;
            color: #ffffff;
        }

        .selection-grid {
            display: grid;
            grid-template-columns: 1.25fr 1.15fr;
            gap: 26px;
            align-items: start;
        }

        .bus-layout-card {
            background: #ffffff;
            border-radius: 18px;
            padding: 26px;
            border: 1.5px solid #E7E3DA;
            box-shadow: 0 8px 25px rgba(20, 43, 74, 0.07);
        }

        .legend-bar {
            display: flex;
            gap: 20px;
            flex-wrap: wrap;
            padding-bottom: 18px;
            margin-bottom: 20px;
            border-bottom: 1px solid #ECECEC;
            font-size: 13px;
            font-weight: 600;
            color: #142B4A;
        }

        .legend-item {
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .legend-box {
            width: 22px;
            height: 22px;
            border-radius: 6px;
            border: 1.5px solid #CBD5E1;
        }

        .legend-box.avail { background: #ffffff; border-color: #142B4A; }
        .legend-box.selected { background: #16A34A; border-color: #16A34A; }
        .legend-box.booked { background: #E2E8F0; border-color: #CBD5E1; }

        .decks-wrapper {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
        }

        .deck-box {
            border: 1.5px solid #E2E8F0;
            border-radius: 14px;
            padding: 16px;
            background: #FAFAF7;
        }

        .deck-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 13px;
            font-weight: 700;
            color: #142B4A;
            padding-bottom: 12px;
            margin-bottom: 14px;
            border-bottom: 1px dashed #CBD5E1;
        }

        .steering-badge {
            font-size: 11px;
            background: #142B4A;
            color: #E8C177;
            padding: 3px 8px;
            border-radius: 5px;
        }

        .seats-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 10px;
        }

        .seat-btn {
            height: 44px;
            border-radius: 8px;
            border: 1.5px solid #142B4A;
            background: #ffffff;
            color: #142B4A;
            font-size: 12.5px;
            font-weight: 700;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: 0.15s;
            user-select: none;
        }

        .seat-btn:hover:not(.booked) {
            border-color: #16A34A;
            background: #F0FDF4;
        }

        .seat-btn.selected {
            background: #16A34A;
            border-color: #16A34A;
            color: #ffffff;
            box-shadow: 0 4px 10px rgba(22, 163, 74, 0.28);
        }

        .seat-btn.booked {
            background: #E2E8F0;
            border-color: #CBD5E1;
            color: #94A3B8;
            cursor: not-allowed;
            text-decoration: line-through;
        }

        .booking-form-card {
            background: #ffffff;
            border-radius: 18px;
            padding: 26px;
            border: 1.5px solid #E7E3DA;
            border-top: 5px solid #D6AD60;
            box-shadow: 0 8px 25px rgba(20, 43, 74, 0.08);
        }

        .booking-form-card h2 {
            font-family: 'Playfair Display', serif;
            font-size: 23px;
            color: #142B4A;
            margin: 0 0 16px;
        }

        .selected-summary-box {
            background: #F8FAFC;
            border: 1px solid #E2E8F0;
            border-radius: 12px;
            padding: 14px 16px;
            margin-bottom: 18px;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            font-size: 13.5px;
            margin-bottom: 8px;
            color: #475569;
        }

        .summary-row:last-child {
            margin-bottom: 0;
            padding-top: 8px;
            border-top: 1px dashed #CBD5E1;
            font-size: 16px;
            font-weight: 700;
            color: #142B4A;
        }

        .passenger-item-card {
            background: #FAFAF7;
            border: 1.5px solid #E7E3DA;
            border-radius: 12px;
            padding: 14px;
            margin-bottom: 14px;
        }

        .passenger-item-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 13px;
            font-weight: 700;
            color: #142B4A;
            margin-bottom: 10px;
        }

        .seat-tag-badge {
            background: #16A34A;
            color: #ffffff;
            padding: 2px 9px;
            border-radius: 5px;
            font-size: 12px;
        }

        .passenger-row-grid {
            display: grid;
            grid-template-columns: 1.7fr 0.7fr 1fr;
            gap: 10px;
        }

        .empty-seat-hint {
            text-align: center;
            padding: 20px;
            background: #F8FAFC;
            border: 1.5px dashed #CBD5E1;
            border-radius: 12px;
            color: #64748B;
            font-size: 13.5px;
            margin-bottom: 16px;
        }

        .contact-section-title {
            font-size: 14px;
            font-weight: 700;
            color: #142B4A;
            margin: 18px 0 10px;
            padding-top: 14px;
            border-top: 1px solid #ECECEC;
        }

        .form-group {
            margin-bottom: 13px;
        }

        .form-group label {
            display: block;
            font-size: 12.5px;
            font-weight: 600;
            color: #142B4A;
            margin-bottom: 5px;
        }

        .form-input {
            width: 100%;
            padding: 10px 12px;
            border: 1.5px solid #E2E5E9;
            border-radius: 9px;
            font-size: 13.5px;
            outline: none;
            font-family: 'Inter', sans-serif;
            background: #ffffff;
        }

        .form-input:focus {
            border-color: #D6AD60;
        }

        .form-input.duplicate-error {
            border-color: #DC2626 !important;
            background: #FEF2F2 !important;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.14) !important;
        }

        .live-dup-alert {
            display: none;
            margin-bottom: 14px;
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

        .two-col-inputs {
            display: grid;
            grid-template-columns: 1.3fr 1fr;
            gap: 12px;
        }

        .btn-confirm-booking {
            width: 100%;
            padding: 14px;
            border: none;
            border-radius: 10px;
            background: #142B4A;
            color: #ffffff;
            font-size: 15.5px;
            font-weight: 700;
            cursor: pointer;
            margin-top: 8px;
            transition: 0.2s;
        }

        .btn-confirm-booking:hover {
            background: #D6AD60;
            color: #142B4A;
        }

        .error-label {
            display: block;
            text-align: center;
            color: #DC2626;
            font-size: 13.5px;
            font-weight: 600;
            margin-top: 12px;
        }

        @media (max-width: 920px) {
            .selection-grid { grid-template-columns: 1fr; }
        }

        @media (max-width: 550px) {
            .decks-wrapper, .passenger-row-grid, .two-col-inputs { grid-template-columns: 1fr; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="seat-page">
        <div class="top-nav-row">
            <a href="BusSearch.aspx" class="back-btn">&larr; Back to Bus Search</a>
        </div>

        <div class="route-summary-card">
            <div>
                <h1>
                    <asp:Label ID="lblSourceCity" runat="server"></asp:Label>
                    <span>&rarr;</span>
                    <asp:Label ID="lblDestinationName" runat="server"></asp:Label>
                </h1>
                <div class="route-meta">
                    <strong><asp:Label ID="lblBusName" runat="server"></asp:Label></strong>
                    (<asp:Label ID="lblBusType" runat="server"></asp:Label>) &bull;
                    Date: <strong><asp:Label ID="lblJourneyDate" runat="server"></asp:Label></strong> &bull;
                    Departure: <strong><asp:Label ID="lblDepartureTime" runat="server"></asp:Label></strong>
                </div>
            </div>
            <div class="fare-pill">
                <small>Ticket Fare / Seat</small>
                <strong>&#8377;<asp:Label ID="lblFarePerSeat" runat="server"></asp:Label></strong>
            </div>
        </div>

        <div class="selection-grid">

            <!-- LEFT: INTERACTIVE SEAT MAP -->
            <div class="bus-layout-card">
                <div class="legend-bar">
                    <div class="legend-item"><span class="legend-box avail"></span> Available</div>
                    <div class="legend-item"><span class="legend-box selected"></span> Selected</div>
                    <div class="legend-item"><span class="legend-box booked"></span> Already Booked</div>
                </div>

                <div class="decks-wrapper">
                    <div class="deck-box">
                        <div class="deck-header">
                            <span>LOWER DECK</span>
                            <span class="steering-badge">Driver &#9788;</span>
                        </div>
                        <div class="seats-grid" id="lowerDeckGrid"></div>
                    </div>

                    <div class="deck-box">
                        <div class="deck-header">
                            <span>UPPER DECK</span>
                            <span>16 Seats</span>
                        </div>
                        <div class="seats-grid" id="upperDeckGrid"></div>
                    </div>
                </div>
            </div>

            <!-- RIGHT: MULTI-PASSENGER DETAILS & CONTACT -->
            <div class="booking-form-card">
                <h2>Passenger &amp; Ticket Details</h2>

                <div class="selected-summary-box">
                    <div class="summary-row">
                        <span>Boarding Point:</span>
                        <strong><asp:Label ID="lblBoardingPoint" runat="server"></asp:Label></strong>
                    </div>
                    <div class="summary-row">
                        <span>Selected Seats:</span>
                        <strong id="displaySelectedSeats" style="color:#16A34A;">None</strong>
                    </div>
                    <div class="summary-row">
                        <span>Total Payable Amount:</span>
                        <strong id="displayTotalAmount">&#8377;0</strong>
                    </div>
                </div>

                <div id="seatConfigWrapper" style="display:none;">
                    <asp:HiddenField ID="hfSelectedSeats" runat="server" />
                    <asp:HiddenField ID="hfBookedSeats" runat="server" />
                    <asp:HiddenField ID="hfFarePerSeat" runat="server" />
                    <asp:HiddenField ID="hfPassengersData" runat="server" />
                </div>

                <div id="passengersContainer">
                    <div class="empty-seat-hint">
                        Click on one or more seats on the left (up to 6 seats) to enter each passenger's unique Name, Age &amp; Gender.
                    </div>
                </div>

                <div id="liveDupAlert" class="live-dup-alert">
                    &#9888; Same passenger name is not allowed! Passenger 1 and Passenger 2 (or any two passengers) must have different names.
                </div>

                <div class="contact-section-title">Contact Details (Ticket will be sent to this Email)</div>

                <div class="two-col-inputs">
                    <div class="form-group">
                        <label>Email ID for E-Ticket</label>
                        <asp:TextBox ID="txtTicketEmail" runat="server" CssClass="form-input" TextMode="Email" placeholder="Enter email for ticket"></asp:TextBox>
                    </div>

                    <div class="form-group">
                        <label>Mobile Number</label>
                        <asp:TextBox ID="txtPassengerMobile" runat="server" CssClass="form-input" MaxLength="10" placeholder="10-digit mobile"></asp:TextBox>
                    </div>
                </div>

                <asp:Button ID="btnConfirmBooking" runat="server" Text="Confirm Booking &amp; Send E-Ticket &rarr;" CssClass="btn-confirm-booking" OnClientClick="return collectPassengerData();" OnClick="btnConfirmBooking_Click" />

                <asp:Label ID="lblMessage" runat="server" CssClass="error-label"></asp:Label>
            </div>

        </div>
    </div>

    <script type="text/javascript">
        // @ts-nocheck
        var selectedSeats = [];
        var bookedSeats = [];
        var farePerSeat = 0;

        function getHiddenInputs() {
            var wrapper = document.getElementById("seatConfigWrapper");
            if (!wrapper) return { selected: null, booked: null, fare: null, passengers: null };
            var inputs = wrapper.getElementsByTagName("input");
            return {
                selected: inputs[0] || null,
                booked: inputs[1] || null,
                fare: inputs[2] || null,
                passengers: inputs[3] || null
            };
        }

        function normalizeName(val) {
            return val.trim().replace(/\s+/g, " ").toLowerCase();
        }

        function checkDuplicatePassengerNames() {
            var inputs = document.querySelectorAll("#passengersContainer .p-name");
            var alertBox = document.getElementById("liveDupAlert");
            var seen = {};
            var hasDuplicate = false;

            inputs.forEach(function (inp) {
                inp.classList.remove("duplicate-error");
            });

            inputs.forEach(function (inp) {
                var norm = normalizeName(inp.value);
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

        function renderDeck(containerId, prefix, count) {
            var container = document.getElementById(containerId);
            if (!container) return;
            container.innerHTML = "";

            for (var i = 1; i <= count; i++) {
                var seatCode = prefix + i;
                var btn = document.createElement("div");
                btn.className = "seat-btn";
                btn.innerText = seatCode;

                if (bookedSeats.indexOf(seatCode) !== -1) {
                    btn.classList.add("booked");
                    btn.title = "Already Booked";
                } else {
                    btn.onclick = (function (code, element) {
                        return function () {
                            toggleSeat(code, element);
                        };
                    })(seatCode, btn);
                }

                container.appendChild(btn);
            }
        }

        function toggleSeat(code, element) {
            var idx = selectedSeats.indexOf(code);
            if (idx === -1) {
                if (selectedSeats.length >= 6) {
                    alert("You can book a maximum of 6 seats in a single ticket.");
                    return;
                }
                selectedSeats.push(code);
                element.classList.add("selected");
            } else {
                selectedSeats.splice(idx, 1);
                element.classList.remove("selected");
            }
            updateSummaryAndForms();
        }

        function updateSummaryAndForms() {
            var seatsDisplay = document.getElementById("displaySelectedSeats");
            var amountDisplay = document.getElementById("displayTotalAmount");
            var hidden = getHiddenInputs();
            var container = document.getElementById("passengersContainer");

            if (!seatsDisplay || !amountDisplay || !hidden.selected || !container) return;

            var savedValues = {};
            var existingCards = container.querySelectorAll(".passenger-item-card");
            existingCards.forEach(function (card) {
                var seat = card.getAttribute("data-seat");
                savedValues[seat] = {
                    name: card.querySelector(".p-name").value,
                    age: card.querySelector(".p-age").value,
                    gender: card.querySelector(".p-gender").value
                };
            });

            container.innerHTML = "";

            if (selectedSeats.length === 0) {
                seatsDisplay.innerText = "None";
                amountDisplay.innerHTML = "&#8377;0";
                hidden.selected.value = "";

                var hint = document.createElement("div");
                hint.className = "empty-seat-hint";
                hint.innerText = "Click on one or more seats on the left (up to 6 seats) to enter each passenger's unique Name, Age & Gender.";
                container.appendChild(hint);
                checkDuplicatePassengerNames();
                return;
            }

            seatsDisplay.innerText = selectedSeats.join(", ") + " (" + selectedSeats.length + " Seat" + (selectedSeats.length > 1 ? "s" : "") + ")";
            var total = selectedSeats.length * farePerSeat;
            amountDisplay.innerHTML = "&#8377;" + total.toFixed(0);
            hidden.selected.value = selectedSeats.join(",");

            selectedSeats.forEach(function (seatCode, index) {
                var prev = savedValues[seatCode] || { name: "", age: "", gender: "Female" };

                var card = document.createElement("div");
                card.className = "passenger-item-card";
                card.setAttribute("data-seat", seatCode);

                var header = document.createElement("div");
                header.className = "passenger-item-header";

                var titleSpan = document.createElement("span");
                titleSpan.innerText = "Passenger " + (index + 1);

                var badgeSpan = document.createElement("span");
                badgeSpan.className = "seat-tag-badge";
                badgeSpan.innerText = "Seat " + seatCode;

                header.appendChild(titleSpan);
                header.appendChild(badgeSpan);

                var rowGrid = document.createElement("div");
                rowGrid.className = "passenger-row-grid";

                var nameInput = document.createElement("input");
                nameInput.type = "text";
                nameInput.className = "form-input p-name";
                nameInput.placeholder = "Unique Full Name";
                nameInput.value = prev.name;
                nameInput.addEventListener("input", checkDuplicatePassengerNames);
                nameInput.addEventListener("blur", checkDuplicatePassengerNames);

                var ageInput = document.createElement("input");
                ageInput.type = "number";
                ageInput.className = "form-input p-age";
                ageInput.placeholder = "Age";
                ageInput.min = "1";
                ageInput.max = "110";
                ageInput.value = prev.age;

                var genderSelect = document.createElement("select");
                genderSelect.className = "form-input p-gender";

                ["Female", "Male", "Other"].forEach(function (g) {
                    var opt = document.createElement("option");
                    opt.value = g;
                    opt.innerText = g;
                    if (prev.gender === g) opt.selected = true;
                    genderSelect.appendChild(opt);
                });

                rowGrid.appendChild(nameInput);
                rowGrid.appendChild(ageInput);
                rowGrid.appendChild(genderSelect);

                card.appendChild(header);
                card.appendChild(rowGrid);
                container.appendChild(card);
            });

            checkDuplicatePassengerNames();
        }

        function collectPassengerData() {
            var hidden = getHiddenInputs();
            if (selectedSeats.length === 0) {
                alert("Please select at least 1 seat from the bus layout.");
                return false;
            }

            if (checkDuplicatePassengerNames()) {
                alert("Passenger 1 and Passenger 2 (or any two passengers) cannot have the same name. Please enter a unique name for each passenger.");
                var firstErr = document.querySelector("#passengersContainer .p-name.duplicate-error");
                if (firstErr) firstErr.focus();
                return false;
            }

            var container = document.getElementById("passengersContainer");
            var cards = container.querySelectorAll(".passenger-item-card");
            var records = [];
            var seenNames = {};

            for (var i = 0; i < cards.length; i++) {
                var seat = cards[i].getAttribute("data-seat");
                var nameInput = cards[i].querySelector(".p-name");
                var name = nameInput.value.trim();
                var age = cards[i].querySelector(".p-age").value.trim();
                var gender = cards[i].querySelector(".p-gender").value;

                if (!name) {
                    alert("Please enter Full Name for Passenger " + (i + 1) + " (Seat " + seat + ").");
                    nameInput.focus();
                    return false;
                }

                var norm = normalizeName(name);
                if (seenNames[norm]) {
                    nameInput.classList.add("duplicate-error");
                    alert("Duplicate name '" + name + "' is not allowed. Please enter a different name for Passenger " + (i + 1) + ".");
                    nameInput.focus();
                    return false;
                }
                seenNames[norm] = true;

                if (!age || parseInt(age, 10) < 1 || parseInt(age, 10) > 110) {
                    alert("Please enter a valid Age for Passenger " + (i + 1) + " (Seat " + seat + ").");
                    return false;
                }

                records.push(seat + "|" + name.replace(/[|;]/g, " ") + "|" + age + "|" + gender);
            }

            if (hidden.passengers) {
                hidden.passengers.value = records.join(";");
            }
            return true;
        }

        window.addEventListener("load", function () {
            var hidden = getHiddenInputs();
            if (hidden.booked && hidden.booked.value) {
                bookedSeats = hidden.booked.value.split(",").map(function (s) {
                    return s.trim();
                });
            }
            if (hidden.fare && hidden.fare.value) {
                farePerSeat = parseFloat(hidden.fare.value) || 0;
            }

            renderDeck("lowerDeckGrid", "L", 16);
            renderDeck("upperDeckGrid", "U", 16);
        });
    </script>
</asp:Content>