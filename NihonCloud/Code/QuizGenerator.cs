using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;

namespace NihonCloud
{
    // Builds one quiz attempt (M5). The correct answers are written to QuizAttemptQuestions
    // and stay on the server; the page never sends them to the browser before submission (N5).
    // The caller must check LevelAccess.IsLevelUnlocked first.
    public static class QuizGenerator
    {
        private static readonly Random Rng = new Random();
        private static readonly object RngLock = new object();

        private static int Next(int max) { lock (RngLock) return Rng.Next(max); }
        private static double NextDouble() { lock (RngLock) return Rng.NextDouble(); }

        private static void Shuffle<T>(IList<T> list)
        {
            for (int i = list.Count - 1; i > 0; i--)
            {
                int j = Next(i + 1);
                T temp = list[i]; list[i] = list[j]; list[j] = temp;
            }
        }

        private class Question
        {
            public string Text;
            public int? CharacterId;   // null for a custom question that isn't about one character
            public int? TypeId;        // a generated question's type ...
            public int? CustomId;      // ... or the admin's QuizQuestions row
            public string[] Options;   // 4 options, already shuffled
            public char Correct;       // 'A'..'D'
        }

        // Returns the new AttemptID, or 0 if no questions could be made
        // (for example Mistakes mode when the member has no wrong answers yet).
        public static int Create(int userId, int levelId, string mode)
        {
            if (mode != "Mistakes") mode = "Level";

            int questionCount = Convert.ToInt32(
                Db.Scalar("SELECT QuestionCount FROM Levels WHERE LevelID = @id", Db.P("@id", levelId)));
            if (questionCount <= 0) return 0;

            DataTable characters = Db.Query(@"
                SELECT c.CharacterID, c.CharType, c.Symbol, c.Romaji, c.Meaning, c.Kunyomi, c.Onyomi,
                       ISNULL(m.QuizSeen, 0) AS QuizSeen, m.LastQuizCorrect, ISNULL(m.Strength, 0) AS Strength
                FROM Characters c
                LEFT JOIN CharacterMastery m ON m.CharacterID = c.CharacterID AND m.UserID = @userId
                WHERE c.LevelID = @levelId",
                Db.P("@userId", userId), Db.P("@levelId", levelId));

            DataTable types = Db.Query(
                "SELECT TypeID, PromptTemplate, PromptField, AnswerField, AppliesTo FROM QuizQuestionTypes WHERE IsEnabled = 1");

            // First example word of each character in this level (for the "example word" question type)
            var examples = new Dictionary<int, DataRow>();
            DataTable exampleRows = Db.Query(@"
                SELECT e.CharacterID, e.Word, e.Meaning
                FROM CharacterExamples e JOIN Characters c ON c.CharacterID = e.CharacterID
                WHERE c.LevelID = @levelId
                ORDER BY e.CharacterID, e.SortOrder", Db.P("@levelId", levelId));
            foreach (DataRow ex in exampleRows.Rows)
            {
                int id = (int)ex["CharacterID"];
                if (!examples.ContainsKey(id)) examples[id] = ex;
            }

            // Which characters may be asked, and how likely each is:
            // Strength-based adaptive learning: weight inversely proportional to mastery (Strength 0-5).
            // Characters with lower strength, or recent mistakes, get higher weights to focus on weak areas.
            // Fully mastered (strength 5) have much lower weight.
            var pool = new List<KeyValuePair<DataRow, double>>();
            foreach (DataRow row in characters.Rows)
            {
                bool wrong = row["LastQuizCorrect"] != DBNull.Value && !(bool)row["LastQuizCorrect"];
                bool unseen = (int)row["QuizSeen"] == 0;
                int strength = (int)row["Strength"];

                if (mode == "Mistakes" && !wrong) continue;

                // Calculate weight based on strength and recent performance
                // Strength ranges from 0 (new) to 5 (mastered)
                double weight;
                if (mode == "Mistakes")
                {
                    // Mistakes mode: boost wrong answers, consider strength
                    weight = 5.0 + (5.0 - strength);  // Range: 5.0 to 10.0
                }
                else
                {
                    // Normal mode: adaptive learning based on strength
                    if (wrong)
                    {
                        // Recent mistake: high priority (base 4.0 + strength penalty)
                        weight = 4.0 + (5.0 - strength) * 0.5;  // Range: 2.5 to 6.5
                    }
                    else if (unseen)
                    {
                        // Never seen: medium priority (base 3.0 + strength penalty)
                        weight = 3.0 + (5.0 - strength) * 0.3;  // Range: 1.5 to 4.5
                    }
                    else
                    {
                        // Seen before: base weight with strength degradation
                        // Fully mastered (strength 5) has very low weight (0.1)
                        // Newer (strength 0) has weight 1.0
                        weight = 1.0 - (strength * 0.18);  // Range: 0.1 to 1.0
                    }
                }

                if (weight > 0)
                {
                    pool.Add(new KeyValuePair<DataRow, double>(row, weight));
                }
            }

            // Up to a third of the quiz comes from the admin's custom questions for this level.
            // Mistakes mode only takes the ones about a character the member got wrong.
            var questions = CustomQuestions(levelId, questionCount / 3,
                mode == "Mistakes" ? new HashSet<int>(pool.Select(p => (int)p.Key["CharacterID"])) : null);

            // A character a custom question is about isn't asked again
            pool.RemoveAll(p => questions.Any(q => q.CharacterId == (int)p.Key["CharacterID"]));

            // Draw characters one at a time by weight, without repeating, until we have enough questions
            while (pool.Count > 0 && questions.Count < questionCount)
            {
                double pick = NextDouble() * pool.Sum(p => p.Value);
                int index = 0;
                for (; index < pool.Count - 1; index++)
                {
                    pick -= pool[index].Value;
                    if (pick < 0) break;
                }
                DataRow chosen = pool[index].Key;
                pool.RemoveAt(index);

                Question q = BuildQuestion(chosen, types, characters, examples);
                if (q != null) questions.Add(q);
            }
            if (questions.Count == 0) return 0;
            Shuffle(questions);   // custom questions mixed in, not all at the start

            // Save the attempt and its questions (status InProgress until it is submitted)
            int attemptId = Convert.ToInt32(Db.Scalar(@"
                INSERT INTO QuizAttempts (UserID, LevelID, Mode, Status, TotalQuestions, StartedAt)
                VALUES (@userId, @levelId, @mode, 'InProgress', @total, SYSDATETIME());
                SELECT CAST(SCOPE_IDENTITY() AS INT);",
                Db.P("@userId", userId), Db.P("@levelId", levelId), Db.P("@mode", mode),
                Db.P("@total", questions.Count)));

            for (int i = 0; i < questions.Count; i++)
            {
                Question q = questions[i];
                Db.Execute(@"
                    INSERT INTO QuizAttemptQuestions
                        (AttemptID, QuestionNo, CharacterID, QuestionTypeID, CustomQuestionID, Prompt, OptionA, OptionB, OptionC, OptionD, CorrectOption)
                    VALUES (@attemptId, @no, @characterId, @typeId, @customId, @prompt, @a, @b, @c, @d, @correct)",
                    Db.P("@attemptId", attemptId), Db.P("@no", i + 1), Db.P("@characterId", q.CharacterId),
                    Db.P("@typeId", q.TypeId), Db.P("@customId", q.CustomId), Db.P("@prompt", q.Text),
                    Db.P("@a", q.Options[0]), Db.P("@b", q.Options[1]), Db.P("@c", q.Options[2]), Db.P("@d", q.Options[3]),
                    Db.P("@correct", q.Correct.ToString()));
            }
            return attemptId;
        }

        // Up to max random enabled custom questions for this level (written on Admin/Questions).
        // onlyCharacters: if set, only questions about one of these characters.
        // The admin's option order is kept, since an option may refer to another ("both A and B").
        private static List<Question> CustomQuestions(int levelId, int max, HashSet<int> onlyCharacters)
        {
            var picked = new List<Question>();
            if (max <= 0) return picked;

            DataTable rows = Db.Query(@"
                SELECT QuestionID, CharacterID, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption
                FROM QuizQuestions
                WHERE LevelID = @levelId AND IsEnabled = 1", Db.P("@levelId", levelId));

            var candidates = rows.Rows.Cast<DataRow>()
                .Where(r => onlyCharacters == null
                            || (r["CharacterID"] != DBNull.Value && onlyCharacters.Contains((int)r["CharacterID"])))
                .ToList();
            Shuffle(candidates);

            foreach (DataRow r in candidates)
            {
                int? characterId = r["CharacterID"] == DBNull.Value ? (int?)null : (int)r["CharacterID"];
                // One question per character: skip a second custom question about the same one
                if (characterId != null && picked.Any(q => q.CharacterId == characterId)) continue;

                picked.Add(new Question
                {
                    Text = (string)r["QuestionText"],
                    CharacterId = characterId,
                    CustomId = (int)r["QuestionID"],
                    Options = new[] { (string)r["OptionA"], (string)r["OptionB"], (string)r["OptionC"], (string)r["OptionD"] },
                    Correct = ((string)r["CorrectOption"])[0]
                });
                if (picked.Count == max) break;
            }
            return picked;
        }

        // One question for one character, using a random enabled question type that fits it.
        // Returns null if no type works (missing data, or fewer than 3 different wrong options).
        private static Question BuildQuestion(DataRow row, DataTable types, DataTable characters, Dictionary<int, DataRow> examples)
        {
            bool isKana = (string)row["CharType"] != "Kanji";
            var usable = types.Rows.Cast<DataRow>()
                              .Where(t => ((string)t["AppliesTo"] == "Kana") == isKana).ToList();
            Shuffle(usable);

            foreach (DataRow type in usable)
            {
                string promptField = (string)type["PromptField"];
                string answerField = (string)type["AnswerField"];
                string promptValue = Field(row, promptField, examples);
                string answer = Field(row, answerField, examples);
                if (string.IsNullOrWhiteSpace(promptValue) || string.IsNullOrWhiteSpace(answer)) continue;

                // Wrong options come from the same level. Skip any that would also be a correct
                // answer (same prompt value, e.g. two kanji with the same meaning).
                var wrong = new List<string>();
                foreach (DataRow other in characters.Rows)
                {
                    if (other == row) continue;
                    string value = Field(other, answerField, examples);
                    if (string.IsNullOrWhiteSpace(value) || value == answer) continue;
                    if (Field(other, promptField, examples) == promptValue) continue;
                    if (!wrong.Contains(value)) wrong.Add(value);
                }
                if (wrong.Count < 3) continue;

                Shuffle(wrong);
                var options = new List<string> { answer, wrong[0], wrong[1], wrong[2] };
                Shuffle(options);

                return new Question
                {
                    Text = ((string)type["PromptTemplate"]).Replace("{prompt}", promptValue),
                    CharacterId = (int)row["CharacterID"],
                    TypeId = (int)type["TypeID"],
                    Options = options.ToArray(),
                    Correct = "ABCD"[options.IndexOf(answer)]
                };
            }
            return null;
        }

        // Reads a named field. ExampleWord / ExampleMeaning come from CharacterExamples;
        // anything else must be a column of the loaded Characters row (an unknown name gives null).
        private static string Field(DataRow row, string field, Dictionary<int, DataRow> examples)
        {
            if (field == "ExampleWord" || field == "ExampleMeaning")
            {
                DataRow ex;
                if (!examples.TryGetValue((int)row["CharacterID"], out ex)) return null;
                return (string)ex[field == "ExampleWord" ? "Word" : "Meaning"];
            }
            if (!row.Table.Columns.Contains(field)) return null;
            object value = row[field];
            return value == DBNull.Value ? null : Convert.ToString(value).Trim();
        }
    }
}