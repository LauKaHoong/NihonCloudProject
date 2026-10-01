using System;
using System.Data;

namespace NihonCloud
{
    // Which levels may the logged-in user open? Admins: all. Members: up to their current level.
    public static class LevelAccess
    {
        private const string UnlockedRule = @"
            (@isAdmin = 1 OR SortOrder <= (SELECT cl.SortOrder
                                           FROM Users u JOIN Levels cl ON cl.LevelID = u.CurrentLevelID
                                           WHERE u.UserID = @userId))";

        // For dropdowns: LevelID, LevelName of every unlocked level, in order
        public static DataTable UnlockedLevels()
        {
            return Db.Query("SELECT LevelID, LevelName FROM Levels WHERE " + UnlockedRule + " ORDER BY SortOrder",
                Db.P("@isAdmin", CurrentUser.IsAdmin), Db.P("@userId", CurrentUser.UserId));
        }

        public static bool IsLevelUnlocked(int levelId)
        {
            object count = Db.Scalar("SELECT COUNT(*) FROM Levels WHERE LevelID = @levelId AND " + UnlockedRule,
                Db.P("@levelId", levelId), Db.P("@isAdmin", CurrentUser.IsAdmin), Db.P("@userId", CurrentUser.UserId));
            return Convert.ToInt32(count) > 0;
        }
    }
}