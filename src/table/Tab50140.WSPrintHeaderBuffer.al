table 50140 "WS Print Header Buffer"
{
    Caption = 'Warehouse Shipment Print Header Buffer';
    TableType = Temporary;

    fields
    {
        field(1; "Document No."; Code[20]) { Caption = 'Document No.'; }
        field(2; "Location Code"; Code[10]) { Caption = 'Location Code'; }
        field(3; "Customer Name"; Text[250]) { Caption = 'Customer Name'; }
        field(4; "District Name"; Text[100]) { Caption = 'District Name'; }
        field(5; "Salesperson Code"; Code[20]) { Caption = 'Salesman Code'; }
        field(6; "Payment Terms Code"; Code[10]) { Caption = 'Payment Terms'; }
        field(7; "Sales Order No."; Text[250]) { Caption = 'Sales Order Number'; }
        field(8; Remarks; Text[2048]) { Caption = 'Remarks'; }
    }

    keys
    {
        key(PK; "Document No.") { Clustered = true; }
    }
}
