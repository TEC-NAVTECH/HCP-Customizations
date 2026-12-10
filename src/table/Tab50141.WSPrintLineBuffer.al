table 50141 "WS Print Line Buffer"
{
    Caption = 'Warehouse Shipment Print Line Buffer';
    TableType = Temporary;

    fields
    {
        field(1; "Document No."; Code[20]) { Caption = 'Document No.'; }
        field(2; "Entry No."; Integer) { Caption = 'Entry No.'; }
        field(3; "Item No."; Code[20]) { Caption = 'Item No.'; }
        field(4; Description; Text[100]) { Caption = 'Description'; }
        field(5; "Location Code"; Code[10]) { Caption = 'Location Code'; }
        field(6; "Unit of Measure Code"; Code[10]) { Caption = 'Unit of Measure Code'; }
        field(7; "Lot No."; Code[50]) { Caption = 'Lot No.'; }
        field(8; Quantity; Decimal) { Caption = 'Quantity'; DecimalPlaces = 0 : 5; }
    }

    keys
    {
        key(PK; "Document No.", "Entry No.") { Clustered = true; }
    }
}
