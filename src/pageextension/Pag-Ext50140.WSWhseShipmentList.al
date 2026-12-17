pageextension 50140 "WS Whse. Shipment List" extends "Warehouse Shipment List"
{
    layout
    {
        addafter("No.")
        {
            field(WSSalesOrderNo; SalesOrderNos)
            {
                ApplicationArea = Warehouse;
                Caption = 'Sales Order Number';
                Editable = false;
                ToolTip = 'Specifies the sales order(s) on this warehouse shipment.';

                // trigger OnDrillDown()
                // begin
                //     WSPrintMgt.OpenSalesOrders(SalesOrderNos, FirstOrderNo);
                // end;
            }
            field(WSPrintPreview; PrintPreviewLbl)
            {
                ApplicationArea = Warehouse;
                Caption = 'Print Preview';
                Editable = false;
                ToolTip = 'Opens the print preview of this warehouse shipment.';

                trigger OnDrillDown()
                begin
                    PrintCurrent();
                end;
            }
        }
        addafter("Location Code")
        {
            field(WSSalesOrderDate; SalesOrderDate)
            {
                ApplicationArea = Warehouse;
                Caption = 'Sales Order Date';
                Editable = false;
                ToolTip = 'Specifies the order date of the sales order.';
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(WSPrintShipment)
            {
                ApplicationArea = Warehouse;
                Caption = 'Print Warehouse Shipment (Lot)';
                Image = Print;
                ToolTip = 'Prints the selected warehouse shipments grouped by lot.';

                trigger OnAction()
                var
                    WhseShptHdr: Record "Warehouse Shipment Header";
                begin
                    CurrPage.SetSelectionFilter(WhseShptHdr);
                    WSPrintMgt.PrintWhseShipment(WhseShptHdr);
                end;
            }
        }
    }

    var
        WSPrintMgt: Codeunit "WS Print Mgt";
        SalesOrderNos: Text;
        FirstOrderNo: Code[20];
        SalesOrderDate: Date;
        PrintPreviewLbl: Label 'Print...';

    trigger OnAfterGetRecord()
    begin
        WSPrintMgt.GetSalesOrderInfo(Rec."No.", SalesOrderNos, FirstOrderNo, SalesOrderDate);
    end;

    local procedure PrintCurrent()
    var
        WhseShptHdr: Record "Warehouse Shipment Header";
    begin
        WhseShptHdr := Rec;
        WhseShptHdr.SetRecFilter();
        WSPrintMgt.PrintWhseShipment(WhseShptHdr);
    end;
}
