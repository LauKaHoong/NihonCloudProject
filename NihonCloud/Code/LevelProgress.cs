using System;

namespace NihonCloud
{
    public static class LevelProgress
    {
        public const string EffectiveStrengthSql = "dbo.fn_EffectiveStrength(m.Strength, m.LastQuizAt)";
    }
}