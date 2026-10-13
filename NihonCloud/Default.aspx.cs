using System;
using System.Collections.Generic;
using System.Text;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;

namespace NihonCloud
{
    // G1 landing page. Everything with a number or a character in it is read from the database (LandingData);
    // the page never invents a figure. Parts whose data is missing are simply left out.
    public partial class _Default : Page
    {
        // How many nodes of the level path look "open". Only decoration: a new member really starts with Hiragana only.
        private const int OpenPathNodes = 2;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            bool loggedIn = CurrentUser.IsLoggedIn;
            divHeroGuest.Visible = !loggedIn;
            divHeroMember.Visible = loggedIn;
            divCloseGuest.Visible = !loggedIn;
            divCloseMember.Visible = loggedIn;

            LandingData d = LandingData.Load(this);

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
                litHeroSub.Text = $"Start free. {d.CharacterCount.Value:N0} characters across {d.LevelCount.Value} levels, " +
                                  "with animated stroke order, real pronunciation, writing practice and quizzes that keep track of what you know.";
            else
                litHeroSub.Text = "Start free. Animated stroke order, real pronunciation, writing practice and quizzes that keep track of what you know.";
        }

        // ---------- 4a See and hear ----------

        private void BuildSeeAndHear(LandingData d)
        {
            if (d.DemoKanji == null) { bandHear.Visible = false; return; }

            bool hasRecording = d.DemoExample != null && d.DemoExample.AudioUrl != null;
            litHearText.Text = hasRecording
                ? "Watch the strokes appear in the right order, then listen to a native speaker say an example word. Every kanji comes with readings and words you will actually meet."
                : "Watch the strokes appear in the right order, then hear how each character sounds. Every kanji comes with readings and words you will actually meet.";

            litHearSymbol.Text = HttpUtility.HtmlEncode(d.DemoKanji.Symbol);
            litHearMeaning.Text = HttpUtility.HtmlEncode(d.DemoKanji.Meaning ?? d.DemoKanji.Reading);
            if (d.DemoExample != null)
                litHearWord.Text = HttpUtility.HtmlEncode(d.DemoExample.Word) +
                                   (string.IsNullOrEmpty(d.DemoExample.Reading) ? "" : " <span class=\"lp-hear-reading\">" + HttpUtility.HtmlEncode(d.DemoExample.Reading) + "</span>");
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

        private void BuildPath(LandingData d)
        {
            if (d.Levels.Count == 0) { bandLevels.Visible = false; return; }

            const int width = 320, step = 108, top = 44, amplitude = 78, radius = 30;
            int n = d.Levels.Count;
            int height = top * 2 + step * (n - 1) + 40;

            var xs = new int[n];
            var ys = new int[n];
            for (int i = 0; i < n; i++)
            {
                xs[i] = width / 2 + (int)Math.Round(amplitude * Math.Sin(i * 1.05));
                ys[i] = top + i * step;
            }

            // The road: a smooth S-curve between neighbouring nodes; solid where it is open, dashed where it is locked
            var open = new StringBuilder();
            var locked = new StringBuilder();
            for (int i = 0; i < n - 1; i++)
            {
                string segment = $"M{xs[i]} {ys[i]} C{xs[i]} {ys[i] + step / 2}, {xs[i + 1]} {ys[i + 1] - step / 2}, {xs[i + 1]} {ys[i + 1]} ";
                if (i + 1 < OpenPathNodes) open.Append(segment); else locked.Append(segment);
            }

            var html = new StringBuilder();
            html.Append("<div class=\"lp-panel lp-path\" style=\"height:" + height + "px\" role=\"list\" aria-label=\"The levels, in order\">");
            html.Append("<svg class=\"lp-path-road\" viewBox=\"0 0 " + width + " " + height + "\" aria-hidden=\"true\" focusable=\"false\">");
            html.Append("<path class=\"lp-road-locked\" d=\"" + locked + "\"/><path class=\"lp-road-open\" d=\"" + open + "\"/></svg>");

            for (int i = 0; i < n; i++)
            {
                bool isOpen = i < OpenPathNodes;
                LandingLevel level = d.Levels[i];
                html.Append("<div class=\"lp-node " + (isOpen ? "is-open" : "is-locked") + "\" role=\"listitem\" style=\"left:" +
                            (xs[i] * 100.0 / width).ToString("0.##", System.Globalization.CultureInfo.InvariantCulture) + "%;top:" + ys[i] + "px\">");
                html.Append("<span class=\"lp-node-dot\" aria-hidden=\"true\">");
                if (isOpen)
                    html.Append((i + 1).ToString());
                else
                    html.Append("<svg viewBox=\"0 0 24 24\" width=\"22\" height=\"22\" focusable=\"false\"><path d=\"M7 11V8a5 5 0 0 1 10 0v3\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\"/><rect x=\"5\" y=\"11\" width=\"14\" height=\"10\" rx=\"2.5\" fill=\"currentColor\"/></svg>");
                html.Append("</span>");
                html.Append("<span class=\"lp-node-label\"><strong>" + HttpUtility.HtmlEncode(level.Name) + "</strong>" +
                            "<small>" + level.Count.ToString("N0") + " characters" + (isOpen ? "" : " · locked") + "</small></span>");
                html.Append("</div>");
            }
            html.Append("</div>");
            litPath.Text = html.ToString();
        }

        // ---------- 5 Preview strip ----------

        private void BuildTiles(LandingData d)
        {
            var sb = new StringBuilder();
            sb.Append("<ul class=\"lp-tiles\">");

            // The first few open tiles: a few kana, then a few kanji (all from the IsPreview set)
            List<LandingChar> kana = d.Preview.FindAll(c => c.Type != "Kanji");
            List<LandingChar> kanji = d.Preview.FindAll(c => c.Type == "Kanji");
            var open = new List<LandingChar>();
            open.AddRange(kana.GetRange(0, Math.Min(3, kana.Count)));
            open.AddRange(kanji.GetRange(0, Math.Min(3, kanji.Count)));

            foreach (LandingChar c in open)
            {
                string url = ResolveUrl("~/Preview") + "?c=" + HttpUtility.UrlEncode(c.Symbol);
                string hint = c.Type == "Kanji" ? (c.Meaning ?? c.Reading) : c.Reading;
                sb.Append("<li><a class=\"lp-tile\" href=\"" + HttpUtility.HtmlAttributeEncode(url) + "\">" +
                          "<span class=\"lp-tile-sym\" lang=\"ja\">" + HttpUtility.HtmlEncode(c.Symbol) + "</span>" +
                          "<span class=\"lp-tile-hint\">" + HttpUtility.HtmlEncode(hint) + "</span></a></li>");
            }

            // The rest are shown as locked tiles. They deliberately do not show the character (G2: guests see only the preview set);
            // each carries the name of a level that still has locked content.
            string registerUrl = HttpUtility.HtmlAttributeEncode(ResolveUrl("~/Register"));
            for (int i = 1; i < d.Levels.Count && i <= 4; i++)
            {
                sb.Append("<li><a class=\"lp-tile is-locked\" href=\"" + registerUrl + "\">" +
                          LockIcon() +
                          "<span class=\"lp-tile-hint\">" + HttpUtility.HtmlEncode(d.Levels[i].Name) + "</span>" +
                          "<span class=\"visually-hidden\">Locked. Register to unlock.</span></a></li>");
            }

            if (d.LockedCount > 0)
            {
                sb.Append("<li><a class=\"lp-tile is-locked is-more\" href=\"" + registerUrl + "\">" +
                          "<span class=\"lp-tile-more\">+" + d.LockedCount.ToString("N0") + "</span>" +
                          "<span class=\"lp-tile-hint\">more. Register free</span></a></li>");
            }

            sb.Append("</ul>");
            litTiles.Text = sb.ToString();
        }

        private static string LockIcon()
        {
            return "<svg class=\"lp-lock\" viewBox=\"0 0 24 24\" width=\"26\" height=\"26\" aria-hidden=\"true\" focusable=\"false\">" +
                   "<path d=\"M7 11V8a5 5 0 0 1 10 0v3\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\"/>" +
                   "<rect x=\"5\" y=\"11\" width=\"14\" height=\"10\" rx=\"2.5\" fill=\"currentColor\"/></svg>";
        }

        // ---------- 6 Stats ----------

        private void BuildStats(LandingData d)
        {
            var items = new List<string>();
            if (d.CharacterCount.HasValue && d.CharacterCount.Value > 0) items.Add(Stat(d.CharacterCount.Value, "characters to learn"));
            if (d.LevelCount.HasValue && d.LevelCount.Value > 0) items.Add(Stat(d.LevelCount.Value, "levels, from hiragana to kanji"));
            if (d.ExampleCount.HasValue && d.ExampleCount.Value > 0) items.Add(Stat(d.ExampleCount.Value, "example words"));
            // Only claimed when the database really has recordings
            if (d.AudioExampleCount.HasValue && d.AudioExampleCount.Value > 0) items.Add(Stat(d.AudioExampleCount.Value, "with native audio"));

            if (items.Count == 0) { secStats.Visible = false; return; }
            litStats.Text = "<ul class=\"lp-stat-list\">" + string.Join("", items) + "</ul>";
        }

        private static string Stat(int value, string label)
        {
            return "<li class=\"lp-stat\"><span class=\"lp-stat-num\" data-count=\"" + value + "\">" + value.ToString("N0") +
                   "</span><span class=\"lp-stat-label\">" + HttpUtility.HtmlEncode(label) + "</span></li>";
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