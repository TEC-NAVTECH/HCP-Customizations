tableextension 50121 "HCP Location Ext" extends Location
{
    fields
    {
        field(50120; "HCPSA English Name"; Text[100])
        {
            Caption = 'HCPSA English Name';
            DataClassification = CustomerContent;
        }
        field(50121; "HCPSA Chinese Name"; Text[100])
        {
            Caption = 'HCPSA Chinese Name';
            DataClassification = CustomerContent;
        }
    }
}
