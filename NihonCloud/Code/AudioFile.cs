using System;
using System.IO;
using System.Web;
using System.Web.Hosting;

namespace NihonCloud
{
    // Turns a recording path from the database (for example /media/audio/1_06_a.mp3) into a web address,
    // but only when the file is really on this copy of the site. Otherwise it returns null,
    // so a page never shows a play button that does nothing.
    public static class AudioFile
    {
        public static string UrlOrNull(object value)
        {
            string path = value == null || value == DBNull.Value ? null : Convert.ToString(value);
            if (string.IsNullOrWhiteSpace(path)) return null;
            path = path.Trim();

            if (path.StartsWith("http://", StringComparison.OrdinalIgnoreCase) ||
                path.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
                return path;

            string appPath = path.StartsWith("~/") ? path : "~/" + path.TrimStart('/');
            try
            {
                if (!File.Exists(HostingEnvironment.MapPath(appPath))) return null;
                return VirtualPathUtility.ToAbsolute(appPath);
            }
            catch (Exception)
            {
                return null;
            }
        }
    }
}