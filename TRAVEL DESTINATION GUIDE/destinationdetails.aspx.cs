using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;

namespace TRAVEL_DESTINATION_GUIDE
{
    public partial class DestinationDetails : System.Web.UI.Page
    {
        private readonly string connString =
            ConfigurationManager.ConnectionStrings["TravelDestinationGuideDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadDestinationDetails();
            }
        }

        private void LoadDestinationDetails()
        {
            string idText = Request.QueryString["id"];
            int destinationId;

            if (!int.TryParse(idText, out destinationId))
            {
                Response.Redirect("INDEX.aspx");
                return;
            }

            string query = @"
                SELECT 
                    d.DestinationId,
                    d.DestinationName,
                    d.Location,
                    d.Description,
                    d.BestTimeToVisit,
                    d.ImagePath,
                    c.CategoryName,
                    dd.FullDescription,
                    dd.MapQuery
                FROM Destinations d
                INNER JOIN Categories c ON d.CategoryId = c.CategoryId
                LEFT JOIN DestinationDetails dd ON d.DestinationId = dd.DestinationId
                WHERE d.DestinationId = @DestinationId AND d.IsActive = 1";

            using (SqlConnection con = new SqlConnection(connString))
            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                cmd.Parameters.Add("@DestinationId", SqlDbType.Int).Value = destinationId;

                con.Open();
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        string name = reader["DestinationName"].ToString();
                        string category = reader["CategoryName"].ToString();
                        string location = reader["Location"] != DBNull.Value
                            ? reader["Location"].ToString()
                            : "India · Gujarat";
                        string description = reader["FullDescription"] != DBNull.Value
                            ? reader["FullDescription"].ToString()
                            : (reader["Description"] != DBNull.Value ? reader["Description"].ToString() : "");
                        string bestTime = reader["BestTimeToVisit"] != DBNull.Value
                            ? reader["BestTimeToVisit"].ToString()
                            : "October - March";
                        string imagePath = reader["ImagePath"].ToString();
                        string rawMapQuery = reader["MapQuery"] != DBNull.Value
                            ? reader["MapQuery"].ToString()
                            : name + ", Gujarat, India";

                        // Display Data
                        imgDestination.ImageUrl = imagePath;
                        imgDestination.AlternateText = name;
                        lblCategory.Text = category;
                        lblName.Text = name;
                        lblLocation.Text = "📍 " + location;
                        lblDescription.Text = description;
                        lblBestTime.Text = bestTime;

                        // Google Maps Embed & Link
                        string encodedMapQuery = HttpUtility.UrlEncode(rawMapQuery);
                        mapFrame.Attributes["src"] = "https://www.google.com/maps?q=" + encodedMapQuery + "&output=embed";
                        googleMapLink.HRef = "https://www.google.com/maps/search/?api=1&query=" + encodedMapQuery;

                        // Routes directly to BusSearch.aspx with destination pre-selected
                        btnBookBus.HRef = "BusSearch.aspx?destId=" + destinationId;
                    }
                    else
                    {
                        Response.Redirect("INDEX.aspx");
                    }
                }
            }
        }
    }
}