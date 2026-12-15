codeunit 50140 "WS Print Mgt"
{
    procedure PrintWhseShipment(var WhseShptHdr: Record "Warehouse Shipment Header")
    var
        WSPrint: Report "Warehouse Shipment Print";
    begin
        WSPrint.SetWarehouseShipments(WhseShptHdr);
        //WSPrint.UseRequestPage(false);
        WSPrint.Run();
    end;

    procedure PrintPostedWhseShipment(var PostedWhseShptHdr: Record "Posted Whse. Shipment Header")
    var
        WSPrint: Report "Warehouse Shipment Print";
    begin
        WSPrint.SetPostedWarehouseShipments(PostedWhseShptHdr);
        WSPrint.UseRequestPage(false);
        WSPrint.Run();
    end;

    /// Distinct sales order numbers on a warehouse shipment (joined with " / "), the first one, and its order date.
    procedure GetSalesOrderInfo(WhseShptNo: Code[20]; var OrderNos: Text; var FirstOrderNo: Code[20]; var OrderDate: Date)
    var
        WhseShptLine: Record "Warehouse Shipment Line";
        SalesHeader: Record "Sales Header";
    begin
        OrderNos := '';
        FirstOrderNo := '';
        OrderDate := 0D;

        WhseShptLine.SetRange("No.", WhseShptNo);
        WhseShptLine.SetRange("Source Document", WhseShptLine."Source Document"::"Sales Order");
        if WhseShptLine.FindSet() then
            repeat
                AddOrderNo(OrderNos, FirstOrderNo, WhseShptLine."Source No.");
            until WhseShptLine.Next() = 0;

        if FirstOrderNo <> '' then
            if SalesHeader.Get(SalesHeader."Document Type"::Order, FirstOrderNo) then
                OrderDate := SalesHeader."Order Date";
    end;

    procedure AddOrderNo(var OrderNos: Text; var FirstOrderNo: Code[20]; SourceNo: Code[20])
    begin
        if StrPos(' / ' + OrderNos + ' / ', ' / ' + SourceNo + ' / ') > 0 then
            exit;
        if OrderNos <> '' then
            OrderNos += ' / ';
        OrderNos += SourceNo;
        if FirstOrderNo = '' then
            FirstOrderNo := SourceNo;
    end;

    procedure OpenSalesOrders(OrderNos: Text; FirstOrderNo: Code[20])
    var
        SalesHeader: Record "Sales Header";
    begin
        if FirstOrderNo = '' then
            exit;
        SalesHeader.SetRange("Document Type", SalesHeader."Document Type"::Order);
        SalesHeader.SetFilter("No.", ConvertStr(DelChr(OrderNos, '=', ' '), '/', '|'));
        if SalesHeader.Count() = 1 then
            Page.Run(Page::"Sales Order", SalesHeader)
        else
            Page.Run(Page::"Sales Order List", SalesHeader);
    end;
}
