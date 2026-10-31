using System;
using System.Web;
using System.Web.Optimization;
using System.Web.Routing;

namespace NihonCloud
{
    public class Global : HttpApplication
    {
        void Application_Start(object sender, EventArgs e)
        {
            DatabaseSetup.EnsureCreated();   // first run on a new machine: creates and fills the database
            RouteConfig.RegisterRoutes(RouteTable.Routes);
            BundleConfig.RegisterBundles(BundleTable.Bundles);
        }
    }
}