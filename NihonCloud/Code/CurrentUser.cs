using System.Web;
using System.Web.SessionState;

namespace NihonCloud
{
    public static class CurrentUser
    {
        private static HttpSessionState Session => HttpContext.Current.Session;

        public static bool IsLoggedIn => Session?["UserID"] != null;
        public static int UserId => (int)Session["UserID"];
        public static string Username => (string)Session["Username"];
        public static string FullName => (string)Session["FullName"];
        public static string Role => (string)Session["Role"];
        public static bool IsAdmin => IsLoggedIn && Role == "Admin";

        public static string HomeUrl => IsAdmin ? "~/Admin/Dashboard" : "~/Member/Practice";

        public static void SignIn(int userId, string username, string fullName, string role)
        {
            Session["UserID"] = userId;
            Session["Username"] = username;
            Session["FullName"] = fullName;
            Session["Role"] = role;
        }

        public static void SignOut()
        {
            Session.Clear();
            Session.Abandon();
        }
    }
}