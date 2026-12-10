pageextension 50143 "WS Posted Whse. Shipm. List" extends "Posted Whse. Shipment List"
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
                ToolTip = 'Prints the selected posted warehouse shipments grouped by lot.';

                trigger OnAction()
                var
                    PostedHdr: Record "Posted Whse. Shipment Header";
                    WSPrintMgt: Codeunit "WS Print Mgt";
                begin
                    CurrPage.SetSelectionFilter(PostedHdr);
                    WSPrintMgt.PrintPostedWhseShipment(PostedHdr);
                end;
            }
        }
    }
}
