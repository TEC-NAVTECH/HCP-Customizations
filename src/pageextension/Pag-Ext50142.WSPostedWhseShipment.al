pageextension 50142 "WS Posted Whse. Shipment" extends "Posted Whse. Shipment"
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
                ToolTip = 'Prints this posted warehouse shipment grouped by lot.';

                trigger OnAction()
                var
                    PostedHdr: Record "Posted Whse. Shipment Header";
                    WSPrintMgt: Codeunit "WS Print Mgt";
                begin
                    PostedHdr := Rec;
                    PostedHdr.SetRecFilter();
                    WSPrintMgt.PrintPostedWhseShipment(PostedHdr);
                end;
            }
        }
    }
}
