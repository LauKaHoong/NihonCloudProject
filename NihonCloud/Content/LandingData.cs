using System;
using System.Collections.Generic;
using System.Data;
using System.IO;
using System.Web;
using System.Web.UI;

namespace NihonCloud
{
    // A character as the landing page needs it
    public class LandingChar
    {
        public string Symbol;
        public string Type;      // Hiragana, Katakana or Kanji
        public string Reading;   // the sound in romaji (kanji: its main reading)
        public string Meaning;   // kanji only; null for kana
        public string Speak;     // what the browser voice says: the kana itself, or a kanji's first reading
        public int Strokes;
    }

    public class LandingLevel
    {
        public string Name;
        public int Count;        // characters in this level, counted in the database
    }

    public class LandingExample
    {
        public string Word;
        public string Reading;
        public string Meaning;
        public string AudioUrl;  // only set when the recording file really exists on this site
    }

    // Everything the landing page shows that comes from the database. Counts are int? on purpose:
    // null means "could not be read", and the page leaves that part out instead of guessing a number.
    public class LandingData
    {
        public int? CharacterCount;
        public int? LevelCount;
        public int? ExampleCount;
        public int? AudioExampleCount;      // example words that have a recording listed in the database
        public int LockedCount;             // characters that are not in the guest preview

        public List<LandingLevel> Levels = new List<LandingLevel>();
        public List<LandingChar> Preview = new List<LandingChar>();

        public LandingChar HeroKana;        // the three characters the hero draws in a loop
        public LandingChar HeroKatakana;
        public LandingChar HeroKanji;
        public LandingChar DemoKanji;       // used by the "see and hear" demo and the flashcard
        public LandingExample DemoExample;

        private const string CacheKey = "NihonCloud.LandingData";

        // The same for every visitor and rarely changes, so it is kept for two minutes instead of
        // asking the database about every character on every page view.
        public static LandingData Load(Page page)
        {
            LandingData cached = HttpRuntime.Cache[CacheKey] as LandingData;
            if (cached != null) return cached;

            var data = new LandingData();
            data.Fill(page);
            HttpRuntime.Cache.Insert(CacheKey, data, null, DateTime.UtcNow.AddMinutes(2),
                                     System.Web.Caching.Cache.NoSlidingExpiration);
            return data;
        }

        private const string CharacterColumns =
            "c.CharType, c.Symbol, c.Romaji, c.Meaning, c.Kunyomi, c.Onyomi, c.StrokeCount";

        private void Fill(Page page)
        {
            // Each part is read on its own: if one query fails (a missing column, say), only that
            // part of the page disappears, and the reason is written to the trace output.
            Try("counts", delegate
            {
                DataRow r = Db.Query(@"SELECT (SELECT COUNT(*) FROM Characters) AS Chars,
                                              (SELECT COUNT(*) FROM Levels) AS LevelCount").Rows[0];
                CharacterCount = Convert.ToInt32(r["Chars"]);
                LevelCount = Convert.ToInt32(r["LevelCount"]);
            });

            Try("example words", delegate
            {
                ExampleCount = Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM CharacterExamples"));
            });

            Try("example audio", delegate
            {
                AudioExampleCount = Convert.ToInt32(Db.Scalar(
                    "SELECT COUNT(*) FROM CharacterExamples WHERE AudioPath IS NOT NULL AND LTRIM(RTRIM(AudioPath)) <> ''"));
            });

            Try("levels", delegate
            {
                foreach (DataRow r in Db.Query(@"
                    SELECT l.LevelName, COUNT(c.CharacterID) AS Cnt
                    FROM Levels l LEFT JOIN Characters c ON c.LevelID = l.LevelID
                    GROUP BY l.LevelID, l.LevelName, l.SortOrder
                    ORDER BY l.SortOrder").Rows)
                {
                    Levels.Add(new LandingLevel { Name = Convert.ToString(r["LevelName"]), Count = Convert.ToInt32(r["Cnt"]) });
                }
            });

            Try("preview characters", delegate
            {
                foreach (DataRow r in Db.Query(@"
                    SELECT " + CharacterColumns + @"
                    FROM Characters c JOIN Levels l ON l.LevelID = c.LevelID
                    WHERE c.IsPreview = 1
                    ORDER BY l.SortOrder, c.SortOrder").Rows)
                {
                    Preview.Add(ToChar(r));
                }
                LockedCount = Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Characters WHERE IsPreview = 0"));
            });

            // Hero characters: a preview hiragana and kanji that are quick to draw (a few strokes),
            // and the first katakana. The preview set only has hiragana and kanji, so the katakana is read separately.
            HeroKana = Preview.Find(c => c.Type == "Hiragana" && c.Strokes >= 2 && c.Strokes <= 4)
                       ?? Preview.Find(c => c.Type == "Hiragana");
            // a kanji with a few strokes so the drawing is worth watching; otherwise the one with the most strokes
            HeroKanji = Preview.Find(c => c.Type == "Kanji" && c.Strokes >= 3 && c.Strokes <= 6);
            if (HeroKanji == null)
            {
                foreach (LandingChar c in Preview)
                    if (c.Type == "Kanji" && (HeroKanji == null || c.Strokes > HeroKanji.Strokes)) HeroKanji = c;
            }

            Try("hero katakana", delegate
            {
                DataTable t = Db.Query(@"
                    SELECT TOP 1 " + CharacterColumns + @"
                    FROM Characters c
                    WHERE c.CharType = 'Katakana'
                    ORDER BY CASE WHEN c.StrokeCount BETWEEN 2 AND 4 THEN 0 ELSE 1 END, c.SortOrder");
                if (t.Rows.Count > 0) HeroKatakana = ToChar(t.Rows[0]);
            });

            // Demo kanji: a preview kanji that has an example word, preferring one with a recording
            Try("demo kanji", delegate
            {
                DataTable t = Db.Query(@"
                    SELECT TOP 1 " + CharacterColumns + @", e.Word, e.Reading AS ExReading, e.Meaning AS ExMeaning, e.AudioPath
                    FROM Characters c
                    JOIN CharacterExamples e ON e.CharacterID = c.CharacterID
                    WHERE c.IsPreview = 1 AND c.CharType = 'Kanji'
                    ORDER BY CASE WHEN e.AudioPath IS NOT NULL AND LTRIM(RTRIM(e.AudioPath)) <> '' THEN 0 ELSE 1 END,
                             CASE WHEN c.StrokeCount BETWEEN 3 AND 8 THEN 0 ELSE 1 END,
                             c.SortOrder, e.SortOrder");
                if (t.Rows.Count == 0) return;

                DataRow r = t.Rows[0];
                DemoKanji = ToChar(r);
                DemoExample = new LandingExample
                {
                    Word = Convert.ToString(r["Word"]),
                    Reading = r["ExReading"] == DBNull.Value ? null : Convert.ToString(r["ExReading"]),
                    Meaning = Convert.ToString(r["ExMeaning"]),
                    AudioUrl = ResolveAudio(page, r["AudioPath"] == DBNull.Value ? null : Convert.ToString(r["AudioPath"]))
                };
            });

            // No example words at all: still demo a preview kanji (without an example word)
            if (DemoKanji == null) DemoKanji = Preview.Find(c => c.Type == "Kanji");

            // "With native audio" is only claimed when recordings are really on this copy of the site.
            // The database may list files that were left out of the project, so look for a few of them.
            if (AudioExampleCount.HasValue && AudioExampleCount.Value > 0)
            {
                bool anyOnDisk = false;
                Try("audio files", delegate
                {
                    foreach (DataRow r in Db.Query(
                        "SELECT TOP 5 AudioPath FROM CharacterExamples WHERE AudioPath IS NOT NULL AND LTRIM(RTRIM(AudioPath)) <> ''").Rows)
                    {
                        if (ResolveAudio(page, Convert.ToString(r["AudioPath"])) != null) { anyOnDisk = true; break; }
                    }
                });
                if (!anyOnDisk) AudioExampleCount = null;
            }
        }

        private static void Try(string what, Action read)
        {
            try { read(); }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceWarning("Landing page: could not read " + what + ": " + ex.Message);
            }
        }

        private static LandingChar ToChar(DataRow r)
        {
            string type = Convert.ToString(r["CharType"]);
            string symbol = Convert.ToString(r["Symbol"]);

            // What the browser voice says: kana say themselves, a kanji says its first kun'yomi (else on'yomi)
            string speak = symbol;
            if (type == "Kanji")
            {
                string readings = r["Kunyomi"] != DBNull.Value ? Convert.ToString(r["Kunyomi"]) : Convert.ToString(r["Onyomi"]);
                if (!string.IsNullOrWhiteSpace(readings))
                {
                    string first = readings.Split(new[] { '、' })[0].Trim().Replace(".", "").Replace("-", "").Replace("・", "");
                    if (first.Length > 0) speak = first;
                }
            }

            return new LandingChar
            {
                Symbol = symbol,
                Type = type,
                Reading = Convert.ToString(r["Romaji"]),
                Meaning = r["Meaning"] == DBNull.Value ? null : Convert.ToString(r["Meaning"]),
                Speak = speak,
                Strokes = r["StrokeCount"] == DBNull.Value ? 0 : Convert.ToInt32(r["StrokeCount"])
            };
        }

        // A recording is only offered when the file is really there. The database may list audio files
        // that were left out of a copy of the project, and a dead play button looks broken.
        private static string ResolveAudio(Page page, string path)
        {
            if (string.IsNullOrWhiteSpace(path)) return null;
            path = path.Trim();

            if (path.StartsWith("http://", StringComparison.OrdinalIgnoreCase) ||
                path.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
                return path;

            string appPath = path.StartsWith("~/") ? path : "~/" + path.TrimStart('/');
            try
            {
                if (!File.Exists(page.Server.MapPath(appPath))) return null;
            }
            catch (Exception)
            {
                return null;
            }
            return page.ResolveUrl(appPath);
        }
    }
}
