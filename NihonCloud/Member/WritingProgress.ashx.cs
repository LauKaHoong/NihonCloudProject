using System;
using System.Data;
using System.Web;
using System.Web.SessionState;

namespace NihonCloud.Member
{
    // Saves a finished writing practice (Writing.aspx talks to this with fetch() when box 3, from memory, is done):
    //   POST character=<CharacterID> mistakes=<mistakes in box 3>
    // Every finish is one more writing attempt. 0 or 1 mistakes counts as written from memory, the same rule as
    // the message on the page, and once earned it stays. The strokes are checked in the browser, so the result
    // is the member's own record of their practice.
    public class WritingProgress : IHttpHandler, IRequiresSessionState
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
                    Fail(context, 401, "You've been logged out, so this practice wasn't saved. Log in again to keep your progress.");
                    return;
                }

                // Only Writing.aspx's own fetch() calls add this header. A form on another site can't,
                // so it can't save practice in a logged-in member's name.
                if (!string.Equals(context.Request.HttpMethod, "POST", StringComparison.OrdinalIgnoreCase)
                    || context.Request.Headers["X-Requested-With"] != "fetch")
                {
                    Fail(context, 403, "Please use the writing page.");
                    return;
                }

                int characterId, mistakes;
                if (!int.TryParse(context.Request.Form["character"], out characterId)
                    || !int.TryParse(context.Request.Form["mistakes"], out mistakes)
                    || mistakes < 0 || mistakes > 1000)
                {
                    Fail(context, 400, "That practice couldn't be read.");
                    return;
                }

                if (Db.Scalar("SELECT 1 FROM Characters WHERE CharacterID = @id", Db.P("@id", characterId)) == null)
                {
                    Fail(context, 400, "That character doesn't exist.");
                    return;
                }

                // Add to the member's row for this character, or start one. The lock stops two tabs
                // finishing at the same moment from both trying to start the row.
                Db.Execute(@"
                    SET XACT_ABORT ON;
                    BEGIN TRANSACTION;
                        UPDATE CharacterMastery WITH (UPDLOCK, HOLDLOCK)
                           SET WritingAttempts = WritingAttempts + 1,
                               BestWritingMistakes = CASE WHEN BestWritingMistakes IS NULL OR @mistakes < BestWritingMistakes
                                                          THEN @mistakes ELSE BestWritingMistakes END,
                               WrittenFromMemory = CASE WHEN @mistakes <= 1 THEN 1 ELSE WrittenFromMemory END,
                               LastWrittenAt = SYSDATETIME()
                         WHERE UserID = @userId AND CharacterID = @characterId;

                        IF @@ROWCOUNT = 0
                            INSERT CharacterMastery (UserID, CharacterID, WritingAttempts, BestWritingMistakes, WrittenFromMemory, LastWrittenAt)
                            VALUES (@userId, @characterId, 1, @mistakes, CASE WHEN @mistakes <= 1 THEN 1 ELSE 0 END, SYSDATETIME());
                    COMMIT TRANSACTION;",
                    Db.P("@userId", CurrentUser.UserId), Db.P("@characterId", characterId), Db.P("@mistakes", mistakes));

                context.Response.Write("{\"saved\":true,\"fromMemory\":" + (mistakes <= 1 ? "true" : "false") + "}");
            }
            catch (Exception ex)
            {
                // the real message only goes out while the site is in debug mode
                Fail(context, 500, context.IsDebuggingEnabled ? ex.Message : "Something went wrong, so this practice wasn't saved.");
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
