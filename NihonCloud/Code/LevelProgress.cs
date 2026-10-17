using System;

namespace NihonCloud
{
    public static class LevelProgress
    {
        public const string EffectiveStrengthSql = "dbo.fn_EffectiveStrength(m.Strength, m.LastQuizAt)";
        public static string TryAdvance(int userId)
        {
            object advanced = Db.Scalar(
                "DECLARE @a BIT; EXEC dbo.sp_TryAdvanceLevel @UserID = @u, @Advanced = @a OUTPUT; SELECT @a;",
                Db.P("@u", userId));
            if (advanced == null || advanced == DBNull.Value || !Convert.ToBoolean(advanced)) return null;

            object name = Db.Scalar(
                "SELECT l.LevelName FROM Users u JOIN Levels l ON l.LevelID = u.CurrentLevelID WHERE u.UserID = @u",
                Db.P("@u", userId));
            return name == null || name == DBNull.Value ? "" : Convert.ToString(name);
        }
    }
}