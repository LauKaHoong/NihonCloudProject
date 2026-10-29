using NihonCloud;
using System;
using System.Collections.Generic;
using System.Data;

namespace NihonCloud.Member
{
    // Member dashboard (M1): overall progress and progress on every level, from vw_UserLevelProgress
    public partial class Dashboard : MemberPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            litName.Text = Server.HtmlEncode(CurrentUser.FullName);

            int userId = CurrentUser.UserId;

            DataTable rows = Db.Query(@"
                SELECT LevelID, LevelName, TotalCharacters, MasteredCharacters,
                       WeakCharacters, SeenCharacters, BestQuizPercentage
                FROM vw_UserLevelProgress
                WHERE UserID = @id
                ORDER BY SortOrder", Db.P("@id", userId));

            var levels = new List<object>();
            int allTotal = 0, allMastered = 0, allWeak = 0, allSeen = 0;
            foreach (DataRow r in rows.Rows)
            {
                int total = (int)r["TotalCharacters"];
                int mastered = (int)r["MasteredCharacters"];
                string best = r["BestQuizPercentage"] == DBNull.Value
                    ? ""
                    : $" · best quiz {Convert.ToDecimal(r["BestQuizPercentage"]):0}%";

                allTotal += total;
                allMastered += mastered;
                allWeak += (int)r["WeakCharacters"];
                allSeen += (int)r["SeenCharacters"];

                levels.Add(new
                {
                    LevelName = (string)r["LevelName"],
                    Summary = $"{mastered}/{total} mastered{best}"
                });
            }

            // The overall card
            litCurrentLevel.Text = $"{allMastered:N0} of {allTotal:N0} characters mastered";
            litCurrentSummary.Text = $"{allWeak:N0} weak · {allSeen:N0} seen";
            barMastered.Style["width"] = (allTotal == 0 ? 0 : allMastered * 100 / allTotal) + "%";

            rptLevels.DataSource = levels;
            rptLevels.DataBind();
        }
    }
}