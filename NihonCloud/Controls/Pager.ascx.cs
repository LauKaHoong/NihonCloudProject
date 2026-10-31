using System;
using System.Web.UI;

namespace NihonCloud.Controls
{
    // The pager under a list (Library, Forum, Admin Activity). Hidden until Show is called with more than one page.
    public partial class Pager : UserControl
    {
        // page: the page on screen; pages: how many there are; urlFor: the address of a given page
        public void Show(int page, int pages, Func<int, string> urlFor)
        {
            phPager.Visible = pages > 1;
            if (pages <= 1) return;

            phPrevious.Visible = page > 1;
            phNoPrevious.Visible = page <= 1;
            if (page > 1) lnkPrevious.NavigateUrl = urlFor(page - 1);

            phNext.Visible = page < pages;
            phNoNext.Visible = page >= pages;
            if (page < pages) lnkNext.NavigateUrl = urlFor(page + 1);

            litPage.Text = page.ToString();
            litPages.Text = pages.ToString();
        }
    }
}
