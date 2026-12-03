pageextension 50126 "HCP Posted Sales Inv. Ext" extends "Posted Sales Invoice"
{
    layout
    {
        addafter("Sell-to Customer Name")
        {
            field("HCP Sell-to Chinese Name"; Rec."Sell-to Chinese Name")
            {
                ApplicationArea = All;
                Editable = false;
                ToolTip = 'Specifies the Chinese name of the sell-to customer.';
            }
        }
        addafter("Bill-to Name")
        {
            field("HCP Bill-to Chinese Name"; Rec."Bill-to Chinese Name")
            {
                ApplicationArea = All;
                Editable = false;
                ToolTip = 'Specifies the Chinese name of the bill-to customer.';
            }
        }
        addafter("Ship-to Name")
        {
            field("HCP Ship-to Chinese Name"; Rec."Ship-to Chinese Name")
            {
                ApplicationArea = All;
                Editable = false;
                ToolTip = 'Specifies the Chinese name of the ship-to address.';
            }
        }
    }
}
