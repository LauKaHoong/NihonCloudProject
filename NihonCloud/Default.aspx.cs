using System;
using System.Collections.Generic;
using System.Text;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;

namespace NihonCloud
{
    // Landing page. Everything with a number or a character in it is read from the database (LandingData);
    // the page never invents a figure. Parts whose data is missing are simply left out.
    public partial class _Default : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            bool loggedIn = CurrentUser.IsLoggedIn;
            divHeroGuest.Visible = !loggedIn;
            divHeroMember.Visible = loggedIn;
            divCloseGuest.Visible = !loggedIn;
            divCloseMember.Visible = loggedIn;

            LandingData d = LandingData.Load();

            BuildHero(d);
            BuildSeeAndHear(d);
            BuildFlashcard(d);
            BuildPath(d);
            BuildTiles(d);
            BuildStats(d);
            BuildScriptData(d);
        }

        // ---------- hero supporting text ----------

        private void BuildHero(LandingData d)
        {
            if (d.CharacterCount.HasValue && d.LevelCount.HasValue && d.CharacterCount.Value > 0)
                litHeroSub.Text = $"Free to start. {d.CharacterCount.Value:N0} characters across {d.LevelCount.Value} levels, " +
                                  "with animated stroke order, real pronunciation, writing practice and quizzes that track what you know.";
            else
                litHeroSub.Text = "Free to start, with animated stroke order, real pronunciation, writing practice and quizzes that track what you know.";
        }

        // ---------- 4a See and hear ----------

        private void BuildSeeAndHear(LandingData d)
        {
            if (d.DemoKanji == null) { bandHear.Visible = false; return; }

            bool hasRecording = d.DemoExample != null && d.DemoExample.AudioUrl != null;
            litHearText.Text = hasRecording
                ? "Watch the strokes appear in the right order, then listen to a native speaker say an example word. Every kanji comes with its readings and words you’ll actually use."
                : "Watch the strokes appear in the right order, then hear how each character sounds. Every kanji comes with its readings and words you’ll actually use.";

            litHearSymbol.Text = HttpUtility.HtmlEncode(d.DemoKanji.Symbol);
            litHearMeaning.Text = HttpUtility.HtmlEncode(d.DemoKanji.Meaning ?? d.DemoKanji.Reading);
            if (d.DemoExample != null)
            {
                litHearWord.Text = d.DemoExample.Word;
                litHearReading.Text = d.DemoExample.Reading;
                phHearReading.Visible = !string.IsNullOrEmpty(d.DemoExample.Reading);
            }
        }

        // ---------- 4c Flashcard ----------

        private void BuildFlashcard(LandingData d)
        {
            if (d.DemoKanji == null) { bandCards.Visible = false; return; }

            litFlashSymbol.Text = HttpUtility.HtmlEncode(d.DemoKanji.Symbol);
            litFlashMeaning.Text = HttpUtility.HtmlEncode(d.DemoKanji.Meaning ?? d.DemoKanji.Reading);
            litFlashReading.Text = HttpUtility.HtmlEncode(d.DemoKanji.Reading);
            if (d.DemoExample != null)
                litFlashWord.Text = HttpUtility.HtmlEncode(d.DemoExample.Word + " · " + d.DemoExample.Meaning);
        }

        // ---------- 4b Level path: a winding road drawn from the Levels table ----------

        // Read by the path's <div> and <svg> in the page
        protected const int PathWidth = 320;
        protected int PathHeight;
        protected string RoadPath;

        private void BuildPath(LandingData d)
        {
            if (d.Levels.Count == 0) { bandLevels.Visible = false; return; }

            const int step = 108, top = 44, amplitude = 78;
            int n = d.Levels.Count;
            PathHeight = top * 2 + step * (n - 1) + 40;

            var xs = new int[n];
            var ys = new int[n];
            for (int i = 0; i < n; i++)
            {
                xs[i] = PathWidth / 2 + (int)Math.Round(amplitude * Math.Sin(i * 1.05));
                ys[i] = top + i * step;
            }

            // The road: a smooth S-curve between neighbouring nodes
            var road = new StringBuilder();
            for (int i = 0; i < n - 1; i++)
                road.Append($"M{xs[i]} {ys[i]} C{xs[i]} {ys[i] + step / 2}, {xs[i + 1]} {ys[i + 1] - step / 2}, {xs[i + 1]} {ys[i + 1]} ");
            RoadPath = road.ToString();

            // One numbered stop per level, placed on the road
            var nodes = new List<object>();
            for (int i = 0; i < n; i++)
            {
                nodes.Add(new
                {
                    Number = i + 1,
                    Name = d.Levels[i].Name,
                    Count = d.Levels[i].Count.ToString("N0"),
                    Left = (xs[i] * 100.0 / PathWidth).ToString("0.##", System.Globalization.CultureInfo.InvariantCulture),
                    Top = ys[i]
                });
            }
            rptPath.DataSource = nodes;
            rptPath.DataBind();
        }

        // ---------- 5 Preview strip ----------

        private void BuildTiles(LandingData d)
        {
            // The first few open tiles: a few kana, then a few kanji (all from the IsPreview set)
            List<LandingChar> kana = d.Preview.FindAll(c => c.Type != "Kanji");
            List<LandingChar> kanji = d.Preview.FindAll(c => c.Type == "Kanji");
            var open = new List<LandingChar>();
            open.AddRange(kana.GetRange(0, Math.Min(3, kana.Count)));
            open.AddRange(kanji.GetRange(0, Math.Min(3, kanji.Count)));

            var tiles = new List<object>();
            foreach (LandingChar c in open)
                tiles.Add(new { c.Symbol, Hint = c.Type == "Kanji" ? (c.Meaning ?? c.Reading) : c.Reading });
            rptTiles.DataSource = tiles;
            rptTiles.DataBind();

            // Every level is open from the start, so the button counts every character
            litRegisterLabel.Text = d.CharacterCount.HasValue && d.CharacterCount.Value > 0
                ? "Register free to learn all " + d.CharacterCount.Value.ToString("N0") + " characters"
                : "Register free";
        }

        // ---------- 6 Stats ----------

        private void BuildStats(LandingData d)
        {
            var items = new List<object>();
            if (d.CharacterCount.HasValue && d.CharacterCount.Value > 0) items.Add(Stat(d.CharacterCount.Value, "characters to learn"));
            if (d.LevelCount.HasValue && d.LevelCount.Value > 0) items.Add(Stat(d.LevelCount.Value, "levels, from hiragana to kanji"));
            if (d.ExampleCount.HasValue && d.ExampleCount.Value > 0) items.Add(Stat(d.ExampleCount.Value, "example words"));
            // Only claimed when the database really has recordings
            if (d.AudioExampleCount.HasValue && d.AudioExampleCount.Value > 0) items.Add(Stat(d.AudioExampleCount.Value, "with native audio"));

            if (items.Count == 0) { secStats.Visible = false; return; }
            rptStats.DataSource = items;
            rptStats.DataBind();
        }

        private static object Stat(int value, string label)
        {
            return new { Value = value, Shown = value.ToString("N0"), Label = label };
        }

        // ---------- data for landing.js ----------

        private void BuildScriptData(LandingData d)
        {
            var hero = new List<object>();
            foreach (LandingChar c in new[] { d.HeroKana, d.HeroKatakana, d.HeroKanji })
                if (c != null) hero.Add(Describe(c));

            var tryChars = new List<object>();
            foreach (LandingChar c in d.Preview)
                if (c.Type == "Hiragana" && tryChars.Count < 6) tryChars.Add(Describe(c));
            if (tryChars.Count == 0 && d.HeroKana != null) tryChars.Add(Describe(d.HeroKana));

            object demo = null;
            if (d.DemoKanji != null)
                demo = new
                {
                    symbol = d.DemoKanji.Symbol,
                    speak = d.DemoKanji.Speak,
                    audioUrl = d.DemoExample != null ? d.DemoExample.AudioUrl : null,
                    word = d.DemoExample != null ? d.DemoExample.Word : null
                };

            string json = new JavaScriptSerializer().Serialize(new { hero = hero, tryChars = tryChars, demo = demo });
            // Safe inside a <script> block: no "</script>" or "<!--" can be formed
            json = json.Replace("<", "\\u003c").Replace(">", "\\u003e").Replace("&", "\\u0026");
            litData.Text = "<script id=\"lp-data\" type=\"application/json\">" + json + "</script>";
        }

        private static object Describe(LandingChar c)
        {
            return new { symbol = c.Symbol, type = c.Type, reading = c.Reading, meaning = c.Meaning, speak = c.Speak };
        }
    }
}