// Field numbers and lengths must be identical on Sales Header and Sales Invoice Header:
// Sales-Post copies the values to the posted invoice with TransferFields.
tableextension 50124 "HCP Sales Header Ext" extends "Sales Header"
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
