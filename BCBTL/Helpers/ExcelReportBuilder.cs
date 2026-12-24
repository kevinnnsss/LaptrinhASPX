using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Text;

namespace BCBTL.Helpers
{
    public class StatisticsExcelReportData
    {
        public string PeriodSummary { get; set; }
        public DateTime GeneratedAt { get; set; }

        // KPI metrics
        public decimal ValidRevenue { get; set; }
        public decimal CompletedRevenue { get; set; }
        public int CompletionRatePct { get; set; }
        public int TotalOrders { get; set; }
        public int ValidOrderCount { get; set; }
        public int CompletedOrderCount { get; set; }
        public int PendingOrderCount { get; set; }
        public int CancelledOrderCount { get; set; }
        public decimal AvgOrderValue { get; set; }
        public int TotalWatchesSold { get; set; }
        public int UniqueCustomers { get; set; }
        public decimal TotalInventoryValue { get; set; }
        public int TotalStockUnits { get; set; }
        public int TotalModels { get; set; }
        public int LowStockCount { get; set; }
        public int CancelRatePct { get; set; }

        public List<StatusSummaryRow> StatusBreakdown { get; set; } = new List<StatusSummaryRow>();
        public List<TopProductRow> TopProducts { get; set; } = new List<TopProductRow>();
        public List<TopCustomerRow> TopCustomers { get; set; } = new List<TopCustomerRow>();
        public List<OrderExportRow> Orders { get; set; } = new List<OrderExportRow>();
        public List<BrandExportRow> Brands { get; set; } = new List<BrandExportRow>();
        public List<LowStockExportRow> LowStockProducts { get; set; } = new List<LowStockExportRow>();
    }

    public class StatusSummaryRow
    {
        public string Status { get; set; }
        public int Count { get; set; }
        public double Ratio { get; set; }
        public decimal Revenue { get; set; }
    }

    public class TopProductRow
    {
        public string Title { get; set; }
        public string BrandName { get; set; }
        public int TotalSold { get; set; }
        public int StockQuantity { get; set; }
        public decimal Revenue { get; set; }
    }

    public class TopCustomerRow
    {
        public string CustomerName { get; set; }
        public string CustomerPhone { get; set; }
        public int OrderCount { get; set; }
        public decimal TotalSpent { get; set; }
    }

    public class OrderExportRow
    {
        public int OrderID { get; set; }
        public string CustomerName { get; set; }
        public string CustomerPhone { get; set; }
        public string CustomerEmail { get; set; }
        public DateTime OrderDate { get; set; }
        public int TotalItems { get; set; }
        public decimal TotalAmount { get; set; }
        public string Status { get; set; }
        public string DeliveryAddress { get; set; }
    }

    public class BrandExportRow
    {
        public string BrandName { get; set; }
        public int ProductCount { get; set; }
        public int TotalStock { get; set; }
        public decimal InventoryValue { get; set; }
        public int SoldQty { get; set; }
        public decimal SoldRevenue { get; set; }
    }

    public class LowStockExportRow
    {
        public int ProductID { get; set; }
        public string Title { get; set; }
        public string BrandName { get; set; }
        public decimal Price { get; set; }
        public int StockQuantity { get; set; }
    }

    /// <summary>
    /// Generates a native, multi-sheet, luxury-styled .xlsx (Office Open XML) workbook
    /// for KevLouis Atelier Admin Statistics without external NuGet dependencies.
    /// </summary>
    public static class ExcelReportBuilder
    {
        private const string NsMain = "http://schemas.openxmlformats.org/spreadsheetml/2006/main";
        private const string NsRel = "http://schemas.openxmlformats.org/officeDocument/2006/relationships";

        // Style indices matching BuildStylesXml()
        private const int S_Default = 0;
        private const int S_BannerTitle = 1;       // Obsidian bg, Gold bold 16pt, center
        private const int S_BannerSub = 2;         // Dark Navy bg, Ivory italic 10pt, center, gold bottom border
        private const int S_MetaBar = 3;           // Cream bg, Dark 10pt, center
        private const int S_SectionTitle = 4;      // Dark Navy bg, Gold bold 11pt, left
        private const int S_TableHeader = 5;       // Warm Gold bg (#EFE6D0), Obsidian bold 10pt, center, border
        private const int S_CellLeft = 6;          // White bg, left, border
        private const int S_CellCenter = 7;        // White bg, center, border
        private const int S_CellInt = 8;           // White bg, #,##0, right, border
        private const int S_CellCurrency = 9;      // White bg, #,##0 "₫", right, border
        private const int S_CellDate = 10;         // White bg, dd/mm/yyyy hh:mm, center, border
        private const int S_CellPercent = 11;      // White bg, 0.0%, right, border
        private const int S_CellWrap = 12;         // White bg, left, wrap, border

        // Alternating zebra row styles (soft ivory #FAF8F2)
        private const int S_AltLeft = 13;
        private const int S_AltCenter = 14;
        private const int S_AltInt = 15;
        private const int S_AltCurrency = 16;
        private const int S_AltDate = 17;
        private const int S_AltPercent = 18;
        private const int S_AltWrap = 19;

        // Emphasis / KPI / Totals
        private const int S_KpiLabel = 20;         // Bold dark left, white bg
        private const int S_KpiValueCurrency = 21; // Bold gold-dark right, currency
        private const int S_KpiValueInt = 22;      // Bold navy right, int
        private const int S_KpiValueUnits = 23;    // Bold navy right, #,##0 "chiếc"
        private const int S_TotalLabel = 24;       // Obsidian bg, Gold bold 10.5pt, right
        private const int S_TotalInt = 25;         // Obsidian bg, White bold 10.5pt, #,##0
        private const int S_TotalCurrency = 26;    // Obsidian bg, Gold bold 11pt, #,##0 "₫"
        private const int S_TotalPercent = 27;     // Obsidian bg, White bold 10.5pt, 0.0%
        private const int S_SubTotalLabel = 28;    // Soft gold bg, Dark bold 10pt, right
        private const int S_SubTotalCurrency = 29; // Soft gold bg, Emerald bold 10.5pt, #,##0 "₫"

        // Status & Rank Badges
        private const int S_StatusCompleted = 30;  // Soft green bg, Emerald bold, center
        private const int S_StatusShipping = 31;   // Soft purple bg, Purple bold, center
        private const int S_StatusConfirmed = 32;  // Soft blue bg, Blue bold, center
        private const int S_StatusPending = 33;    // Soft amber bg, Amber bold, center
        private const int S_StatusCancelled = 34;  // Soft red bg, Crimson bold, center
        private const int S_RankGold = 35;         // Gold bg, Dark bold, center
        private const int S_RankSilver = 36;       // Silver bg, Dark bold, center
        private const int S_RankBronze = 37;       // Bronze bg, Dark bold, center
        private const int S_CellCurrencyBold = 38; // White bg, bold currency
        private const int S_AltCurrencyBold = 39;  // Alt bg, bold currency
        private const int S_EmptyNotice = 40;      // Soft green bg, Emerald bold, center

        public static byte[] BuildStatisticsWorkbook(StatisticsExcelReportData data)
        {
            if (data == null) throw new ArgumentNullException(nameof(data));

            using (var ms = new MemoryStream())
            {
                using (var archive = new ZipArchive(ms, ZipArchiveMode.Create, true))
                {
                    WriteEntry(archive, "[Content_Types].xml", BuildContentTypesXml());
                    WriteEntry(archive, "_rels/.rels", BuildRootRelsXml());
                    WriteEntry(archive, "xl/workbook.xml", BuildWorkbookXml());
                    WriteEntry(archive, "xl/_rels/workbook.xml.rels", BuildWorkbookRelsXml());
                    WriteEntry(archive, "xl/styles.xml", BuildStylesXml());
                    WriteEntry(archive, "xl/worksheets/sheet1.xml", BuildSummarySheetXml(data));
                    WriteEntry(archive, "xl/worksheets/sheet2.xml", BuildOrdersSheetXml(data));
                    WriteEntry(archive, "xl/worksheets/sheet3.xml", BuildInventoryBrandSheetXml(data));
                }

                return ms.ToArray();
            }
        }

        private static void WriteEntry(ZipArchive archive, string path, string content)
        {
            var entry = archive.CreateEntry(path, CompressionLevel.Optimal);
            using (var stream = entry.Open())
            using (var writer = new StreamWriter(stream, new UTF8Encoding(false)))
            {
                writer.Write(content);
            }
        }

        private static string BuildContentTypesXml()
        {
            return "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
                 + "<Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\">"
                 + "<Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/>"
                 + "<Default Extension=\"xml\" ContentType=\"application/xml\"/>"
                 + "<Override PartName=\"/xl/workbook.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml\"/>"
                 + "<Override PartName=\"/xl/styles.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml\"/>"
                 + "<Override PartName=\"/xl/worksheets/sheet1.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml\"/>"
                 + "<Override PartName=\"/xl/worksheets/sheet2.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml\"/>"
                 + "<Override PartName=\"/xl/worksheets/sheet3.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml\"/>"
                 + "</Types>";
        }

        private static string BuildRootRelsXml()
        {
            return "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
                 + "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">"
                 + "<Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument\" Target=\"xl/workbook.xml\"/>"
                 + "</Relationships>";
        }

        private static string BuildWorkbookXml()
        {
            return "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
                 + "<workbook xmlns=\"" + NsMain + "\" xmlns:r=\"" + NsRel + "\">"
                 + "<sheets>"
                 + "<sheet name=\"Tổng Quan\" sheetId=\"1\" r:id=\"rId1\"/>"
                 + "<sheet name=\"Chi Tiết Đơn Hàng\" sheetId=\"2\" r:id=\"rId2\"/>"
                 + "<sheet name=\"Thương Hiệu &amp; Tồn Kho\" sheetId=\"3\" r:id=\"rId3\"/>"
                 + "</sheets>"
                 + "</workbook>";
        }

        private static string BuildWorkbookRelsXml()
        {
            return "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
                 + "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">"
                 + "<Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet\" Target=\"worksheets/sheet1.xml\"/>"
                 + "<Relationship Id=\"rId2\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet\" Target=\"worksheets/sheet2.xml\"/>"
                 + "<Relationship Id=\"rId3\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet\" Target=\"worksheets/sheet3.xml\"/>"
                 + "<Relationship Id=\"rId4\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles\" Target=\"styles.xml\"/>"
                 + "</Relationships>";
        }

        private static string BuildStylesXml()
        {
            var sb = new StringBuilder();
            sb.Append("<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>");
            sb.Append("<styleSheet xmlns=\"").Append(NsMain).Append("\">");

            // Custom number formats
            sb.Append("<numFmts count=\"5\">");
            sb.Append("<numFmt numFmtId=\"164\" formatCode=\"#,##0&quot; ₫ &quot;\"/>");
            sb.Append("<numFmt numFmtId=\"165\" formatCode=\"#,##0\"/>");
            sb.Append("<numFmt numFmtId=\"166\" formatCode=\"dd/mm/yyyy hh:mm\"/>");
            sb.Append("<numFmt numFmtId=\"167\" formatCode=\"0.0%\"/>");
            sb.Append("<numFmt numFmtId=\"168\" formatCode=\"#,##0&quot; chiếc&quot;\"/>");
            sb.Append("</numFmts>");

            // Fonts (indices 0..14)
            sb.Append("<fonts count=\"15\">");
            sb.Append(Font(10, "FF1E293B", false, false)); // 0: Default dark
            sb.Append(Font(15, "FFE8CE93", true, false));  // 1: Banner Title Gold
            sb.Append(Font(10, "FFD6CFC2", false, true));  // 2: Banner Subtitle Ivory Italic
            sb.Append(Font(10, "FF334155", true, false));  // 3: Meta bar
            sb.Append(Font(11, "FFE8CE93", true, false));  // 4: Section Header Gold
            sb.Append(Font(10, "FF0B0E14", true, false));  // 5: Table Header / Bold Dark
            sb.Append(Font(11, "FF9A7024", true, false));  // 6: KPI Gold-Dark Bold
            sb.Append(Font(11, "FF0B0E14", true, false));  // 7: KPI Navy Bold
            sb.Append(Font(10, "FFFFFFFF", true, false));  // 8: White Bold (totals)
            sb.Append(Font(11, "FFE8CE93", true, false));  // 9: Gold Bold 11pt (total currency)
            sb.Append(Font(10, "FF137A40", true, false));  // 10: Emerald Bold (Completed)
            sb.Append(Font(10, "FF6D28D9", true, false));  // 11: Purple Bold (Shipping)
            sb.Append(Font(10, "FF1D4ED8", true, false));  // 12: Blue Bold (Confirmed)
            sb.Append(Font(10, "FFB45309", true, false));  // 13: Amber Bold (Pending)
            sb.Append(Font(10, "FF991B1B", true, false));  // 14: Crimson Bold (Cancelled/LowStock)
            sb.Append("</fonts>");

            // Fills (0=none, 1=gray125 required by Excel; custom fills start at 2..15)
            sb.Append("<fills count=\"16\">");
            sb.Append("<fill><patternFill patternType=\"none\"/></fill>");       // 0
            sb.Append("<fill><patternFill patternType=\"gray125\"/></fill>");    // 1
            sb.Append(SolidFill("FF0B0E14")); // 2: Obsidian Navy
            sb.Append(SolidFill("FF151C28")); // 3: Deep Slate Navy
            sb.Append(SolidFill("FFF7F3E8")); // 4: Warm Cream
            sb.Append(SolidFill("FFEFE6D0")); // 5: Soft Luxury Gold
            sb.Append(SolidFill("FFFFFFFF")); // 6: Pure White
            sb.Append(SolidFill("FFFAF8F2")); // 7: Zebra Soft Ivory
            sb.Append(SolidFill("FFECFDF3")); // 8: Soft Emerald
            sb.Append(SolidFill("FFF5F3FF")); // 9: Soft Purple
            sb.Append(SolidFill("FFEFF6FF")); // 10: Soft Blue
            sb.Append(SolidFill("FFFEF3C7")); // 11: Soft Amber
            sb.Append(SolidFill("FFFEF2F2")); // 12: Soft Red
            sb.Append(SolidFill("FFE8CE93")); // 13: Rank 1 Gold
            sb.Append(SolidFill("FFE2E8F0")); // 14: Rank 2 Silver
            sb.Append(SolidFill("FFFDE6D2")); // 15: Rank 3 Bronze
            sb.Append("</fills>");

            // Borders (0..4)
            sb.Append("<borders count=\"5\">");
            sb.Append("<border><left/><right/><top/><bottom/><diagonal/></border>"); // 0: None
            sb.Append("<border><left/><right/><top/><bottom style=\"medium\"><color rgb=\"FFC6A15B\"/></bottom><diagonal/></border>"); // 1: Gold bottom
            sb.Append("<border><left style=\"thin\"><color rgb=\"FFE2DDD2\"/></left><right style=\"thin\"><color rgb=\"FFE2DDD2\"/></right><top style=\"thin\"><color rgb=\"FFE2DDD2\"/></top><bottom style=\"thin\"><color rgb=\"FFE2DDD2\"/></bottom><diagonal/></border>"); // 2: Thin warm gray grid
            sb.Append("<border><left style=\"thin\"><color rgb=\"FFC6A15B\"/></left><right style=\"thin\"><color rgb=\"FFC6A15B\"/></right><top style=\"medium\"><color rgb=\"FFC6A15B\"/></top><bottom style=\"medium\"><color rgb=\"FFC6A15B\"/></bottom><diagonal/></border>"); // 3: Gold header/total frame
            sb.Append("<border><left style=\"thin\"><color rgb=\"FFE2DDD2\"/></left><right style=\"thin\"><color rgb=\"FFE2DDD2\"/></right><top style=\"thin\"><color rgb=\"FFE2DDD2\"/></top><bottom style=\"medium\"><color rgb=\"FFC6A15B\"/></bottom><diagonal/></border>"); // 4: Meta bottom gold
            sb.Append("</borders>");

            sb.Append("<cellStyleXfs count=\"1\"><xf numFmtId=\"0\" fontId=\"0\" fillId=\"0\" borderId=\"0\"/></cellStyleXfs>");

            // CellXfs (indices 0..40)
            sb.Append("<cellXfs count=\"41\">");
            sb.Append(Xf(0, 0, 0, 0, null, "center", false));          // 0: S_Default
            sb.Append(Xf(0, 1, 2, 0, "center", "center", false));      // 1: S_BannerTitle
            sb.Append(Xf(0, 2, 3, 1, "center", "center", false));      // 2: S_BannerSub
            sb.Append(Xf(0, 3, 4, 4, "center", "center", false));      // 3: S_MetaBar
            sb.Append(Xf(0, 4, 3, 1, "left", "center", false));        // 4: S_SectionTitle
            sb.Append(Xf(0, 5, 5, 3, "center", "center", true));       // 5: S_TableHeader
            sb.Append(Xf(0, 0, 6, 2, "left", "center", false));        // 6: S_CellLeft
            sb.Append(Xf(0, 0, 6, 2, "center", "center", false));      // 7: S_CellCenter
            sb.Append(Xf(165, 0, 6, 2, "right", "center", false));     // 8: S_CellInt
            sb.Append(Xf(164, 0, 6, 2, "right", "center", false));     // 9: S_CellCurrency
            sb.Append(Xf(166, 0, 6, 2, "center", "center", false));    // 10: S_CellDate
            sb.Append(Xf(167, 0, 6, 2, "right", "center", false));     // 11: S_CellPercent
            sb.Append(Xf(0, 0, 6, 2, "left", "center", true));         // 12: S_CellWrap

            sb.Append(Xf(0, 0, 7, 2, "left", "center", false));        // 13: S_AltLeft
            sb.Append(Xf(0, 0, 7, 2, "center", "center", false));      // 14: S_AltCenter
            sb.Append(Xf(165, 0, 7, 2, "right", "center", false));     // 15: S_AltInt
            sb.Append(Xf(164, 0, 7, 2, "right", "center", false));     // 16: S_AltCurrency
            sb.Append(Xf(166, 0, 7, 2, "center", "center", false));    // 17: S_AltDate
            sb.Append(Xf(167, 0, 7, 2, "right", "center", false));     // 18: S_AltPercent
            sb.Append(Xf(0, 0, 7, 2, "left", "center", true));         // 19: S_AltWrap

            sb.Append(Xf(0, 5, 6, 2, "left", "center", false));        // 20: S_KpiLabel
            sb.Append(Xf(164, 6, 6, 2, "right", "center", false));     // 21: S_KpiValueCurrency
            sb.Append(Xf(165, 7, 6, 2, "right", "center", false));     // 22: S_KpiValueInt
            sb.Append(Xf(168, 7, 6, 2, "right", "center", false));     // 23: S_KpiValueUnits
            sb.Append(Xf(0, 9, 2, 3, "right", "center", false));       // 24: S_TotalLabel
            sb.Append(Xf(165, 8, 2, 3, "right", "center", false));     // 25: S_TotalInt
            sb.Append(Xf(164, 9, 2, 3, "right", "center", false));     // 26: S_TotalCurrency
            sb.Append(Xf(167, 8, 2, 3, "right", "center", false));     // 27: S_TotalPercent
            sb.Append(Xf(0, 5, 5, 3, "right", "center", false));       // 28: S_SubTotalLabel
            sb.Append(Xf(164, 10, 5, 3, "right", "center", false));    // 29: S_SubTotalCurrency

            sb.Append(Xf(0, 10, 8, 2, "center", "center", false));     // 30: S_StatusCompleted
            sb.Append(Xf(0, 11, 9, 2, "center", "center", false));     // 31: S_StatusShipping
            sb.Append(Xf(0, 12, 10, 2, "center", "center", false));    // 32: S_StatusConfirmed
            sb.Append(Xf(0, 13, 11, 2, "center", "center", false));    // 33: S_StatusPending
            sb.Append(Xf(0, 14, 12, 2, "center", "center", false));    // 34: S_StatusCancelled
            sb.Append(Xf(0, 5, 13, 2, "center", "center", false));     // 35: S_RankGold
            sb.Append(Xf(0, 5, 14, 2, "center", "center", false));     // 36: S_RankSilver
            sb.Append(Xf(0, 5, 15, 2, "center", "center", false));     // 37: S_RankBronze
            sb.Append(Xf(164, 5, 6, 2, "right", "center", false));     // 38: S_CellCurrencyBold
            sb.Append(Xf(164, 5, 7, 2, "right", "center", false));     // 39: S_AltCurrencyBold
            sb.Append(Xf(0, 10, 8, 2, "center", "center", false));     // 40: S_EmptyNotice
            sb.Append("</cellXfs>");

            sb.Append("</styleSheet>");
            return sb.ToString();
        }

        private static string Font(int size, string argb, bool bold, bool italic)
        {
            var sb = new StringBuilder("<font>");
            if (bold) sb.Append("<b/>");
            if (italic) sb.Append("<i/>");
            sb.Append("<sz val=\"").Append(size).Append("\"/>");
            sb.Append("<color rgb=\"").Append(argb).Append("\"/>");
            sb.Append("<name val=\"Segoe UI\"/>");
            sb.Append("</font>");
            return sb.ToString();
        }

        private static string SolidFill(string argb)
        {
            return "<fill><patternFill patternType=\"solid\"><fgColor rgb=\"" + argb + "\"/><bgColor indexed=\"64\"/></patternFill></fill>";
        }

        private static string Xf(int numFmtId, int fontId, int fillId, int borderId, string hAlign, string vAlign, bool wrap)
        {
            var sb = new StringBuilder();
            sb.Append("<xf numFmtId=\"").Append(numFmtId)
              .Append("\" fontId=\"").Append(fontId)
              .Append("\" fillId=\"").Append(fillId)
              .Append("\" borderId=\"").Append(borderId)
              .Append("\" xfId=\"0\"");
            if (numFmtId > 0) sb.Append(" applyNumberFormat=\"1\"");
            if (fontId > 0) sb.Append(" applyFont=\"1\"");
            if (fillId > 0) sb.Append(" applyFill=\"1\"");
            if (borderId > 0) sb.Append(" applyBorder=\"1\"");
            if (!string.IsNullOrEmpty(hAlign) || !string.IsNullOrEmpty(vAlign) || wrap)
            {
                sb.Append(" applyAlignment=\"1\"><alignment");
                if (!string.IsNullOrEmpty(hAlign)) sb.Append(" horizontal=\"").Append(hAlign).Append("\"");
                if (!string.IsNullOrEmpty(vAlign)) sb.Append(" vertical=\"").Append(vAlign).Append("\"");
                if (wrap) sb.Append(" wrapText=\"1\"");
                sb.Append("/></xf>");
            }
            else
            {
                sb.Append("/>");
            }
            return sb.ToString();
        }

        // =========================================================================
        // SHEET 1: TỔNG QUAN (Executive Dashboard)
        // =========================================================================
        private static string BuildSummarySheetXml(StatisticsExcelReportData data)
        {
            var sheet = new WorksheetWriter(new double[] { 8, 34, 20, 23, 18, 22, 26 }, freezeRow: 0);

            int r = 1;
            sheet.AddBanner(ref r, 7,
                "KEVLOUIS ATELIER — BÁO CÁO THỐNG KÊ KINH DOANH",
                "Haute Horlogerie • Hệ Thống Quản Trị Kinh Doanh Đồng Hồ Cao Cấp",
                string.Format("Phạm vi: {0}   |   Xuất lúc: {1:dd/MM/yyyy HH:mm}", data.PeriodSummary, data.GeneratedAt));

            r++; // Blank spacer row

            // Section I: KPI
            sheet.AddSectionHeader(r++, 7, "I. CHỈ SỐ HIỆU SUẤT KINH DOANH CHÍNH (KPI)");
            sheet.StartRow(r, 26);
            sheet.TextCell(r, 1, "STT", S_TableHeader);
            sheet.TextCell(r, 2, "Chỉ Số Kinh Doanh", S_TableHeader);
            sheet.TextCell(r, 3, "", S_TableHeader);
            sheet.TextCell(r, 4, "Giá Trị", S_TableHeader);
            sheet.TextCell(r, 5, "Ghi Chú / Chi Tiết", S_TableHeader);
            sheet.TextCell(r, 6, "", S_TableHeader);
            sheet.TextCell(r, 7, "", S_TableHeader);
            sheet.EndRow();
            sheet.AddMerge(r, 2, r, 3);
            sheet.AddMerge(r, 5, r, 7);
            r++;

            AddKpiRow(sheet, ref r, 1, "Doanh Thu Hợp Lệ (Loại Trừ Đơn Hủy)", data.ValidRevenue, S_KpiValueCurrency,
                string.Format("Đã hoàn tất: {0:N0} ₫ ({1}% tỷ lệ hoàn tất)", data.CompletedRevenue, data.CompletionRatePct));
            AddKpiRow(sheet, ref r, 2, "Tổng Số Đơn Hàng", data.TotalOrders, S_KpiValueInt,
                string.Format("{0} hoàn tất • {1} chờ xử lý • {2} hợp lệ • {3} đã hủy", data.CompletedOrderCount, data.PendingOrderCount, data.ValidOrderCount, data.CancelledOrderCount));
            AddKpiRow(sheet, ref r, 3, "Giá Trị Đơn Trung Bình (AOV)", data.AvgOrderValue, S_KpiValueCurrency,
                "Trung bình doanh thu trên mỗi đơn hàng hợp lệ");
            AddKpiRow(sheet, ref r, 4, "Tổng Đồng Hồ Đã Bán", data.TotalWatchesSold, S_KpiValueUnits,
                string.Format("Từ {0:N0} khách hàng đặt mua trong kỳ", data.UniqueCustomers));
            AddKpiRow(sheet, ref r, 5, "Tổng Giá Trị Tồn Kho Hiện Tại", data.TotalInventoryValue, S_KpiValueCurrency,
                string.Format("Tổng tồn: {0:N0} chiếc / {1:N0} mẫu đồng hồ đang mở bán", data.TotalStockUnits, data.TotalModels));
            AddKpiRowText(sheet, ref r, 6, "Cảnh Báo Tồn Kho & Tỷ Lệ Hủy",
                string.Format("{0} mẫu (≤ 5 chiếc)", data.LowStockCount),
                data.LowStockCount > 0 ? S_StatusCancelled : S_StatusCompleted,
                string.Format("Tỷ lệ hủy đơn trong kỳ: {0}%", data.CancelRatePct));

            r++; // Blank spacer row

            // Section II: Order Status Breakdown
            sheet.AddSectionHeader(r++, 7, "II. CƠ CẤU TRẠNG THÁI ĐƠN HÀNG");
            sheet.StartRow(r, 26);
            sheet.TextCell(r, 1, "STT", S_TableHeader);
            sheet.TextCell(r, 2, "Trạng Thái Đơn Hàng", S_TableHeader);
            sheet.TextCell(r, 3, "", S_TableHeader);
            sheet.TextCell(r, 4, "Số Đơn", S_TableHeader);
            sheet.TextCell(r, 5, "Tỷ Trọng (%)", S_TableHeader);
            sheet.TextCell(r, 6, "Tổng Giá Trị (VNĐ)", S_TableHeader);
            sheet.TextCell(r, 7, "", S_TableHeader);
            sheet.EndRow();
            sheet.AddMerge(r, 2, r, 3);
            sheet.AddMerge(r, 6, r, 7);
            r++;

            int statusStart = r;
            for (int i = 0; i < data.StatusBreakdown.Count; i++)
            {
                var st = data.StatusBreakdown[i];
                bool alt = (i % 2 == 1);
                int statusStyle = GetStatusStyle(st.Status);
                sheet.StartRow(r, 22);
                sheet.NumberCell(r, 1, i + 1, alt ? S_AltCenter : S_CellCenter);
                sheet.TextCell(r, 2, st.Status, statusStyle);
                sheet.TextCell(r, 3, "", statusStyle);
                sheet.NumberCell(r, 4, st.Count, alt ? S_AltInt : S_CellInt);
                sheet.NumberCell(r, 5, st.Ratio, alt ? S_AltPercent : S_CellPercent);
                sheet.NumberCell(r, 6, st.Revenue, alt ? S_AltCurrency : S_CellCurrency);
                sheet.TextCell(r, 7, "", alt ? S_AltCurrency : S_CellCurrency);
                sheet.EndRow();
                sheet.AddMerge(r, 2, r, 3);
                sheet.AddMerge(r, 6, r, 7);
                r++;
            }
            int statusEnd = r - 1;
            if (statusEnd >= statusStart)
            {
                sheet.StartRow(r, 25);
                sheet.TextCell(r, 1, "TỔNG CỘNG ĐƠN HÀNG", S_TotalLabel);
                sheet.TextCell(r, 2, "", S_TotalLabel);
                sheet.TextCell(r, 3, "", S_TotalLabel);
                sheet.FormulaCell(r, 4, string.Format("SUM(D{0}:D{1})", statusStart, statusEnd), S_TotalInt);
                sheet.FormulaCell(r, 5, string.Format("SUM(E{0}:E{1})", statusStart, statusEnd), S_TotalPercent);
                sheet.FormulaCell(r, 6, string.Format("SUM(F{0}:F{1})", statusStart, statusEnd), S_TotalCurrency);
                sheet.TextCell(r, 7, "", S_TotalCurrency);
                sheet.EndRow();
                sheet.AddMerge(r, 1, r, 3);
                sheet.AddMerge(r, 6, r, 7);
                r++;
            }

            r++; // Blank spacer row

            // Section III: Top Selling Products
            sheet.AddSectionHeader(r++, 7, "III. TOP ĐỒNG HỒ BÁN CHẠY NHẤT");
            sheet.StartRow(r, 26);
            sheet.TextCell(r, 1, "Top", S_TableHeader);
            sheet.TextCell(r, 2, "Tên Đồng Hồ", S_TableHeader);
            sheet.TextCell(r, 3, "Thương Hiệu", S_TableHeader);
            sheet.TextCell(r, 4, "Đã Bán", S_TableHeader);
            sheet.TextCell(r, 5, "Tồn Kho", S_TableHeader);
            sheet.TextCell(r, 6, "Doanh Thu Đóng Góp (VNĐ)", S_TableHeader);
            sheet.TextCell(r, 7, "", S_TableHeader);
            sheet.EndRow();
            sheet.AddMerge(r, 6, r, 7);
            r++;

            if (data.TopProducts.Count == 0)
            {
                sheet.StartRow(r, 24);
                sheet.TextCell(r, 1, "Chưa có dữ liệu bán hàng trong khoảng thời gian đã chọn.", S_CellCenter);
                for (int c = 2; c <= 7; c++) sheet.TextCell(r, c, "", S_CellCenter);
                sheet.EndRow();
                sheet.AddMerge(r, 1, r, 7);
                r++;
            }
            else
            {
                for (int i = 0; i < data.TopProducts.Count; i++)
                {
                    var p = data.TopProducts[i];
                    bool alt = (i % 2 == 1);
                    int rankStyle = i == 0 ? S_RankGold : (i == 1 ? S_RankSilver : (i == 2 ? S_RankBronze : (alt ? S_AltCenter : S_CellCenter)));
                    sheet.StartRow(r, 22);
                    sheet.NumberCell(r, 1, i + 1, rankStyle);
                    sheet.TextCell(r, 2, p.Title, alt ? S_AltLeft : S_CellLeft);
                    sheet.TextCell(r, 3, p.BrandName, alt ? S_AltCenter : S_CellCenter);
                    sheet.NumberCell(r, 4, p.TotalSold, alt ? S_AltInt : S_CellInt);
                    sheet.NumberCell(r, 5, p.StockQuantity, p.StockQuantity <= 5 ? S_StatusCancelled : (alt ? S_AltInt : S_CellInt));
                    sheet.NumberCell(r, 6, p.Revenue, alt ? S_AltCurrencyBold : S_CellCurrencyBold);
                    sheet.TextCell(r, 7, "", alt ? S_AltCurrencyBold : S_CellCurrencyBold);
                    sheet.EndRow();
                    sheet.AddMerge(r, 6, r, 7);
                    r++;
                }
            }

            r++; // Blank spacer row

            // Section IV: Top Customers
            sheet.AddSectionHeader(r++, 7, "IV. TOP KHÁCH HÀNG THÂN THIẾT");
            sheet.StartRow(r, 26);
            sheet.TextCell(r, 1, "Top", S_TableHeader);
            sheet.TextCell(r, 2, "Họ Tên Khách Hàng", S_TableHeader);
            sheet.TextCell(r, 3, "", S_TableHeader);
            sheet.TextCell(r, 4, "Số Điện Thoại", S_TableHeader);
            sheet.TextCell(r, 5, "Số Đơn", S_TableHeader);
            sheet.TextCell(r, 6, "Tổng Chi Tiêu (VNĐ)", S_TableHeader);
            sheet.TextCell(r, 7, "", S_TableHeader);
            sheet.EndRow();
            sheet.AddMerge(r, 2, r, 3);
            sheet.AddMerge(r, 6, r, 7);
            r++;

            if (data.TopCustomers.Count == 0)
            {
                sheet.StartRow(r, 24);
                sheet.TextCell(r, 1, "Chưa có khách hàng đặt đơn trong khoảng thời gian đã chọn.", S_CellCenter);
                for (int c = 2; c <= 7; c++) sheet.TextCell(r, c, "", S_CellCenter);
                sheet.EndRow();
                sheet.AddMerge(r, 1, r, 7);
                r++;
            }
            else
            {
                for (int i = 0; i < data.TopCustomers.Count; i++)
                {
                    var c = data.TopCustomers[i];
                    bool alt = (i % 2 == 1);
                    int rankStyle = i == 0 ? S_RankGold : (i == 1 ? S_RankSilver : (i == 2 ? S_RankBronze : (alt ? S_AltCenter : S_CellCenter)));
                    sheet.StartRow(r, 22);
                    sheet.NumberCell(r, 1, i + 1, rankStyle);
                    sheet.TextCell(r, 2, c.CustomerName, alt ? S_AltLeft : S_CellLeft);
                    sheet.TextCell(r, 3, "", alt ? S_AltLeft : S_CellLeft);
                    sheet.TextCell(r, 4, c.CustomerPhone, alt ? S_AltCenter : S_CellCenter);
                    sheet.NumberCell(r, 5, c.OrderCount, alt ? S_AltInt : S_CellInt);
                    sheet.NumberCell(r, 6, c.TotalSpent, alt ? S_AltCurrencyBold : S_CellCurrencyBold);
                    sheet.TextCell(r, 7, "", alt ? S_AltCurrencyBold : S_CellCurrencyBold);
                    sheet.EndRow();
                    sheet.AddMerge(r, 2, r, 3);
                    sheet.AddMerge(r, 6, r, 7);
                    r++;
                }
            }

            return sheet.BuildXml();
        }

        private static void AddKpiRow(WorksheetWriter sheet, ref int r, int stt, string label, decimal value, int valueStyle, string note)
        {
            sheet.StartRow(r, 23);
            sheet.NumberCell(r, 1, stt, S_CellCenter);
            sheet.TextCell(r, 2, label, S_KpiLabel);
            sheet.TextCell(r, 3, "", S_KpiLabel);
            sheet.NumberCell(r, 4, value, valueStyle);
            sheet.TextCell(r, 5, note, S_CellLeft);
            sheet.TextCell(r, 6, "", S_CellLeft);
            sheet.TextCell(r, 7, "", S_CellLeft);
            sheet.EndRow();
            sheet.AddMerge(r, 2, r, 3);
            sheet.AddMerge(r, 5, r, 7);
            r++;
        }

        private static void AddKpiRowText(WorksheetWriter sheet, ref int r, int stt, string label, string value, int valueStyle, string note)
        {
            sheet.StartRow(r, 23);
            sheet.NumberCell(r, 1, stt, S_CellCenter);
            sheet.TextCell(r, 2, label, S_KpiLabel);
            sheet.TextCell(r, 3, "", S_KpiLabel);
            sheet.TextCell(r, 4, value, valueStyle);
            sheet.TextCell(r, 5, note, S_CellLeft);
            sheet.TextCell(r, 6, "", S_CellLeft);
            sheet.TextCell(r, 7, "", S_CellLeft);
            sheet.EndRow();
            sheet.AddMerge(r, 2, r, 3);
            sheet.AddMerge(r, 5, r, 7);
            r++;
        }

        // =========================================================================
        // SHEET 2: CHI TIẾT ĐƠN HÀNG (Full Orders Table with AutoFilter & Formulas)
        // =========================================================================
        private static string BuildOrdersSheetXml(StatisticsExcelReportData data)
        {
            // Columns A..J: STT, Mã Đơn, Khách Hàng, SĐT, Email, Ngày Đặt, Số SP, Tổng Tiền, Trạng Thái, Địa Chỉ
            var sheet = new WorksheetWriter(new double[] { 9, 13, 24, 19, 28, 19, 12, 24, 19, 42 }, freezeRow: 5);

            int r = 1;
            sheet.AddBanner(ref r, 10,
                "KEVLOUIS ATELIER — DANH SÁCH CHI TIẾT ĐƠN HÀNG",
                "Dữ liệu đơn hàng được trích xuất từ hệ thống Quản Trị KevLouis Atelier",
                string.Format("Phạm vi: {0}   |   Tổng số đơn: {1:N0}   |   Xuất lúc: {2:dd/MM/yyyy HH:mm}",
                    data.PeriodSummary, data.Orders.Count, data.GeneratedAt));

            r++; // Row 4 spacer

            // Row 5: Frozen Table Header
            int headerRow = r;
            sheet.StartRow(r, 28);
            sheet.TextCell(r, 1, "STT", S_TableHeader);
            sheet.TextCell(r, 2, "Mã Đơn", S_TableHeader);
            sheet.TextCell(r, 3, "Khách Hàng", S_TableHeader);
            sheet.TextCell(r, 4, "Số Điện Thoại", S_TableHeader);
            sheet.TextCell(r, 5, "Email", S_TableHeader);
            sheet.TextCell(r, 6, "Ngày Đặt", S_TableHeader);
            sheet.TextCell(r, 7, "Số SP", S_TableHeader);
            sheet.TextCell(r, 8, "Tổng Tiền (VNĐ)", S_TableHeader);
            sheet.TextCell(r, 9, "Trạng Thái", S_TableHeader);
            sheet.TextCell(r, 10, "Địa Chỉ Giao Hàng", S_TableHeader);
            sheet.EndRow();
            r++;

            int dataStartRow = r;
            if (data.Orders.Count == 0)
            {
                sheet.StartRow(r, 26);
                sheet.TextCell(r, 1, "Không có đơn hàng nào trong khoảng thời gian đã chọn.", S_CellCenter);
                for (int c = 2; c <= 10; c++) sheet.TextCell(r, c, "", S_CellCenter);
                sheet.EndRow();
                sheet.AddMerge(r, 1, r, 10);
                r++;
            }
            else
            {
                for (int i = 0; i < data.Orders.Count; i++)
                {
                    var o = data.Orders[i];
                    bool alt = (i % 2 == 1);
                    double rowH = (o.DeliveryAddress != null && o.DeliveryAddress.Length > 38) ? 32 : 23;
                    sheet.StartRow(r, rowH);
                    sheet.NumberCell(r, 1, i + 1, alt ? S_AltCenter : S_CellCenter);
                    sheet.TextCell(r, 2, "#" + o.OrderID, alt ? S_AltCenter : S_CellCenter);
                    sheet.TextCell(r, 3, o.CustomerName ?? "", alt ? S_AltLeft : S_CellLeft);
                    sheet.TextCell(r, 4, o.CustomerPhone ?? "", alt ? S_AltCenter : S_CellCenter);
                    sheet.TextCell(r, 5, o.CustomerEmail ?? "", alt ? S_AltLeft : S_CellLeft);
                    sheet.DateCell(r, 6, o.OrderDate, alt ? S_AltDate : S_CellDate);
                    sheet.NumberCell(r, 7, o.TotalItems, alt ? S_AltInt : S_CellInt);
                    sheet.NumberCell(r, 8, o.TotalAmount, alt ? S_AltCurrencyBold : S_CellCurrencyBold);
                    sheet.TextCell(r, 9, o.Status ?? "", GetStatusStyle(o.Status));
                    sheet.TextCell(r, 10, o.DeliveryAddress ?? "", alt ? S_AltWrap : S_CellWrap);
                    sheet.EndRow();
                    r++;
                }

                int dataEndRow = r - 1;
                sheet.SetAutoFilter(string.Format("A{0}:J{1}", headerRow, dataEndRow));

                // Total Row (all orders)
                sheet.StartRow(r, 26);
                sheet.TextCell(r, 1, string.Format("TỔNG CỘNG ({0:N0} ĐƠN HÀNG)", data.Orders.Count), S_TotalLabel);
                for (int c = 2; c <= 6; c++) sheet.TextCell(r, c, "", S_TotalLabel);
                sheet.FormulaCell(r, 7, string.Format("SUM(G{0}:G{1})", dataStartRow, dataEndRow), S_TotalInt);
                sheet.FormulaCell(r, 8, string.Format("SUM(H{0}:H{1})", dataStartRow, dataEndRow), S_TotalCurrency);
                sheet.TextCell(r, 9, "", S_TotalLabel);
                sheet.TextCell(r, 10, "", S_TotalLabel);
                sheet.EndRow();
                sheet.AddMerge(r, 1, r, 6);
                sheet.AddMerge(r, 9, r, 10);
                r++;

                // Valid Revenue Subtotal Row (excluding Cancelled)
                sheet.StartRow(r, 25);
                sheet.TextCell(r, 1, "DOANH THU HỢP LỆ (KHÔNG TÍNH ĐƠN ĐÃ HỦY)", S_SubTotalLabel);
                for (int c = 2; c <= 7; c++) sheet.TextCell(r, c, "", S_SubTotalLabel);
                sheet.FormulaCell(r, 8, string.Format("SUMIF(I{0}:I{1},\"<>Đã hủy\",H{0}:H{1})", dataStartRow, dataEndRow), S_SubTotalCurrency);
                sheet.TextCell(r, 9, string.Format("{0:N0} đơn hợp lệ", data.ValidOrderCount), S_SubTotalLabel);
                sheet.TextCell(r, 10, "", S_SubTotalLabel);
                sheet.EndRow();
                sheet.AddMerge(r, 1, r, 7);
                sheet.AddMerge(r, 9, r, 10);
            }

            return sheet.BuildXml();
        }

        // =========================================================================
        // SHEET 3: THƯƠNG HIỆU & TỒN KHO
        // =========================================================================
        private static string BuildInventoryBrandSheetXml(StatisticsExcelReportData data)
        {
            var sheet = new WorksheetWriter(new double[] { 8, 32, 18, 16, 26, 17, 26 }, freezeRow: 0);

            int r = 1;
            sheet.AddBanner(ref r, 7,
                "KEVLOUIS ATELIER — PHÂN TÍCH THƯƠNG HIỆU & TỒN KHO",
                "Đánh giá sức khỏe tồn kho & hiệu quả kinh doanh theo từng hãng đồng hồ",
                string.Format("Phạm vi: {0}   |   Xuất lúc: {1:dd/MM/yyyy HH:mm}", data.PeriodSummary, data.GeneratedAt));

            r++; // Blank row

            // Section I: Brand Performance
            sheet.AddSectionHeader(r++, 7, "I. THỐNG KÊ HIỆU QUẢ THEO THƯƠNG HIỆU");
            sheet.StartRow(r, 27);
            sheet.TextCell(r, 1, "STT", S_TableHeader);
            sheet.TextCell(r, 2, "Thương Hiệu", S_TableHeader);
            sheet.TextCell(r, 3, "Số Mẫu", S_TableHeader);
            sheet.TextCell(r, 4, "Tổng Tồn Kho", S_TableHeader);
            sheet.TextCell(r, 5, "Giá Trị Tồn Kho (VNĐ)", S_TableHeader);
            sheet.TextCell(r, 6, "Đã Bán (Chiếc)", S_TableHeader);
            sheet.TextCell(r, 7, "Doanh Thu Bán (VNĐ)", S_TableHeader);
            sheet.EndRow();
            r++;

            int brandStart = r;
            for (int i = 0; i < data.Brands.Count; i++)
            {
                var b = data.Brands[i];
                bool alt = (i % 2 == 1);
                sheet.StartRow(r, 22);
                sheet.NumberCell(r, 1, i + 1, alt ? S_AltCenter : S_CellCenter);
                sheet.TextCell(r, 2, b.BrandName, alt ? S_AltLeft : S_CellLeft);
                sheet.NumberCell(r, 3, b.ProductCount, alt ? S_AltInt : S_CellInt);
                sheet.NumberCell(r, 4, b.TotalStock, alt ? S_AltInt : S_CellInt);
                sheet.NumberCell(r, 5, b.InventoryValue, alt ? S_AltCurrency : S_CellCurrency);
                sheet.NumberCell(r, 6, b.SoldQty, alt ? S_AltInt : S_CellInt);
                sheet.NumberCell(r, 7, b.SoldRevenue, alt ? S_AltCurrencyBold : S_CellCurrencyBold);
                sheet.EndRow();
                r++;
            }
            int brandEnd = r - 1;
            if (brandEnd >= brandStart)
            {
                sheet.StartRow(r, 26);
                sheet.TextCell(r, 1, "TỔNG HỆ THỐNG", S_TotalLabel);
                sheet.TextCell(r, 2, "", S_TotalLabel);
                sheet.FormulaCell(r, 3, string.Format("SUM(C{0}:C{1})", brandStart, brandEnd), S_TotalInt);
                sheet.FormulaCell(r, 4, string.Format("SUM(D{0}:D{1})", brandStart, brandEnd), S_TotalInt);
                sheet.FormulaCell(r, 5, string.Format("SUM(E{0}:E{1})", brandStart, brandEnd), S_TotalCurrency);
                sheet.FormulaCell(r, 6, string.Format("SUM(F{0}:F{1})", brandStart, brandEnd), S_TotalInt);
                sheet.FormulaCell(r, 7, string.Format("SUM(G{0}:G{1})", brandStart, brandEnd), S_TotalCurrency);
                sheet.EndRow();
                sheet.AddMerge(r, 1, r, 2);
                r++;
            }

            r++; // Blank row

            // Section II: Low Stock Alert
            sheet.AddSectionHeader(r++, 7, "II. CẢNH BÁO TỒN KHO CẦN NHẬP THÊM (≤ 5 CHIẾC)");
            sheet.StartRow(r, 27);
            sheet.TextCell(r, 1, "STT", S_TableHeader);
            sheet.TextCell(r, 2, "Tên Đồng Hồ", S_TableHeader);
            sheet.TextCell(r, 3, "Thương Hiệu", S_TableHeader);
            sheet.TextCell(r, 4, "Mã SP", S_TableHeader);
            sheet.TextCell(r, 5, "Đơn Giá (VNĐ)", S_TableHeader);
            sheet.TextCell(r, 6, "Tồn Kho", S_TableHeader);
            sheet.TextCell(r, 7, "Mức Cảnh Báo", S_TableHeader);
            sheet.EndRow();
            r++;

            if (data.LowStockProducts.Count == 0)
            {
                sheet.StartRow(r, 26);
                sheet.TextCell(r, 1, "✔ Tất cả sản phẩm đều có mức tồn kho an toàn (> 5 chiếc).", S_EmptyNotice);
                for (int c = 2; c <= 7; c++) sheet.TextCell(r, c, "", S_EmptyNotice);
                sheet.EndRow();
                sheet.AddMerge(r, 1, r, 7);
            }
            else
            {
                for (int i = 0; i < data.LowStockProducts.Count; i++)
                {
                    var p = data.LowStockProducts[i];
                    bool alt = (i % 2 == 1);
                    bool isOut = p.StockQuantity <= 0;
                    sheet.StartRow(r, 22);
                    sheet.NumberCell(r, 1, i + 1, alt ? S_AltCenter : S_CellCenter);
                    sheet.TextCell(r, 2, p.Title, alt ? S_AltLeft : S_CellLeft);
                    sheet.TextCell(r, 3, p.BrandName, alt ? S_AltCenter : S_CellCenter);
                    sheet.TextCell(r, 4, "SP-" + p.ProductID, alt ? S_AltCenter : S_CellCenter);
                    sheet.NumberCell(r, 5, p.Price, alt ? S_AltCurrency : S_CellCurrency);
                    sheet.NumberCell(r, 6, p.StockQuantity, isOut ? S_StatusCancelled : S_StatusPending);
                    sheet.TextCell(r, 7, isOut ? "Hết hàng — Nhập gấp" : "Sắp hết — Cần nhập thêm", isOut ? S_StatusCancelled : S_StatusPending);
                    sheet.EndRow();
                    r++;
                }
            }

            return sheet.BuildXml();
        }

        private static int GetStatusStyle(string status)
        {
            switch ((status ?? "").Trim())
            {
                case "Đã hoàn tất": return S_StatusCompleted;
                case "Đang giao": return S_StatusShipping;
                case "Đã xác nhận": return S_StatusConfirmed;
                case "Chờ xử lý": return S_StatusPending;
                case "Đã hủy": return S_StatusCancelled;
                default: return S_CellCenter;
            }
        }

        // =========================================================================
        // INTERNAL OOXML WORKSHEET WRITER
        // =========================================================================
        private sealed class WorksheetWriter
        {
            private readonly double[] _colWidths;
            private readonly int _freezeRow;
            private readonly StringBuilder _rowsXml = new StringBuilder();
            private readonly List<string> _merges = new List<string>();
            private string _autoFilterRef;

            public WorksheetWriter(double[] colWidths, int freezeRow)
            {
                _colWidths = colWidths;
                _freezeRow = freezeRow;
            }

            public void SetAutoFilter(string rangeRef)
            {
                _autoFilterRef = rangeRef;
            }

            public void AddBanner(ref int r, int colCount, string title, string subtitle, string meta)
            {
                StartRow(r, 34);
                TextCell(r, 1, title, S_BannerTitle);
                for (int c = 2; c <= colCount; c++) TextCell(r, c, "", S_BannerTitle);
                EndRow();
                AddMerge(r, 1, r, colCount);
                r++;

                StartRow(r, 21);
                TextCell(r, 1, subtitle, S_BannerSub);
                for (int c = 2; c <= colCount; c++) TextCell(r, c, "", S_BannerSub);
                EndRow();
                AddMerge(r, 1, r, colCount);
                r++;

                StartRow(r, 22);
                TextCell(r, 1, meta, S_MetaBar);
                for (int c = 2; c <= colCount; c++) TextCell(r, c, "", S_MetaBar);
                EndRow();
                AddMerge(r, 1, r, colCount);
                r++;
            }

            public void AddSectionHeader(int r, int colCount, string text)
            {
                StartRow(r, 24);
                TextCell(r, 1, "  " + text, S_SectionTitle);
                for (int c = 2; c <= colCount; c++) TextCell(r, c, "", S_SectionTitle);
                EndRow();
                AddMerge(r, 1, r, colCount);
            }

            public void StartRow(int rowIndex, double height)
            {
                _rowsXml.Append("<row r=\"").Append(rowIndex)
                        .Append("\" ht=\"").Append(height.ToString("0.##", CultureInfo.InvariantCulture))
                        .Append("\" customHeight=\"1\">");
            }

            public void EndRow()
            {
                _rowsXml.Append("</row>");
            }

            public void TextCell(int row, int col, string text, int styleIndex)
            {
                string cellRef = ColName(col) + row;
                string safe = EscapeXml(SanitizeXmlString(text ?? ""));
                _rowsXml.Append("<c r=\"").Append(cellRef)
                        .Append("\" s=\"").Append(styleIndex)
                        .Append("\" t=\"inlineStr\"><is><t xml:space=\"preserve\">")
                        .Append(safe)
                        .Append("</t></is></c>");
            }

            public void NumberCell(int row, int col, int value, int styleIndex)
            {
                string cellRef = ColName(col) + row;
                _rowsXml.Append("<c r=\"").Append(cellRef)
                        .Append("\" s=\"").Append(styleIndex)
                        .Append("\"><v>")
                        .Append(value.ToString(CultureInfo.InvariantCulture))
                        .Append("</v></c>");
            }

            public void NumberCell(int row, int col, decimal value, int styleIndex)
            {
                string cellRef = ColName(col) + row;
                _rowsXml.Append("<c r=\"").Append(cellRef)
                        .Append("\" s=\"").Append(styleIndex)
                        .Append("\"><v>")
                        .Append(value.ToString(CultureInfo.InvariantCulture))
                        .Append("</v></c>");
            }

            public void NumberCell(int row, int col, double value, int styleIndex)
            {
                string cellRef = ColName(col) + row;
                _rowsXml.Append("<c r=\"").Append(cellRef)
                        .Append("\" s=\"").Append(styleIndex)
                        .Append("\"><v>")
                        .Append(value.ToString("0.######", CultureInfo.InvariantCulture))
                        .Append("</v></c>");
            }

            public void DateCell(int row, int col, DateTime date, int styleIndex)
            {
                double oaDate = (date - new DateTime(1899, 12, 30)).TotalDays;
                NumberCell(row, col, oaDate, styleIndex);
            }

            public void FormulaCell(int row, int col, string formula, int styleIndex)
            {
                string cellRef = ColName(col) + row;
                _rowsXml.Append("<c r=\"").Append(cellRef)
                        .Append("\" s=\"").Append(styleIndex)
                        .Append("\"><f>")
                        .Append(EscapeXml(formula))
                        .Append("</f></c>");
            }

            public void AddMerge(int r1, int c1, int r2, int c2)
            {
                _merges.Add(string.Format("{0}{1}:{2}{3}", ColName(c1), r1, ColName(c2), r2));
            }

            public string BuildXml()
            {
                var sb = new StringBuilder();
                sb.Append("<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>");
                sb.Append("<worksheet xmlns=\"").Append(NsMain).Append("\">");

                // 1. sheetPr (fit to 1 page wide for printing)
                sb.Append("<sheetPr><pageSetUpPr fitToPage=\"1\"/></sheetPr>");

                // 2. sheetViews (freeze header row if requested)
                sb.Append("<sheetViews><sheetView tabSelected=\"0\" workbookViewId=\"0\">");
                if (_freezeRow > 0)
                {
                    sb.Append("<pane ySplit=\"").Append(_freezeRow)
                      .Append("\" topLeftCell=\"A").Append(_freezeRow + 1)
                      .Append("\" activePane=\"bottomLeft\" state=\"frozen\"/>");
                }
                sb.Append("</sheetView></sheetViews>");

                // 3. sheetFormatPr
                sb.Append("<sheetFormatPr defaultRowHeight=\"20\"/>");

                // 4. cols
                sb.Append("<cols>");
                for (int i = 0; i < _colWidths.Length; i++)
                {
                    sb.Append("<col min=\"").Append(i + 1)
                      .Append("\" max=\"").Append(i + 1)
                      .Append("\" width=\"").Append(_colWidths[i].ToString("0.##", CultureInfo.InvariantCulture))
                      .Append("\" customWidth=\"1\"/>");
                }
                sb.Append("</cols>");

                // 5. sheetData
                sb.Append("<sheetData>");
                sb.Append(_rowsXml);
                sb.Append("</sheetData>");

                // 6. autoFilter
                if (!string.IsNullOrEmpty(_autoFilterRef))
                {
                    sb.Append("<autoFilter ref=\"").Append(_autoFilterRef).Append("\"/>");
                }

                // 7. mergeCells
                if (_merges.Count > 0)
                {
                    sb.Append("<mergeCells count=\"").Append(_merges.Count).Append("\">");
                    foreach (var m in _merges)
                    {
                        sb.Append("<mergeCell ref=\"").Append(m).Append("\"/>");
                    }
                    sb.Append("</mergeCells>");
                }

                // 8. pageMargins
                sb.Append("<pageMargins left=\"0.4\" right=\"0.4\" top=\"0.5\" bottom=\"0.5\" header=\"0.3\" footer=\"0.3\"/>");

                // 9. pageSetup (landscape, fit 1 page wide)
                sb.Append("<pageSetup orientation=\"landscape\" fitToWidth=\"1\" fitToHeight=\"0\"/>");

                sb.Append("</worksheet>");
                return sb.ToString();
            }

            private static string ColName(int col)
            {
                string name = "";
                while (col > 0)
                {
                    int mod = (col - 1) % 26;
                    name = Convert.ToChar('A' + mod) + name;
                    col = (col - mod) / 26;
                }
                return name;
            }

            private static string SanitizeXmlString(string s)
            {
                if (string.IsNullOrEmpty(s)) return "";
                var sb = new StringBuilder(s.Length);
                foreach (char ch in s)
                {
                    if (ch == 0x9 || ch == 0xA || ch == 0xD || (ch >= 0x20 && ch <= 0xD7FF) || (ch >= 0xE000 && ch <= 0xFFFD))
                    {
                        sb.Append(ch);
                    }
                }
                return sb.ToString();
            }

            private static string EscapeXml(string s)
            {
                return s.Replace("&", "&amp;")
                        .Replace("<", "&lt;")
                        .Replace(">", "&gt;")
                        .Replace("\"", "&quot;")
                        .Replace("'", "&apos;");
            }
        }
    }
}
