using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.UI;

namespace TRAVEL_DESTINATION_GUIDE
{
    public partial class Ticket : System.Web.UI.Page
    {
        private readonly string connString = ConfigurationManager.ConnectionStrings["TravelDestinationGuideDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserEmail"] == null)
            {
                Response.Redirect("INDEX.aspx?auth=open&returnUrl=" + Server.UrlEncode(Request.RawUrl));
                return;
            }

            if (!IsPostBack)
            {
                LoadTicketDetails();
            }
        }

        private List<string> ParsePassengerEntries(string rawPassengers)
        {
            List<string> result = new List<string>();
            if (string.IsNullOrWhiteSpace(rawPassengers))
            {
                return result;
            }

            if (rawPassengers.Contains("|"))
            {
                string[] pipeParts = rawPassengers.Split(new[] { '|' }, StringSplitOptions.RemoveEmptyEntries);
                foreach (string p in pipeParts)
                {
                    if (!string.IsNullOrWhiteSpace(p))
                    {
                        result.Add(p.Trim());
                    }
                }
                return result;
            }

            string[] safeParts = Regex.Split(rawPassengers, @",\s*(?![^()]*\))");
            foreach (string p in safeParts)
            {
                if (!string.IsNullOrWhiteSpace(p))
                {
                    result.Add(p.Trim());
                }
            }
            return result;
        }

        private void LoadTicketDetails()
        {
            int bookingId;
            if (!int.TryParse(Request.QueryString["bookingId"], out bookingId))
            {
                Response.Redirect("MyBookings.aspx");
                return;
            }

            string userEmail = Session["UserEmail"].ToString();

            string query = @"
                SELECT 
                    bk.BookingId, bk.Email, bk.JourneyDate, bk.SelectedSeats, bk.TotalSeatsCount,
                    bk.PassengerName, bk.PassengerAge, bk.PassengerGender, bk.PassengerMobile,
                    bk.TotalAmount, bk.Status,
                    r.SourceCity, r.BoardingPoint, r.DroppingPoint, r.DepartureTime, r.ArrivalTime,
                    b.BusName, b.BusNumber, b.BusType,
                    d.DestinationName
                FROM Bookings bk
                INNER JOIN Routes r ON bk.RouteId = r.RouteId
                INNER JOIN Buses b ON r.BusId = b.BusId
                INNER JOIN Destinations d ON r.DestinationId = d.DestinationId
                WHERE bk.BookingId = @BookingId AND bk.Email = @Email";

            using (SqlConnection con = new SqlConnection(connString))
            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                cmd.Parameters.Add("@BookingId", SqlDbType.Int).Value = bookingId;
                cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userEmail;

                con.Open();
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        string bookingStatus = reader["Status"].ToString().Trim();
                        bool isCancelled = bookingStatus.Equals("Cancelled", StringComparison.OrdinalIgnoreCase);

                        lblBookingId.Text = reader["BookingId"].ToString();
                        lblSource.Text = reader["SourceCity"].ToString();
                        lblDestination.Text = reader["DestinationName"].ToString();
                        lblDeparture.Text = reader["DepartureTime"].ToString();
                        lblArrival.Text = reader["ArrivalTime"].ToString();

                        string recipientEmail = !string.IsNullOrEmpty(Request.QueryString["sentTo"])
                            ? Request.QueryString["sentTo"]
                            : reader["Email"].ToString();

                        if (isCancelled)
                        {
                            pnlStatusBanner.CssClass = "status-banner cancelled-banner";
                            litBannerMessage.Text = "<span>&#10006; This Bus Ticket has been <strong>CANCELLED</strong>.</span>";
                            lblBannerStatus.Text = "CANCELLED";

                            pnlTicketCard.CssClass = "ticket-card cancelled-ticket";
                            lblHeaderStatusPill.Text = "CANCELLED";
                            lblHeaderStatusPill.CssClass = "ticket-status-pill cancelled";

                            lblSeats.Text = reader["SelectedSeats"] + " (CANCELLED)";
                            lblSeats.CssClass = "seat-highlight cancelled";
                            lblFareCaption.Text = "Ticket Amount (Cancelled)";
                            phPrintButton.Visible = false;
                        }
                        else
                        {
                            pnlStatusBanner.CssClass = "status-banner";
                            litBannerMessage.Text = "<span>&#10004; Booking Confirmed! E-Ticket generated &amp; sent to <strong>" + HttpUtility.HtmlEncode(recipientEmail) + "</strong></span>";
                            lblBannerStatus.Text = "CONFIRMED";

                            pnlTicketCard.CssClass = "ticket-card";
                            lblHeaderStatusPill.Text = "CONFIRMED";
                            lblHeaderStatusPill.CssClass = "ticket-status-pill";

                            lblSeats.Text = reader["SelectedSeats"].ToString();
                            lblSeats.CssClass = "seat-highlight";
                            lblFareCaption.Text = "Total Fare Paid";
                            phPrintButton.Visible = true;
                        }

                        int totalSeats = Convert.ToInt32(reader["TotalSeatsCount"]);
                        lblTotalPassengersCount.Text = totalSeats + (totalSeats > 1 ? " Passengers" : " Passenger");

                        List<string> passengerItems = ParsePassengerEntries(reader["PassengerName"].ToString());
                        StringBuilder sbPassengers = new StringBuilder();

                        string rowStatusText = isCancelled ? "CANCELLED" : "CONFIRMED";
                        string rowStatusColor = isCancelled ? "#DC2626" : "#16A34A";

                        for (int i = 0; i < passengerItems.Count; i++)
                        {
                            string pInfo = HttpUtility.HtmlEncode(passengerItems[i]);
                            sbPassengers.Append("<div class='passenger-pill-row'>");
                            sbPassengers.Append("<span>" + (i + 1) + ". " + pInfo + "</span>");
                            sbPassengers.Append("<span style='color:" + rowStatusColor + "; font-size:12.5px; font-weight:700;'>" + rowStatusText + "</span>");
                            sbPassengers.Append("</div>");
                        }
                        litPassengersList.Text = sbPassengers.ToString();

                        lblContactInfo.Text = reader["PassengerMobile"] + " | " + recipientEmail;
                        lblBusDetails.Text = reader["BusName"] + " (" + reader["BusNumber"] + " - " + reader["BusType"] + ")";
                        lblJourneyDate.Text = Convert.ToDateTime(reader["JourneyDate"]).ToString("dd MMM yyyy");
                        lblBoardingPoint.Text = reader["BoardingPoint"].ToString();
                        lblDroppingPoint.Text = reader["DroppingPoint"].ToString();
                        lblTotalAmount.Text = Convert.ToDecimal(reader["TotalAmount"]).ToString("0.00");
                    }
                    else
                    {
                        Response.Redirect("MyBookings.aspx");
                    }
                }
            }
        }
    }
}