table 50121 "IJ Layout Buffer"
{
    Caption = 'IJ Layout Buffer';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Sequence No."; Integer) { }
        field(2; "Layout No."; Integer) { }
        field(3; "Document Title"; Text[50]) { }
        field(4; "Stamp Number"; Text[10]) { }
        field(5; "Show Pharma Stamp"; Boolean) { }
        field(6; "Show Poison Block"; Boolean) { }
        field(7; "Show Recall Box"; Boolean) { }
        field(8; "Show Chop Box"; Boolean) { }
        field(9; "Suppress Page Break"; Boolean) { }
    }

    keys
    {
        key(PK; "Sequence No.")
        {
            Clustered = true;
        }
    }
}
