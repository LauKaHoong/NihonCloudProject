<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Pager.ascx.cs" Inherits="NihonCloud.Controls.Pager" %>
<%-- Previous / Page x of y / Next, as Bootstrap pagination items. The page around it supplies the <ul class="pagination">. --%>
<asp:PlaceHolder ID="phPager" runat="server" Visible="false">
    <asp:PlaceHolder ID="phPrevious" runat="server">
        <li class="page-item"><asp:HyperLink ID="lnkPrevious" runat="server" CssClass="page-link">Previous</asp:HyperLink></li>
    </asp:PlaceHolder>
    <asp:PlaceHolder ID="phNoPrevious" runat="server">
        <li class="page-item disabled"><span class="page-link">Previous</span></li>
    </asp:PlaceHolder>
    <li class="page-item disabled"><span class="page-link">Page <asp:Literal ID="litPage" runat="server" /> of <asp:Literal ID="litPages" runat="server" /></span></li>
    <asp:PlaceHolder ID="phNext" runat="server">
        <li class="page-item"><asp:HyperLink ID="lnkNext" runat="server" CssClass="page-link">Next</asp:HyperLink></li>
    </asp:PlaceHolder>
    <asp:PlaceHolder ID="phNoNext" runat="server">
        <li class="page-item disabled"><span class="page-link">Next</span></li>
    </asp:PlaceHolder>
</asp:PlaceHolder>
