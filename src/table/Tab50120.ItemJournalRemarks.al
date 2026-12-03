table 50120 "Item Journal Remarks"
{
    Caption = 'Item Journal Remarks';
    DataClassification = CustomerContent;
    LookupPageId = "Item Journal Remarks";
    DrillDownPageId = "Item Journal Remarks";

    fields
    {
        field(1; "Code"; Code[20])
        {
            Caption = 'Code';
            NotBlank = true;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
        }
    }

    keys
    {
        key(PK; "Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Code", Description)
        {
        }
    }
}
