using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Net;
using System.Net.Mail;
using System.Text.RegularExpressions;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace TRAVEL_DESTINATION_GUIDE
{
    public partial class INDEX : System.Web.UI.Page
    {
        private readonly string connString =
            ConfigurationManager.ConnectionStrings["TravelDestinationGuideDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                EnsureWishlistTableExists();
                txtsearch.Text = string.Empty;
                lblModalMessage.Text = string.Empty;
                pnlWishToast.Visible = false;
                ViewState["SelectedCategory"] = null;
                LoadDestinations(null, null);

                if (Request.QueryString["auth"] == "open" || !string.IsNullOrEmpty(Request.QueryString["returnUrl"]))
                {
                    ViewState["ShowAuthModal"] = true;
                }
            }
        }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            hfIsPostBack.Value = IsPostBack.ToString().ToLower();
            hfIsLoggedIn.Value = (!string.IsNullOrEmpty(GetCurrentUserKey())).ToString().ToLower();
            hfShowModal.Value = (ViewState["ShowAuthModal"] != null && (bool)ViewState["ShowAuthModal"]).ToString().ToLower();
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

        protected void btnall_Click(object sender, EventArgs e)
        {
            pnlWishToast.Visible = false;
            txtsearch.Text = string.Empty;
            ViewState["SelectedCategory"] = null;
            SetActiveTab(btnall);
            LoadDestinations(null, null);
        }

        protected void btnreligious_Click(object sender, EventArgs e)
        {
            pnlWishToast.Visible = false;
            ViewState["SelectedCategory"] = "Religious";
            SetActiveTab(btnreligious);
            LoadDestinations("Religious", txtsearch.Text.Trim());
        }

        protected void btnhistorical_Click(object sender, EventArgs e)
        {
            pnlWishToast.Visible = false;
            ViewState["SelectedCategory"] = "Historical";
            SetActiveTab(btnhistorical);
            LoadDestinations("Historical", txtsearch.Text.Trim());
        }

        protected void btnmountain_Click(object sender, EventArgs e)
        {
            pnlWishToast.Visible = false;
            ViewState["SelectedCategory"] = "Mountain";
            SetActiveTab(btnmountain);
            LoadDestinations("Mountain", txtsearch.Text.Trim());
        }

        protected void txtsearch_TextChanged(object sender, EventArgs e)
        {
            pnlWishToast.Visible = false;
            string selectedCategory = ViewState["SelectedCategory"] as string;
            LoadDestinations(selectedCategory, txtsearch.Text.Trim());
        }

        private void SetActiveTab(Button activeBtn)
        {
            Button[] allTabs = { btnall, btnreligious, btnhistorical, btnmountain };
            foreach (Button btn in allTabs)
            {
                btn.CssClass = btn.CssClass.Replace(" active", string.Empty).Trim();
            }
            if (activeBtn != null && !activeBtn.CssClass.Contains("active"))
            {
                activeBtn.CssClass += " active";
            }
        }

        private HashSet<int> GetUserWishlistedIds()
        {
            HashSet<int> ids = new HashSet<int>();
            string userKey = GetCurrentUserKey();
            if (string.IsNullOrEmpty(userKey))
            {
                return ids;
            }

            try
            {
                using (SqlConnection con = new SqlConnection(connString))
                using (SqlCommand cmd = new SqlCommand("SELECT DestinationId FROM Wishlist WHERE Email = @Email", con))
                {
                    cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userKey;
                    con.Open();
                    using (SqlDataReader rdr = cmd.ExecuteReader())
                    {
                        while (rdr.Read())
                        {
                            ids.Add(Convert.ToInt32(rdr["DestinationId"]));
                        }
                    }
                }
            }
            catch
            {
            }

            return ids;
        }

        private void LoadDestinations(string categoryName, string searchText)
        {
            string query = @"
                SELECT
                    d.DestinationId,
                    d.DestinationName,
                    d.BestTimeToVisit,
                    d.ImagePath,
                    c.CategoryName
                FROM Destinations d
                INNER JOIN Categories c ON d.CategoryId = c.CategoryId
                WHERE d.IsActive = 1";

            if (!string.IsNullOrWhiteSpace(categoryName))
            {
                query += " AND c.CategoryName = @CategoryName";
            }

            if (!string.IsNullOrWhiteSpace(searchText))
            {
                query += " AND (d.DestinationName LIKE @Search OR c.CategoryName LIKE @Search)";
            }

            query += " ORDER BY d.DestinationName ASC";

            using (SqlConnection con = new SqlConnection(connString))
            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                if (!string.IsNullOrWhiteSpace(categoryName))
                {
                    cmd.Parameters.Add("@CategoryName", SqlDbType.NVarChar, 100).Value = categoryName;
                }

                if (!string.IsNullOrWhiteSpace(searchText))
                {
                    cmd.Parameters.Add("@Search", SqlDbType.NVarChar, 150).Value = "%" + searchText + "%";
                }

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    dt.Columns.Add("IsWishlisted", typeof(bool));
                    HashSet<int> wishlistedIds = GetUserWishlistedIds();

                    foreach (DataRow row in dt.Rows)
                    {
                        int destId = Convert.ToInt32(row["DestinationId"]);
                        row["IsWishlisted"] = wishlistedIds.Contains(destId);
                    }

                    repeter.DataSource = dt;
                    repeter.DataBind();
                }
            }
        }

        /* ================= CARD HEART WISHLIST TOGGLE ================= */
        protected void repeter_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "ToggleWishlist")
            {
                string userKey = GetCurrentUserKey();
                if (string.IsNullOrEmpty(userKey))
                {
                    ViewState["ShowAuthModal"] = true;
                    ShowModalError("Please login first to save destinations to your Wishlist.");
                    return;
                }

                EnsureWishlistTableExists();
                int destinationId = Convert.ToInt32(e.CommandArgument);

                try
                {
                    using (SqlConnection con = new SqlConnection(connString))
                    {
                        con.Open();

                        string checkSql = "SELECT COUNT(1) FROM Wishlist WHERE Email = @Email AND DestinationId = @DestinationId";
                        using (SqlCommand checkCmd = new SqlCommand(checkSql, con))
                        {
                            checkCmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userKey;
                            checkCmd.Parameters.Add("@DestinationId", SqlDbType.Int).Value = destinationId;

                            int exists = Convert.ToInt32(checkCmd.ExecuteScalar());
                            if (exists > 0)
                            {
                                string delSql = "DELETE FROM Wishlist WHERE Email = @Email AND DestinationId = @DestinationId";
                                using (SqlCommand delCmd = new SqlCommand(delSql, con))
                                {
                                    delCmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userKey;
                                    delCmd.Parameters.Add("@DestinationId", SqlDbType.Int).Value = destinationId;
                                    delCmd.ExecuteNonQuery();
                                }

                                pnlWishToast.Visible = true;
                                lblWishToast.Text = "Removed from your Wishlist.";
                            }
                            else
                            {
                                string insSql = "INSERT INTO Wishlist (Email, DestinationId) VALUES (@Email, @DestinationId)";
                                using (SqlCommand insCmd = new SqlCommand(insSql, con))
                                {
                                    insCmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userKey;
                                    insCmd.Parameters.Add("@DestinationId", SqlDbType.Int).Value = destinationId;
                                    insCmd.ExecuteNonQuery();
                                }

                                pnlWishToast.Visible = true;
                                lblWishToast.Text = "&#9829; Added to your Wishlist! Click 'Wishlist' in the top menu to view.";
                            }
                        }
                    }
                }
                catch (Exception ex)
                {
                    pnlWishToast.Visible = true;
                    lblWishToast.Text = "Wishlist Error: " + ex.Message;
                }

                string selectedCategory = ViewState["SelectedCategory"] as string;
                LoadDestinations(selectedCategory, txtsearch.Text.Trim());

                Site1 master = this.Master as Site1;
                if (master != null)
                {
                    master.UpdateHeaderState();
                }
            }
        }

        /* ================= CAPTCHA REFRESH (SYNC BOTH IMAGES) ================= */
        protected void btnRefreshCaptcha_Click(object sender, EventArgs e)
        {
            ViewState["ShowAuthModal"] = true;
            RefreshCaptchaImages();
            lblModalMessage.Text = string.Empty;
        }

        private void RefreshCaptchaImages()
        {
            string freshUrl = "captcha.aspx?t=" + DateTime.Now.Ticks.ToString();
            imgSignupCaptcha.ImageUrl = freshUrl;
            imgLoginCaptcha.ImageUrl = freshUrl;
            txtSignupCaptcha.Text = string.Empty;
            txtLoginCaptcha.Text = string.Empty;
        }

        /* ================= MERGED LOGIN LOGIC (ADMIN + USER) ================= */
        protected void btnLogin_Click(object sender, EventArgs e)
        {
            ViewState["ShowAuthModal"] = true;

            string email = txtLoginEmail.Text.Trim();
            string password = txtLoginPassword.Text;
            string captcha = txtLoginCaptcha.Text.Trim();

            if (string.IsNullOrEmpty(email) || string.IsNullOrEmpty(password) || string.IsNullOrEmpty(captcha))
            {
                ShowModalError("Please enter email/ID, password, and captcha.");
                return;
            }

            // Normal users ke liye '@' compulsory rakho, sirf Admin_781012 ko bina '@' allow karo
            if (!email.Equals("Admin_781012", StringComparison.OrdinalIgnoreCase) && !email.Contains("@"))
            {
                ShowModalError("Please include an '@' in the email address.");
                return;
            }

            string sessionCaptcha = Session["CaptchaCode"] as string;
            if (sessionCaptcha == null || !captcha.Equals(sessionCaptcha, StringComparison.OrdinalIgnoreCase))
            {
                ShowModalError("Invalid Captcha.");
                return;
            }

            string clientIp = Request.UserHostAddress ?? "";

            // 1. DIRECT ADMIN LOGIN CHECK (Admin_781012 / ADMIN@781012)
            if (email.Equals("Admin_781012", StringComparison.OrdinalIgnoreCase) && password == "ADMIN@781012")
            {
                using (SqlConnection con = new SqlConnection(connString))
                {
                    con.Open();

                    string ensureAdminSql = @"
                        IF NOT EXISTS (SELECT 1 FROM Users WHERE Email = N'Admin_781012')
                            INSERT INTO Users (Email, FullName, Mobile, Password, Role)
                            VALUES (N'Admin_781012', N'System Admin', N'9999999999', N'ADMIN@781012', N'Admin');
                        ELSE
                            UPDATE Users
                            SET FullName = N'System Admin', Mobile = N'9999999999', Role = N'Admin', Password = N'ADMIN@781012'
                            WHERE Email = N'Admin_781012';";

                    using (SqlCommand adminCmd = new SqlCommand(ensureAdminSql, con))
                    {
                        adminCmd.ExecuteNonQuery();
                    }

                    string logQuery = "INSERT INTO LoginHistory (Email, IpAddress) VALUES (@Email, @Ip)";
                    using (SqlCommand logCmd = new SqlCommand(logQuery, con))
                    {
                        logCmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = "Admin_781012";
                        logCmd.Parameters.Add("@Ip", SqlDbType.NVarChar, 50).Value = clientIp;
                        logCmd.ExecuteNonQuery();
                    }
                }

                Session["UserEmail"] = "Admin_781012";
                Session["UserName"] = "System Admin";
                Session["UserMobile"] = "9999999999";
                Session["UserRole"] = "Admin";

                ViewState["ShowAuthModal"] = false;
                string welcomeScript = "alert('Welcome, Admin!'); window.location='AdminDashboard.aspx';";
                ClientScript.RegisterStartupScript(this.GetType(), "AdminWelcomeRedirect", welcomeScript, true);
                return;
            }

            // 2. STANDARD DATABASE USER / ADMIN LOGIN
            using (SqlConnection con = new SqlConnection(connString))
            {
                con.Open();

                string query = @"
                    SELECT Email, FullName, Mobile, Role
                    FROM Users
                    WHERE Email = @Email AND Password = @Password";

                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = email;
                    cmd.Parameters.Add("@Password", SqlDbType.NVarChar, 100).Value = password;

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            string userEmail = reader["Email"].ToString();
                            string fullName = reader["FullName"].ToString();
                            string mobile = reader["Mobile"].ToString();
                            string role = reader["Role"].ToString();

                            reader.Close();

                            string logQuery = "INSERT INTO LoginHistory (Email, IpAddress) VALUES (@Email, @Ip)";
                            using (SqlCommand logCmd = new SqlCommand(logQuery, con))
                            {
                                logCmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = userEmail;
                                logCmd.Parameters.Add("@Ip", SqlDbType.NVarChar, 50).Value = clientIp;
                                logCmd.ExecuteNonQuery();
                            }

                            Session["UserEmail"] = userEmail;
                            Session["UserName"] = fullName;
                            Session["UserMobile"] = mobile;
                            Session["UserRole"] = role;

                            if (userEmail.Contains("@"))
                            {
                                EmailHelper.SendLoginAlertEmail(fullName, userEmail, clientIp);
                            }

                            string returnUrl = Request.QueryString["returnUrl"];
                            if (!string.IsNullOrEmpty(returnUrl))
                            {
                                Response.Redirect(Server.UrlDecode(returnUrl));
                            }
                            else if (role.Equals("Admin", StringComparison.OrdinalIgnoreCase))
                            {
                                ViewState["ShowAuthModal"] = false;
                                string welcomeScript = "alert('Welcome, Admin!'); window.location='AdminDashboard.aspx';";
                                ClientScript.RegisterStartupScript(this.GetType(), "AdminWelcomeRedirect", welcomeScript, true);
                            }
                            else
                            {
                                Response.Redirect("INDEX.aspx");
                            }
                        }
                        else
                        {
                            ShowModalError("Invalid Email or Password.");
                        }
                    }
                }
            }
        }

        /* ================= FORGOT PASSWORD (OTP AUTHENTICATION) ================= */
        protected void lnkForgotPassword_Click(object sender, EventArgs e)
        {
            ViewState["ShowAuthModal"] = true;
            pnlLoginBox.Visible = false;
            pnlForgotBox.Visible = true;
            pnlOtpVerifyStep.Visible = false;
            pnlOtpHint.Visible = false;
            txtForgotEmail.Text = txtLoginEmail.Text.Trim();
            lblModalMessage.Text = string.Empty;
        }

        protected void lnkBackToLogin_Click(object sender, EventArgs e)
        {
            ViewState["ShowAuthModal"] = true;
            pnlForgotBox.Visible = false;
            pnlLoginBox.Visible = true;
            pnlOtpVerifyStep.Visible = false;
            pnlOtpHint.Visible = false;
            RefreshCaptchaImages();
            lblModalMessage.Text = string.Empty;
        }

        protected void btnSendOtp_Click(object sender, EventArgs e)
        {
            ViewState["ShowAuthModal"] = true;
            pnlLoginBox.Visible = false;
            pnlForgotBox.Visible = true;

            string email = txtForgotEmail.Text.Trim();
            if (string.IsNullOrEmpty(email))
            {
                ShowModalError("Please enter your registered email address.");
                return;
            }

            string userName = string.Empty;
            using (SqlConnection con = new SqlConnection(connString))
            {
                con.Open();
                string sql = "SELECT FullName FROM Users WHERE Email = @Email";
                using (SqlCommand cmd = new SqlCommand(sql, con))
                {
                    cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = email;
                    object result = cmd.ExecuteScalar();
                    if (result == null || result == DBNull.Value)
                    {
                        pnlOtpVerifyStep.Visible = false;
                        ShowModalError("No account found with this email address.");
                        return;
                    }
                    userName = result.ToString();
                }
            }

            Random rnd = new Random();
            string otp = rnd.Next(100000, 999999).ToString();

            Session["ResetOtpCode"] = otp;
            Session["ResetOtpEmail"] = email;
            Session["ResetOtpExpiry"] = DateTime.Now.AddMinutes(5);

            bool emailSent = SendOtpEmailViaGmail(userName, email, otp);

            pnlOtpVerifyStep.Visible = true;
            txtResetOtp.Text = string.Empty;
            txtNewPassword.Text = string.Empty;
            txtConfirmNewPassword.Text = string.Empty;

            if (emailSent)
            {
                pnlOtpHint.Visible = false;
                ShowModalSuccess("6-digit OTP sent to " + email + ". Valid for 5 minutes.");
            }
            else
            {
                pnlOtpHint.Visible = true;
                lblOtpHint.Text = "<strong>Demo OTP (SMTP not configured):</strong> Your 6-digit OTP is <strong>" + otp + "</strong>";
                ShowModalSuccess("OTP generated! Enter the 6-digit OTP and set your new password.");
            }
        }

        protected void btnResetPassword_Click(object sender, EventArgs e)
        {
            ViewState["ShowAuthModal"] = true;
            pnlLoginBox.Visible = false;
            pnlForgotBox.Visible = true;
            pnlOtpVerifyStep.Visible = true;

            string email = txtForgotEmail.Text.Trim();
            string enteredOtp = txtResetOtp.Text.Trim();
            string newPassword = txtNewPassword.Text;
            string confirmPassword = txtConfirmNewPassword.Text;

            string sessionOtp = Session["ResetOtpCode"] as string;
            string sessionEmail = Session["ResetOtpEmail"] as string;
            DateTime? expiry = Session["ResetOtpExpiry"] as DateTime?;

            if (string.IsNullOrEmpty(sessionOtp) || string.IsNullOrEmpty(sessionEmail) || expiry == null)
            {
                ShowModalError("OTP session expired. Please click 'Send 6-Digit OTP' again.");
                return;
            }

            if (DateTime.Now > expiry.Value)
            {
                Session.Remove("ResetOtpCode");
                Session.Remove("ResetOtpEmail");
                Session.Remove("ResetOtpExpiry");
                ShowModalError("OTP has expired (5 mins limit). Please request a new OTP.");
                return;
            }

            if (!email.Equals(sessionEmail, StringComparison.OrdinalIgnoreCase) || enteredOtp != sessionOtp)
            {
                ShowModalError("Invalid 6-digit OTP. Please check and try again.");
                return;
            }

            if (!Regex.IsMatch(newPassword, @"^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^a-zA-Z0-9]).{8,}$"))
            {
                ShowModalError("New password must be at least 8 characters with 1 Capital, 1 Small, 1 Number, and 1 Special symbol.");
                return;
            }

            if (newPassword != confirmPassword)
            {
                ShowModalError("New Password and Confirm New Password do not match.");
                return;
            }

            using (SqlConnection con = new SqlConnection(connString))
            {
                con.Open();
                string updateSql = "UPDATE Users SET Password = @Password WHERE Email = @Email";
                using (SqlCommand cmd = new SqlCommand(updateSql, con))
                {
                    cmd.Parameters.Add("@Password", SqlDbType.NVarChar, 100).Value = newPassword;
                    cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = sessionEmail;
                    cmd.ExecuteNonQuery();
                }
            }

            Session.Remove("ResetOtpCode");
            Session.Remove("ResetOtpEmail");
            Session.Remove("ResetOtpExpiry");

            pnlForgotBox.Visible = false;
            pnlOtpVerifyStep.Visible = false;
            pnlOtpHint.Visible = false;
            pnlLoginBox.Visible = true;

            txtLoginEmail.Text = email;
            txtLoginPassword.Text = string.Empty;
            RefreshCaptchaImages();

            ShowModalSuccess("Password updated successfully! Please login with your new password.");
        }

        private bool SendOtpEmailViaGmail(string name, string toEmail, string otp)
        {
            try
            {
                string senderEmail = ConfigurationManager.AppSettings["SmtpEmail"];
                string appPassword = ConfigurationManager.AppSettings["SmtpPassword"];

                if (string.IsNullOrWhiteSpace(senderEmail) || string.IsNullOrWhiteSpace(appPassword))
                {
                    return false;
                }

                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

                string htmlBody = @"
                <div style='font-family:Segoe UI,Arial,sans-serif;background:#F4F6F9;padding:28px 14px;'>
                    <div style='max-width:560px;margin:0 auto;background:#FFFFFF;border-radius:16px;overflow:hidden;box-shadow:0 10px 30px rgba(20,43,74,0.12);border:1px solid #E2E8F0;'>
                        <div style='background:linear-gradient(135deg,#142B4A 0%,#1E4270 100%);padding:24px;text-align:center;border-bottom:4px solid #D6AD60;'>
                            <div style='font-size:11px;letter-spacing:2px;color:#E8C177;font-weight:700;'>TRAVEL DESTINATION GUIDE</div>
                            <h2 style='margin:6px 0 0;color:#FFFFFF;font-size:22px;'>Password Reset OTP</h2>
                        </div>
                        <div style='padding:26px;color:#1E293B;font-size:14.5px;line-height:1.6;'>
                            <p>Hello <strong>" + name + @"</strong>,</p>
                            <p>Use the following 6-digit One-Time Password (OTP) to reset your account password:</p>
                            <div style='background:#FFFBEB;border:2px dashed #D6AD60;border-radius:12px;padding:16px;text-align:center;margin:18px 0;'>
                                <span style='font-size:30px;font-weight:800;letter-spacing:8px;color:#142B4A;'>" + otp + @"</span>
                            </div>
                            <p style='font-size:13px;color:#64748B;'>This OTP is valid for <strong>5 minutes</strong>. Do not share it with anyone.</p>
                        </div>
                    </div>
                </div>";

                using (MailMessage mail = new MailMessage())
                {
                    mail.From = new MailAddress(senderEmail, "Travel Destination Guide");
                    mail.To.Add(toEmail);
                    mail.Subject = "Password Reset OTP - Travel Destination Guide";
                    mail.Body = htmlBody;
                    mail.IsBodyHtml = true;

                    using (SmtpClient smtp = new SmtpClient("smtp.gmail.com", 587))
                    {
                        smtp.Credentials = new NetworkCredential(senderEmail, appPassword);
                        smtp.EnableSsl = true;
                        smtp.Timeout = 15000;
                        smtp.Send(mail);
                    }
                }

                return true;
            }
            catch
            {
                return false;
            }
        }

        /* ================= MERGED SIGNUP LOGIC ================= */
        protected void btnSignup_Click(object sender, EventArgs e)
        {
            ViewState["ShowAuthModal"] = true;

            string name = txtSignupName.Text.Trim();
            string mobile = txtSignupMobile.Text.Trim();
            string email = txtSignupEmail.Text.Trim();
            string password = txtSignupPassword.Text;
            string confirmPassword = txtSignupConfirmPassword.Text;
            string captcha = txtSignupCaptcha.Text.Trim();

            if (string.IsNullOrEmpty(name) ||
                string.IsNullOrEmpty(mobile) ||
                string.IsNullOrEmpty(email) ||
                string.IsNullOrEmpty(password) ||
                string.IsNullOrEmpty(confirmPassword) ||
                string.IsNullOrEmpty(captcha))
            {
                ShowModalError("Please fill all fields.");
                return;
            }

            if (!Regex.IsMatch(mobile, @"^[0-9]{10}$"))
            {
                ShowModalError("Please enter a valid 10-digit mobile number.");
                return;
            }

            if (!Regex.IsMatch(password, @"^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^a-zA-Z0-9]).{8,}$"))
            {
                ShowModalError("Password must be at least 8 characters and include 1 Capital letter, 1 Small letter, 1 Number, and 1 Special symbol.");
                return;
            }

            if (password != confirmPassword)
            {
                ShowModalError("Password and Confirm Password do not match.");
                return;
            }

            string sessionCaptcha = Session["CaptchaCode"] as string;
            if (sessionCaptcha == null || !captcha.Equals(sessionCaptcha, StringComparison.OrdinalIgnoreCase))
            {
                ShowModalError("Invalid Captcha.");
                return;
            }

            using (SqlConnection con = new SqlConnection(connString))
            {
                con.Open();

                string checkQuery = "SELECT COUNT(1) FROM Users WHERE Email = @Email";
                using (SqlCommand checkCmd = new SqlCommand(checkQuery, con))
                {
                    checkCmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = email;
                    int exists = Convert.ToInt32(checkCmd.ExecuteScalar());
                    if (exists > 0)
                    {
                        ShowModalError("This email is already registered. Please login on the right side.");
                        return;
                    }
                }

                string insertQuery = @"
                    INSERT INTO Users (Email, FullName, Mobile, Password, Role)
                    VALUES (@Email, @FullName, @Mobile, @Password, N'User');";

                using (SqlCommand insertCmd = new SqlCommand(insertQuery, con))
                {
                    insertCmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = email;
                    insertCmd.Parameters.Add("@FullName", SqlDbType.NVarChar, 100).Value = name;
                    insertCmd.Parameters.Add("@Mobile", SqlDbType.NVarChar, 15).Value = mobile;
                    insertCmd.Parameters.Add("@Password", SqlDbType.NVarChar, 100).Value = password;
                    insertCmd.ExecuteNonQuery();
                }
            }

            EmailHelper.SendWelcomeEmail(name, email);

            txtSignupName.Text = string.Empty;
            txtSignupMobile.Text = string.Empty;
            txtSignupEmail.Text = string.Empty;
            txtSignupPassword.Text = string.Empty;
            txtSignupConfirmPassword.Text = string.Empty;

            pnlForgotBox.Visible = false;
            pnlLoginBox.Visible = true;
            txtLoginEmail.Text = email;
            txtLoginPassword.Focus();
            RefreshCaptchaImages();

            ShowModalSuccess("Account created successfully! Please login now on the right side to continue.");
        }

        private void ShowModalError(string msg)
        {
            lblModalMessage.Text = msg;
            lblModalMessage.ForeColor = System.Drawing.Color.Red;
        }

        private void ShowModalSuccess(string msg)
        {
            lblModalMessage.Text = msg;
            lblModalMessage.ForeColor = System.Drawing.Color.FromArgb(22, 163, 74);
        }
    }
}