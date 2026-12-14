using System;
using System.Data;
using System.Data.SqlClient;
using System.Net;
using System.Net.Mail;
using System.Security.Cryptography;
using System.Text;

namespace BCBTL
{
    public static class CustomerTools
    {
        public static WatchStoreDataContext OpenStore() { return DbContextHelper.GetContext(); }

        private static readonly object SchemaLock = new object();
        private static bool schemaReady;

        public static DataTable Query(string sql, params object[] args)
        {
            using (var db = DbContextHelper.GetContext())
            using (var cmd = new SqlCommand(sql, (SqlConnection)db.Connection))
            using (var adapter = new SqlDataAdapter(cmd))
            {
                lock (SchemaLock)
                {
                    if (!schemaReady)
                    {
                        using (var reader = new System.IO.StreamReader(typeof(CustomerTools).Assembly.GetManifestResourceStream("UpgradeWatch.sql")))
                        using (var migration = new SqlCommand(reader.ReadToEnd(), cmd.Connection))
                        {
                            cmd.Connection.Open();
                            migration.ExecuteNonQuery();
                            schemaReady = true;
                        }
                    }
                }
                for (int i = 0; i < args.Length; i++)
                    cmd.Parameters.AddWithValue("@p" + i, args[i]);
                var table = new DataTable();
                adapter.Fill(table);
                return table;
            }
        }

        private static byte[] Digest(string value)
        {
            using (var sha = SHA256.Create())
                return sha.ComputeHash(Encoding.UTF8.GetBytes(value));
        }

        public static void RequestReset(string user, string email)
        {
            var host = Environment.GetEnvironmentVariable("WATCH_SMTP_HOST");
            var login = Environment.GetEnvironmentVariable("WATCH_SMTP_USER");
            var password = Environment.GetEnvironmentVariable("WATCH_SMTP_PASSWORD");
            var origin = Environment.GetEnvironmentVariable("WATCH_SITE_URL");
            Uri site;
            if (string.IsNullOrWhiteSpace(host) || string.IsNullOrWhiteSpace(login) ||
                string.IsNullOrWhiteSpace(password) || !Uri.TryCreate(origin, UriKind.Absolute, out site)
                || site.Scheme != "https")
                throw new InvalidOperationException();

            var bytes = new byte[32];
            using (var rng = RandomNumberGenerator.Create()) rng.GetBytes(bytes);
            var token = BitConverter.ToString(bytes).Replace("-", "");
            var result = Query(@"
                SET XACT_ABORT ON;
                BEGIN TRAN;
                DECLARE @now datetime2=SYSUTCDATETIME();
                IF EXISTS(SELECT 1 FROM dbo.Acounts WHERE Username=@p0 AND Email=@p1
                    AND Active=1 AND [Lock]=0 AND Permission=2)
                AND NOT EXISTS(SELECT 1 FROM dbo.WatchRecovery WITH(UPDLOCK,HOLDLOCK)
                    WHERE Username=@p0 AND Issued>DATEADD(minute,-2,@now))
                BEGIN
                    DELETE dbo.WatchRecovery WHERE Username=@p0;
                    INSERT dbo.WatchRecovery(Username,TokenHash,Issued,Mail,PasswordStamp)
                    OUTPUT inserted.Mail
                    SELECT Username,@p2,@now,Email,HASHBYTES('SHA2_256',Password)
                    FROM dbo.Acounts WHERE Username=@p0 AND Email=@p1 AND Active=1 AND [Lock]=0 AND Permission=2;
                END
                COMMIT;", user, email, Digest(token));
            if (result.Rows.Count == 0) return;
            try
            {
                var recipient = new MailAddress((string)result.Rows[0][0]);
                using (var client = new SmtpClient(host, 587))
                using (var message = new MailMessage(new MailAddress(login), recipient))
                {
                    client.EnableSsl = true;
                    client.Credentials = new NetworkCredential(login, password);
                    client.Timeout = 12000;
                    message.Subject = "KevLouis | Đặt lại mật khẩu";
                    message.Body = "Liên kết dùng một lần, có hiệu lực 15 phút. Nếu bạn không yêu cầu, hãy bỏ qua thư này.\n"
                        + new Uri(site, "Recovery.aspx#"+token);
                    client.Send(message);
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceError("Watch recovery delivery: " + ex.GetType().Name);
            }
        }

        public static bool Reset(string token, string password)
        {
            if (token.Length != 64 || password.Length < 8 || password.Length > 128) return false;
            return Query(@"
                SET XACT_ABORT ON;
                BEGIN TRAN;
                DECLARE @used TABLE (Username varchar(50));
                UPDATE a SET Password=@p1 OUTPUT inserted.Username INTO @used
                FROM dbo.Acounts a JOIN dbo.WatchRecovery r WITH(UPDLOCK,HOLDLOCK) ON a.Username=r.Username
                WHERE r.TokenHash=@p0 AND r.Issued>DATEADD(minute,-15,SYSUTCDATETIME())
                AND a.Email=r.Mail AND a.Active=1 AND a.[Lock]=0 AND a.Permission=2
                AND HASHBYTES('SHA2_256',a.Password)=r.PasswordStamp;
                DELETE dbo.WatchRecovery WHERE Username IN (SELECT Username FROM @used);
                COMMIT;
                SELECT Username FROM @used;", Digest(token), SecurityHelper.HashPassword(password)).Rows.Count == 1;
        }
    }
}
