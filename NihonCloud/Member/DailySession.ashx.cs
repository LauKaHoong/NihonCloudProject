using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data;
using System.IO;
using System.Text;
using System.Web;
using System.Web.SessionState;

namespace NihonCloud.Member
{
    // Data for the daily practice session (Daily.aspx). The page talks to this with fetch():
    //   GET  ?action=start                        today's characters, their words, and wrong-answer choices
    //   POST action=learned  id=<character>       the member has seen the learn screen
    //   POST action=answer   id=<character> type=<question type> answer=<chosen text> word=<example word> giveUp=0|1
    //   POST action=finish                        checks the member in for today, returns the streak
    public class DailySession : IHttpHandler, IRequiresSessionState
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
                    Fail(context, 401, "Please log in again.");
                    return;
                }

                int userId = CurrentUser.UserId;
                bool isPost = string.Equals(context.Request.HttpMethod, "POST", StringComparison.OrdinalIgnoreCase);
                string action = isPost ? context.Request.Form["action"] : context.Request.QueryString["action"];

                // Saves only from Daily.aspx's own fetch() calls, which add this header. A form on another
                // site can't, so it can't post answers in a logged-in member's name.
                if (isPost && context.Request.Headers["X-Requested-With"] != "fetch")
                {
                    Fail(context, 403, "Please use the practice page.");
                    return;
                }

                if (!isPost && action == "start") { Start(context, userId); return; }
                if (isPost && action == "learned") { Learned(context, userId); return; }
                if (isPost && action == "answer") { Answer(context, userId); return; }
                if (isPost && action == "finish") { Finish(context, userId); return; }

                Fail(context, 400, "Unknown request.");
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

        // ---------- actions ----------

        private static void Start(HttpContext context, int userId)
        {
            int goal = Convert.ToInt32(Db.Scalar("SELECT DailyCardGoal FROM Users WHERE UserID = @u", Db.P("@u", userId)));
            DailyPractice.EnsureTodaysSet(userId, goal);

            DataTable chars = Db.Query(@"
                SELECT c.CharacterID, c.LevelID, c.CharType, c.Symbol, c.Romaji, c.Meaning,
                       c.Kunyomi, c.KunyomiRomaji, c.Onyomi, c.OnyomiRomaji, c.AudioPath,
                       CASE WHEN m.CharacterID IS NULL
                              OR (m.QuizSeen = 0 AND m.WritingAttempts = 0 AND m.LastReviewedAt IS NULL)
                            THEN 1 ELSE 0 END AS IsNew,
                       CASE WHEN m.CharacterID IS NULL THEN 0 ELSE " + LevelProgress.EffectiveStrengthSql + @" END AS Strength
                FROM DailyCards d
                JOIN Characters c ON c.CharacterID = d.CharacterID
                LEFT JOIN CharacterMastery m ON m.UserID = d.UserID AND m.CharacterID = d.CharacterID
                WHERE d.UserID = @u AND d.CardDate = CAST(SYSDATETIME() AS date)
                ORDER BY d.Slot", Db.P("@u", userId));

            DataTable examples = Db.Query(@"
                SELECT e.CharacterID, e.Word, e.Reading, e.Meaning, e.AudioPath
                FROM CharacterExamples e
                JOIN DailyCards d ON d.CharacterID = e.CharacterID
                WHERE d.UserID = @u AND d.CardDate = CAST(SYSDATETIME() AS date)
                ORDER BY e.CharacterID, e.SortOrder", Db.P("@u", userId));

            var levelIds = new List<int>();
            foreach (DataRow r in chars.Rows)
            {
                int levelId = Convert.ToInt32(r["LevelID"]);
                if (!levelIds.Contains(levelId)) levelIds.Add(levelId);
            }

            var sb = new StringBuilder();
            sb.Append("{\"goal\":").Append(goal);
            sb.Append(",\"checkedIn\":").Append(DailyPractice.GetStatus(userId).CheckedIn ? "true" : "false");

            // the day's characters, each with up to three example words
            sb.Append(",\"items\":[");
            for (int i = 0; i < chars.Rows.Count; i++)
            {
                DataRow r = chars.Rows[i];
                int id = Convert.ToInt32(r["CharacterID"]);
                if (i > 0) sb.Append(',');
                sb.Append("{\"id\":").Append(id);
                sb.Append(",\"type\":").Append(Q(r["CharType"]));
                sb.Append(",\"symbol\":").Append(Q(r["Symbol"]));
                sb.Append(",\"romaji\":").Append(Q(r["Romaji"]));
                sb.Append(",\"meaning\":").Append(Q(r["Meaning"]));
                sb.Append(",\"kun\":").Append(Q(r["Kunyomi"]));
                sb.Append(",\"kunR\":").Append(Q(r["KunyomiRomaji"]));
                sb.Append(",\"on\":").Append(Q(r["Onyomi"]));
                sb.Append(",\"onR\":").Append(Q(r["OnyomiRomaji"]));
                sb.Append(",\"audio\":").Append(Q(ResolveAudio(context, r["AudioPath"])));
                sb.Append(",\"strength\":").Append(Convert.ToInt32(r["Strength"]));
                sb.Append(",\"isNew\":").Append(Convert.ToInt32(r["IsNew"]) == 1 ? "true" : "false");
                sb.Append(",\"examples\":[");
                int taken = 0;
                foreach (DataRow e in examples.Rows)
                {
                    if (Convert.ToInt32(e["CharacterID"]) != id) continue;
                    if (taken == 3) break;
                    if (taken > 0) sb.Append(',');
                    sb.Append("{\"w\":").Append(Q(e["Word"]));
                    sb.Append(",\"r\":").Append(Q(e["Reading"]));
                    sb.Append(",\"m\":").Append(Q(e["Meaning"]));
                    sb.Append(",\"a\":").Append(Q(ResolveAudio(context, e["AudioPath"]))).Append('}');
                    taken++;
                }
                sb.Append("]}");
            }
            sb.Append(']');

            // wrong-answer choices: other characters and words from the same levels
            sb.Append(",\"poolChars\":[");
            bool first = true;
            foreach (int levelId in levelIds)
            {
                DataTable pool = Db.Query(@"
                    SELECT TOP 60 CharacterID, CharType, Symbol, Romaji, Meaning
                    FROM Characters WHERE LevelID = @l ORDER BY NEWID()", Db.P("@l", levelId));
                foreach (DataRow r in pool.Rows)
                {
                    if (!first) sb.Append(',');
                    first = false;
                    sb.Append("{\"id\":").Append(Convert.ToInt32(r["CharacterID"]));
                    sb.Append(",\"type\":").Append(Q(r["CharType"]));
                    sb.Append(",\"symbol\":").Append(Q(r["Symbol"]));
                    sb.Append(",\"romaji\":").Append(Q(r["Romaji"]));
                    sb.Append(",\"meaning\":").Append(Q(r["Meaning"])).Append('}');
                }
            }
            sb.Append(']');

            sb.Append(",\"poolWords\":[");
            if (levelIds.Count > 0)
            {
                // the ids come from the database as numbers, so joining them into the query is safe
                string idList = string.Join(",", levelIds);
                DataTable words = Db.Query(@"
                    SELECT TOP 120 e.Word, e.Meaning
                    FROM CharacterExamples e
                    JOIN Characters c ON c.CharacterID = e.CharacterID
                    WHERE c.LevelID IN (" + idList + ") ORDER BY NEWID()");
                for (int i = 0; i < words.Rows.Count; i++)
                {
                    if (i > 0) sb.Append(',');
                    sb.Append("{\"w\":").Append(Q(words.Rows[i]["Word"]));
                    sb.Append(",\"m\":").Append(Q(words.Rows[i]["Meaning"])).Append('}');
                }
            }
            sb.Append("]}");

            context.Response.Write(sb.ToString());
        }

        // The member saw the learn screen: that counts as studied
        private static void Learned(HttpContext context, int userId)
        {
            int characterId;
            if (!ReadCharacter(context, userId, out characterId)) return;

            Db.Execute(@"
                UPDATE CharacterMastery SET LastReviewedAt = SYSDATETIME()
                WHERE UserID = @u AND CharacterID = @c;
                IF @@ROWCOUNT = 0
                    INSERT CharacterMastery (UserID, CharacterID, LastReviewedAt)
                    VALUES (@u, @c, SYSDATETIME());",
                Db.P("@u", userId), Db.P("@c", characterId));

            context.Response.Write("{\"ok\":true}");
        }

        // One answer. Feeds the same right/wrong record the Quiz uses.
        // giveUp = 1: still wrong after several tries today, so mark it weak for tomorrow.
        private static void Answer(HttpContext context, int userId)
        {
            int characterId;
            if (!ReadCharacter(context, userId, out characterId)) return;

            // The server decides whether the chosen answer is right; the browser only says what was chosen.
            // Answers are compared, never shown, so they are read without ASP.NET's check for < and &#.
            NameValueCollection form = context.Request.Unvalidated.Form;
            bool? right = IsRightAnswer(characterId, context.Request.Form["type"],
                                        (form["answer"] ?? "").Trim(), (form["word"] ?? "").Trim());
            if (right == null) { Fail(context, 400, "Bad request."); return; }
            int correct = right.Value ? 1 : 0;
            bool giveUp = context.Request.Form["giveUp"] == "1";

            // stored strength: one step up or down from what it is now (2 if never answered), kept between 1 and 5
            Db.Execute(@"
                DECLARE @eff INT = 0;
                SELECT @eff = " + LevelProgress.EffectiveStrengthSql + @"
                  FROM CharacterMastery m WHERE m.UserID = @u AND m.CharacterID = @c;
                IF @eff = 0 SET @eff = 2;
                DECLARE @new INT = @eff + CASE WHEN @ok = 1 THEN 1 ELSE -1 END;
                IF @new < 1 SET @new = 1;
                IF @new > 5 SET @new = 5;

                UPDATE CharacterMastery
                   SET QuizSeen = QuizSeen + 1, QuizCorrect = QuizCorrect + @ok, LastQuizCorrect = @ok,
                       LastQuizAt = SYSDATETIME(), LastReviewedAt = SYSDATETIME(), Strength = @new
                 WHERE UserID = @u AND CharacterID = @c;
                IF @@ROWCOUNT = 0
                    INSERT CharacterMastery (UserID, CharacterID, QuizSeen, QuizCorrect, LastQuizCorrect, LastQuizAt, LastReviewedAt, Strength)
                    VALUES (@u, @c, 1, @ok, @ok, SYSDATETIME(), SYSDATETIME(), @new);",
                Db.P("@u", userId), Db.P("@c", characterId), Db.P("@ok", correct));

            if (giveUp)
            {
                Db.Execute("UPDATE CharacterMastery SET LastQuizCorrect = 0 WHERE UserID = @u AND CharacterID = @c",
                    Db.P("@u", userId), Db.P("@c", characterId));
            }

            // enough strong characters in the current level? then the next level opens
            string newLevel = LevelProgress.TryAdvance(userId);
            context.Response.Write(newLevel == null
                ? "{\"ok\":true}"
                : "{\"ok\":true,\"levelUp\":" + Q(newLevel) + "}");
        }

        // Is the chosen answer right for this question type (the same types Daily.aspx builds)?
        // null when the request doesn't describe a real question. word: the example word a word question is about.
        // Text answers ignore case like the page does; characters must match exactly, so あ and ア stay different.
        private static bool? IsRightAnswer(int characterId, string type, string answer, string word)
        {
            if (type == "sound" || type == "kana" || type == "meaning" || type == "kanji")
            {
                DataTable found = Db.Query("SELECT Symbol, Romaji, Meaning FROM Characters WHERE CharacterID = @c",
                    Db.P("@c", characterId));
                if (found.Rows.Count == 0) return null;
                DataRow c = found.Rows[0];

                if (type == "sound") return SameText(answer, c["Romaji"]);
                if (type == "meaning") return SameText(answer, c["Meaning"]);
                return answer == Convert.ToString(c["Symbol"]).Trim();
            }

            if (type == "wordMeaning" || type == "meaningWord")
            {
                // the word must be one of this character's own examples
                foreach (DataRow e in Db.Query("SELECT Word, Meaning FROM CharacterExamples WHERE CharacterID = @c",
                                               Db.P("@c", characterId)).Rows)
                {
                    if (Convert.ToString(e["Word"]).Trim() != word) continue;
                    return type == "wordMeaning" ? SameText(answer, e["Meaning"]) : answer == word;
                }
            }
            return null;
        }

        private static bool SameText(string answer, object value)
        {
            string expected = value == null || value == DBNull.Value ? "" : Convert.ToString(value).Trim();
            return expected.Length > 0 && string.Equals(answer, expected, StringComparison.OrdinalIgnoreCase);
        }

        // Checks in only if at least one of today's characters was practiced, so a streak needs real practice
        private static void Finish(HttpContext context, int userId)
        {
            if (DailyPractice.GetStatus(userId).Touched == 0)
            {
                Fail(context, 400, "Practice today's characters first.");
                return;
            }
            DailyPractice.CheckIn(userId);
            context.Response.Write("{\"ok\":true,\"streak\":" + DailyPractice.Streak(userId) + "}");
        }

        // ---------- helpers ----------

        // The character must be a number and part of today's set for this member
        private static bool ReadCharacter(HttpContext context, int userId, out int characterId)
        {
            if (!int.TryParse(context.Request.Form["id"], out characterId) || !DailyPractice.InTodaysSet(userId, characterId))
            {
                Fail(context, 400, "That character is not in today's practice.");
                return false;
            }
            return true;
        }

        private static void Fail(HttpContext context, int status, string message)
        {
            context.Response.StatusCode = status;
            context.Response.TrySkipIisCustomErrors = true;   // send this JSON, not IIS's own error page
            context.Response.Write("{\"error\":" + Q(message) + "}");
        }

        // A recording is only offered when the file is really there (same rule as the landing page)
        private static string ResolveAudio(HttpContext context, object value)
        {
            string path = value == null || value == DBNull.Value ? null : Convert.ToString(value);
            if (string.IsNullOrWhiteSpace(path)) return null;
            path = path.Trim();

            if (path.StartsWith("http://", StringComparison.OrdinalIgnoreCase) ||
                path.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
                return path;

            string appPath = path.StartsWith("~/") ? path : "~/" + path.TrimStart('/');
            try
            {
                if (!File.Exists(context.Server.MapPath(appPath))) return null;
                return VirtualPathUtility.ToAbsolute(appPath);
            }
            catch (Exception)
            {
                return null;
            }
        }

        // JSON string (or null). "<" is escaped so the text can never close a script tag.
        private static string Q(object value)
        {
            if (value == null || value == DBNull.Value) return "null";
            string s = Convert.ToString(value);

            var sb = new StringBuilder(s.Length + 2);
            sb.Append('"');
            foreach (char c in s)
            {
                switch (c)
                {
                    case '"': sb.Append("\\\""); break;
                    case '\\': sb.Append("\\\\"); break;
                    case '\n': sb.Append("\\n"); break;
                    case '\r': sb.Append("\\r"); break;
                    case '\t': sb.Append("\\t"); break;
                    case '<': sb.Append("\\u003c"); break;
                    default:
                        if (c < ' ') sb.Append("\\u").Append(((int)c).ToString("x4"));
                        else sb.Append(c);
                        break;
                }
            }
            sb.Append('"');
            return sb.ToString();
        }
    }
}