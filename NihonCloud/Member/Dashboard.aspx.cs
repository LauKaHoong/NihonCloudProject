using NihonCloud;
using System;
using System.Collections.Generic;
using System.Data;

namespace NihonCloud.Member
{
    // Member dashboard (M1): current level and progress on every level, from vw_UserLevelProgress
    public partial class Dashboard : MemberPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            litName.Text = Server.HtmlEncode(CurrentUser.FullName);

            int userId = CurrentUser.UserId;
            int currentLevelId = Convert.ToInt32(
                Db.Scalar("SELECT CurrentLevelID FROM Users WHERE UserID = @id", Db.P("@id", userId)));

            DataTable rows = Db.Query(@"
                SELECT LevelID, LevelName, TotalCharacters, MasteredCharacters, StrongCharacters, UnlockCoverage,
                       WeakCharacters, SeenCharacters, BestQuizPercentage, IsUnlocked
                FROM vw_UserLevelProgress
                WHERE UserID = @id
                ORDER BY SortOrder", Db.P("@id", userId));

            var levels = new List<object>();
            for (int i = 0; i < rows.Rows.Count; i++)
            {
                DataRow r = rows.Rows[i];
                bool unlocked = CurrentUser.IsAdmin || Convert.ToInt32(r["IsUnlocked"]) == 1;
                int total = (int)r["TotalCharacters"];
                int mastered = (int)r["MasteredCharacters"];
                string best = r["BestQuizPercentage"] == DBNull.Value
                    ? ""
                    : $" · best quiz {Convert.ToDecimal(r["BestQuizPercentage"]):0}%";

                levels.Add(new
                {
                    LevelName = (string)r["LevelName"],
                    IsUnlocked = unlocked,
                    Summary = unlocked ? $"{mastered}/{total} mastered{best}" : "Locked"
                });

                // Fill the "current level" card
                if ((int)r["LevelID"] == currentLevelId)
                {
                    string nextLevel = i + 1 < rows.Rows.Count ? (string)rows.Rows[i + 1]["LevelName"] : null;
                    // The next level unlocks when enough of this level's characters reach strength 3 (same rule as sp_TryAdvanceLevel)
                    int needed = (int)Math.Ceiling((int)r["UnlockCoverage"] * total / 100.0);
                    litCurrentLevel.Text = Server.HtmlEncode((string)r["LevelName"]);
                    litCurrentSummary.Text =
                        $"{mastered} of {total} mastered · {r["WeakCharacters"]} weak · {r["SeenCharacters"]} seen" +
                        (nextLevel != null
                            ? $" · {r["StrongCharacters"]} of {needed} characters at strength 3 needed to unlock {Server.HtmlEncode(nextLevel)}"
                            : " · this is the final level");
                    barMastered.Style["width"] = (total == 0 ? 0 : mastered * 100 / total) + "%";
                }
            }

            rptLevels.DataSource = levels;
            rptLevels.DataBind();
        }
    }
}