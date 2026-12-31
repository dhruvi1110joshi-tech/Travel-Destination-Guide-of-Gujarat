using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;
using System.Web.UI;

namespace TRAVEL_DESTINATION_GUIDE
{
    public partial class captcha : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Random CAPTCHA code generate karo
            string captchaCode = GenerateCaptchaCode(6);

            // Session me CAPTCHA save karo
            Session["CaptchaCode"] = captchaCode;

            // CAPTCHA image generate karo
            GenerateCaptchaImage(captchaCode);
        }


        // ==========================================
        // RANDOM CAPTCHA CODE
        // ==========================================

        private string GenerateCaptchaCode(int length)
        {
            const string characters =
                "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

            Random random = new Random();

            char[] code = new char[length];

            for (int i = 0; i < length; i++)
            {
                code[i] = characters[random.Next(characters.Length)];
            }

            return new string(code);
        }


        // ==========================================
        // CAPTCHA IMAGE GENERATION
        // ==========================================

        private void GenerateCaptchaImage(string captchaCode)
        {
            int width = 180;
            int height = 52;

            using (Bitmap bitmap = new Bitmap(width, height))
            {
                using (Graphics graphics = Graphics.FromImage(bitmap))
                {
                    graphics.SmoothingMode =
                        SmoothingMode.AntiAlias;

                    graphics.TextRenderingHint =
                        TextRenderingHint.AntiAlias;

                    // Background
                    graphics.Clear(Color.FromArgb(245, 243, 237));

                    Random random = new Random();


                    // ==================================
                    // RANDOM LINES
                    // ==================================

                    using (Pen linePen = new Pen(
                        Color.FromArgb(180, 160, 120), 1))
                    {
                        for (int i = 0; i < 6; i++)
                        {
                            graphics.DrawLine(
                                linePen,
                                random.Next(width),
                                random.Next(height),
                                random.Next(width),
                                random.Next(height));
                        }
                    }


                    // ==================================
                    // CAPTCHA TEXT
                    // ==================================

                    using (Font font = new Font(
                        "Arial",
                        25,
                        FontStyle.Bold))
                    {
                        using (Brush brush = new SolidBrush(
                            Color.FromArgb(20, 50, 74)))
                        {
                            graphics.DrawString(
                                captchaCode,
                                font,
                                brush,
                                18,
                                10);
                        }
                    }


                    // ==================================
                    // RANDOM DOTS
                    // ==================================

                    using (Brush dotBrush = new SolidBrush(
                        Color.FromArgb(201, 154, 59)))
                    {
                        for (int i = 0; i < 35; i++)
                        {
                            int x = random.Next(width);
                            int y = random.Next(height);

                            graphics.FillEllipse(
                                dotBrush,
                                x,
                                y,
                                2,
                                2);
                        }
                    }
                }


                // ==================================
                // SEND IMAGE TO BROWSER
                // ==================================

                Response.Clear();

                Response.ContentType = "image/png";

                Response.Cache.SetCacheability(
                    System.Web.HttpCacheability.NoCache);

                Response.Cache.SetNoStore();

                Response.Cache.SetExpires(
                    DateTime.UtcNow.AddMinutes(-1));

                bitmap.Save(
                    Response.OutputStream,
                    ImageFormat.Png);

                Response.End();
            }
        }
    }
}