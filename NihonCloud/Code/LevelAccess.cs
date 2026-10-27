using System;
using System.Data;
using System.Data.SqlClient;

namespace NihonCloud
{
    // Which levels may the logged-in user open? Admins: all. Members: up to their current level.
    public static class LevelAccess
    {
        // The rule as SQL, for a query that has the Levels table as l. Pass Parameters() with the query.
        public const string UnlockedRule = @"
            (@isAdmin = 1 OR l.SortOrder <= (SELECT cl.SortOrder
                                             FROM Users u JOIN Levels cl ON cl.LevelID = u.CurrentLevelID
                                             WHERE u.UserID = @userId))";

        // @isAdmin and @userId for UnlockedRule, plus any of the query's own parameters
        public static SqlParameter[] Parameters(params SqlParameter[] others)
        {
            var all = new SqlParameter[others.Length + 2];
            all[0] = Db.P("@isAdmin", CurrentUser.IsAdmin);
            all[1] = Db.P("@userId", CurrentUser.UserId);
            others.CopyTo(all, 2);
            return all;
        }

        // For dropdowns: LevelID, LevelName of every unlocked level, in order
        public static DataTable UnlockedLevels()
        {
            return Db.Query("SELECT l.LevelID, l.LevelName FROM Levels l WHERE " + UnlockedRule + " ORDER BY l.SortOrder",
                Parameters());
        }

        public static bool IsLevelUnlocked(int levelId)
        {
            object count = Db.Scalar("SELECT COUNT(*) FROM Levels l WHERE l.LevelID = @levelId AND " + UnlockedRule,
                Parameters(Db.P("@levelId", levelId)));
            return Convert.ToInt32(count) > 0;
        }
    }
}
