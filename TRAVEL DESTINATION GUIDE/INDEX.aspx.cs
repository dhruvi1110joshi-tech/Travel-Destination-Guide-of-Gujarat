using System;
using System.Collections.Generic;

namespace TRAVEL_DESTINATION_GUIDE
{
    public partial class INDEX : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadDestinations();
            }
        }

        private void LoadDestinations()
        {
            List<Destination> destinations = new List<Destination>();

            // Akshardham Temple
            destinations.Add(new Destination
            {
                Id = 1,
                PhotoUrl = "images/Akshardham temple.jpg",
                Category = "Historical",
                Name = "Akshardham Temple",
                Country = "India",
                Tagline = "Gandhinagar, Gujarat",
                Desc = "Akshardham Temple is a beautiful and famous temple located in Gandhinagar, Gujarat.",
                BestTime = "October - March"
            });

            repeter.DataSource = destinations;
            repeter.DataBind();
        }
    }

    public class Destination
    {
        public int Id { get; set; }
        public string PhotoUrl { get; set; }
        public string Category { get; set; }
        public string Name { get; set; }
        public string Country { get; set; }
        public string Tagline { get; set; }
        public string Desc { get; set; }
        public string BestTime { get; set; }
    }
}