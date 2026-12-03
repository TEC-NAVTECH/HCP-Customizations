pageextension 50123 "HCP Ship-to Address Ext" extends "Ship-to Address"
{
    layout
    {
        addafter(Name)
        {
            field("HCP Chinese Name"; Rec."Chinese Name")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Chinese name of the ship-to address. It is copied to the sales documents and printed on the invoice.';
            }
        }
    }
}
