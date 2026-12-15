// report 50140 "Warehouse Shipment Print"
// {
//     Caption = 'Warehouse Shipment';
//     UsageCategory = None;
//     //UseRequestPage = false;
//     DefaultRenderingLayout = RDLC;

//     dataset
//     {
//         dataitem(Header; "WS Print Header Buffer")
//         {
//             column(Header_DocNo; "Document No.") { }
//             column(Header_CompanyName; CompanyNameTxt) { }
//             column(Header_LocationCode; "Location Code") { }
//             column(Header_CustomerName; "Customer Name") { }
//             column(Header_DistrictName; "District Name") { }
//             column(Header_SalespersonCode; "Salesperson Code") { }
//             column(Header_PaymentTerms; "Payment Terms Code") { }
//             column(Header_SalesOrderNo; "Sales Order No.") { }
//             column(Header_Remarks; Remarks) { }

//             dataitem(Line; "WS Print Line Buffer")
//             {
//                 DataItemLink = "Document No." = field("Document No.");
//                 DataItemLinkReference = Header;

//                 column(Line_ItemNo; "Item No.") { }
//                 column(Line_Description; Description) { }
//                 column(Line_LocationCode; "Location Code") { }
//                 column(Line_LotNo; "Lot No.") { }
//                 column(Line_Quantity; Quantity) { }
//                 column(Line_UoMCode; "Unit of Measure Code") { }
//             }

//             trigger OnPreDataItem()
//             begin
//                 CompanyNameTxt := CompanyProperty.DisplayName();
//                 if IsPosted then
//                     BuildFromPostedShipments()
//                 else
//                     BuildFromWarehouseShipments();
//             end;
//         }
//     }

//     rendering
//     {
//         layout(RDLC)
//         {
//             Type = RDLC;
//             LayoutFile = './src/ReportLayout/WarehouseShipmentPrint.rdl';
//             Caption = 'Warehouse Shipment (RDLC)';
//         }
//     }

//     var
//         SourceWhseShptHdr: Record "Warehouse Shipment Header";
//         SourcePostedHdr: Record "Posted Whse. Shipment Header";
//         WSPrintMgt: Codeunit "WS Print Mgt";
//         IsPosted: Boolean;
//         CompanyNameTxt: Text;
//         NextEntryNo: Integer;

//     procedure SetWarehouseShipments(var WhseShptHdr: Record "Warehouse Shipment Header")
//     begin
//         SourceWhseShptHdr.Copy(WhseShptHdr);
//         IsPosted := false;
//     end;

//     procedure SetPostedWarehouseShipments(var PostedWhseShptHdr: Record "Posted Whse. Shipment Header")
//     begin
//         SourcePostedHdr.Copy(PostedWhseShptHdr);
//         IsPosted := true;
//     end;

//     // ---------- Warehouse Shipment (not posted) ----------
//     local procedure BuildFromWarehouseShipments()
//     var
//         WhseShptLine: Record "Warehouse Shipment Line";
//         SalesHeader: Record "Sales Header";
//         OrderNos: Text;
//         FirstOrderNo: Code[20];
//         OrderDate: Date;
//     begin
//         if not SourceWhseShptHdr.FindSet() then
//             exit;
//         repeat
//             Header.Init();
//             Header."Document No." := SourceWhseShptHdr."No.";
//             Header."Location Code" := SourceWhseShptHdr."Location Code";

//             WhseShptLine.SetRange("No.", SourceWhseShptHdr."No.");
//             if WhseShptLine.FindSet() then
//                 repeat
//                     AddUnpostedLine(WhseShptLine);
//                 until WhseShptLine.Next() = 0;

//             WSPrintMgt.GetSalesOrderInfo(SourceWhseShptHdr."No.", OrderNos, FirstOrderNo, OrderDate);
//             Header."Sales Order No." := CopyStr(OrderNos, 1, MaxStrLen(Header."Sales Order No."));
//             if SalesHeader.Get(SalesHeader."Document Type"::Order, FirstOrderNo) then begin
//                 SetCustomerInfo(SalesHeader."Sell-to Customer No.", SalesHeader."Sell-to Customer Name", SalesHeader."Sell-to Customer Name 2");
//                 Header."Salesperson Code" := SalesHeader."Salesperson Code";
//                 Header."Payment Terms Code" := SalesHeader."Payment Terms Code";
//                 Header.Remarks := CopyStr(SalesHeader.GetWorkDescription(), 1, MaxStrLen(Header.Remarks));
//             end;
//             Header.Insert();
//         until SourceWhseShptHdr.Next() = 0;
//     end;

//     local procedure AddUnpostedLine(WhseShptLine: Record "Warehouse Shipment Line")
//     var
//         ReservEntry: Record "Reservation Entry";
//         Found: Boolean;
//     begin
//         // 1) lot tracking on the source document line
//         ReservEntry.SetRange("Source Type", WhseShptLine."Source Type");
//         ReservEntry.SetRange("Source Subtype", WhseShptLine."Source Subtype");
//         ReservEntry.SetRange("Source ID", WhseShptLine."Source No.");
//         ReservEntry.SetRange("Source Ref. No.", WhseShptLine."Source Line No.");
//         ReservEntry.SetRange(Positive, false);
//         ReservEntry.SetFilter("Lot No.", '<>%1', '');
//         ReservEntry.SetFilter("Qty. to Handle (Base)", '<>0');
//         if ReservEntry.FindSet() then
//             repeat
//                 AddBufferLine(WhseShptLine."No.", WhseShptLine."Item No.", WhseShptLine.Description, WhseShptLine."Location Code",
//                   WhseShptLine."Unit of Measure Code", ReservEntry."Lot No.",
//                   Abs(ReservEntry."Qty. to Handle (Base)") / QtyPer(WhseShptLine."Qty. per Unit of Measure"));
//                 Found := true;
//             until ReservEntry.Next() = 0;

//         // 2) fallback: lots from the registered pick
//         if not Found then
//             Found := AddLotsFromRegisteredPick(WhseShptLine);

//         // 3) no lot at all
//         if not Found then
//             AddBufferLine(WhseShptLine."No.", WhseShptLine."Item No.", WhseShptLine.Description, WhseShptLine."Location Code",
//               WhseShptLine."Unit of Measure Code", '', WhseShptLine."Qty. to Ship");
//     end;

//     local procedure AddLotsFromRegisteredPick(WhseShptLine: Record "Warehouse Shipment Line"): Boolean
//     var
//         RegActLine: Record "Registered Whse. Activity Line";
//         Found: Boolean;
//     begin
//         RegActLine.SetRange("Activity Type", RegActLine."Activity Type"::Pick);
//         RegActLine.SetRange("Whse. Document Type", RegActLine."Whse. Document Type"::Shipment);
//         RegActLine.SetRange("Whse. Document No.", WhseShptLine."No.");
//         RegActLine.SetRange("Whse. Document Line No.", WhseShptLine."Line No.");
//         RegActLine.SetRange("Action Type", RegActLine."Action Type"::Take);
//         RegActLine.SetFilter("Lot No.", '<>%1', '');
//         if RegActLine.FindSet() then
//             repeat
//                 AddBufferLine(WhseShptLine."No.", WhseShptLine."Item No.", WhseShptLine.Description, WhseShptLine."Location Code",
//                   WhseShptLine."Unit of Measure Code", RegActLine."Lot No.",
//                   RegActLine."Qty. (Base)" / QtyPer(WhseShptLine."Qty. per Unit of Measure"));
//                 Found := true;
//             until RegActLine.Next() = 0;
//         exit(Found);
//     end;

//     // ---------- Posted Warehouse Shipment ----------
//     local procedure BuildFromPostedShipments()
//     var
//         PostedLine: Record "Posted Whse. Shipment Line";
//         SalesShptHdr: Record "Sales Shipment Header";
//         SalesHeader: Record "Sales Header";
//         OrderNos: Text;
//         FirstOrderNo: Code[20];
//         PostedSourceNo: Code[20];
//     begin
//         if not SourcePostedHdr.FindSet() then
//             exit;
//         repeat
//             Header.Init();
//             Header."Document No." := SourcePostedHdr."No.";
//             Header."Location Code" := SourcePostedHdr."Location Code";
//             OrderNos := '';
//             FirstOrderNo := '';
//             PostedSourceNo := '';

//             PostedLine.SetRange("No.", SourcePostedHdr."No.");
//             if PostedLine.FindSet() then
//                 repeat
//                     AddPostedLine(PostedLine);
//                     if PostedLine."Source Document" = PostedLine."Source Document"::"Sales Order" then begin
//                         WSPrintMgt.AddOrderNo(OrderNos, FirstOrderNo, PostedLine."Source No.");
//                         if PostedSourceNo = '' then
//                             PostedSourceNo := PostedLine."Posted Source No.";
//                     end;
//                 until PostedLine.Next() = 0;

//             Header."Sales Order No." := CopyStr(OrderNos, 1, MaxStrLen(Header."Sales Order No."));
//             if SalesShptHdr.Get(PostedSourceNo) then begin
//                 SetCustomerInfo(SalesShptHdr."Sell-to Customer No.", SalesShptHdr."Sell-to Customer Name", SalesShptHdr."Sell-to Customer Name 2");
//                 Header."Salesperson Code" := SalesShptHdr."Salesperson Code";
//                 Header."Payment Terms Code" := SalesShptHdr."Payment Terms Code";
//             end;
//             // work description only exists while the sales order still exists
//             if SalesHeader.Get(SalesHeader."Document Type"::Order, FirstOrderNo) then
//                 Header.Remarks := CopyStr(SalesHeader.GetWorkDescription(), 1, MaxStrLen(Header.Remarks));
//             Header.Insert();
//         until SourcePostedHdr.Next() = 0;
//     end;

//     local procedure AddPostedLine(PostedLine: Record "Posted Whse. Shipment Line")
//     var
//         ItemLedgEntry: Record "Item Ledger Entry";
//         Found: Boolean;
//     begin
//         ItemLedgEntry.SetRange("Document No.", PostedLine."Posted Source No.");
//         ItemLedgEntry.SetRange("Document Line No.", PostedLine."Source Line No.");
//         ItemLedgEntry.SetRange("Item No.", PostedLine."Item No.");
//         if ItemLedgEntry.FindSet() then
//             repeat
//                 AddBufferLine(PostedLine."No.", PostedLine."Item No.", PostedLine.Description, PostedLine."Location Code",
//                   PostedLine."Unit of Measure Code", ItemLedgEntry."Lot No.",
//                   Abs(ItemLedgEntry.Quantity) / QtyPer(PostedLine."Qty. per Unit of Measure"));
//                 Found := true;
//             until ItemLedgEntry.Next() = 0;

//         if not Found then
//             AddBufferLine(PostedLine."No.", PostedLine."Item No.", PostedLine.Description, PostedLine."Location Code",
//               PostedLine."Unit of Measure Code", '', PostedLine.Quantity);
//     end;

//     // ---------- helpers ----------
//     local procedure AddBufferLine(DocNo: Code[20]; ItemNo: Code[20]; Descr: Text[100]; LocCode: Code[10]; UoMCode: Code[10]; LotNo: Code[50]; Qty: Decimal)
//     begin
//         // group by item / location / UoM / lot and sum the quantity
//         Line.Reset();
//         Line.SetRange("Document No.", DocNo);
//         Line.SetRange("Item No.", ItemNo);
//         Line.SetRange("Location Code", LocCode);
//         Line.SetRange("Unit of Measure Code", UoMCode);
//         Line.SetRange("Lot No.", LotNo);
//         if Line.FindFirst() then begin
//             Line.Quantity += Qty;
//             Line.Modify();
//         end else begin
//             NextEntryNo += 1;
//             Line.Init();
//             Line."Document No." := DocNo;
//             Line."Entry No." := NextEntryNo;
//             Line."Item No." := ItemNo;
//             Line.Description := Descr;
//             Line."Location Code" := LocCode;
//             Line."Unit of Measure Code" := UoMCode;
//             Line."Lot No." := LotNo;
//             Line.Quantity := Qty;
//             Line.Insert();
//         end;
//         Line.Reset();
//     end;

//     local procedure SetCustomerInfo(CustNo: Code[20]; Name: Text; Name2: Text)
//     var
//         Customer: Record Customer;
//         Territory: Record Territory;
//     begin
//         // Name 1 + Chinese name (Name 2)
//         Header."Customer Name" := CopyStr(DelChr(Name + ' ' + Name2, '<>', ' '), 1, MaxStrLen(Header."Customer Name"));
//         // ASSUMPTION: "District Name" = name of the customer's Territory Code. Change here if you use another field.
//         if Customer.Get(CustNo) then
//             if Territory.Get(Customer."Territory Code") then
//                 Header."District Name" := Territory.Name;
//     end;

//     local procedure QtyPer(QtyPerUoM: Decimal): Decimal
//     begin
//         if QtyPerUoM = 0 then
//             exit(1);
//         exit(QtyPerUoM);
//     end;
// }
