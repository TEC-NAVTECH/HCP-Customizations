tableextension 50125 "HCP Sales Inv. Header Ext" extends "Sales Invoice Header"
{
    fields
    {
        field(50120; "Sell-to Chinese Name"; Text[100])
        {
            Caption = 'Sell-to Chinese Name';
            DataClassification = CustomerContent;
        }
        field(50121; "Bill-to Chinese Name"; Text[100])
        {
            Caption = 'Bill-to Chinese Name';
            DataClassification = CustomerContent;
        }
        field(50122; "Ship-to Chinese Name"; Text[100])
        {
            Caption = 'Ship-to Chinese Name';
            DataClassification = CustomerContent;
        }
    }
}
