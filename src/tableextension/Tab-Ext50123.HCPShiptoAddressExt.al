tableextension 50123 "HCP Ship-to Address Ext" extends "Ship-to Address"
{
    fields
    {
        field(50120; "Chinese Name"; Text[100])
        {
            Caption = 'Chinese Name';
            DataClassification = CustomerContent;
        }
    }
}
