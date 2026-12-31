using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace TRAVEL_DESTINATION_GUIDE
{
    public partial class BookBus : System.Web.UI.Page
    {
        private readonly string connString =
            ConfigurationManager.ConnectionStrings["TravelDestinationGuideDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserEmail"] == null)
            {
                Response.Redirect("INDEX.aspx?auth=open&returnUrl=" + Server.UrlEncode("BookBus.aspx"));
                return;
            }

            if (!IsPostBack)
            {
                txtAccountEmail.Text = Session["UserEmail"].ToString();
                if (Session["UserMobile"] != null)
                {
                    txtMobile.Text = Session["UserMobile"].ToString();
                }

                txtTravelDate.Text = DateTime.Today.AddDays(1).ToString("yyyy-MM-dd");
                LoadDestinationsDropdown();

                if (!string.IsNullOrEmpty(Request.QueryString["destId"]))
                {
                    string destId = Request.QueryString["destId"];
                    if (ddlDestination.Items.FindByValue(destId) != null)
                    {
                        ddlDestination.SelectedValue = destId;
                    }
                }

                BindPassengerRows(Convert.ToInt32(ddlSeats.SelectedValue));
                CalculateTotalFare();
            }
        }

        private void LoadDestinationsDropdown()
        {
            using (SqlConnection con = new SqlConnection(connString))
            using (SqlCommand cmd = new SqlCommand("SELECT DestinationId, DestinationName FROM Destinations WHERE IsActive = 1 ORDER BY DestinationName ASC", con))
            using (SqlDataAdapter da = new SqlDataAdapter(cmd))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);
                ddlDestination.DataSource = dt;
                ddlDestination.DataBind();
            }
        }

        private void BindPassengerRows(int count)
        {
            List<int> rows = new List<int>();
            for (int i = 1; i <= count; i++)
            {
                rows.Add(i);
            }
            rptPassengers.DataSource = rows;
            rptPassengers.DataBind();

            if (rptPassengers.Items.Count > 0 && Session["UserName"] != null)
            {
                TextBox firstNameBox = rptPassengers.Items[0].FindControl("txtPName") as TextBox;
                if (firstNameBox != null && string.IsNullOrWhiteSpace(firstNameBox.Text))
                {
                    firstNameBox.Text = Session["UserName"].ToString();
                }
            }
        }

        protected void UpdateSeatsOrFare_Changed(object sender, EventArgs e)
        {
            lblMessage.Text = string.Empty;
            int seats = Convert.ToInt32(ddlSeats.SelectedValue);
            BindPassengerRows(seats);
            CalculateTotalFare();
        }

        private decimal CalculateTotalFare()
        {
            string[] parts = ddlBusType.SelectedValue.Split('|');
            decimal ratePerSeat = parts.Length > 1 ? Convert.ToDecimal(parts[1]) : 850m;
            int seats = Convert.ToInt32(ddlSeats.SelectedValue);
            decimal total = ratePerSeat * seats;
            lblTotalFare.Text = "₹ " + total.ToString("N2");
            return total;
        }

        protected void btnConfirmBooking_Click(object sender, EventArgs e)
        {
            string mobile = txtMobile.Text.Trim();
            string email = Session["UserEmail"].ToString().Trim();
            string fromCity = ddlFromCity.SelectedValue;

            if (ddlDestination.SelectedItem == null)
            {
                ShowError("Please select a destination.");
                return;
            }

            int destinationId = Convert.ToInt32(ddlDestination.SelectedValue);
            string destinationName = ddlDestination.SelectedItem.Text;

            if (string.IsNullOrEmpty(mobile) || string.IsNullOrEmpty(txtTravelDate.Text))
            {
                ShowError("Please fill mobile number and travel date.");
                return;
            }

            if (!Regex.IsMatch(mobile, @"^[0-9]{10}$"))
            {
                ShowError("Please enter a valid 10-digit mobile number.");
                return;
            }

            DateTime travelDate;
            if (!DateTime.TryParse(txtTravelDate.Text, out travelDate) || travelDate.Date < DateTime.Today)
            {
                ShowError("Please select today or a future travel date.");
                return;
            }

            HashSet<string> uniqueNames = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            List<string> formattedPassengers = new List<string>();
            List<string> seatLabels = new List<string>();
            string firstPassengerAge = "25";
            string firstPassengerGender = "Female";

            for (int i = 0; i < rptPassengers.Items.Count; i++)
            {
                RepeaterItem item = rptPassengers.Items[i];
                TextBox txtName = item.FindControl("txtPName") as TextBox;
                TextBox txtAge = item.FindControl("txtPAge") as TextBox;
                DropDownList ddlGender = item.FindControl("ddlPGender") as DropDownList;

                string pName = txtName != null ? txtName.Text.Trim() : string.Empty;
                string pAge = txtAge != null ? txtAge.Text.Trim() : string.Empty;
                string pGender = ddlGender != null ? ddlGender.SelectedValue : "Female";

                if (string.IsNullOrEmpty(pName) || string.IsNullOrEmpty(pAge))
                {
                    ShowError("Please enter Full Name and Age for Passenger " + (i + 1) + ".");
                    return;
                }

                int ageNum;
                if (!int.TryParse(pAge, out ageNum) || ageNum < 1 || ageNum > 110)
                {
                    ShowError("Please enter a valid age for Passenger " + (i + 1) + ".");
                    return;
                }

                string normalizedName = Regex.Replace(pName, @"\s+", " ").Trim();
                if (!uniqueNames.Add(normalizedName))
                {
                    if (txtName != null)
                    {
                        txtName.CssClass = "form-control passenger-name-input duplicate-error";
                    }
                    ShowError("Same name '" + normalizedName + "' cannot be used for multiple passengers. Please enter a different name for Passenger " + (i + 1) + ".");
                    return;
                }

                if (i == 0)
                {
                    firstPassengerAge = ageNum.ToString();
                    firstPassengerGender = pGender;
                }

                formattedPassengers.Add(normalizedName + " (Age: " + ageNum + ", " + pGender + ")");
                seatLabels.Add("S" + (i + 1));
            }

            string[] busParts = ddlBusType.SelectedValue.Split('|');
            string busType = busParts[0];
            int seats = formattedPassengers.Count;
            decimal totalFare = CalculateTotalFare();
            string combinedPassengers = string.Join(" | ", formattedPassengers);
            string selectedSeats = string.Join(", ", seatLabels);

            int newBookingId = 0;

            using (SqlConnection con = new SqlConnection(connString))
            {
                con.Open();

                int routeId = EnsureRouteAndBusExist(con, fromCity, destinationId, busType, totalFare / seats);

                string insertBookingSql = @"
                    INSERT INTO Bookings
                    (Email, RouteId, JourneyDate, SelectedSeats, TotalSeatsCount, PassengerName, PassengerAge, PassengerGender, PassengerMobile, TotalAmount, Status)
                    VALUES
                    (@Email, @RouteId, @JourneyDate, @SelectedSeats, @TotalSeatsCount, @PassengerName, @PassengerAge, @PassengerGender, @PassengerMobile, @TotalAmount, N'Confirmed');
                    SELECT SCOPE_IDENTITY();";

                using (SqlCommand cmd = new SqlCommand(insertBookingSql, con))
                {
                    cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = email;
                    cmd.Parameters.Add("@RouteId", SqlDbType.Int).Value = routeId;
                    cmd.Parameters.Add("@JourneyDate", SqlDbType.Date).Value = travelDate.Date;
                    cmd.Parameters.Add("@SelectedSeats", SqlDbType.NVarChar, 200).Value = selectedSeats;
                    cmd.Parameters.Add("@TotalSeatsCount", SqlDbType.Int).Value = seats;
                    cmd.Parameters.Add("@PassengerName", SqlDbType.NVarChar, -1).Value = combinedPassengers;
                    cmd.Parameters.Add("@PassengerAge", SqlDbType.Int).Value = Convert.ToInt32(firstPassengerAge);
                    cmd.Parameters.Add("@PassengerGender", SqlDbType.NVarChar, 20).Value = firstPassengerGender;
                    cmd.Parameters.Add("@PassengerMobile", SqlDbType.NVarChar, 15).Value = mobile;
                    cmd.Parameters.Add("@TotalAmount", SqlDbType.Decimal).Value = totalFare;
                    newBookingId = Convert.ToInt32(cmd.ExecuteScalar());
                }
            }

            SendTicketEmail(email, newBookingId, fromCity, destinationName, travelDate, busType, selectedSeats, formattedPassengers, totalFare);

            Response.Redirect("Ticket.aspx?bookingId=" + newBookingId + "&sentTo=" + Server.UrlEncode(email));
        }

        private int EnsureRouteAndBusExist(SqlConnection con, string sourceCity, int destinationId, string busType, decimal farePerSeat)
        {
            string findRouteSql = @"
                SELECT TOP 1 r.RouteId
                FROM Routes r
                INNER JOIN Buses b ON r.BusId = b.BusId
                WHERE r.SourceCity = @SourceCity AND r.DestinationId = @DestinationId AND b.BusType = @BusType";

            using (SqlCommand findCmd = new SqlCommand(findRouteSql, con))
            {
                findCmd.Parameters.Add("@SourceCity", SqlDbType.NVarChar, 100).Value = sourceCity;
                findCmd.Parameters.Add("@DestinationId", SqlDbType.Int).Value = destinationId;
                findCmd.Parameters.Add("@BusType", SqlDbType.NVarChar, 100).Value = busType;
                object existing = findCmd.ExecuteScalar();
                if (existing != null && existing != DBNull.Value)
                {
                    return Convert.ToInt32(existing);
                }
            }

            int busId;
            string insertBusSql = @"
                INSERT INTO Buses (BusName, BusNumber, BusType, TotalSeats)
                VALUES (@BusName, @BusNumber, @BusType, 40);
                SELECT SCOPE_IDENTITY();";

            using (SqlCommand busCmd = new SqlCommand(insertBusSql, con))
            {
                busCmd.Parameters.Add("@BusName", SqlDbType.NVarChar, 150).Value = "Gujarat Tourism Express";
                busCmd.Parameters.Add("@BusNumber", SqlDbType.NVarChar, 50).Value = "GJ-01-TG-2026";
                busCmd.Parameters.Add("@BusType", SqlDbType.NVarChar, 100).Value = busType;
                busId = Convert.ToInt32(busCmd.ExecuteScalar());
            }

            string insertRouteSql = @"
                INSERT INTO Routes (BusId, SourceCity, DestinationId, BoardingPoint, DroppingPoint, DepartureTime, ArrivalTime, Fare)
                VALUES (@BusId, @SourceCity, @DestinationId, @BoardingPoint, @DroppingPoint, N'07:00 AM', N'01:30 PM', @Fare);
                SELECT SCOPE_IDENTITY();";

            using (SqlCommand routeCmd = new SqlCommand(insertRouteSql, con))
            {
                routeCmd.Parameters.Add("@BusId", SqlDbType.Int).Value = busId;
                routeCmd.Parameters.Add("@SourceCity", SqlDbType.NVarChar, 100).Value = sourceCity;
                routeCmd.Parameters.Add("@DestinationId", SqlDbType.Int).Value = destinationId;
                routeCmd.Parameters.Add("@BoardingPoint", SqlDbType.NVarChar, 150).Value = sourceCity + " Central Bus Stand";
                routeCmd.Parameters.Add("@DroppingPoint", SqlDbType.NVarChar, 150).Value = "Main Tourist Gate";
                routeCmd.Parameters.Add("@Fare", SqlDbType.Decimal).Value = farePerSeat;
                return Convert.ToInt32(routeCmd.ExecuteScalar());
            }
        }

        private void SendTicketEmail(string toEmail, int bookingId, string fromCity, string destinationName, DateTime travelDate, string busType, string seats, List<string> passengers, decimal totalFare)
        {
            try
            {
                string apiKey = ""; // Paste your Brevo API key here
                if (string.IsNullOrWhiteSpace(apiKey))
                {
                    return;
                }

                string passengerText = string.Join("\\n- ", passengers);
                string bodyText =
                    "Your Bus E-Ticket is Confirmed!\\n\\n"
                    + "Ticket / PNR No: TDG-" + bookingId + "\\n"
                    + "Route: " + fromCity + " to " + destinationName + "\\n"
                    + "Journey Date: " + travelDate.ToString("dd MMM yyyy") + "\\n"
                    + "Bus Type: " + busType + "\\n"
                    + "Confirmed Seats: " + seats + "\\n"
                    + "Total Paid: Rs. " + totalFare.ToString("0.00") + "\\n\\n"
                    + "Passengers:\\n- " + passengerText + "\\n\\n"
                    + "Have a safe journey!\\nTravel Destination Guide Team";

                string safeEmail = toEmail.Replace("\\", "\\\\").Replace("\"", "\\\"");
                string safeBody = bodyText.Replace("\"", "\\\"");

                string json =
                    "{"
                    + "\"sender\":{\"name\":\"Travel Destination Guide\",\"email\":\"traveldestinationguide781012@gmail.com\"},"
                    + "\"to\":[{\"email\":\"" + safeEmail + "\"}],"
                    + "\"subject\":\"Bus E-Ticket Confirmed (PNR: TDG-" + bookingId + ")\","
                    + "\"textContent\":\"" + safeBody + "\""
                    + "}";

                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
                HttpWebRequest request = (HttpWebRequest)WebRequest.Create("https://api.brevo.com/v3/smtp/email");
                request.Method = "POST";
                request.ContentType = "application/json";
                request.Accept = "application/json";
                request.Timeout = 15000;
                request.Headers.Add("api-key", apiKey);

                byte[] data = Encoding.UTF8.GetBytes(json);
                request.ContentLength = data.Length;

                using (Stream reqStream = request.GetRequestStream())
                {
                    reqStream.Write(data, 0, data.Length);
                }

                using (HttpWebResponse resp = (HttpWebResponse)request.GetResponse()) { }
            }
            catch
            {
            }
        }

        private void ShowError(string msg)
        {
            lblMessage.Text = msg;
            lblMessage.ForeColor = System.Drawing.Color.Red;
        }
    }
}