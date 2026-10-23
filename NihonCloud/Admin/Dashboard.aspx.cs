using NihonCloud;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace NihonCloud.Admin
{
    public partial class Dashboard : AdminPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            System.Data.DataRow stats = Db.Query(@"
                SELECT (SELECT COUNT(*) FROM Users WHERE Role = 'Member')                AS Members,
                       (SELECT COUNT(*) FROM Characters)                                  AS Characters,
                       (SELECT COUNT(*) FROM QuizQuestionTypes WHERE IsEnabled = 1)       AS QuestionTypesOn,
                       (SELECT COUNT(*) FROM QuizQuestions)                               AS CustomQuestions,
                       (SELECT COUNT(*) FROM ForumPosts)                                  AS ForumPosts,
                       (SELECT COUNT(*) FROM QuizAttempts
                         WHERE Status = 'Completed' AND CompletedAt >= DATEADD(DAY, -7, SYSDATETIME())) AS QuizzesThisWeek").Rows[0];

            litStats.Text = Stat(stats["Members"], "Members")
                          + Stat(stats["Characters"], "Characters")
                          + Stat(stats["QuestionTypesOn"], "Question types on")
                          + Stat(stats["CustomQuestions"], "Custom questions")
                          + Stat(stats["ForumPosts"], "Forum posts")
                          + Stat(stats["QuizzesThisWeek"], "Quizzes this week");

            // Recent activity: the latest five of each
            rptMembers.DataSource = Db.Query(@"
                SELECT TOP 5 u.FullName, u.Username, u.CreatedAt, l.LevelName
                FROM Users u JOIN Levels l ON l.LevelID = u.CurrentLevelID
                WHERE u.Role = 'Member'
                ORDER BY u.CreatedAt DESC");
            rptMembers.DataBind();
            lblNoMembers.Visible = rptMembers.Items.Count == 0;

            rptQuizzes.DataSource = Db.Query(@"
                SELECT TOP 5 u.Username, l.LevelName, l.PassMark, a.Score, a.TotalQuestions, a.CompletedAt
                FROM QuizAttempts a
                JOIN Users u ON u.UserID = a.UserID
                JOIN Levels l ON l.LevelID = a.LevelID
                WHERE a.Status = 'Completed'
                ORDER BY a.CompletedAt DESC");
            rptQuizzes.DataBind();
            lblNoQuizzes.Visible = rptQuizzes.Items.Count == 0;

            rptPosts.DataSource = Db.Query(@"
                SELECT TOP 5 p.PostID, p.Title, p.CreatedAt, u.Username
                FROM ForumPosts p JOIN Users u ON u.UserID = p.UserID
                ORDER BY p.CreatedAt DESC");
            rptPosts.DataBind();
            lblNoPosts.Visible = rptPosts.Items.Count == 0;
        }

        // One stat tile (same markup as the Practice page)
        private static string Stat(object value, string label)
        {
            return "<div class=\"col-6 col-md-4 col-xl-2\"><div class=\"nc-stat h-100\"><div class=\"nc-stat-value\">" +
                   Convert.ToInt32(value).ToString("N0") + "</div><div class=\"nc-stat-label\">" + label + "</div></div></div>";
        }
    }
}