using System;
using System.Configuration;
using System.Net;
using System.Net.Mail;

namespace TRAVEL_DESTINATION_GUIDE
{
    public static class EmailHelper
    {
        private static bool SendHtmlEmail(string toEmail, string subject, string htmlBody)
        {
            try
            {
                string senderEmail = ConfigurationManager.AppSettings["SmtpEmail"];
                string appPassword = ConfigurationManager.AppSettings["SmtpPassword"];

                if (string.IsNullOrWhiteSpace(senderEmail) || string.IsNullOrWhiteSpace(appPassword) || string.IsNullOrWhiteSpace(toEmail))
                {
                    return false;
                }

                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

                using (MailMessage mail = new MailMessage())
                {
                    mail.From = new MailAddress(senderEmail, "Travel Destination Guide");
                    mail.To.Add(toEmail);
                    mail.ReplyToList.Add(new MailAddress(senderEmail, "Travel Destination Guide Support"));
                    mail.Headers.Add("X-Priority", "3");
                    mail.Subject = subject;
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

        private static string WrapTemplate(string headerTitle, string headerSubtitle, string badgeText, string badgeBg, string badgeColor, string bodyHtml)
        {
            return @"
            <div style='font-family:Segoe UI,Arial,sans-serif;background:#F4F6F9;padding:28px 14px;'>
                <div style='max-width:600px;margin:0 auto;background:#FFFFFF;border-radius:16px;overflow:hidden;box-shadow:0 10px 30px rgba(20,43,74,0.12);border:1px solid #E2E8F0;'>
                    <div style='background:linear-gradient(135deg,#142B4A 0%,#1E4270 100%);padding:28px 24px;text-align:center;border-bottom:4px solid #D6AD60;'>
                        <div style='font-size:11px;letter-spacing:2px;text-transform:uppercase;color:#E8C177;font-weight:700;'>TRAVEL DESTINATION GUIDE · GUJARAT</div>
                        <h1 style='margin:8px 0 4px;font-size:24px;color:#FFFFFF;'>" + headerTitle + @"</h1>
                        <p style='margin:0;font-size:13.5px;color:#CBD5E1;'>" + headerSubtitle + @"</p>
                    </div>
                    <div style='padding:26px 26px 20px;color:#1E293B;font-size:14.5px;line-height:1.65;'>
                        <div style='margin-bottom:16px;'>
                            <span style='display:inline-block;background:" + badgeBg + @";color:" + badgeColor + @";font-size:12px;font-weight:700;padding:5px 12px;border-radius:999px;'>" + badgeText + @"</span>
                        </div>
                        " + bodyHtml + @"
                    </div>
                    <div style='background:#F8FAFC;padding:16px 24px;text-align:center;border-top:1px solid #E2E8F0;font-size:12px;color:#64748B;'>
                        Thank you for travelling with <strong style='color:#142B4A;'>Travel Destination Guide</strong>.<br/>
                        This is an automated message — please do not reply directly.
                    </div>
                </div>
            </div>";
        }

        // 1. CREATE ACCOUNT WELCOME EMAIL
        public static void SendWelcomeEmail(string name, string toEmail)
        {
            string body = @"
                <p>Hello <strong style='color:#142B4A;'>" + name + @"</strong>,</p>
                <p>Welcome to <strong>Travel Destination Guide</strong>! Your account has been created successfully.</p>
                <div style='background:#FFFBEB;border-left:4px solid #D6AD60;padding:14px 16px;border-radius:8px;margin:16px 0;'>
                    <strong style='color:#92400E;'>What you can do now:</strong>
                    <ul style='margin:8px 0 0;padding-left:18px;color:#334155;'>
                        <li>Explore Religious, Historical &amp; Mountain destinations across Gujarat</li>
                        <li>Save favourite places to your personal Wishlist</li>
                        <li>Book AC/Sleeper buses with instant seat selection</li>
                    </ul>
                </div>
                <p style='margin-top:16px;'>Registered Email: <strong>" + toEmail + @"</strong></p>";

            string html = WrapTemplate(
                "Welcome Aboard!",
                "Your Gujarat travel journey starts here",
                "ACCOUNT CREATED",
                "#DCFCE7",
                "#166534",
                body
            );

            SendHtmlEmail(toEmail, "Welcome to Travel Destination Guide!", html);
        }

        // 2. LOGIN ALERT EMAIL
        public static void SendLoginAlertEmail(string name, string toEmail, string ipAddress)
        {
            string loginTime = DateTime.Now.ToString("dd MMM yyyy, hh:mm tt");
            string body = @"
                <p>Hello <strong style='color:#142B4A;'>" + name + @"</strong>,</p>
                <p>We noticed a new sign-in to your <strong>Travel Destination Guide</strong> account.</p>
                <table style='width:100%;border-collapse:collapse;margin:16px 0;background:#F8FAFC;border-radius:10px;overflow:hidden;'>
                    <tr>
                        <td style='padding:10px 14px;border-bottom:1px solid #E2E8F0;color:#64748B;font-size:13px;'>Account Email</td>
                        <td style='padding:10px 14px;border-bottom:1px solid #E2E8F0;font-weight:700;color:#142B4A;'>" + toEmail + @"</td>
                    </tr>
                    <tr>
                        <td style='padding:10px 14px;border-bottom:1px solid #E2E8F0;color:#64748B;font-size:13px;'>Login Time</td>
                        <td style='padding:10px 14px;border-bottom:1px solid #E2E8F0;font-weight:700;color:#142B4A;'>" + loginTime + @"</td>
                    </tr>
                    <tr>
                        <td style='padding:10px 14px;color:#64748B;font-size:13px;'>IP Address</td>
                        <td style='padding:10px 14px;font-weight:700;color:#142B4A;'>" + (string.IsNullOrEmpty(ipAddress) ? "Local Device" : ipAddress) + @"</td>
                    </tr>
                </table>
                <p style='font-size:13px;color:#64748B;'>If this was you, no action is needed. If not, please reset your password immediately using Forgot Password.</p>";

            string html = WrapTemplate(
                "New Login Detected",
                "Account security notification",
                "LOGIN SUCCESSFUL",
                "#DBEAFE",
                "#1E40AF",
                body
            );

            SendHtmlEmail(toEmail, "Login Alert - Travel Destination Guide", html);
        }

        // SHARED TICKET DESIGN BUILDER (EXACT BOARDING PASS STYLE FOR BOOKED & CANCELLED)
        private static string BuildTicketCardHtml(
            bool isCancelled,
            string bookingId,
            string busName,
            string busType,
            string sourceCity,
            string destinationName,
            string boardingPoint,
            string droppingPoint,
            string travelDate,
            string departureTime,
            string arrivalTime,
            string seats,
            string passengers,
            string mobile,
            string totalAmount)
        {
            string headerBg = isCancelled
                ? "linear-gradient(135deg,#7F1D1D 0%,#991B1B 100%)"
                : "linear-gradient(135deg,#142B4A 0%,#1E4270 100%)";

            string statusBadge = isCancelled
                ? "<span style='display:inline-block;background:#FEE2E2;color:#991B1B;border:1.5px solid #EF4444;padding:5px 14px;border-radius:999px;font-size:11.5px;font-weight:800;letter-spacing:1px;'>&#10006; CANCELLED TICKET</span>"
                : "<span style='display:inline-block;background:#DCFCE7;color:#166534;border:1.5px solid #22C55E;padding:5px 14px;border-radius:999px;font-size:11.5px;font-weight:800;letter-spacing:1px;'>&#10004; CONFIRMED E-TICKET</span>";

            string amountLabel = isCancelled ? "REFUNDABLE FARE" : "TOTAL FARE PAID";
            string amountColor = isCancelled ? "#DC2626" : "#16A34A";

            string stampBanner = isCancelled
                ? @"<div style='background:#FEF2F2;border:2px dashed #EF4444;border-radius:10px;padding:12px 16px;margin:16px 0;text-align:center;'>
                        <div style='font-size:16px;font-weight:900;color:#B91C1C;letter-spacing:2px;'>TICKET CANCELLED</div>
                        <div style='font-size:12px;color:#7F1D1D;margin-top:3px;'>Cancelled on " + DateTime.Now.ToString("dd MMM yyyy, hh:mm tt") + @" · Refund will be credited in 3–5 working days</div>
                    </div>"
                : "";

            return @"
            <div style='font-family:Segoe UI,Arial,sans-serif;background:#EEF2F6;padding:26px 12px;'>
                <div style='max-width:640px;margin:0 auto;background:#FFFFFF;border-radius:18px;overflow:hidden;box-shadow:0 14px 36px rgba(20,43,74,0.16);border:1.5px solid #CBD5E1;'>
                    
                    <!-- TOP BOARDING PASS HEADER -->
                    <div style='background:" + headerBg + @";padding:22px 26px;border-bottom:4px solid #D6AD60;'>
                        <table style='width:100%;border-collapse:collapse;'>
                            <tr>
                                <td style='vertical-align:middle;'>
                                    <div style='font-size:11px;letter-spacing:2px;color:#E8C177;font-weight:700;'>TRAVEL DESTINATION GUIDE · GUJARAT</div>
                                    <div style='font-size:22px;font-weight:800;color:#FFFFFF;margin-top:4px;'>BUS E-TICKET / BOARDING PASS</div>
                                </td>
                                <td style='text-align:right;vertical-align:middle;'>
                                    " + statusBadge + @"
                                    <div style='font-size:13px;color:#E8C177;font-weight:800;margin-top:6px;'>PNR: " + bookingId + @"</div>
                                </td>
                            </tr>
                        </table>
                    </div>

                    <!-- ROUTE & JOURNEY STRIP -->
                    <div style='background:#F8FAFC;padding:20px 26px;border-bottom:2px dashed #CBD5E1;'>
                        <table style='width:100%;border-collapse:collapse;'>
                            <tr>
                                <td style='width:38%;vertical-align:top;'>
                                    <div style='font-size:11px;color:#64748B;font-weight:700;text-transform:uppercase;'>FROM (ORIGIN)</div>
                                    <div style='font-size:20px;font-weight:800;color:#142B4A;margin-top:2px;'>" + sourceCity + @"</div>
                                    <div style='font-size:12.5px;color:#334155;margin-top:3px;'><strong>Departure:</strong> " + departureTime + @"</div>
                                    <div style='font-size:11.5px;color:#64748B;margin-top:2px;'>Boarding: " + boardingPoint + @"</div>
                                </td>
                                <td style='width:24%;text-align:center;vertical-align:middle;'>
                                    <div style='font-size:22px;color:#D6AD60;font-weight:800;'>&#10142;</div>
                                    <div style='display:inline-block;background:#142B4A;color:#E8C177;font-size:11px;font-weight:700;padding:4px 10px;border-radius:999px;margin-top:4px;'>" + travelDate + @"</div>
                                </td>
                                <td style='width:38%;text-align:right;vertical-align:top;'>
                                    <div style='font-size:11px;color:#64748B;font-weight:700;text-transform:uppercase;'>TO (DESTINATION)</div>
                                    <div style='font-size:20px;font-weight:800;color:#142B4A;margin-top:2px;'>" + destinationName + @"</div>
                                    <div style='font-size:12.5px;color:#334155;margin-top:3px;'><strong>Arrival:</strong> " + (string.IsNullOrWhiteSpace(arrivalTime) ? "As per schedule" : arrivalTime) + @"</div>
                                    <div style='font-size:11.5px;color:#64748B;margin-top:2px;'>Dropping: " + (string.IsNullOrWhiteSpace(droppingPoint) ? destinationName + " Bus Stand" : droppingPoint) + @"</div>
                                </td>
                            </tr>
                        </table>
                    </div>

                    <!-- TICKET BODY -->
                    <div style='padding:22px 26px;'>
                        " + stampBanner + @"

                        <!-- BUS & SEAT SUMMARY BOXES -->
                        <table style='width:100%;border-collapse:collapse;margin-bottom:16px;'>
                            <tr>
                                <td style='width:50%;padding:10px 12px;background:#F8FAFC;border:1px solid #E2E8F0;border-radius:8px 0 0 8px;'>
                                    <div style='font-size:11px;color:#64748B;font-weight:700;'>BUS OPERATOR &amp; COACH</div>
                                    <div style='font-size:14.5px;font-weight:800;color:#142B4A;margin-top:3px;'>" + busName + @"</div>
                                    <div style='font-size:12px;color:#475569;'>" + busType + @"</div>
                                </td>
                                <td style='width:50%;padding:10px 12px;background:#FFFBEB;border:1px solid #FDE68A;border-radius:0 8px 8px 0;text-align:right;'>
                                    <div style='font-size:11px;color:#92400E;font-weight:700;'>SEAT NUMBER(S)</div>
                                    <div style='font-size:18px;font-weight:900;color:#142B4A;margin-top:3px;'>" + seats + @"</div>
                                    <div style='font-size:12px;color:#78350F;'>Contact: " + (string.IsNullOrWhiteSpace(mobile) ? "Registered Mobile" : mobile) + @"</div>
                                </td>
                            </tr>
                        </table>

                        <!-- PASSENGER DETAILS -->
                        <div style='border:1px solid #E2E8F0;border-radius:10px;overflow:hidden;margin-bottom:16px;'>
                            <div style='background:#142B4A;color:#FFFFFF;padding:8px 14px;font-size:12px;font-weight:700;letter-spacing:0.5px;'>PASSENGER DETAILS</div>
                            <div style='padding:12px 14px;font-size:13.5px;color:#1E293B;font-weight:600;line-height:1.6;'>
                                " + passengers + @"
                            </div>
                        </div>

                        <!-- FARE FOOTER -->
                        <div style='background:#F8FAFC;border:1px solid #E2E8F0;border-radius:10px;padding:12px 16px;'>
                            <table style='width:100%;border-collapse:collapse;'>
                                <tr>
                                    <td style='font-size:13px;font-weight:700;color:#475569;'>" + amountLabel + @"</td>
                                    <td style='text-align:right;font-size:20px;font-weight:900;color:" + amountColor + @";'>&#8377; " + totalAmount + @"</td>
                                </tr>
                            </table>
                        </div>

                        <div style='margin-top:14px;font-size:11.5px;color:#64748B;line-height:1.5;'>
                            <strong>Important:</strong> Please carry a valid government photo ID proof during boarding and reach the boarding point at least 15 minutes before departure.
                        </div>
                    </div>

                    <!-- BOTTOM FOOTER -->
                    <div style='background:#142B4A;color:#CBD5E1;padding:14px 24px;text-align:center;font-size:11.5px;'>
                        Travel Destination Guide · Official Digital Ticket · Support: traveldestinationguide781012@gmail.com
                    </div>
                </div>
            </div>";
        }

        // 3. BUS TICKET BOOKED EMAIL (FULL BOARDING PASS)
        public static void SendTicketBookedEmail(
            string toEmail, string bookingId, string busName, string busType,
            string sourceCity, string destinationName, string boardingPoint, string droppingPoint,
            string travelDate, string departureTime, string arrivalTime,
            string seats, string passengers, string mobile, string totalAmount)
        {
            string html = BuildTicketCardHtml(
                false, bookingId, busName, busType,
                sourceCity, destinationName, boardingPoint, droppingPoint,
                travelDate, departureTime, arrivalTime,
                seats, passengers, mobile, totalAmount
            );

            SendHtmlEmail(toEmail, "Bus E-Ticket Confirmed (" + bookingId + ") - " + sourceCity + " to " + destinationName, html);
        }

        // 4. BUS TICKET CANCELLED EMAIL (FULL BOARDING PASS WITH CANCELLED STAMP)
        public static void SendTicketCancelledEmail(
            string toEmail, string bookingId, string busName, string busType,
            string sourceCity, string destinationName, string boardingPoint, string droppingPoint,
            string travelDate, string departureTime, string arrivalTime,
            string seats, string passengers, string mobile, string refundAmount)
        {
            string html = BuildTicketCardHtml(
                true, bookingId, busName, busType,
                sourceCity, destinationName, boardingPoint, droppingPoint,
                travelDate, departureTime, arrivalTime,
                seats, passengers, mobile, refundAmount
            );

            SendHtmlEmail(toEmail, "Ticket Cancelled (" + bookingId + ") - " + sourceCity + " to " + destinationName, html);
        }
    }
}