using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace TRAVEL_DESTINATION_GUIDE
{
    public partial class MyBookings : System.Web.UI.Page
    {
        private readonly string connString =
            ConfigurationManager.ConnectionStrings["TravelDestinationGuideDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            string userEmail = GetCurrentUserEmail();
            if (string.IsNullOrEmpty(userEmail))
            {
                Response.Redirect("INDEX.aspx?auth=open&returnUrl=" + Server.UrlEncode("MyBookings.aspx"));
                return;
            }

            if (!IsPostBack)
            {
                if (Request.QueryString["booked"] == "1")
                {
                    ShowAlert("&#10004; Your bus ticket has been booked successfully!", false);
                }
                LoadMyBookings();
            }
        }

        private string GetCurrentUserEmail()
        {
            if (Session["UserEmail"] != null && !string.IsNullOrWhiteSpace(Session["UserEmail"].ToString()))
            {
                return Session["UserEmail"].ToString().Trim();
            }
            if (Session["UserId"] != null && !string.IsNullOrWhiteSpace(Session["UserId"].ToString()))
            {
                return Session["UserId"].ToString().Trim();
            }
            return string.Empty;
        }

        private void LoadMyBookings()
        {
            string userEmail = GetCurrentUserEmail();
            DataTable combinedDt = new DataTable();
            combinedDt.Columns.Add("SourceTable", typeof(string));
            combinedDt.Columns.Add("BookingId", typeof(int));
            combinedDt.Columns.Add("SourceCity", typeof(string));
            combinedDt.Columns.Add("DestinationName", typeof(string));
            combinedDt.Columns.Add("JourneyDate", typeof(DateTime));
            combinedDt.Columns.Add("BusInfo", typeof(string));
            combinedDt.Columns.Add("SelectedSeats", typeof(string));
            combinedDt.Columns.Add("TotalSeatsCount", typeof(int));
            combinedDt.Columns.Add("PassengerName", typeof(string));
            combinedDt.Columns.Add("TotalAmount", typeof(decimal));
            combinedDt.Columns.Add("Status", typeof(string));

            using (SqlConnection con = new SqlConnection(connString))
            {
                con.Open();

                // 1. Load from primary Bookings table (joined with Routes, Buses, Destinations)
                try
                {
                    string queryMain = @"
                        SELECT
                            bk.BookingId,
                            r.SourceCity,
                            d.DestinationName,
                            bk.JourneyDate,
                            (b.BusName + ' (' + b.BusType + ')') AS BusInfo,
                            bk.SelectedSeats,
                            bk.TotalSeatsCount,
                            bk.PassengerName,
                            bk.TotalAmount,
                            bk.Status
                        FROM Bookings bk
                        INNER JOIN Routes r ON bk.RouteId = r.RouteId
                        INNER JOIN Buses b ON r.BusId = b.BusId
                        INNER JOIN Destinations d ON r.DestinationId = d.DestinationId
                        WHERE bk.Email = @Email
                        ORDER BY bk.BookingId DESC";

                    using (SqlCommand cmd = new SqlCommand(queryMain, con))
                    {
                        cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userEmail;
                        using (SqlDataReader rdr = cmd.ExecuteReader())
                        {
                            while (rdr.Read())
                            {
                                combinedDt.Rows.Add(
                                    "Bookings",
                                    Convert.ToInt32(rdr["BookingId"]),
                                    rdr["SourceCity"].ToString(),
                                    rdr["DestinationName"].ToString(),
                                    Convert.ToDateTime(rdr["JourneyDate"]),
                                    rdr["BusInfo"].ToString(),
                                    rdr["SelectedSeats"].ToString(),
                                    Convert.ToInt32(rdr["TotalSeatsCount"]),
                                    rdr["PassengerName"].ToString(),
                                    Convert.ToDecimal(rdr["TotalAmount"]),
                                    rdr["Status"].ToString()
                                );
                            }
                        }
                    }
                }
                catch
                {
                }

                // 2. Fallback: also load any legacy rows from BusBookings if that table exists
                try
                {
                    string queryLegacy = @"
                        SELECT
                            BookingId,
                            FromCity,
                            DestinationName,
                            TravelDate,
                            BusType,
                            Seats,
                            PassengerName,
                            TotalFare,
                            BookingStatus
                        FROM BusBookings
                        WHERE Email = @Email
                        ORDER BY BookingId DESC";

                    using (SqlCommand cmd = new SqlCommand(queryLegacy, con))
                    {
                        cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userEmail;
                        using (SqlDataReader rdr = cmd.ExecuteReader())
                        {
                            while (rdr.Read())
                            {
                                int seats = Convert.ToInt32(rdr["Seats"]);
                                combinedDt.Rows.Add(
                                    "BusBookings",
                                    Convert.ToInt32(rdr["BookingId"]),
                                    rdr["FromCity"].ToString(),
                                    rdr["DestinationName"].ToString(),
                                    Convert.ToDateTime(rdr["TravelDate"]),
                                    rdr["BusType"].ToString(),
                                    seats + (seats > 1 ? " Seats" : " Seat"),
                                    seats,
                                    rdr["PassengerName"].ToString(),
                                    Convert.ToDecimal(rdr["TotalFare"]),
                                    rdr["BookingStatus"].ToString()
                                );
                            }
                        }
                    }
                }
                catch
                {
                }
            }

            if (combinedDt.Rows.Count == 0)
            {
                pnlEmpty.Visible = true;
                rptBookings.DataSource = null;
                rptBookings.DataBind();
            }
            else
            {
                pnlEmpty.Visible = false;
                rptBookings.DataSource = combinedDt;
                rptBookings.DataBind();
            }
        }

        protected void rptBookings_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "CancelBooking")
            {
                string[] parts = e.CommandArgument.ToString().Split('|');
                if (parts.Length != 2) return;

                string sourceTable = parts[0];
                int bookingId = Convert.ToInt32(parts[1]);
                string userEmail = GetCurrentUserEmail();

                string busName = "Gujarat Express";
                string busType = "AC Coach";
                string sourceCity = "";
                string destinationName = "";
                string boardingPoint = "";
                string droppingPoint = "";
                string travelDate = "";
                string departureTime = "";
                string arrivalTime = "";
                string seats = "";
                string passengers = "";
                string mobile = Session["UserMobile"] != null ? Session["UserMobile"].ToString() : "";
                string refundAmount = "0.00";

                using (SqlConnection con = new SqlConnection(connString))
                {
                    con.Open();

                    // 1. Fetch full ticket details before cancelling
                    if (sourceTable == "Bookings")
                    {
                        string fetchSql = @"
                            SELECT r.SourceCity, r.BoardingPoint, r.DroppingPoint, r.DepartureTime, r.ArrivalTime,
                                   bk.JourneyDate, b.BusName, b.BusNumber, b.BusType, d.DestinationName,
                                   bk.SelectedSeats, bk.PassengerName, bk.PassengerMobile, bk.TotalAmount
                            FROM Bookings bk
                            INNER JOIN Routes r ON bk.RouteId = r.RouteId
                            INNER JOIN Buses b ON r.BusId = b.BusId
                            INNER JOIN Destinations d ON r.DestinationId = d.DestinationId
                            WHERE bk.BookingId = @BookingId AND bk.Email = @Email";

                        using (SqlCommand fetchCmd = new SqlCommand(fetchSql, con))
                        {
                            fetchCmd.Parameters.Add("@BookingId", SqlDbType.Int).Value = bookingId;
                            fetchCmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userEmail;
                            using (SqlDataReader rdr = fetchCmd.ExecuteReader())
                            {
                                if (rdr.Read())
                                {
                                    string bNum = rdr["BusNumber"].ToString();
                                    busName = string.IsNullOrWhiteSpace(bNum) ? rdr["BusName"].ToString() : (rdr["BusName"].ToString() + " (" + bNum + ")");
                                    busType = rdr["BusType"].ToString();
                                    sourceCity = rdr["SourceCity"].ToString();
                                    destinationName = rdr["DestinationName"].ToString();
                                    boardingPoint = rdr["BoardingPoint"].ToString();
                                    droppingPoint = rdr["DroppingPoint"].ToString();
                                    travelDate = Convert.ToDateTime(rdr["JourneyDate"]).ToString("dd MMM yyyy");
                                    departureTime = rdr["DepartureTime"].ToString();
                                    arrivalTime = rdr["ArrivalTime"].ToString();
                                    seats = rdr["SelectedSeats"].ToString();
                                    passengers = rdr["PassengerName"].ToString();
                                    mobile = rdr["PassengerMobile"].ToString();
                                    refundAmount = Convert.ToDecimal(rdr["TotalAmount"]).ToString("0.00");
                                }
                            }
                        }
                    }
                    else
                    {
                        string fetchLegacySql = @"
                            SELECT FromCity, DestinationName, TravelDate, BusType, Seats, PassengerName, TotalFare
                            FROM BusBookings
                            WHERE BookingId = @BookingId AND Email = @Email";

                        using (SqlCommand fetchCmd = new SqlCommand(fetchLegacySql, con))
                        {
                            fetchCmd.Parameters.Add("@BookingId", SqlDbType.Int).Value = bookingId;
                            fetchCmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userEmail;
                            using (SqlDataReader rdr = fetchCmd.ExecuteReader())
                            {
                                if (rdr.Read())
                                {
                                    busName = rdr["BusType"].ToString();
                                    busType = rdr["BusType"].ToString();
                                    sourceCity = rdr["FromCity"].ToString();
                                    destinationName = rdr["DestinationName"].ToString();
                                    boardingPoint = sourceCity + " Bus Stand";
                                    droppingPoint = destinationName + " Bus Stand";
                                    travelDate = Convert.ToDateTime(rdr["TravelDate"]).ToString("dd MMM yyyy");
                                    departureTime = "Scheduled";
                                    arrivalTime = "Scheduled";
                                    seats = rdr["Seats"].ToString() + " Seat(s)";
                                    passengers = rdr["PassengerName"].ToString();
                                    refundAmount = Convert.ToDecimal(rdr["TotalFare"]).ToString("0.00");
                                }
                            }
                        }
                    }

                    // 2. Mark booking as Cancelled
                    string updateSql = sourceTable == "Bookings"
                        ? "UPDATE Bookings SET Status = N'Cancelled' WHERE BookingId = @BookingId AND Email = @Email"
                        : "UPDATE BusBookings SET BookingStatus = N'Cancelled' WHERE BookingId = @BookingId AND Email = @Email";

                    using (SqlCommand cmd = new SqlCommand(updateSql, con))
                    {
                        cmd.Parameters.Add("@BookingId", SqlDbType.Int).Value = bookingId;
                        cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userEmail;
                        cmd.ExecuteNonQuery();
                    }
                }

                // 3. Send Full Boarding Pass Ticket with RED CANCELLED STAMP
                EmailHelper.SendTicketCancelledEmail(
                    userEmail,
                    "TDG-" + bookingId,
                    busName,
                    busType,
                    sourceCity,
                    destinationName,
                    boardingPoint,
                    droppingPoint,
                    travelDate,
                    departureTime,
                    arrivalTime,
                    seats,
                    passengers,
                    mobile,
                    refundAmount
                );

                ShowAlert("Ticket #TDG-" + bookingId + " has been cancelled & cancellation ticket sent to your email.", false);
                LoadMyBookings();

                Site1 master = this.Master as Site1;
                if (master != null)
                {
                    master.UpdateHeaderState();
                }
            }
        }

        private void ShowAlert(string message, bool isError)
        {
            pnlStatus.Visible = true;
            pnlStatus.CssClass = isError ? "alert-banner alert-error" : "alert-banner alert-success";
            lblStatusMsg.Text = message;
        }
    }
}