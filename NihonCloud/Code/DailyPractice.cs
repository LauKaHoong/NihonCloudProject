using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace NihonCloud
{
    public static class DailyPractice
    {
        public static readonly int[] Goals = { 10, 15, 20 };
        private const string NotSeen = @"
            (m.CharacterID IS NULL OR (m.QuizSeen = 0 AND m.WritingAttempts = 0 AND m.LastReviewedAt IS NULL))";

        private const string NotInTodaysSet = @"
            c.CharacterID NOT IN (SELECT CharacterID FROM DailyCards
                                  WHERE UserID = @u AND CardDate = CAST(SYSDATETIME() AS date))";

        private static bool IsDuplicateKey(SqlException ex)
        {
            return ex.Number == 2627 || ex.Number == 2601;
        }
        public static void EnsureTodaysSet(int userId, int goal)
        {
            int have = Convert.ToInt32(Db.Scalar(
                "SELECT COUNT(*) FROM DailyCards WHERE UserID = @u AND CardDate = CAST(SYSDATETIME() AS date)",
                Db.P("@u", userId)));

            if (have > goal)
            {
                Db.Execute("DELETE FROM DailyCards WHERE UserID = @u AND CardDate = CAST(SYSDATETIME() AS date) AND Slot >= @goal",
                    Db.P("@u", userId), Db.P("@goal", goal));
                return;
            }
            if (have == goal) return;

            int need = goal - have;

            // The level the member chose for new characters (0 = automatic, in order)
            int newFromLevel = Convert.ToInt32(Db.Scalar(
                "SELECT COALESCE(DailyLevelID, 0) FROM Users WHERE UserID = @u", Db.P("@u", userId)));

            DataTable review = Db.Query(@"
                SELECT TOP (@need) c.CharacterID
                FROM Characters c
                JOIN Levels l ON l.LevelID = c.LevelID
                JOIN CharacterMastery m ON m.UserID = @u AND m.CharacterID = c.CharacterID
                WHERE NOT " + NotSeen + @"
                  AND " + NotInTodaysSet + @"
                ORDER BY CASE WHEN " + LevelProgress.EffectiveStrengthSql + @" = 0 THEN 3
                              ELSE " + LevelProgress.EffectiveStrengthSql + @" END,
                         COALESCE(m.LastQuizAt, m.LastReviewedAt, m.LastWrittenAt),
                         l.SortOrder, c.SortOrder",
                Db.P("@need", need), Db.P("@u", userId));

            DataTable fresh = Db.Query(@"
                SELECT TOP (@need) c.CharacterID
                FROM Characters c
                JOIN Levels l ON l.LevelID = c.LevelID
                LEFT JOIN CharacterMastery m ON m.UserID = @u AND m.CharacterID = c.CharacterID
                WHERE " + NotSeen + @"
                  AND " + NotInTodaysSet + @"
                ORDER BY CASE WHEN @newFrom <> 0 AND l.LevelID = @newFrom THEN 0 ELSE 1 END,
                         l.SortOrder, c.SortOrder",
                Db.P("@need", need), Db.P("@u", userId), Db.P("@newFrom", newFromLevel));

            int wantNew = Math.Min(fresh.Rows.Count, Math.Max((need + 1) / 2, need - review.Rows.Count));
            int wantReview = Math.Min(review.Rows.Count, need - wantNew);

            int slot = have;
            for (int i = 0; i < wantReview; i++) AddToSet(userId, Convert.ToInt32(review.Rows[i]["CharacterID"]), slot++);
            for (int i = 0; i < wantNew; i++) AddToSet(userId, Convert.ToInt32(fresh.Rows[i]["CharacterID"]), slot++);
        }

        // After the member changes where new characters come from: if today's practice has not been
        // started, build today's set again so the change applies straight away.
        // Otherwise today's set stays as it is and the change applies from tomorrow.
        public static bool RestartSetIfNotStarted(int userId)
        {
            Status status = GetStatus(userId);
            if (status.Touched > 0 || status.CheckedIn) return false;

            Db.Execute("DELETE FROM DailyCards WHERE UserID = @u AND CardDate = CAST(SYSDATETIME() AS date)",
                Db.P("@u", userId));
            return true;
        }

        private static void AddToSet(int userId, int characterId, int slot)
        {
            try
            {
                Db.Execute(@"
                    INSERT DailyCards (UserID, CardDate, CharacterID, Slot)
                    VALUES (@u, CAST(SYSDATETIME() AS date), @c, @s)",
                    Db.P("@u", userId), Db.P("@c", characterId), Db.P("@s", slot));
            }
            catch (SqlException ex)
            {
                if (!IsDuplicateKey(ex)) throw;
            }
        }

        public static bool InTodaysSet(int userId, int characterId)
        {
            return Convert.ToInt32(Db.Scalar(@"
                SELECT COUNT(*) FROM DailyCards
                WHERE UserID = @u AND CardDate = CAST(SYSDATETIME() AS date) AND CharacterID = @c",
                Db.P("@u", userId), Db.P("@c", characterId))) > 0;
        }
        public class Status
        {
            public int Total;
            public int Touched;
            public bool CheckedIn;
        }

        public static Status GetStatus(int userId)
        {
            DataTable t = Db.Query(@"
                SELECT COUNT(*) AS Total,
                       COALESCE(SUM(CASE WHEN m.LastReviewedAt >= CAST(CAST(SYSDATETIME() AS date) AS datetime2)
                                          OR m.LastQuizAt     >= CAST(CAST(SYSDATETIME() AS date) AS datetime2)
                                          OR m.LastWrittenAt  >= CAST(CAST(SYSDATETIME() AS date) AS datetime2)
                                         THEN 1 ELSE 0 END), 0) AS Touched
                FROM DailyCards d
                LEFT JOIN CharacterMastery m ON m.UserID = d.UserID AND m.CharacterID = d.CharacterID
                WHERE d.UserID = @u AND d.CardDate = CAST(SYSDATETIME() AS date)",
                Db.P("@u", userId));

            return new Status
            {
                Total = Convert.ToInt32(t.Rows[0]["Total"]),
                Touched = Convert.ToInt32(t.Rows[0]["Touched"]),
                CheckedIn = Convert.ToInt32(Db.Scalar(@"
                    SELECT COUNT(*) FROM DailyCheckIns
                    WHERE UserID = @u AND CheckInDate = CAST(SYSDATETIME() AS date)",
                    Db.P("@u", userId))) > 0
            };
        }

        public static void CheckIn(int userId)
        {
            try
            {
                Db.Execute(@"
                    INSERT DailyCheckIns (UserID, CheckInDate)
                    SELECT @u, CAST(SYSDATETIME() AS date)
                    WHERE NOT EXISTS (SELECT 1 FROM DailyCheckIns
                                      WHERE UserID = @u AND CheckInDate = CAST(SYSDATETIME() AS date))",
                    Db.P("@u", userId));
            }
            catch (SqlException ex)
            {
                if (!IsDuplicateKey(ex)) throw;
            }
        }
        public static int Streak(int userId)
        {
            DateTime today = Convert.ToDateTime(Db.Scalar("SELECT CAST(SYSDATETIME() AS date)")).Date;
            var days = new HashSet<DateTime>();
            foreach (DataRow r in Db.Query("SELECT CheckInDate FROM DailyCheckIns WHERE UserID = @u",
                         Db.P("@u", userId)).Rows)
                days.Add(Convert.ToDateTime(r["CheckInDate"]).Date);

            DateTime d = days.Contains(today) ? today : today.AddDays(-1);
            int streak = 0;
            while (days.Contains(d)) { streak++; d = d.AddDays(-1); }
            return streak;
        }
    }
}