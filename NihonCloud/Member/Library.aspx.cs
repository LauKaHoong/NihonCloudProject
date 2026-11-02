using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web;

namespace NihonCloud.Member
{
    // Character library: filter by level, search, 50 per page.
    public partial class Library : MemberPage
    {
        private const int PageSize = 50;

        // Where a card leads: the writing practice page for that character
        private const string CharacterUrl = "~/Member/Writing?id=";

        protected string CharacterLink(object characterId)
        {
            return ResolveUrl(CharacterUrl + characterId);
        }

        // When several levels are listed, a heading starts each one so the grid isn't one long wall
        private bool showLevelHeadings;
        private string lastLevel;

        protected string LevelHeading(object levelName)
        {
            string name = Convert.ToString(levelName);
            if (!showLevelHeadings || name == lastLevel) return "";
            lastLevel = name;
            // Close the grid so far (empty before the first heading) and open a new one under the heading
            return "</div><h2 class=\"h5 mt-4 mb-2\">" + Server.HtmlEncode(name) + "</h2><div class=\"nc-card-grid\">";
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            DataTable levels = Db.Query("SELECT LevelID, LevelName FROM Levels ORDER BY SortOrder");
            var levelIds = new List<int>();
            foreach (DataRow r in levels.Rows) levelIds.Add((int)r["LevelID"]);

            // The filters come from the address. Read without ASP.NET's request check: a search may contain < (it is only ever shown encoded)
            string search = (Request.Unvalidated.QueryString["q"] ?? "").Trim();
            if (search.Length > 30) search = search.Substring(0, 30);
            txtSearch.Text = search;

            // No level in the address, or "level=all": every level. The list is paged and sorted by level,
            // so the first page is still the start of hiragana, under its own heading.
            int levelId;
            int.TryParse(Request.QueryString["level"], out levelId);   // 0 for none, "all" or anything that isn't a number
            if (levelId != 0 && !levelIds.Contains(levelId))
            {
                lblMessage.Text = "That level doesn't exist. Showing all levels.";
                lblMessage.Visible = true;
                levelId = 0;
            }

            // Level pills: "All levels", then every level
            // On a phone the picked level moves to the front with an x that goes back to all levels
            string allUrl = Url(0, search, 1);
            var pills = new List<object> { Pill("All levels", allUrl, levelId == 0, null) };
            foreach (DataRow r in levels.Rows)
            {
                int id = (int)r["LevelID"];
                pills.Add(Pill((string)r["LevelName"], Url(id, search, 1), levelId == id, allUrl));
            }
            rptLevels.DataSource = pills;
            rptLevels.DataBind();

            // The filter. Only fixed text and generated parameter names go into the SQL; every value is a parameter.
            List<int> ids = levelId == 0 ? levelIds : new List<int> { levelId };
            string like = "%" + search.Replace("[", "[[]").Replace("%", "[%]").Replace("_", "[_]") + "%";

            var names = new List<string>();
            for (int i = 0; i < ids.Count; i++) names.Add("@l" + i);
            string where = "c.LevelID IN (" + string.Join(",", names) + ")";
            if (search.Length > 0)
            {
                // Symbol compared as plain code points, so あ and ア stay different characters
                where += " AND (c.Symbol = @q COLLATE Latin1_General_100_BIN2 OR c.Romaji LIKE @like OR c.Meaning LIKE @like)";
            }

            // A SqlParameter can only belong to one command, so make a fresh list for each query
            Func<List<SqlParameter>> filterParameters = () =>
            {
                var p = new List<SqlParameter>();
                for (int i = 0; i < ids.Count; i++) p.Add(Db.P("@l" + i, ids[i]));
                if (search.Length > 0) { p.Add(Db.P("@q", search)); p.Add(Db.P("@like", like)); }
                return p;
            };

            int total = Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Characters c WHERE " + where, filterParameters().ToArray()));
            int pages = Math.Max(1, (total + PageSize - 1) / PageSize);

            int page;
            if (!int.TryParse(Request.QueryString["page"], out page) || page < 1) page = 1;
            if (page > pages) page = pages;

            // Set here: ASP.NET's own form address would stop the page on a < in the search
            Form.Action = Url(levelId, search, page);
            // Clearing the search keeps a level that was picked; from "all levels" it goes back to the start
            lnkClear.NavigateUrl = levelId == 0 ? ResolveUrl("~/Member/Library") : Url(levelId, "", 1);

            var paged = filterParameters();
            paged.Add(Db.P("@skip", (page - 1) * PageSize));
            paged.Add(Db.P("@take", PageSize));
            rptChars.DataSource = Db.Query(@"
                SELECT c.CharacterID, c.Symbol, COALESCE(c.Meaning, c.Romaji) AS Hint, l.LevelName
                FROM Characters c JOIN Levels l ON l.LevelID = c.LevelID
                WHERE " + where + @"
                ORDER BY l.SortOrder, c.SortOrder
                OFFSET @skip ROWS FETCH NEXT @take ROWS ONLY", paged.ToArray());
            showLevelHeadings = levelId == 0;
            rptChars.DataBind();

            if (total == 0)
            {
                litCount.Text = "No characters found.";
            }
            else
            {
                int from = (page - 1) * PageSize + 1;
                int to = Math.Min(page * PageSize, total);
                litCount.Text = $"Showing {from:N0}-{to:N0} of {total:N0}";
            }

            // Previous / page x of y / Next
            pager.Show(page, pages, p => Url(levelId, search, p));
        }

        // Search: look through every level, with the text in the address (so F5 doesn't resubmit a form).
        // The level pills then narrow the results down.
        protected void btnSearch_Click(object sender, EventArgs e)
        {
            Response.Redirect(Url(0, txtSearch.Text.Trim(), 1));
        }

        private string Url(int levelId, string search, int page)
        {
            var parts = new List<string>();
            parts.Add("level=" + (levelId == 0 ? "all" : levelId.ToString()));
            if (search.Length > 0) parts.Add("q=" + HttpUtility.UrlEncode(search));
            if (page > 1) parts.Add("page=" + page);
            return ResolveUrl("~/Member/Library") + (parts.Count > 0 ? "?" + string.Join("&", parts) : "");
        }

        private static object Pill(string text, string url, bool active, string clearUrl)
        {
            // ClearUrl is null for "All levels": there is nothing to clear
            return new { Text = text, Url = url, Active = active, ClearUrl = active ? clearUrl : null };
        }
    }
}