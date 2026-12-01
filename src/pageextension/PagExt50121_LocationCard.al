pageextension 50121 "HCP Location Card Ext" extends "Location Card"
{
    layout
    {
        addlast(General)
        {
            field("HCPSA English Name"; Rec."HCPSA English Name")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the English company name printed on the item journal memo when the first line uses this location.';
            }
            field("HCPSA Chinese Name"; Rec."HCPSA Chinese Name")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Chinese company name printed on the item journal memo when the first line uses this location.';
            }
        }
    }
}
