<%@ Page Title="My Wishlist - Travel Destination Guide" Language="C#" MasterPageFile="~/Site1.Master" AutoEventWireup="true" CodeBehind="Wishlist.aspx.cs" Inherits="TRAVEL_DESTINATION_GUIDE.Wishlist" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-banner {
            background: #142B4A;
            color: #ffffff;
            padding: 40px 20px;
            text-align: center;
        }

        .page-banner span {
            color: #D6AD60;
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 0.2em;
            text-transform: uppercase;
            display: block;
            margin-bottom: 8px;
        }

        .page-banner h1 {
            font-family: 'Playfair Display', serif;
            font-size: 36px;
            margin: 0 0 8px;
        }

        .page-banner p {
            color: #DDE5EA;
            font-size: 14px;
            margin: 0;
        }

        .wishlist-container {
            max-width: 1180px;
            margin: 0 auto;
            padding: 40px 24px 80px;
        }

        .wishlist-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(290px, 1fr));
            gap: 28px;
        }

        .wish-card {
            background: #ffffff;
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 8px 24px rgba(20, 43, 74, 0.10);
            border: 1px solid #E7E3DA;
            display: flex;
            flex-direction: column;
        }

        .wish-photo {
            position: relative;
            height: 200px;
            overflow: hidden;
        }

        .wish-photo img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .wish-cat {
            position: absolute;
            top: 12px;
            left: 12px;
            background: rgba(20, 43, 74, 0.92);
            color: #ffffff;
            font-size: 11px;
            font-weight: 700;
            padding: 5px 12px;
            border-radius: 999px;
        }

        .wish-body {
            padding: 18px;
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .wish-body h3 {
            font-family: 'Playfair Display', serif;
            font-size: 21px;
            color: #142B4A;
            margin: 0 0 8px;
        }

        .wish-meta {
            font-size: 13px;
            color: #64748B;
            margin-bottom: 16px;
        }

        .wish-actions {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }

        .btn-details {
            flex: 1;
            text-align: center;
            padding: 9px 12px;
            border-radius: 8px;
            background: #142B4A;
            color: #ffffff;
            text-decoration: none;
            font-size: 13px;
            font-weight: 600;
        }

        .btn-book {
            flex: 1;
            text-align: center;
            padding: 9px 12px;
            border-radius: 8px;
            background: #D6AD60;
            color: #142B4A;
            text-decoration: none;
            font-size: 13px;
            font-weight: 700;
        }

        .btn-remove {
            width: 100%;
            margin-top: 8px;
            padding: 8px;
            border: 1.5px solid #FCA5A5;
            background: #FEF2F2;
            color: #DC2626;
            border-radius: 8px;
            font-size: 12.5px;
            font-weight: 600;
            cursor: pointer;
        }

        .btn-remove:hover {
            background: #DC2626;
            color: #ffffff;
        }

        .empty-state {
            text-align: center;
            background: #ffffff;
            padding: 60px 24px;
            border-radius: 16px;
            border: 1.5px dashed #CBD5E1;
        }

        .empty-state h3 {
            font-family: 'Playfair Display', serif;
            font-size: 24px;
            color: #142B4A;
            margin-bottom: 10px;
        }

        .empty-state a {
            display: inline-block;
            margin-top: 14px;
            padding: 11px 22px;
            background: #142B4A;
            color: #ffffff;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <div class="page-banner">
        <span>Saved Destinations</span>
        <h1>My Wishlist &#9829;</h1>
        <p>Places you loved while exploring Gujarat</p>
    </div>

    <div class="wishlist-container">
        <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="empty-state">
            <h3>Your Wishlist is Empty</h3>
            <p>Click the heart icon on any destination card on the Home page to save it here.</p>
            <a href="INDEX.aspx">Explore Destinations</a>
        </asp:Panel>

        <div class="wishlist-grid">
            <asp:Repeater ID="rptWishlist" runat="server" OnItemCommand="rptWishlist_ItemCommand">
                <ItemTemplate>
                    <div class="wish-card">
                        <div class="wish-photo">
                            <img src='<%# Eval("ImagePath") %>' alt='<%# Eval("DestinationName") %>' />
                            <span class="wish-cat"><%# Eval("CategoryName") %></span>
                        </div>
                        <div class="wish-body">
                            <div>
                                <h3><%# Eval("DestinationName") %></h3>
                                <div class="wish-meta">
                                    Best time to visit: <strong><%# Eval("BestTimeToVisit") %></strong>
                                </div>
                            </div>
                            <div>
                                <div class="wish-actions">
                                    <a href='DestinationDetails.aspx?id=<%# Eval("DestinationId") %>' class="btn-details">View Details</a>
                                    <a href='BookBus.aspx?destId=<%# Eval("DestinationId") %>' class="btn-book">Book Bus</a>
                                </div>
                                <asp:Button ID="btnRemove" runat="server" Text="Remove from Wishlist"
                                    CssClass="btn-remove"
                                    CommandName="RemoveWish"
                                    CommandArgument='<%# Eval("DestinationId") %>'
                                    CausesValidation="false" />
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </div>

</asp:Content>