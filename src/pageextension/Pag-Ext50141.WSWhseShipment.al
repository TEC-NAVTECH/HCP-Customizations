pageextension 50141 "WS Whse. Shipment" extends "Warehouse Shipment"
{
    actions
    {
        addlast(Processing)
        {
            action(WSPrintShipment)
            {
                ApplicationArea = Warehouse;
                Caption = 'Print Warehouse Shipment (Lot)';
                Image = Print;
                ToolTip = 'Prints this warehouse shipment grouped by lot.';

                trigger OnAction()
                var
                    WhseShptHdr: Record "Warehouse Shipment Header";
                    WSPrintMgt: Codeunit "WS Print Mgt";
                begin
                    WhseShptHdr := Rec;
                    WhseShptHdr.SetRecFilter();
                    WSPrintMgt.PrintWhseShipment(WhseShptHdr);
                end;
            }
        }
    }
}
