using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace TRAVEL_DESTINATION_GUIDE
{
    public partial class Wishlist : System.Web.UI.Page
    {
        private readonly string connString =
            ConfigurationManager.ConnectionStrings["TravelDestinationGuideDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            string userKey = GetCurrentUserKey();
            if (string.IsNullOrEmpty(userKey))
            {
                Response.Redirect("INDEX.aspx?auth=open&returnUrl=" + Server.UrlEncode("Wishlist.aspx"));
                return;
            }

            if (!IsPostBack)
            {
                EnsureWishlistTableExists();
                LoadWishlist();
            }
        }

        private string GetCurrentUserKey()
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

        private void EnsureWishlistTableExists()
        {
            try
            {
                string sql = @"
                    IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Wishlist')
                    BEGIN
                        CREATE TABLE Wishlist (
                            WishlistId INT IDENTITY(1,1) PRIMARY KEY,
                            Email NVARCHAR(150) NOT NULL,
                            DestinationId INT NOT NULL,
                            AddedDate DATETIME DEFAULT GETDATE()
                        );
                    END";

                using (SqlConnection con = new SqlConnection(connString))
                using (SqlCommand cmd = new SqlCommand(sql, con))
                {
                    con.Open();
                    cmd.ExecuteNonQuery();
                }
            }
            catch
            {
            }
        }

        private void LoadWishlist()
        {
            string userKey = GetCurrentUserKey();
            string query = @"
                SELECT
                    d.DestinationId,
                    d.DestinationName,
                    d.BestTimeToVisit,
                    d.ImagePath,
                    c.CategoryName
                FROM Wishlist w
                INNER JOIN Destinations d ON w.DestinationId = d.DestinationId
                INNER JOIN Categories c ON d.CategoryId = c.CategoryId
                WHERE w.Email = @Email
                ORDER BY w.WishlistId DESC";

            using (SqlConnection con = new SqlConnection(connString))
            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userKey;
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    if (dt.Rows.Count == 0)
                    {
                        pnlEmpty.Visible = true;
                        rptWishlist.DataSource = null;
                        rptWishlist.DataBind();
                    }
                    else
                    {
                        pnlEmpty.Visible = false;
                        rptWishlist.DataSource = dt;
                        rptWishlist.DataBind();
                    }
                }
            }
        }

        protected void rptWishlist_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "RemoveWish")
            {
                int destinationId = Convert.ToInt32(e.CommandArgument);
                string userKey = GetCurrentUserKey();

                using (SqlConnection con = new SqlConnection(connString))
                using (SqlCommand cmd = new SqlCommand("DELETE FROM Wishlist WHERE Email = @Email AND DestinationId = @DestinationId", con))
                {
                    cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userKey;
                    cmd.Parameters.Add("@DestinationId", SqlDbType.Int).Value = destinationId;
                    con.Open();
                    cmd.ExecuteNonQuery();
                }

                LoadWishlist();

                Site1 master = this.Master as Site1;
                if (master != null)
                {
                    master.UpdateHeaderState();
                }
            }
        }
    }
}