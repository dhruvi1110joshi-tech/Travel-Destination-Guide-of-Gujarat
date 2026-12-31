using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web.UI;

namespace TRAVEL_DESTINATION_GUIDE
{
    public partial class SeatSelection : System.Web.UI.Page
    {
        private readonly string connString = ConfigurationManager.ConnectionStrings["TravelDestinationGuideDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserEmail"] == null)
            {
                string returnUrl = Server.UrlEncode(Request.RawUrl);
                Response.Redirect("INDEX.aspx?auth=open&returnUrl=" + returnUrl);
                return;
            }

            if (!IsPostBack)
            {
                txtTicketEmail.Text = Session["UserEmail"].ToString();

                if (Session["UserMobile"] != null)
                    txtPassengerMobile.Text = Session["UserMobile"].ToString();

                LoadRouteAndBookedSeats();
            }
        }

        private void LoadRouteAndBookedSeats()
        {
            int routeId;
            DateTime journeyDate;

            if (!int.TryParse(Request.QueryString["routeId"], out routeId) ||
                !DateTime.TryParse(Request.QueryString["date"], out journeyDate))
            {
                Response.Redirect("BusSearch.aspx");
                return;
            }

            using (SqlConnection con = new SqlConnection(connString))
            {
                con.Open();

                string routeQuery = @"
                    SELECT 
                        r.RouteId, r.SourceCity, r.BoardingPoint, r.DroppingPoint,
                        r.DepartureTime, r.ArrivalTime, r.Fare,
                        b.BusName, b.BusNumber, b.BusType,
                        d.DestinationName
                    FROM Routes r
                    INNER JOIN Buses b ON r.BusId = b.BusId
                    INNER JOIN Destinations d ON r.DestinationId = d.DestinationId
                    WHERE r.RouteId = @RouteId AND r.IsActive = 1";

                using (SqlCommand cmd = new SqlCommand(routeQuery, con))
                {
                    cmd.Parameters.Add("@RouteId", SqlDbType.Int).Value = routeId;
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            lblSourceCity.Text = reader["SourceCity"].ToString();
                            lblDestinationName.Text = reader["DestinationName"].ToString();
                            lblBusName.Text = reader["BusName"].ToString();
                            lblBusType.Text = reader["BusType"].ToString();
                            lblJourneyDate.Text = journeyDate.ToString("dd MMM yyyy");
                            lblDepartureTime.Text = reader["DepartureTime"].ToString();
                            lblBoardingPoint.Text = reader["BoardingPoint"].ToString();

                            decimal fare = Convert.ToDecimal(reader["Fare"]);
                            lblFarePerSeat.Text = fare.ToString("0");
                            hfFarePerSeat.Value = fare.ToString("0.00");
                        }
                        else
                        {
                            Response.Redirect("BusSearch.aspx");
                            return;
                        }
                    }
                }

                string bookedQuery = @"
                    SELECT SelectedSeats 
                    FROM Bookings 
                    WHERE RouteId = @RouteId 
                      AND JourneyDate = @JourneyDate 
                      AND Status = N'Confirmed'";

                List<string> allBookedSeats = new List<string>();
                using (SqlCommand cmd = new SqlCommand(bookedQuery, con))
                {
                    cmd.Parameters.Add("@RouteId", SqlDbType.Int).Value = routeId;
                    cmd.Parameters.Add("@JourneyDate", SqlDbType.Date).Value = journeyDate.Date;

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            string seatsStr = reader["SelectedSeats"].ToString();
                            var seats = seatsStr.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries)
                                                .Select(s => s.Trim());
                            allBookedSeats.AddRange(seats);
                        }
                    }
                }

                hfBookedSeats.Value = string.Join(",", allBookedSeats.Distinct());
            }
        }

        protected void btnConfirmBooking_Click(object sender, EventArgs e)
        {
            int routeId;
            DateTime journeyDate;

            if (!int.TryParse(Request.QueryString["routeId"], out routeId) ||
                !DateTime.TryParse(Request.QueryString["date"], out journeyDate))
            {
                Response.Redirect("BusSearch.aspx");
                return;
            }

            string selectedSeatsRaw = hfSelectedSeats.Value.Trim();
            string passengersDataRaw = hfPassengersData.Value.Trim();
            string ticketRecipientEmail = txtTicketEmail.Text.Trim();
            string mobile = txtPassengerMobile.Text.Trim();
            string accountEmail = Session["UserEmail"].ToString();

            if (string.IsNullOrEmpty(selectedSeatsRaw) || string.IsNullOrEmpty(passengersDataRaw))
            {
                lblMessage.Text = "Please select seats and fill details for all passengers.";
                LoadRouteAndBookedSeats();
                return;
            }

            if (string.IsNullOrEmpty(ticketRecipientEmail) || !Regex.IsMatch(ticketRecipientEmail, @"^[^@\s]+@[^@\s]+\.[^@\s]+$"))
            {
                lblMessage.Text = "Please enter a valid Email ID to receive the E-Ticket.";
                LoadRouteAndBookedSeats();
                return;
            }

            if (!Regex.IsMatch(mobile, @"^[0-9]{10}$"))
            {
                lblMessage.Text = "Please enter a valid 10-digit mobile number.";
                LoadRouteAndBookedSeats();
                return;
            }

            var passengerRows = passengersDataRaw.Split(new[] { ';' }, StringSplitOptions.RemoveEmptyEntries);
            List<string> chosenSeats = new List<string>();
            List<string> formattedPassengerList = new List<string>();
            HashSet<string> uniquePassengerNames = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

            int primaryAge = 25;
            string primaryGender = "Female";

            for (int i = 0; i < passengerRows.Length; i++)
            {
                var parts = passengerRows[i].Split('|');
                if (parts.Length < 4) continue;

                string seat = parts[0].Trim();
                string pName = Regex.Replace(parts[1].Trim(), @"\s+", " ");
                int pAge;
                int.TryParse(parts[2].Trim(), out pAge);
                string pGender = parts[3].Trim();

                if (string.IsNullOrWhiteSpace(pName))
                {
                    lblMessage.Text = "Please enter Full Name for Passenger " + (i + 1) + ".";
                    LoadRouteAndBookedSeats();
                    return;
                }

                // STRICT SERVER-SIDE DUPLICATE NAME BLOCK
                if (!uniquePassengerNames.Add(pName))
                {
                    lblMessage.Text = "Same passenger name '" + pName + "' cannot be added for multiple seats. Please enter a unique name for each passenger.";
                    LoadRouteAndBookedSeats();
                    return;
                }

                if (i == 0)
                {
                    primaryAge = pAge > 0 ? pAge : 25;
                    primaryGender = pGender;
                }

                chosenSeats.Add(seat);
                formattedPassengerList.Add(pName + " (" + pAge + "Y, " + pGender + " - Seat " + seat + ")");
            }

            if (chosenSeats.Count == 0)
            {
                lblMessage.Text = "Invalid passenger details. Please try again.";
                LoadRouteAndBookedSeats();
                return;
            }

            string combinedPassengersSummary = string.Join(", ", formattedPassengerList);
            string finalSeatsString = string.Join(", ", chosenSeats);

            int newBookingId = 0;
            string busName = "", busNumber = "", busType = "", sourceCity = "", destinationName = "", boardingPoint = "", droppingPoint = "", departureTime = "", arrivalTime = "";
            decimal totalAmount = 0;

            using (SqlConnection con = new SqlConnection(connString))
            {
                con.Open();

                string checkQuery = @"
                    SELECT SelectedSeats FROM Bookings 
                    WHERE RouteId = @RouteId AND JourneyDate = @JourneyDate AND Status = N'Confirmed'";

                HashSet<string> alreadyBooked = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                using (SqlCommand checkCmd = new SqlCommand(checkQuery, con))
                {
                    checkCmd.Parameters.Add("@RouteId", SqlDbType.Int).Value = routeId;
                    checkCmd.Parameters.Add("@JourneyDate", SqlDbType.Date).Value = journeyDate.Date;
                    using (SqlDataReader r = checkCmd.ExecuteReader())
                    {
                        while (r.Read())
                        {
                            foreach (string s in r["SelectedSeats"].ToString().Split(','))
                            {
                                alreadyBooked.Add(s.Trim());
                            }
                        }
                    }
                }

                if (chosenSeats.Any(s => alreadyBooked.Contains(s)))
                {
                    lblMessage.Text = "One or more selected seats were just booked. Please select other seats.";
                    LoadRouteAndBookedSeats();
                    return;
                }

                decimal farePerSeat = 0;
                string routeInfoQuery = @"
                    SELECT r.Fare, r.SourceCity, r.BoardingPoint, r.DroppingPoint, r.DepartureTime, r.ArrivalTime,
                           b.BusName, b.BusNumber, b.BusType, d.DestinationName
                    FROM Routes r
                    INNER JOIN Buses b ON r.BusId = b.BusId
                    INNER JOIN Destinations d ON r.DestinationId = d.DestinationId
                    WHERE r.RouteId = @RouteId";

                using (SqlCommand infoCmd = new SqlCommand(routeInfoQuery, con))
                {
                    infoCmd.Parameters.Add("@RouteId", SqlDbType.Int).Value = routeId;
                    using (SqlDataReader r = infoCmd.ExecuteReader())
                    {
                        if (r.Read())
                        {
                            farePerSeat = Convert.ToDecimal(r["Fare"]);
                            sourceCity = r["SourceCity"].ToString();
                            boardingPoint = r["BoardingPoint"].ToString();
                            droppingPoint = r["DroppingPoint"].ToString();
                            departureTime = r["DepartureTime"].ToString();
                            arrivalTime = r["ArrivalTime"].ToString();
                            busName = r["BusName"].ToString();
                            busNumber = r["BusNumber"].ToString();
                            busType = r["BusType"].ToString();
                            destinationName = r["DestinationName"].ToString();
                        }
                    }
                }

                totalAmount = farePerSeat * chosenSeats.Count;

                string insertBooking = @"
                    INSERT INTO Bookings 
                    (Email, RouteId, JourneyDate, SelectedSeats, TotalSeatsCount, PassengerName, PassengerAge, PassengerGender, PassengerMobile, TotalAmount, Status)
                    OUTPUT INSERTED.BookingId
                    VALUES 
                    (@Email, @RouteId, @JourneyDate, @SelectedSeats, @TotalSeatsCount, @PassengerName, @PassengerAge, @PassengerGender, @PassengerMobile, @TotalAmount, N'Confirmed');";

                using (SqlCommand insertCmd = new SqlCommand(insertBooking, con))
                {
                    insertCmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = accountEmail;
                    insertCmd.Parameters.Add("@RouteId", SqlDbType.Int).Value = routeId;
                    insertCmd.Parameters.Add("@JourneyDate", SqlDbType.Date).Value = journeyDate.Date;
                    insertCmd.Parameters.Add("@SelectedSeats", SqlDbType.NVarChar, 100).Value = finalSeatsString;
                    insertCmd.Parameters.Add("@TotalSeatsCount", SqlDbType.Int).Value = chosenSeats.Count;
                    insertCmd.Parameters.Add("@PassengerName", SqlDbType.NVarChar, 500).Value = combinedPassengersSummary;
                    insertCmd.Parameters.Add("@PassengerAge", SqlDbType.Int).Value = primaryAge;
                    insertCmd.Parameters.Add("@PassengerGender", SqlDbType.NVarChar, 20).Value = primaryGender;
                    insertCmd.Parameters.Add("@PassengerMobile", SqlDbType.NVarChar, 15).Value = mobile;
                    insertCmd.Parameters.Add("@TotalAmount", SqlDbType.Decimal).Value = totalAmount;

                    newBookingId = Convert.ToInt32(insertCmd.ExecuteScalar());
                }
            }

            string fullBusTitle = string.IsNullOrWhiteSpace(busNumber) ? busName : (busName + " (" + busNumber + ")");
            string passengerHtmlLines = string.Join("<br/>", formattedPassengerList);

            // Send Full Boarding Pass Ticket Email
            EmailHelper.SendTicketBookedEmail(
                ticketRecipientEmail,
                "TDG-" + newBookingId,
                fullBusTitle,
                busType,
                sourceCity,
                destinationName,
                boardingPoint,
                droppingPoint,
                journeyDate.ToString("dd MMM yyyy"),
                departureTime,
                arrivalTime,
                finalSeatsString,
                passengerHtmlLines,
                mobile,
                totalAmount.ToString("0.00")
            );

            Response.Redirect("Ticket.aspx?bookingId=" + newBookingId + "&sentTo=" + Server.UrlEncode(ticketRecipientEmail));
        }
    }
}