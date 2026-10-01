using System.Web;
using System.Web.SessionState;

namespace NihonCloud
{
    // The logged-in user, stored in Session. Any page or the master page can ask:
    //   if (CurrentUser.IsLoggedIn) ...   CurrentUser.UserId   CurrentUser.IsAdmin
    public static class CurrentUser
    {
        private static HttpSessionState Session => HttpContext.Current.Session;

        public static bool IsLoggedIn => Session?["UserID"] != null;
        public static int UserId => (int)Session["UserID"];
        public static string Username => (string)Session["Username"];
        public static string FullName => (string)Session["FullName"];
        public static string Role => (string)Session["Role"];
        public static bool IsAdmin => IsLoggedIn && Role == "Admin";

        // Where each role lands after logging in
        public static string HomeUrl => IsAdmin ? "~/Admin/Dashboard" : "~/Member/Dashboard";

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