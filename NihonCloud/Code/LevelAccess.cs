using System;
using System.Data;
using System.Data.SqlClient;

namespace NihonCloud
{
    // Every level is open to every member. This class stays so pages that ask "may this member use this level?" keep working.
    public static class LevelAccess
    {
        // The rule as SQL, for a query that has the Levels table as l. Every level is open, so it is always true.
        // Kept so pages that put it into their queries keep working; pass Parameters() with the query as before.
        public const string UnlockedRule = "(1 = 1)";

        // @isAdmin and @userId, plus any of the query's own parameters. Unused parameters do no harm.
        public static SqlParameter[] Parameters(params SqlParameter[] others)
        {
            var all = new SqlParameter[others.Length + 2];
            all[0] = Db.P("@isAdmin", CurrentUser.IsAdmin);
            all[1] = Db.P("@userId", CurrentUser.UserId);
            others.CopyTo(all, 2);
            return all;
        }

        // For dropdowns: LevelID, LevelName of every level, in order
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
