pageextension 50122 "HCP Customer Card Ext" extends "Customer Card"
{
    layout
    {
        addafter(Name)
        {
            field("HCP Chinese Name"; Rec."Chinese Name")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Chinese name of the customer. It is copied to the sales documents and printed on the invoice.';
            }
        }
    }
}
