using System;
using System.Data;
using System.Web;
using System.Web.SessionState;

namespace NihonCloud.Member
{
    // Saves a quiz answer the moment it is chosen (Quiz.aspx talks to this with fetch()), so a member can
    // leave and finish later without losing anything:
    //   POST attempt=<AttemptID> no=<QuestionNo> option=A|B|C|D
    // Only the member's own quiz, and only while it is still InProgress. Marking still happens on submit.
    public class QuizProgress : IHttpHandler, IRequiresSessionState
    {
        public bool IsReusable { get { return false; } }

        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json";
            context.Response.Cache.SetCacheability(HttpCacheability.NoCache);
            context.Response.Cache.SetNoStore();

            try
            {
                if (!CurrentUser.IsLoggedIn || !StillActive())
                {
                    Fail(context, 401, "You've been logged out. Log in again to keep saving. Answers saved before this are safe.");
                    return;
                }

                // Only Quiz.aspx's own fetch() calls add this header. A form on another site can't,
                // so it can't change answers in a logged-in member's name.
                if (!string.Equals(context.Request.HttpMethod, "POST", StringComparison.OrdinalIgnoreCase)
                    || context.Request.Headers["X-Requested-With"] != "fetch")
                {
                    Fail(context, 403, "Please use the quiz page.");
                    return;
                }

                int attemptId, questionNo;
                string option = context.Request.Form["option"] ?? "";
                if (!int.TryParse(context.Request.Form["attempt"], out attemptId)
                    || !int.TryParse(context.Request.Form["no"], out questionNo)
                    || option.Length != 1 || "ABCD".IndexOf(option, StringComparison.Ordinal) < 0)
                {
                    Fail(context, 400, "That answer couldn't be read.");
                    return;
                }

                // The UPDATE checks ownership and status itself, so a finished quiz can't be changed
                int saved = Db.Execute(@"
                    UPDATE q SET SelectedOption = @option
                    FROM QuizAttemptQuestions q JOIN QuizAttempts a ON a.AttemptID = q.AttemptID
                    WHERE q.AttemptID = @attemptId AND q.QuestionNo = @questionNo
                      AND a.UserID = @userId AND a.Status = 'InProgress'",
                    Db.P("@option", option), Db.P("@attemptId", attemptId),
                    Db.P("@questionNo", questionNo), Db.P("@userId", CurrentUser.UserId));

                if (saved == 0)
                {
                    // Nothing changed: either the quiz is no longer open, or it has no question with that number
                    bool stillOpen = Db.Scalar(
                        "SELECT 1 FROM QuizAttempts WHERE AttemptID = @attemptId AND UserID = @userId AND Status = 'InProgress'",
                        Db.P("@attemptId", attemptId), Db.P("@userId", CurrentUser.UserId)) != null;
                    if (stillOpen) Fail(context, 400, "That question isn't part of this quiz.");
                    else Fail(context, 409, "This quiz has already been submitted.");
                    return;
                }
                context.Response.Write("{\"saved\":true}");
            }
            catch (Exception ex)
            {
                // the real message only goes out while the site is in debug mode
                Fail(context, 500, context.IsDebuggingEnabled ? ex.Message : "Something went wrong. Please try again.");
            }
        }

        private static bool StillActive()
        {
            DataTable account = Db.Query("SELECT IsActive, Role FROM Users WHERE UserID = @id",
                                         Db.P("@id", CurrentUser.UserId));
            return account.Rows.Count == 1
                && (bool)account.Rows[0]["IsActive"]
                && (string)account.Rows[0]["Role"] == CurrentUser.Role;
        }

        private static void Fail(HttpContext context, int status, string message)
        {
            context.Response.StatusCode = status;
            context.Response.TrySkipIisCustomErrors = true;   // send this JSON, not IIS's own error page
            context.Response.Write("{\"error\":\"" + HttpUtility.JavaScriptStringEncode(message) + "\"}");
        }
    }
}
