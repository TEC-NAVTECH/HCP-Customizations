codeunit 50120 "HCP Chinese Name Mgt"
{
    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnAfterValidateEvent', 'Sell-to Customer No.', false, false)]
    local procedure OnAfterValidateSellToCustomerNo(var Rec: Record "Sales Header"; var xRec: Record "Sales Header"; CurrFieldNo: Integer)
    begin
        Rec."Sell-to Chinese Name" := GetCustomerChineseName(Rec."Sell-to Customer No.");
        // Bill-to and ship-to are re-defaulted from the sell-to customer, so refresh them as well.
        Rec."Bill-to Chinese Name" := GetCustomerChineseName(Rec."Bill-to Customer No.");
        Rec."Ship-to Chinese Name" := GetShipToChineseName(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnAfterValidateEvent', 'Bill-to Customer No.', false, false)]
    local procedure OnAfterValidateBillToCustomerNo(var Rec: Record "Sales Header"; var xRec: Record "Sales Header"; CurrFieldNo: Integer)
    begin
        Rec."Bill-to Chinese Name" := GetCustomerChineseName(Rec."Bill-to Customer No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnAfterValidateEvent', 'Ship-to Code', false, false)]
    local procedure OnAfterValidateShipToCode(var Rec: Record "Sales Header"; var xRec: Record "Sales Header"; CurrFieldNo: Integer)
    begin
        Rec."Ship-to Chinese Name" := GetShipToChineseName(Rec);
    end;

    local procedure GetCustomerChineseName(CustomerNo: Code[20]): Text[100]
    var
        Customer: Record Customer;
    begin
        if CustomerNo = '' then
            exit('');
        if Customer.Get(CustomerNo) then
            exit(Customer."Chinese Name");
        exit('');
    end;

    // A ship-to code gives the Chinese name of that ship-to address; no code means the sell-to customer's.
    local procedure GetShipToChineseName(var SalesHeader: Record "Sales Header"): Text[100]
    var
        ShipToAddress: Record "Ship-to Address";
    begin
        if SalesHeader."Ship-to Code" <> '' then
            if ShipToAddress.Get(SalesHeader."Sell-to Customer No.", SalesHeader."Ship-to Code") then
                exit(ShipToAddress."Chinese Name");
        exit(GetCustomerChineseName(SalesHeader."Sell-to Customer No."));
    end;

    // Posting the sales order: when the order has no ship-to code, the ship-to Chinese name
    // on the posted sales invoice is taken from the sell-to Chinese name.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforeSalesInvHeaderInsert', '', false, false)]
    local procedure OnBeforeSalesInvHeaderInsert(var SalesInvHeader: Record "Sales Invoice Header"; var SalesHeader: Record "Sales Header")
    begin
        if SalesHeader."Ship-to Code" = '' then
            SalesInvHeader."Ship-to Chinese Name" := SalesInvHeader."Sell-to Chinese Name";
    end;
}
