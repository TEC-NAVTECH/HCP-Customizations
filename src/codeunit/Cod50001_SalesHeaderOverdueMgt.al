codeunit 50001 "Sales Header Overdue Mgt."
{
    Permissions = TableData "Sales Header" = rimd,
                  TableData "Approval Entry" = rimd,
                  TableData Customer = r,
                  TableData "Cust. Ledger Entry" = r;

    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnAfterValidateEvent', 'Sell-to Customer No.', false, false)]
    local procedure OnAfterValidateSellToCustomerNo(var Rec: Record "Sales Header"; var xRec: Record "Sales Header"; CurrFieldNo: Integer)
    var
        Customer: Record Customer;
        cu80: codeunit 80;
    begin
        Rec."Overdue Tolerance Approved" := false;
        Rec."Overdue Tolernce Aprv Required" := false;
        Rec."Credit Limit Aprv Required" := false;
        if Rec."Sell-to Customer No." = '' then begin
            clear(Rec."Overdue Days Tolerance");
            exit;
        end;
        if Customer.Get(Rec."Sell-to Customer No.") then Rec."Overdue Days Tolerance" := Customer."Overdue Days Tolerance";
    end;

    [EventSubscriber(ObjectType::Report, report::"Get Source Documents", OnAfterCreateShptHeader, '', false, false)]
    local procedure OnAfterCreateShptHeader(var WarehouseShipmentHeader: Record "Warehouse Shipment Header"; WarehouseRequest: Record "Warehouse Request"; SalesLine: Record "Sales Line")
    var
        salesHeader: Record "Sales Header";
    begin
        if salesline."Document Type" <> salesHeader."Document Type"::Order then exit;
        if not salesHeader.Get(salesline."Document Type", salesline."Document No.") then exit;
        warehouseShipmentHeader."Preorder Sales Order Status" := salesHeader."Preorder Sales Order Status";
        warehouseShipmentHeader.Modify();
    end;

    // ON REOPEN SALES ORDER

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnAfterReopenSalesDoc', '', false, false)]
    local procedure OnAfterReopenSalesDoc(var SalesHeader: Record "Sales Header"; PreviewMode: Boolean; SkipWhseRequestOperations: Boolean)
    begin
        if PreviewMode then exit;
        if SalesHeader."Document Type" <> SalesHeader."Document Type"::Order then exit;

        CancelOpenApprovalEntries(SalesHeader);

        SalesHeader."Overdue Tolerance Approved" := false;
        SalesHeader."Overdue Tolernce Aprv Required" := false;
        SalesHeader."Credit Limit Aprv Required" := false;
        SalesHeader.Modify(true);
    end;

    // Cancels any Approval Entry still in Open status that points
    local procedure CancelOpenApprovalEntries(SalesHeader: Record "Sales Header")
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        ApprovalEntry.SetRange("Table ID", Database::"Sales Header");
        ApprovalEntry.SetRange(Status, ApprovalEntry.Status::Open);
        ApprovalEntry.SetRange("Record ID to Approve", SalesHeader.RecordId);
        if ApprovalEntry.FindSet(true) then
            repeat
                ApprovalEntry.Status := ApprovalEntry.Status::Canceled;
                ApprovalEntry."Last Date-Time Modified" := CurrentDateTime;
                ApprovalEntry.Modify();
            until ApprovalEntry.Next() = 0;
    end;

    //"CANCEL APPROVAL REQUEST" ACTION
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnCancelSalesApprovalRequest', '', false, false)]
    local procedure OnCancelSalesApprovalRequest(var SalesHeader: Record "Sales Header")
    var
        SalesHeaderToUpdate: Record "Sales Header";
    begin
        if SalesHeader."Document Type" <> SalesHeader."Document Type"::Order then exit;
        if not SalesHeaderToUpdate.Get(SalesHeader."Document Type", SalesHeader."No.") then exit;

        SalesHeaderToUpdate."Overdue Tolerance Approved" := false;
        SalesHeaderToUpdate."Overdue Tolernce Aprv Required" := false;
        SalesHeaderToUpdate."Credit Limit Aprv Required" := false;
        SalesHeaderToUpdate.Modify(true);

        SalesHeader := SalesHeaderToUpdate;
    end;

    // WRITE THE APPROVAL REASON ON EACH APPROVAL ENTRY
    [EventSubscriber(ObjectType::Table, Database::"Approval Entry", 'OnAfterInsertEvent', '', false, false)]
    local procedure SetApprovalReason(var Rec: Record "Approval Entry"; RunTrigger: Boolean)
    var
        SalesHeader: Record "Sales Header";
        RecRef: RecordRef;
        Reason: Text;
    begin
        if Rec.IsTemporary then exit;
        if Rec."Table ID" <> Database::"Sales Header" then exit;
        if not RecRef.Get(Rec."Record ID to Approve") then exit;
        RecRef.SetTable(SalesHeader);
        if SalesHeader."Document Type" <> SalesHeader."Document Type"::Order then exit;

        if SalesHeader."Overdue Tolernce Aprv Required" then
            Reason := 'Over Overdue Tolerance';
        if SalesHeader."Credit Limit Aprv Required" then begin
            if Reason <> '' then
                Reason += ' & ';
            Reason += 'Over Sales Credit Limit';
        end;
        if Reason = '' then exit;

        Rec."Approval Reason" := CopyStr(Reason, 1, MaxStrLen(Rec."Approval Reason"));
        Rec.Modify();
    end;
}
