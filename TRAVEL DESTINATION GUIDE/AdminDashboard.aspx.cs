using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace TRAVEL_DESTINATION_GUIDE
{
    public partial class AdminDashboard : System.Web.UI.Page
    {
        private readonly string connString = ConfigurationManager.ConnectionStrings["TravelDestinationGuideDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserEmail"] == null || Session["UserRole"] == null ||
                !Session["UserRole"].ToString().Equals("Admin", StringComparison.OrdinalIgnoreCase))
            {
                Response.Redirect("INDEX.aspx?auth=open");
                return;
            }

            if (!IsPostBack)
            {
                lblAdminName.Text = Session["UserEmail"].ToString();
                LoadOverviewData();
            }
        }

        protected void SwitchTab_Click(object sender, EventArgs e)
        {
            pnlAlert.Visible = false;
            Button clickedBtn = (Button)sender;
            string tab = clickedBtn.CommandArgument;

            btnTabOverview.CssClass = "tab-btn";
            btnTabDestinations.CssClass = "tab-btn";
            btnTabBuses.CssClass = "tab-btn";
            btnTabBookings.CssClass = "tab-btn";
            btnTabUsers.CssClass = "tab-btn";

            pnlOverview.Visible = false;
            pnlDestinations.Visible = false;
            pnlBuses.Visible = false;
            pnlBookings.Visible = false;
            pnlUsers.Visible = false;

            switch (tab)
            {
                case "Overview":
                    btnTabOverview.CssClass = "tab-btn active";
                    pnlOverview.Visible = true;
                    LoadOverviewData();
                    break;
                case "Destinations":
                    btnTabDestinations.CssClass = "tab-btn active";
                    pnlDestinations.Visible = true;
                    LoadCategoriesDropdown();
                    LoadDestinations();
                    break;
                case "Buses":
                    btnTabBuses.CssClass = "tab-btn active";
                    pnlBuses.Visible = true;
                    LoadDestinationDropdown();
                    LoadBusRoutes();
                    break;
                case "Bookings":
                    btnTabBookings.CssClass = "tab-btn active";
                    pnlBookings.Visible = true;
                    LoadAllBookings();
                    break;
                case "Users":
                    btnTabUsers.CssClass = "tab-btn active";
                    pnlUsers.Visible = true;
                    LoadUsersAndLogs();
                    break;
            }
        }

        // ==================== 1. OVERVIEW ====================
        private void LoadOverviewData()
        {
            using (SqlConnection con = new SqlConnection(connString))
            {
                con.Open();

                lblTotalUsers.Text = ExecuteScalarInt(con, "SELECT COUNT(*) FROM Users WHERE Role <> N'Admin'").ToString();
                lblTotalDestinations.Text = ExecuteScalarInt(con, "SELECT COUNT(*) FROM Destinations WHERE IsActive = 1").ToString();
                lblTotalRoutes.Text = ExecuteScalarInt(con, "SELECT COUNT(*) FROM Routes WHERE IsActive = 1").ToString();
                lblConfirmedBookings.Text = ExecuteScalarInt(con, "SELECT COUNT(*) FROM Bookings WHERE Status = N'Confirmed'").ToString();

                using (SqlCommand revCmd = new SqlCommand("SELECT ISNULL(SUM(TotalAmount), 0) FROM Bookings WHERE Status = N'Confirmed'", con))
                {
                    decimal rev = Convert.ToDecimal(revCmd.ExecuteScalar());
                    lblTotalRevenue.Text = rev.ToString("0");
                }

                string recentBookingsSql = @"
                    SELECT TOP 8 bk.BookingId, bk.Email, (r.SourceCity + N' → ' + d.DestinationName) AS RouteInfo,
                           bk.JourneyDate, bk.SelectedSeats, bk.TotalAmount, bk.Status
                    FROM Bookings bk
                    INNER JOIN Routes r ON bk.RouteId = r.RouteId
                    INNER JOIN Destinations d ON r.DestinationId = d.DestinationId
                    ORDER BY bk.BookingId DESC";

                using (SqlDataAdapter da = new SqlDataAdapter(recentBookingsSql, con))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    gvRecentBookings.DataSource = dt;
                    gvRecentBookings.DataBind();
                }

                try
                {
                    string loginSql = "SELECT TOP 10 Email, LoginTime, IpAddress FROM LoginHistory ORDER BY LoginTime DESC";
                    using (SqlDataAdapter da = new SqlDataAdapter(loginSql, con))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);
                        gvRecentLogins.DataSource = dt;
                        gvRecentLogins.DataBind();
                    }
                }
                catch { }
            }
        }

        // ==================== 2. MANAGE DESTINATIONS ====================
        private void LoadCategoriesDropdown()
        {
            using (SqlConnection con = new SqlConnection(connString))
            {
                string sql = "SELECT CategoryId, CategoryName FROM Categories ORDER BY CategoryName ASC";
                using (SqlDataAdapter da = new SqlDataAdapter(sql, con))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    ddlDestCategory.DataSource = dt;
                    ddlDestCategory.DataTextField = "CategoryName";
                    ddlDestCategory.DataValueField = "CategoryId";
                    ddlDestCategory.DataBind();
                }
            }
        }

        private void LoadDestinations()
        {
            using (SqlConnection con = new SqlConnection(connString))
            {
                string sql = @"
                    SELECT d.DestinationId,
                           d.DestinationName,
                           c.CategoryName,
                           ISNULL(d.BestTimeToVisit, N'October to March') AS BestTimeToVisit,
                           ISNULL(d.ImagePath, N'images/default.jpg') AS ImagePath,
                           d.IsActive
                    FROM Destinations d
                    INNER JOIN Categories c ON d.CategoryId = c.CategoryId
                    ORDER BY d.DestinationId DESC";

                using (SqlDataAdapter da = new SqlDataAdapter(sql, con))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    gvDestinations.DataSource = dt;
                    gvDestinations.DataBind();
                }
            }
        }

        protected void btnAddDestination_Click(object sender, EventArgs e)
        {
            string name = txtDestName.Text.Trim();
            string bestTime = txtBestTime.Text.Trim();
            string img = string.IsNullOrWhiteSpace(txtDestImage.Text) ? "images/default.jpg" : txtDestImage.Text.Trim();

            if (string.IsNullOrEmpty(name) || string.IsNullOrEmpty(ddlDestCategory.SelectedValue))
            {
                ShowAlert("Please enter Destination Name and select a Category.", true);
                return;
            }

            int categoryId = Convert.ToInt32(ddlDestCategory.SelectedValue);
            if (string.IsNullOrEmpty(bestTime)) bestTime = "October to March";

            using (SqlConnection con = new SqlConnection(connString))
            {
                con.Open();

                if (string.IsNullOrEmpty(hfEditDestinationId.Value))
                {
                    string insertSql = @"
                        INSERT INTO Destinations (DestinationName, CategoryId, BestTimeToVisit, ImagePath, IsActive)
                        VALUES (@Name, @CatId, @BestTime, @Img, 1)";
                    using (SqlCommand cmd = new SqlCommand(insertSql, con))
                    {
                        cmd.Parameters.AddWithValue("@Name", name);
                        cmd.Parameters.AddWithValue("@CatId", categoryId);
                        cmd.Parameters.AddWithValue("@BestTime", bestTime);
                        cmd.Parameters.AddWithValue("@Img", img);
                        cmd.ExecuteNonQuery();
                    }
                    ShowAlert("Destination '" + name + "' added successfully!", false);
                }
                else
                {
                    int editId = Convert.ToInt32(hfEditDestinationId.Value);
                    string updateSql = @"
                        UPDATE Destinations
                        SET DestinationName = @Name, CategoryId = @CatId, BestTimeToVisit = @BestTime, ImagePath = @Img
                        WHERE DestinationId = @Id";
                    using (SqlCommand cmd = new SqlCommand(updateSql, con))
                    {
                        cmd.Parameters.AddWithValue("@Name", name);
                        cmd.Parameters.AddWithValue("@CatId", categoryId);
                        cmd.Parameters.AddWithValue("@BestTime", bestTime);
                        cmd.Parameters.AddWithValue("@Img", img);
                        cmd.Parameters.AddWithValue("@Id", editId);
                        cmd.ExecuteNonQuery();
                    }
                    ShowAlert("Destination '" + name + "' updated successfully!", false);
                }
            }

            ResetDestinationForm();
            LoadDestinations();
        }

        protected void btnCancelEdit_Click(object sender, EventArgs e)
        {
            ResetDestinationForm();
        }

        private void ResetDestinationForm()
        {
            hfEditDestinationId.Value = "";
            txtDestName.Text = "";
            txtBestTime.Text = "";
            txtDestImage.Text = "";
            lblDestFormTitle.Text = "Add New Gujarat Destination";
            btnAddDestination.Text = "Save Destination";
            btnCancelEdit.Visible = false;
        }

        protected void gvDestinations_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int destId = Convert.ToInt32(e.CommandArgument);

            using (SqlConnection con = new SqlConnection(connString))
            {
                con.Open();

                if (e.CommandName == "EditDest")
                {
                    string selectSql = "SELECT DestinationName, CategoryId, BestTimeToVisit, ImagePath FROM Destinations WHERE DestinationId = @Id";
                    using (SqlCommand cmd = new SqlCommand(selectSql, con))
                    {
                        cmd.Parameters.AddWithValue("@Id", destId);
                        using (SqlDataReader rdr = cmd.ExecuteReader())
                        {
                            if (rdr.Read())
                            {
                                hfEditDestinationId.Value = destId.ToString();
                                txtDestName.Text = rdr["DestinationName"].ToString();
                                ddlDestCategory.SelectedValue = rdr["CategoryId"].ToString();
                                txtBestTime.Text = rdr["BestTimeToVisit"].ToString();
                                txtDestImage.Text = rdr["ImagePath"].ToString();

                                lblDestFormTitle.Text = "Edit Destination #" + destId;
                                btnAddDestination.Text = "Update Destination";
                                btnCancelEdit.Visible = true;
                            }
                        }
                    }
                    return;
                }
                else if (e.CommandName == "ToggleDest")
                {
                    using (SqlCommand cmd = new SqlCommand("UPDATE Destinations SET IsActive = CASE WHEN IsActive = 1 THEN 0 ELSE 1 END WHERE DestinationId = @Id", con))
                    {
                        cmd.Parameters.AddWithValue("@Id", destId);
                        cmd.ExecuteNonQuery();
                    }
                    ShowAlert("Destination active status updated.", false);
                }
                else if (e.CommandName == "DeleteDest")
                {
                    try
                    {
                        using (SqlCommand cmd = new SqlCommand("DELETE FROM Destinations WHERE DestinationId = @Id", con))
                        {
                            cmd.Parameters.AddWithValue("@Id", destId);
                            cmd.ExecuteNonQuery();
                        }
                        ShowAlert("Destination deleted permanently.", false);
                    }
                    catch
                    {
                        ShowAlert("Cannot delete this destination because bus routes or wishlist items are linked to it. Click 'Toggle Active' instead.", true);
                    }
                }
            }

            LoadDestinations();
        }

        // ==================== 3. BUSES & ROUTES ====================
        private void LoadDestinationDropdown()
        {
            using (SqlConnection con = new SqlConnection(connString))
            {
                string sql = "SELECT DestinationId, DestinationName FROM Destinations WHERE IsActive = 1 ORDER BY DestinationName";
                using (SqlDataAdapter da = new SqlDataAdapter(sql, con))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    ddlRouteDestination.DataSource = dt;
                    ddlRouteDestination.DataTextField = "DestinationName";
                    ddlRouteDestination.DataValueField = "DestinationId";
                    ddlRouteDestination.DataBind();
                }
            }
        }

        private void LoadBusRoutes()
        {
            using (SqlConnection con = new SqlConnection(connString))
            {
                string sql = @"
                    SELECT r.RouteId, b.BusName, b.BusNumber, b.BusType, r.SourceCity, d.DestinationName, r.DepartureTime, r.Fare
                    FROM Routes r
                    INNER JOIN Buses b ON r.BusId = b.BusId
                    INNER JOIN Destinations d ON r.DestinationId = d.DestinationId
                    WHERE r.IsActive = 1
                    ORDER BY r.RouteId DESC";
                using (SqlDataAdapter da = new SqlDataAdapter(sql, con))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    gvRoutes.DataSource = dt;
                    gvRoutes.DataBind();
                }
            }
        }

        protected void btnAddBusRoute_Click(object sender, EventArgs e)
        {
            decimal fare;
            if (string.IsNullOrWhiteSpace(txtBusName.Text) || string.IsNullOrWhiteSpace(txtSourceCity.Text) ||
                !decimal.TryParse(txtFare.Text.Trim(), out fare) || string.IsNullOrEmpty(ddlRouteDestination.SelectedValue))
            {
                ShowAlert("Please fill all required Bus & Route fields with a valid numeric fare.", true);
                return;
            }

            using (SqlConnection con = new SqlConnection(connString))
            {
                con.Open();

                int newBusId;
                string busSql = @"
                    INSERT INTO Buses (BusName, BusNumber, BusType, TotalSeats)
                    OUTPUT INSERTED.BusId
                    VALUES (@BusName, @BusNum, @BusType, 32)";
                using (SqlCommand cmd = new SqlCommand(busSql, con))
                {
                    cmd.Parameters.AddWithValue("@BusName", txtBusName.Text.Trim());
                    cmd.Parameters.AddWithValue("@BusNum", string.IsNullOrWhiteSpace(txtBusNumber.Text) ? "GJ-01-TDG-01" : txtBusNumber.Text.Trim());
                    cmd.Parameters.AddWithValue("@BusType", ddlBusType.SelectedValue);
                    newBusId = Convert.ToInt32(cmd.ExecuteScalar());
                }

                string routeSql = @"
                    INSERT INTO Routes (BusId, DestinationId, SourceCity, BoardingPoint, DroppingPoint, DepartureTime, ArrivalTime, Fare, IsActive)
                    VALUES (@BusId, @DestId, @Source, @Boarding, @Dropping, @DepTime, @ArrTime, @Fare, 1)";
                using (SqlCommand cmd = new SqlCommand(routeSql, con))
                {
                    cmd.Parameters.AddWithValue("@BusId", newBusId);
                    cmd.Parameters.AddWithValue("@DestId", Convert.ToInt32(ddlRouteDestination.SelectedValue));
                    cmd.Parameters.AddWithValue("@Source", txtSourceCity.Text.Trim());
                    cmd.Parameters.AddWithValue("@Boarding", string.IsNullOrWhiteSpace(txtBoardingPoint.Text) ? txtSourceCity.Text.Trim() + " Central" : txtBoardingPoint.Text.Trim());
                    cmd.Parameters.AddWithValue("@Dropping", string.IsNullOrWhiteSpace(txtDroppingPoint.Text) ? ddlRouteDestination.SelectedItem.Text + " Stand" : txtDroppingPoint.Text.Trim());
                    cmd.Parameters.AddWithValue("@DepTime", string.IsNullOrWhiteSpace(txtDepartureTime.Text) ? "10:00 PM" : txtDepartureTime.Text.Trim());
                    cmd.Parameters.AddWithValue("@ArrTime", string.IsNullOrWhiteSpace(txtArrivalTime.Text) ? "06:00 AM" : txtArrivalTime.Text.Trim());
                    cmd.Parameters.AddWithValue("@Fare", fare);
                    cmd.ExecuteNonQuery();
                }
            }

            txtBusName.Text = "";
            txtBusNumber.Text = "";
            txtSourceCity.Text = "";
            txtBoardingPoint.Text = "";
            txtDroppingPoint.Text = "";
            txtDepartureTime.Text = "";
            txtArrivalTime.Text = "";
            txtFare.Text = "";

            ShowAlert("New Bus & Route added successfully!", false);
            LoadBusRoutes();
        }

        protected void gvRoutes_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "DeleteRoute")
            {
                int routeId = Convert.ToInt32(e.CommandArgument);
                using (SqlConnection con = new SqlConnection(connString))
                using (SqlCommand cmd = new SqlCommand("UPDATE Routes SET IsActive = 0 WHERE RouteId = @Id", con))
                {
                    cmd.Parameters.AddWithValue("@Id", routeId);
                    con.Open();
                    cmd.ExecuteNonQuery();
                }
                ShowAlert("Bus route deactivated.", false);
                LoadBusRoutes();
            }
        }

        // ==================== 4. ALL BOOKINGS ====================
        private void LoadAllBookings()
        {
            string filter = ddlBookingFilter.SelectedValue;
            string whereClause = filter == "ALL" ? "" : " WHERE bk.Status = @Status";

            string sql = @"
                SELECT bk.BookingId, bk.Email, bk.PassengerName,
                       (r.SourceCity + N' → ' + d.DestinationName) AS RouteInfo,
                       bk.JourneyDate, bk.SelectedSeats, bk.TotalAmount, bk.Status
                FROM Bookings bk
                INNER JOIN Routes r ON bk.RouteId = r.RouteId
                INNER JOIN Destinations d ON r.DestinationId = d.DestinationId"
                + whereClause + " ORDER BY bk.BookingId DESC";

            using (SqlConnection con = new SqlConnection(connString))
            using (SqlCommand cmd = new SqlCommand(sql, con))
            {
                if (filter != "ALL")
                    cmd.Parameters.AddWithValue("@Status", filter);

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    gvAllBookings.DataSource = dt;
                    gvAllBookings.DataBind();
                }
            }
        }

        protected void ddlBookingFilter_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadAllBookings();
        }

        protected void gvAllBookings_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "AdminCancel")
            {
                int bookingId = Convert.ToInt32(e.CommandArgument);
                using (SqlConnection con = new SqlConnection(connString))
                {
                    con.Open();

                    string fetchSql = @"
                        SELECT bk.Email, r.SourceCity, r.BoardingPoint, r.DroppingPoint, r.DepartureTime, r.ArrivalTime,
                               bk.JourneyDate, b.BusName, b.BusNumber, b.BusType, d.DestinationName,
                               bk.SelectedSeats, bk.PassengerName, bk.PassengerMobile, bk.TotalAmount
                        FROM Bookings bk
                        INNER JOIN Routes r ON bk.RouteId = r.RouteId
                        INNER JOIN Buses b ON r.BusId = b.BusId
                        INNER JOIN Destinations d ON r.DestinationId = d.DestinationId
                        WHERE bk.BookingId = @Id";

                    using (SqlCommand fetchCmd = new SqlCommand(fetchSql, con))
                    {
                        fetchCmd.Parameters.AddWithValue("@Id", bookingId);
                        using (SqlDataReader rdr = fetchCmd.ExecuteReader())
                        {
                            if (rdr.Read())
                            {
                                string bNum = rdr["BusNumber"].ToString();
                                string fullBus = string.IsNullOrWhiteSpace(bNum) ? rdr["BusName"].ToString() : (rdr["BusName"].ToString() + " (" + bNum + ")");
                                EmailHelper.SendTicketCancelledEmail(
                                    rdr["Email"].ToString(),
                                    "TDG-" + bookingId,
                                    fullBus,
                                    rdr["BusType"].ToString(),
                                    rdr["SourceCity"].ToString(),
                                    rdr["DestinationName"].ToString(),
                                    rdr["BoardingPoint"].ToString(),
                                    rdr["DroppingPoint"].ToString(),
                                    Convert.ToDateTime(rdr["JourneyDate"]).ToString("dd MMM yyyy"),
                                    rdr["DepartureTime"].ToString(),
                                    rdr["ArrivalTime"].ToString(),
                                    rdr["SelectedSeats"].ToString(),
                                    rdr["PassengerName"].ToString(),
                                    rdr["PassengerMobile"].ToString(),
                                    Convert.ToDecimal(rdr["TotalAmount"]).ToString("0.00")
                                );
                            }
                        }
                    }

                    using (SqlCommand updCmd = new SqlCommand("UPDATE Bookings SET Status = N'Cancelled' WHERE BookingId = @Id", con))
                    {
                        updCmd.Parameters.AddWithValue("@Id", bookingId);
                        updCmd.ExecuteNonQuery();
                    }
                }

                ShowAlert("Ticket #TDG-" + bookingId + " cancelled by Admin & email sent to user.", false);
                LoadAllBookings();
            }
        }

        // ==================== 5. USERS & LOGIN LOGS ====================
        private void LoadUsersAndLogs()
        {
            using (SqlConnection con = new SqlConnection(connString))
            {
                using (SqlDataAdapter da = new SqlDataAdapter("SELECT FullName, Email, Mobile, Role FROM Users ORDER BY Role ASC, FullName ASC", con))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    gvUsers.DataSource = dt;
                    gvUsers.DataBind();
                }

                try
                {
                    using (SqlDataAdapter da = new SqlDataAdapter("SELECT Email, LoginTime, IpAddress FROM LoginHistory ORDER BY LoginTime DESC", con))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);
                        gvFullLoginHistory.DataSource = dt;
                        gvFullLoginHistory.DataBind();
                    }
                }
                catch { }
            }
        }

        private int ExecuteScalarInt(SqlConnection con, string query)
        {
            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                object res = cmd.ExecuteScalar();
                return res != null ? Convert.ToInt32(res) : 0;
            }
        }

        private void ShowAlert(string message, bool isError)
        {
            pnlAlert.Visible = true;
            lblAlert.Text = message;
            lblAlert.CssClass = isError ? "alert-msg alert-error" : "alert-msg alert-success";
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("INDEX.aspx");
        }
    }
}