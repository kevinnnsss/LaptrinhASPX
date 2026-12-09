using System;
using System.Globalization;
using System.Text.RegularExpressions;

namespace BCBTL
{
    /// <summary>
    /// Bộ xử lý chuẩn hóa thông số Đường kính mặt đồng hồ (Case Diameter - mm)
    /// dùng chung cho Trang chủ, Danh sách sản phẩm, Chi tiết sản phẩm, Thử cổ tay 3D và Quản trị Admin.
    /// </summary>
    public static class WatchSpecHelper
    {
        private static readonly Regex ExplicitDiameterRegex = new Regex(
            @"(?:đường\s*kính(?:\s*mặt(?:\s*đồng\s*hồ|\s*số)?)?|size\s*mặt|kích\s*thước\s*mặt)\s*(?:<[^>]+>\s*)*[:\-]?\s*(?:<[^>]+>\s*)*(\d{2}(?:[.,]\d+)?)\s*mm\b",
            RegexOptions.IgnoreCase | RegexOptions.Compiled | RegexOptions.CultureInvariant);

        private static readonly Regex GenericMmRegex = new Regex(
            @"\b(\d{2}(?:[.,]\d+)?)\s*mm\b",
            RegexOptions.IgnoreCase | RegexOptions.Compiled | RegexOptions.CultureInvariant);

        private static readonly Regex SummaryReplaceRegex = new Regex(
            @"(?:đường\s*kính(?:\s*mặt(?:\s*đồng\s*hồ|\s*số)?)?|size\s*mặt)\s*[:\-]?\s*\d{2}(?:[.,]\d+)?\s*mm",
            RegexOptions.IgnoreCase | RegexOptions.Compiled | RegexOptions.CultureInvariant);

        /// <summary>
        /// Trích xuất đường kính mặt đồng hồ (mm) từ thông tin sản phẩm, có cơ chế suy luận chuẩn theo dòng máy / giới tính.
        /// </summary>
        public static double ExtractDiameterMm(string title, string summary, string contents, int gender)
        {
            string[] explicitSources = new[] { summary ?? string.Empty, contents ?? string.Empty, title ?? string.Empty };
            foreach (string src in explicitSources)
            {
                if (string.IsNullOrEmpty(src)) continue;
                Match m = ExplicitDiameterRegex.Match(src);
                if (m.Success && TryParseDoubleInvariant(m.Groups[1].Value, out double explicitVal) && explicitVal >= 18.0 && explicitVal <= 55.0)
                {
                    return Math.Round(explicitVal, 1);
                }
            }

            string[] genericSources = new[] { title ?? string.Empty, summary ?? string.Empty, contents ?? string.Empty };
            foreach (string src in genericSources)
            {
                if (string.IsNullOrEmpty(src)) continue;
                MatchCollection matches = GenericMmRegex.Matches(src);
                foreach (Match m in matches)
                {
                    if (TryParseDoubleInvariant(m.Groups[1].Value, out double parsed) && parsed >= 20.0 && parsed <= 52.0)
                    {
                        return Math.Round(parsed, 1);
                    }
                }
            }

            string lowerTitle = (title ?? string.Empty).ToLowerInvariant();
            if (lowerTitle.Contains("efr-539") || lowerTitle.Contains("edifice")) return 49.5;
            if (lowerTitle.Contains("ga-2100") || lowerTitle.Contains("g-shock")) return 45.4;
            if (lowerTitle.Contains("mtp-1374")) return 43.5;
            if (lowerTitle.Contains("bga-280") || lowerTitle.Contains("baby-g")) return 43.4;
            if (lowerTitle.Contains("srpd") || lowerTitle.Contains("seiko 5")) return 42.5;
            if (lowerTitle.Contains("submariner") || lowerTitle.Contains("sbga211") || lowerTitle.Contains("snowflake")) return 41.0;
            if (lowerTitle.Contains("presage")) return 40.5;
            if (lowerTitle.Contains("daytona") || lowerTitle.Contains("day-date") || lowerTitle.Contains("gmt-master") || lowerTitle.Contains("tsuyosa") || lowerTitle.Contains("bm7100")) return 40.0;
            if (lowerTitle.Contains("alpinist") || lowerTitle.Contains("spb121")) return 39.5;
            if (lowerTitle.Contains("datejust 36")) return 36.0;
            if (lowerTitle.Contains("em0500")) return 32.0;
            if (lowerTitle.Contains("ltp-v007") || lowerTitle.Contains("tank")) return 22.0;
            if (lowerTitle.Contains("lady") || lowerTitle.Contains("lukia") || lowerTitle.Contains("ssvr131")) return 28.0;

            if (gender == 2) return 32.0;
            if (gender == 0) return 38.0;
            return 40.0;
        }

        /// <summary>
        /// Định dạng ngắn gọn chuẩn hiển thị (VD: "40 mm", "42.5 mm").
        /// </summary>
        public static string FormatDiameter(double mm)
        {
            return mm.ToString("0.#", CultureInfo.InvariantCulture) + " mm";
        }

        /// <summary>
        /// Định dạng chi tiết kèm tư vấn chu vi cổ tay cho bảng Thông số kỹ thuật.
        /// </summary>
        public static string FormatDiameterDetailed(double mm)
        {
            string sizeStr = FormatDiameter(mm);
            if (mm <= 25.0)
                return sizeStr + " (Dáng nhỏ thanh lịch, cổ tay 13 – 15 cm)";
            if (mm <= 30.0)
                return sizeStr + " (Nữ nhỏ gọn, cổ tay 13.5 – 15.5 cm)";
            if (mm < 36.0)
                return sizeStr + " (Thanh mảnh, cổ tay 14 – 16 cm)";
            if (mm <= 38.5)
                return sizeStr + " (Cổ điển cân đối, cổ tay 15 – 17 cm)";
            if (mm <= 41.5)
                return sizeStr + " (Tiêu chuẩn vàng, cổ tay 16 – 18.5 cm)";
            if (mm <= 44.5)
                return sizeStr + " (Thể thao khỏe khoắn, cổ tay 16.5 – 19.5 cm)";
            return sizeStr + " (Form thể thao bề thế, cổ tay từ 17 cm)";
        }

        /// <summary>
        /// Phân tích giá trị đường kính mặt người dùng nhập trong trang Quản trị (VD: "40", "42.5", "40mm").
        /// </summary>
        public static bool TryParseDiameterInput(string rawInput, out double mm)
        {
            mm = 0;
            if (string.IsNullOrWhiteSpace(rawInput)) return false;

            string cleaned = Regex.Replace(rawInput.Trim(), @"\s*mm\s*$", "", RegexOptions.IgnoreCase);
            if (TryParseDoubleInvariant(cleaned, out double parsed) && parsed >= 18.0 && parsed <= 55.0)
            {
                mm = Math.Round(parsed, 1);
                return true;
            }
            return false;
        }

        /// <summary>
        /// Chèn hoặc cập nhật thông số "Đường kính mặt XX mm" vào chuỗi Sumary mà không làm trùng lặp dữ liệu.
        /// </summary>
        public static string UpsertDiameterInSummary(string summary, double mm)
        {
            string formatted = "Đường kính mặt " + FormatDiameter(mm);
            string cleanSummary = (summary ?? string.Empty).Trim();

            if (string.IsNullOrEmpty(cleanSummary))
            {
                return formatted + ".";
            }

            string result;
            if (SummaryReplaceRegex.IsMatch(cleanSummary))
            {
                result = SummaryReplaceRegex.Replace(cleanSummary, formatted, 1);
            }
            else
            {
                string sep = cleanSummary.EndsWith(".") ? " " : ". ";
                result = cleanSummary + sep + formatted + ".";
            }

            return result.Length > 495 ? result.Substring(0, 495) : result;
        }

        private static bool TryParseDoubleInvariant(string text, out double value)
        {
            value = 0;
            if (string.IsNullOrWhiteSpace(text)) return false;
            string normalized = text.Trim().Replace(',', '.');
            return double.TryParse(normalized, NumberStyles.Float, CultureInfo.InvariantCulture, out value);
        }
    }
}
