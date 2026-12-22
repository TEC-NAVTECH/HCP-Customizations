tableextension 50003 "PSZ Item Ledger Entry" extends "Item Ledger Entry"
{
    fields
    {
        field(50100; "Packing Size"; text[30])
        {
            Caption = 'Packing Size';
            DataClassification = CustomerContent;
        }

        // ---- Receiving sheet fields (IDs from 50023), same as on the Item Journal Line ----
        field(50023; "Janco Label"; Text[100])
        {
            Caption = 'Janco Label';
            DataClassification = CustomerContent;
        }
        // Named "Quantity Text" because the base table already has a field called "Quantity".
        field(50024; "Janco Quantity Text"; Text[100])
        {
            Caption = 'Janco Quantity (Text)';
            DataClassification = CustomerContent;
        }
        field(50025; Customer; Text[100])
        {
            Caption = 'Customer';
            DataClassification = CustomerContent;
            TableRelation = Customer.Name;
            ValidateTableRelation = false;
        }
        field(50026; Region; Text[100])
        {
            Caption = 'Region';
            DataClassification = CustomerContent;
        }
        field(50027; Remarks; Text[250])
        {
            Caption = 'Remarks';
            DataClassification = CustomerContent;
        }
        field(50122; "HCP Note"; Blob)
        {
            Caption = 'Note';
            DataClassification = CustomerContent;
        }
    }
}
