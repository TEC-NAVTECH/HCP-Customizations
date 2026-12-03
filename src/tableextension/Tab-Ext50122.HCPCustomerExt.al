tableextension 50122 "HCP Customer Ext" extends Customer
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
