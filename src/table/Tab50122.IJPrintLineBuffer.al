table 50122 "IJ Print Line Buffer"
{
    Caption = 'IJ Print Line Buffer';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Row No."; Integer) { }
        field(2; "Row Type"; Integer) { }          // 1 = item line, 2 = lot / serial row
        field(3; "Issue No."; Code[20]) { }
        field(4; "Product Code"; Text[50]) { }
        field(5; "Product Code 2"; Text[50]) { }
        field(6; Description; Text[250]) { }
        field(7; Quantity; Decimal) { }
        field(8; Remarks; Text[100]) { }
    }

    keys
    {
        key(PK; "Row No.")
        {
            Clustered = true;
        }
    }
}
