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

            gvStats.DataSource = Db.Query(@"
                SELECT (SELECT COUNT(*) FROM Users WHERE Role = 'Member')                AS Members,
                       (SELECT COUNT(*) FROM Characters)                                  AS Characters,
                       (SELECT COUNT(*) FROM QuizQuestionTypes WHERE IsEnabled = 1)       AS QuestionTypesOn,
                       (SELECT COUNT(*) FROM QuizQuestions)                               AS CustomQuestions,
                       (SELECT COUNT(*) FROM ForumPosts)                                  AS ForumPosts,
                       (SELECT COUNT(*) FROM QuizAttempts
                         WHERE Status = 'Completed' AND CompletedAt >= DATEADD(DAY, -7, SYSDATETIME())) AS QuizzesThisWeek");
            gvStats.DataBind();
        }
    }
}