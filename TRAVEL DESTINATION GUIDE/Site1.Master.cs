using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace TRAVEL_DESTINATION_GUIDE
{
    public partial class Site1 : System.Web.UI.MasterPage
    {
        private readonly string connString =
            ConfigurationManager.ConnectionStrings["TravelDestinationGuideDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            UpdateHeaderState();
        }

        public void UpdateHeaderState()
        {
            Panel guestPanel = this.FindControl("pnlGuest") as Panel;
            Panel loggedInPanel = this.FindControl("pnlLoggedIn") as Panel;
            Label welcomeLabel = this.FindControl("lblWelcomeName") as Label;

            if (Session["UserEmail"] != null || Session["UserId"] != null)
            {
                if (guestPanel != null) guestPanel.Visible = false;
                if (loggedInPanel != null) loggedInPanel.Visible = true;

                string userEmail = Session["UserEmail"] != null ? Session["UserEmail"].ToString().Trim() : string.Empty;
                string fullName = Session["UserName"] != null ? Session["UserName"].ToString().Trim() : string.Empty;

                if (string.IsNullOrEmpty(fullName) && !string.IsNullOrEmpty(userEmail))
                {
                    fullName = FetchUserFullName(userEmail);
                    if (!string.IsNullOrEmpty(fullName))
                    {
                        Session["UserName"] = fullName;
                    }
                }

                if (welcomeLabel != null)
                {
                    welcomeLabel.Text = !string.IsNullOrEmpty(fullName) ? fullName : userEmail;
                }

                if (!string.IsNullOrEmpty(userEmail))
                {
                    LoadUserNavCounts(userEmail);
                }
            }
            else
            {
                if (guestPanel != null) guestPanel.Visible = true;
                if (loggedInPanel != null) loggedInPanel.Visible = false;
            }
        }

        private string FetchUserFullName(string userEmail)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(connString))
                using (SqlCommand cmd = new SqlCommand("SELECT FullName FROM Users WHERE Email = @Email", con))
                {
                    cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userEmail;
                    con.Open();
                    object result = cmd.ExecuteScalar();
                    if (result != null && result != DBNull.Value)
                    {
                        return result.ToString().Trim();
                    }
                }
            }
            catch
            {
            }
            return string.Empty;
        }

        private void LoadUserNavCounts(string userEmail)
        {
            Label wishlistBadge = this.FindControl("lblWishlistCount") as Label;
            Label bookingBadge = this.FindControl("lblBookingCount") as Label;

            try
            {
                using (SqlConnection con = new SqlConnection(connString))
                {
                    con.Open();

                    string wishQuery = "SELECT COUNT(1) FROM Wishlist WHERE Email = @Email";
                    using (SqlCommand wishCmd = new SqlCommand(wishQuery, con))
                    {
                        wishCmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userEmail;
                        int wishCount = Convert.ToInt32(wishCmd.ExecuteScalar());
                        if (wishlistBadge != null)
                        {
                            wishlistBadge.Text = wishCount.ToString();
                            wishlistBadge.Visible = wishCount > 0;
                        }
                    }

                    int bookCount = GetTotalBookingsCount(con, userEmail);
                    if (bookingBadge != null)
                    {
                        bookingBadge.Text = bookCount.ToString();
                        bookingBadge.Visible = bookCount > 0;
                    }
                }
            }
            catch
            {
                if (wishlistBadge != null) wishlistBadge.Visible = false;
                if (bookingBadge != null) bookingBadge.Visible = false;
            }
        }

        private int GetTotalBookingsCount(SqlConnection con, string userEmail)
        {
            try
            {
                using (SqlCommand cmd = new SqlCommand("SELECT COUNT(1) FROM Bookings WHERE Email = @Email", con))
                {
                    cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userEmail;
                    return Convert.ToInt32(cmd.ExecuteScalar());
                }
            }
            catch
            {
                try
                {
                    using (SqlCommand cmd = new SqlCommand("SELECT COUNT(1) FROM BusBookings WHERE Email = @Email", con))
                    {
                        cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userEmail;
                        return Convert.ToInt32(cmd.ExecuteScalar());
                    }
                }
                catch
                {
                    return 0;
                }
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("INDEX.aspx");
        }
    }
}