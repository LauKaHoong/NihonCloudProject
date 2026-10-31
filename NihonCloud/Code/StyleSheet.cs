using System.IO;
using System.Web;
using System.Web.Hosting;

namespace NihonCloud
{
    // The address of one of the site's stylesheets, for a <link> tag. ?v= changes whenever the file is saved,
    // so browsers never keep showing an old copy.
    public static class StyleSheet
    {
        public static string Url(string path)
        {
            return VirtualPathUtility.ToAbsolute(path) + "?v=" + File.GetLastWriteTimeUtc(HostingEnvironment.MapPath(path)).Ticks;
        }
    }
}
