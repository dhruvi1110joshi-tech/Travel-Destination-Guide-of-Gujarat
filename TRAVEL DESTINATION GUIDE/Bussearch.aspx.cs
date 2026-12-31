using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace TRAVEL_DESTINATION_GUIDE
{
    public partial class BusSearch : System.Web.UI.Page
    {
        private readonly string connString = ConfigurationManager.ConnectionStrings["TravelDestinationGuideDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Login Protection (redirects to INDEX merged auth popup)
            if (Session["UserEmail"] == null)
            {
                string returnUrl = Server.UrlEncode(Request.RawUrl);
                Response.Redirect("INDEX.aspx?auth=open&returnUrl=" + returnUrl);
                return;
            }

            if (!IsPostBack)
            {
                // Minimum date aaj ki set karo taaki past date select na ho
                string today = DateTime.Today.ToString("yyyy-MM-dd");
                txtJourneyDate.Attributes["min"] = today;
                txtJourneyDate.Text = DateTime.Today.AddDays(1).ToString("yyyy-MM-dd");

                LoadDropdowns();

                // Agar user DestinationDetails.aspx se "Book Bus" click karke aaya hai
                string destIdQuery = Request.QueryString["destId"];
                if (!string.IsNullOrEmpty(destIdQuery) && ddlDestination.Items.FindByValue(destIdQuery) != null)
                {
                    ddlDestination.SelectedValue = destIdQuery;
                }

                SearchAvailableBuses();
            }
        }

        private void LoadDropdowns()
        {
            using (SqlConnection con = new SqlConnection(connString))
            {
                con.Open();

                // 1. Load Distinct Source Cities from Routes
                string sourceQuery = "SELECT DISTINCT SourceCity FROM Routes WHERE IsActive = 1 ORDER BY SourceCity ASC";
                using (SqlCommand cmd = new SqlCommand(sourceQuery, con))
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    ddlSourceCity.DataSource = reader;
                    ddlSourceCity.DataTextField = "SourceCity";
                    ddlSourceCity.DataValueField = "SourceCity";
                    ddlSourceCity.DataBind();
                }

                if (ddlSourceCity.Items.FindByValue("Ahmedabad") != null)
                {
                    ddlSourceCity.SelectedValue = "Ahmedabad";
                }

                // 2. Load All Active Destinations
                string destQuery = "SELECT DestinationId, DestinationName FROM Destinations WHERE IsActive = 1 ORDER BY DestinationName ASC";
                using (SqlCommand cmd = new SqlCommand(destQuery, con))
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    ddlDestination.DataSource = reader;
                    ddlDestination.DataTextField = "DestinationName";
                    ddlDestination.DataValueField = "DestinationId";
                    ddlDestination.DataBind();
                }
            }
        }

        protected void btnSearchBuses_Click(object sender, EventArgs e)
        {
            SearchAvailableBuses();
        }

        private void SearchAvailableBuses()
        {
            if (ddlSourceCity.Items.Count == 0 || ddlDestination.Items.Count == 0)
            {
                return;
            }

            string sourceCity = ddlSourceCity.SelectedValue;
            int destinationId = Convert.ToInt32(ddlDestination.SelectedValue);
            string destinationName = ddlDestination.SelectedItem.Text;
            string busTypeFilter = ddlBusType.SelectedValue;

            DateTime journeyDate;
            if (!DateTime.TryParse(txtJourneyDate.Text, out journeyDate) || journeyDate.Date < DateTime.Today)
            {
                journeyDate = DateTime.Today.AddDays(1);
                txtJourneyDate.Text = journeyDate.ToString("yyyy-MM-dd");
            }

            lblRouteHeading.Text = sourceCity + " &rarr; " + destinationName + " (" + journeyDate.ToString("dd MMM yyyy") + ")";

            string query = @"
                SELECT 
                    r.RouteId,
                    r.SourceCity,
                    r.BoardingPoint,
                    r.DroppingPoint,
                    r.DepartureTime,
                    r.ArrivalTime,
                    r.Duration,
                    r.Fare,
                    b.BusName,
                    b.BusNumber,
                    b.BusType,
                    b.TotalSeats,
                    b.Amenities,
                    b.Rating,
                    d.DestinationName,
                    (b.TotalSeats - ISNULL((
                        SELECT SUM(bk.TotalSeatsCount)
                        FROM Bookings bk
                        WHERE bk.RouteId = r.RouteId 
                          AND bk.JourneyDate = @JourneyDate 
                          AND bk.Status = N'Confirmed'
                    ), 0)) AS AvailableSeats
                FROM Routes r
                INNER JOIN Buses b ON r.BusId = b.BusId
                INNER JOIN Destinations d ON r.DestinationId = d.DestinationId
                WHERE r.IsActive = 1 
                  AND b.IsActive = 1
                  AND r.SourceCity = @SourceCity
                  AND r.DestinationId = @DestinationId";

            if (busTypeFilter != "ALL")
            {
                query += " AND b.BusType LIKE @BusType";
            }

            query += " ORDER BY r.Fare ASC";

            using (SqlConnection con = new SqlConnection(connString))
            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                cmd.Parameters.Add("@SourceCity", SqlDbType.NVarChar, 100).Value = sourceCity;
                cmd.Parameters.Add("@DestinationId", SqlDbType.Int).Value = destinationId;
                cmd.Parameters.Add("@JourneyDate", SqlDbType.Date).Value = journeyDate.Date;

                if (busTypeFilter != "ALL")
                {
                    cmd.Parameters.Add("@BusType", SqlDbType.NVarChar, 50).Value = "%" + busTypeFilter + "%";
                }

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    rptBuses.DataSource = dt;
                    rptBuses.DataBind();

                    lblBusCount.Text = dt.Rows.Count + " Bus(es) Found";
                    pnlNoBuses.Visible = (dt.Rows.Count == 0);
                }
            }
        }
    }
}