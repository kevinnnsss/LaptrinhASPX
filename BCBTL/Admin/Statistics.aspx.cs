using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Web.Script.Serialization;
using System.Web.UI;

namespace BCBTL.Admin
{
    public partial class Statistics : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadAllStatistics();
            }
        }

        protected void ddlRangePreset_SelectedIndexChanged(object sender, EventArgs e)
        {
            DateTime today = DateTime.Today;
            switch (ddlRangePreset.SelectedValue)
            {
                case "7D":
                    txtFromDate.Text = today.AddDays(-6).ToString("yyyy-MM-dd");
                    txtToDate.Text = today.ToString("yyyy-MM-dd");
                    break;
                case "30D":
                    txtFromDate.Text = today.AddDays(-29).ToString("yyyy-MM-dd");
                    txtToDate.Text = today.ToString("yyyy-MM-dd");
                    break;
                case "6M":
                    txtFromDate.Text = new DateTime(today.Year, today.Month, 1).AddMonths(-5).ToString("yyyy-MM-dd");
                    txtToDate.Text = today.ToString("yyyy-MM-dd");
                    break;
                case "YEAR":
                    txtFromDate.Text = new DateTime(today.Year, 1, 1).ToString("yyyy-MM-dd");
                    txtToDate.Text = today.ToString("yyyy-MM-dd");
                    break;
                case "ALL":
                    txtFromDate.Text = string.Empty;
                    txtToDate.Text = string.Empty;
                    break;
            }

            LoadAllStatistics();
        }

        protected void btnApplyFilter_Click(object sender, EventArgs e)
        {
            if (!string.IsNullOrEmpty(txtFromDate.Text) || !string.IsNullOrEmpty(txtToDate.Text))
            {
                if (ddlRangePreset.SelectedValue == "ALL")
                {
                    ddlRangePreset.SelectedValue = "CUSTOM";
                }
            }
            LoadAllStatistics();
        }

        private void GetDateRange(out DateTime? fromDate, out DateTime? toDateInclusive)
        {
            fromDate = null;
            toDateInclusive = null;

            if (DateTime.TryParse(txtFromDate.Text, out DateTime f))
            {
                fromDate = f.Date;
            }
            if (DateTime.TryParse(txtToDate.Text, out DateTime t))
            {
                toDateInclusive = t.Date.AddDays(1).AddTicks(-1);
            }
        }

        private void LoadAllStatistics()
        {
            GetDateRange(out DateTime? fromDate, out DateTime? toDate);

            litGeneratedAt.Text = DateTime.Now.ToString("dd/MM/yyyy HH:mm");
            if (fromDate.HasValue && toDate.HasValue)
            {
                litPeriodSummary.Text = string.Format("Từ {0:dd/MM/yyyy} đến {1:dd/MM/yyyy}", fromDate.Value, toDate.Value);
            }
            else if (fromDate.HasValue)
            {
                litPeriodSummary.Text = string.Format("Từ ngày {0:dd/MM/yyyy} đến nay", fromDate.Value);
            }
            else if (toDate.HasValue)
            {
                litPeriodSummary.Text = string.Format("Tính đến ngày {0:dd/MM/yyyy}", toDate.Value);
            }
            else
            {
                litPeriodSummary.Text = "Toàn bộ dữ liệu hệ thống";
            }

            using (var db = DbContextHelper.GetContext())
            {
                var ordersQuery = db.Orders.AsQueryable();
                if (fromDate.HasValue) ordersQuery = ordersQuery.Where(o => o.OrderDate >= fromDate.Value);
                if (toDate.HasValue) ordersQuery = ordersQuery.Where(o => o.OrderDate <= toDate.Value);

                var orders = ordersQuery.ToList();
                var validOrders = orders.Where(o => o.Status != "Đã hủy").ToList();
                var completedOrders = orders.Where(o => o.Status == "Đã hoàn tất").ToList();
                var pendingOrders = orders.Where(o => o.Status == "Chờ xử lý").ToList();
                var cancelledOrders = orders.Where(o => o.Status == "Đã hủy").ToList();

                int totalOrders = orders.Count;
                int validOrderCount = validOrders.Count;
                decimal validRevenue = validOrders.Sum(o => o.TotalAmount);
                decimal completedRevenue = completedOrders.Sum(o => o.TotalAmount);
                decimal avgOrderVal = validOrderCount > 0 ? validRevenue / validOrderCount : 0;
                int completionPct = totalOrders > 0 ? (int)Math.Round(completedOrders.Count * 100.0 / totalOrders) : 0;
                int cancelPct = totalOrders > 0 ? (int)Math.Round(cancelledOrders.Count * 100.0 / totalOrders) : 0;

                var validOrderIds = validOrders.Select(o => o.OrderID).ToList();
                var validOrderDetails = db.OrderDetails.Where(d => validOrderIds.Contains(d.OrderID)).ToList();
                int totalWatchesSold = validOrderDetails.Sum(d => d.Quantity);
                int uniqueCustomers = validOrders
                    .Select(o => (o.CustomerPhone ?? o.CustomerName ?? string.Empty).Trim().ToLowerInvariant())
                    .Where(k => !string.IsNullOrEmpty(k))
                    .Distinct()
                    .Count();

                // Active products + prices + brand menus
                var products = (from p in db.PageItems
                                join pr in db.ProductPrices on p.ID_P equals pr.ID_P
                                join m in db.Menus on p.ID_MN equals m.ID_MN
                                where p.ItemType == 1 && p.Hide == false
                                select new
                                {
                                    p.ID_P,
                                    p.Title,
                                    p.Image,
                                    p.Gender,
                                    BrandName = m.Lable,
                                    pr.Price,
                                    pr.StockQuantity
                                }).ToList();

                int totalModels = products.Count;
                int totalStockUnits = products.Sum(p => p.StockQuantity);
                decimal totalInventoryValue = products.Sum(p => p.Price * p.StockQuantity);
                var lowStockProducts = products.Where(p => p.StockQuantity <= 5).OrderBy(p => p.StockQuantity).ToList();

                // Bind KPI Cards
                litValidRevenue.Text = validRevenue.ToString("N0") + " ₫";
                litCompletedRevenue.Text = completedRevenue.ToString("N0") + " ₫";
                litCompletionRate.Text = completionPct + "%";

                litTotalOrders.Text = totalOrders.ToString("N0");
                litOrderBreakdown.Text = string.Format("{0} hoàn tất • {1} chờ xử lý", completedOrders.Count, pendingOrders.Count);
                litActiveOrders.Text = validOrderCount.ToString("N0");

                litAvgOrderValue.Text = avgOrderVal.ToString("N0") + " ₫";
                litTotalWatchesSold.Text = totalWatchesSold.ToString("N0") + " chiếc";
                litUniqueCustomers.Text = uniqueCustomers.ToString("N0");

                litInventoryValue.Text = totalInventoryValue.ToString("N0") + " ₫";
                litTotalStockUnits.Text = totalStockUnits.ToString("N0");
                litTotalModels.Text = totalModels.ToString("N0");

                litLowStockCount.Text = lowStockProducts.Count.ToString("N0");
                litCancelRate.Text = cancelPct + "%";

                // 1. Revenue Time-Series Chart JSON
                bool groupByDay = ddlRangePreset.SelectedValue == "7D" || ddlRangePreset.SelectedValue == "30D" ||
                                  (fromDate.HasValue && toDate.HasValue && (toDate.Value - fromDate.Value).TotalDays <= 45);
                litChartGranularity.Text = groupByDay ? "Theo ngày" : "Theo tháng";

                var revenuePoints = new List<object>();
                if (groupByDay)
                {
                    var grouped = validOrders
                        .GroupBy(o => o.OrderDate.Date)
                        .OrderBy(g => g.Key)
                        .Select(g => new
                        {
                            Label = g.Key.ToString("dd/MM"),
                            Revenue = g.Sum(x => x.TotalAmount),
                            OrderCount = g.Count(),
                            RevenueText = g.Sum(x => x.TotalAmount).ToString("N0") + " ₫"
                        }).ToList();
                    revenuePoints.AddRange(grouped);
                }
                else
                {
                    var grouped = validOrders
                        .GroupBy(o => new { o.OrderDate.Year, o.OrderDate.Month })
                        .OrderBy(g => g.Key.Year).ThenBy(g => g.Key.Month)
                        .Select(g => new
                        {
                            Label = string.Format("T{0}/{1}", g.Key.Month, g.Key.Year % 100),
                            Revenue = g.Sum(x => x.TotalAmount),
                            OrderCount = g.Count(),
                            RevenueText = g.Sum(x => x.TotalAmount).ToString("N0") + " ₫"
                        }).ToList();
                    revenuePoints.AddRange(grouped);
                }

                // 2. Order Status Donut JSON
                litDonutTotalOrders.Text = totalOrders.ToString("N0");
                var statusSummary = new[]
                {
                    new { Status = "Đã hoàn tất", Count = orders.Count(o => o.Status == "Đã hoàn tất"), Color = "#137A40" },
                    new { Status = "Đang giao",   Count = orders.Count(o => o.Status == "Đang giao"),   Color = "#6D28D9" },
                    new { Status = "Đã xác nhận", Count = orders.Count(o => o.Status == "Đã xác nhận"), Color = "#1D4ED8" },
                    new { Status = "Chờ xử lý",   Count = orders.Count(o => o.Status == "Chờ xử lý"),   Color = "#C6A15B" },
                    new { Status = "Đã hủy",      Count = orders.Count(o => o.Status == "Đã hủy"),      Color = "#8F1D24" }
                };

                var serializer = new JavaScriptSerializer();
                hfRevenueSeriesJson.Value = serializer.Serialize(revenuePoints);
                hfOrderStatusJson.Value = serializer.Serialize(statusSummary);

                // 3. Brand Breakdown
                var soldByProduct = validOrderDetails
                    .GroupBy(d => d.ID_P)
                    .ToDictionary(
                        g => g.Key,
                        g => new { Qty = g.Sum(x => x.Quantity), Rev = g.Sum(x => x.Quantity * x.UnitPrice) }
                    );

                var brandRows = products
                    .GroupBy(p => p.BrandName)
                    .Select(g => new
                    {
                        BrandName = g.Key,
                        ProductCount = g.Count(),
                        TotalStock = g.Sum(x => x.StockQuantity),
                        InventoryValue = g.Sum(x => x.Price * x.StockQuantity),
                        SoldQty = g.Sum(x => soldByProduct.ContainsKey(x.ID_P) ? soldByProduct[x.ID_P].Qty : 0),
                        SoldRevenue = g.Sum(x => soldByProduct.ContainsKey(x.ID_P) ? soldByProduct[x.ID_P].Rev : 0m)
                    })
                    .OrderByDescending(x => x.InventoryValue)
                    .ToList();

                decimal maxBrandInv = brandRows.Any() ? Math.Max(1m, brandRows.Max(b => b.InventoryValue)) : 1m;
                rptBrandStats.DataSource = brandRows.Select(b => new
                {
                    b.BrandName,
                    b.ProductCount,
                    b.TotalStock,
                    b.InventoryValue,
                    b.SoldQty,
                    b.SoldRevenue,
                    BarPercent = Math.Max(6, (int)Math.Round(b.InventoryValue * 100m / maxBrandInv))
                }).ToList();
                rptBrandStats.DataBind();

                // 4. Gender & Price Segments
                int maleCount = products.Count(p => p.Gender == 1);
                int femaleUnisexCount = totalModels - maleCount;
                litMaleCount.Text = maleCount.ToString("N0");
                litFemaleUnisexCount.Text = femaleUnisexCount.ToString("N0");
                litMalePct.Text = (totalModels > 0 ? (int)Math.Round(maleCount * 100.0 / totalModels) : 0) + "%";
                litFemaleUnisexPct.Text = (totalModels > 0 ? (int)Math.Round(femaleUnisexCount * 100.0 / totalModels) : 0) + "%";

                var segments = new[]
                {
                    new { Label = "Phổ thông (< 5 triệu)", Count = products.Count(p => p.Price < 5000000m), Color = "#1D4ED8" },
                    new { Label = "Trung cấp (5 – 20 triệu)", Count = products.Count(p => p.Price >= 5000000m && p.Price < 20000000m), Color = "#137A40" },
                    new { Label = "Cao cấp (20 – 100 triệu)", Count = products.Count(p => p.Price >= 20000000m && p.Price < 100000000m), Color = "#C6A15B" },
                    new { Label = "Haute Horlogerie (≥ 100 triệu)", Count = products.Count(p => p.Price >= 100000000m), Color = "#0B0E14" }
                }.Select(s => new
                {
                    s.Label,
                    s.Count,
                    s.Color,
                    Percent = totalModels > 0 ? (int)Math.Round(s.Count * 100.0 / totalModels) : 0
                }).ToList();

                rptPriceSegments.DataSource = segments;
                rptPriceSegments.DataBind();

                // 5. Top Selling Products
                var topProducts = validOrderDetails
                    .GroupBy(d => d.ID_P)
                    .Select(g =>
                    {
                        var prod = products.FirstOrDefault(p => p.ID_P == g.Key);
                        return new
                        {
                            ID_P = g.Key,
                            Title = prod != null ? prod.Title : ("Sản phẩm #" + g.Key),
                            Image = prod != null ? prod.Image : "default-watch.jpg",
                            BrandName = prod != null ? prod.BrandName : "KevLouis",
                            StockQuantity = prod != null ? prod.StockQuantity : 0,
                            TotalSold = g.Sum(x => x.Quantity),
                            Revenue = g.Sum(x => x.Quantity * x.UnitPrice)
                        };
                    })
                    .OrderByDescending(x => x.TotalSold)
                    .ThenByDescending(x => x.Revenue)
                    .Take(6)
                    .ToList();

                gvTopProducts.DataSource = topProducts;
                gvTopProducts.DataBind();

                // 6. Top Customers
                var topCustomers = validOrders
                    .GroupBy(o => new { Name = o.CustomerName ?? "Khách lẻ", Phone = o.CustomerPhone ?? "" })
                    .Select(g => new
                    {
                        CustomerName = g.Key.Name,
                        CustomerPhone = g.Key.Phone,
                        OrderCount = g.Count(),
                        TotalSpent = g.Sum(x => x.TotalAmount)
                    })
                    .OrderByDescending(x => x.TotalSpent)
                    .Take(6)
                    .ToList();

                gvTopCustomers.DataSource = topCustomers;
                gvTopCustomers.DataBind();

                // 7. Inventory Alert Grid
                gvInventoryAlert.DataSource = lowStockProducts;
                gvInventoryAlert.DataBind();
            }
        }

        protected void btnExportCsv_Click(object sender, EventArgs e)
        {
            GetDateRange(out DateTime? fromDate, out DateTime? toDate);

            using (var db = DbContextHelper.GetContext())
            {
                var query = db.Orders.AsQueryable();
                if (fromDate.HasValue) query = query.Where(o => o.OrderDate >= fromDate.Value);
                if (toDate.HasValue) query = query.Where(o => o.OrderDate <= toDate.Value);

                var rows = query.OrderByDescending(o => o.OrderDate).ToList();

                var sb = new StringBuilder();
                sb.AppendLine("MaDon,KhachHang,SoDienThoai,Email,NgayDat,TongTienVND,TrangThai");
                foreach (var o in rows)
                {
                    sb.AppendFormat("{0},\"{1}\",\"{2}\",\"{3}\",{4:dd/MM/yyyy HH:mm},{5},\"{6}\"\r\n",
                        o.OrderID,
                        (o.CustomerName ?? "").Replace("\"", "\"\""),
                        (o.CustomerPhone ?? "").Replace("\"", "\"\""),
                        (o.CustomerEmail ?? "").Replace("\"", "\"\""),
                        o.OrderDate,
                        o.TotalAmount,
                        (o.Status ?? "").Replace("\"", "\"\""));
                }

                Response.Clear();
                Response.Buffer = true;
                Response.ContentType = "text/csv";
                Response.ContentEncoding = Encoding.UTF8;
                Response.AddHeader("Content-Disposition", "attachment;filename=BaoCao_KevLouis_" + DateTime.Now.ToString("yyyyMMdd_HHmm") + ".csv");
                Response.BinaryWrite(Encoding.UTF8.GetPreamble());
                Response.Write(sb.ToString());
                Response.End();
            }
        }
    }
}
