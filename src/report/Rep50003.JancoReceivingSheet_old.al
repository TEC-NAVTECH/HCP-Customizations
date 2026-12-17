// // Janco Receiving Sheet (駿高收貨單)
// // One line per POSTED warehouse shipment, exported to Excel in the layout of the sample sheet.
// //
// // ASSUMPTIONS - please check against your extension before compiling:
// //   1. "Posted Whse. Shipment Header" has the custom field  Label  (confirmed to exist).
// //   2. Object ID 50003 is free in your app.
// //   3. Excel Buffer (table 370) is available (Base Application).
// report 50003 "Janco Receiving Sheet"
// {
//     Caption = 'Janco Receiving Sheet (駿高收貨單)';
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     ProcessingOnly = true;



//     dataset
//     {
//         dataitem(PostedWhseShipmentHeader; "Posted Whse. Shipment Header")
//         {
//             RequestFilterFields = "Posting Date", "Location Code", "No.";

//             trigger OnAfterGetRecord()
//             var
//                 InvoiceNos: List of [Text];
//                 ShipToNames: List of [Text];
//                 ShipToCities: List of [Text];
//                 WorkDescriptions: List of [Text];
//                 Pcs: Integer;
//                 DebugInfo: Text;
//             begin
//                 LineCounter += 1;

//                 DebugInfo := CollectRelatedDocuments(InvoiceNos, ShipToNames, ShipToCities, WorkDescriptions);
//                 Pcs := CountDistinctLabels(PostedWhseShipmentHeader.Label);

//                 ExcelBuf.NewRow();
//                 // A 單數
//                 ExcelBuf.AddColumn(LineCounter, false, '', false, false, false, '0', ExcelBuf."Cell Type"::Number);
//                 // B 發票號碼  (all related posted sales invoices)
//                 ExcelBuf.AddColumn(JoinList(InvoiceNos), false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);
//                 // C BARCODE NBR  (Label of the posted warehouse shipment)
//                 ExcelBuf.AddColumn(PostedWhseShipmentHeader.Label, false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);
//                 // D 公司名 / 收件人  (Ship-to Name of the posted sales invoice(s))
//                 ExcelBuf.AddColumn(JoinList(ShipToNames), false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);
//                 // E 地區  (Ship-to City of the posted sales shipment(s))
//                 ExcelBuf.AddColumn(JoinList(ShipToCities), false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);
//                 // F 件數  (counted from Label; blank if Label is empty)
//                 if Pcs > 0 then
//                     ExcelBuf.AddColumn(Pcs, false, '', false, false, false, '0', ExcelBuf."Cell Type"::Number)
//                 else
//                     ExcelBuf.AddColumn('', false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);
//                 // G 備註  (Work Description of the posted sales invoice(s))
//                 ExcelBuf.AddColumn(JoinList(WorkDescriptions), false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);
//                 // H debug (only when the option is ticked)
//                 if ShowDebugInfo then
//                     ExcelBuf.AddColumn(DebugInfo, false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);
//             end;
//         }
//     }

//     trigger OnPreReport()
//     begin
//         ExcelBuf.DeleteAll();
//         LineCounter := 0;

//         ExcelBuf.NewRow();
//         ExcelBuf.AddColumn(CompanyName(), false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
//         ExcelBuf.NewRow();
//         ExcelBuf.AddColumn('駿高收貨單', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
//         ExcelBuf.NewRow();
//         ExcelBuf.AddColumn('出單日 :', false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);
//         ExcelBuf.AddColumn(Format(Today(), 0, '<Day,2>/<Month,2>/<Year4>'), false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);

//         ExcelBuf.NewRow();
//         ExcelBuf.AddColumn('單數', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
//         ExcelBuf.AddColumn('發票號碼', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
//         ExcelBuf.AddColumn('BARCODE NBR', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
//         ExcelBuf.AddColumn('公司名 / 收件人', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
//         ExcelBuf.AddColumn('地區', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
//         ExcelBuf.AddColumn('件數', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
//         ExcelBuf.AddColumn('備註', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
//         if ShowDebugInfo then
//             ExcelBuf.AddColumn('Debug', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
//     end;

//     trigger OnPostReport()
//     begin
//         ExcelBuf.CreateNewBook('收貨表');
//         ExcelBuf.WriteSheet('駿高收貨單', CompanyName(), UserId());
//         ExcelBuf.CloseBook();
//         ExcelBuf.OpenExcel();
//     end;

//     var
//         ExcelBuf: Record "Excel Buffer" temporary;
//         LineCounter: Integer;
//         ShowDebugInfo: Boolean;
//         Separator: Label ' / ', Locked = true;

//     // ------------------------------------------------------------------
//     // Related documents of the current posted warehouse shipment
//     //   Posted Whse. Shipment Line "Posted Source No." -> Sales Shipment Header  (ship-to city)
//     //   Sales shipment -> posted sales invoice(s), found in three ways:
//     //     L1. Sales Invoice Line "Shipment No."  (invoices made with Get Shipment Lines)
//     //     L2. Item Ledger Entry (Sales Shipment) -> Value Entry (Sales Invoice)
//     //     L3. Fallback only if L1 and L2 found nothing for that shipment:
//     //         Sales Invoice Header "Order No." = Sales Shipment Header "Order No."
//     //         (can also pick up invoices of other partial shipments of the same order)
//     // Returns a debug text for column H.
//     // ------------------------------------------------------------------
//     local procedure CollectRelatedDocuments(var InvoiceNos: List of [Text]; var ShipToNames: List of [Text]; var ShipToCities: List of [Text]; var WorkDescriptions: List of [Text]) DebugInfo: Text
//     var
//         PostedWhseShptLine: Record "Posted Whse. Shipment Line";
//         SalesShptHeader: Record "Sales Shipment Header";
//         SalesInvLine: Record "Sales Invoice Line";
//         SalesInvHeader: Record "Sales Invoice Header";
//         ItemLedgEntry: Record "Item Ledger Entry";
//         ValueEntry: Record "Value Entry";
//         ShipmentNos: List of [Code[20]];
//         ShipmentNo: Code[20];
//         L1List: List of [Text];
//         L2List: List of [Text];
//         L3List: List of [Text];
//     begin
//         // Take every posted source no. of the lines that exists as a Sales Shipment Header
//         PostedWhseShptLine.SetRange("No.", PostedWhseShipmentHeader."No.");
//         if PostedWhseShptLine.FindSet() then
//             repeat
//                 if (PostedWhseShptLine."Posted Source No." <> '') and
//                    not ShipmentNos.Contains(PostedWhseShptLine."Posted Source No.")
//                 then
//                     if SalesShptHeader.Get(PostedWhseShptLine."Posted Source No.") then
//                         ShipmentNos.Add(PostedWhseShptLine."Posted Source No.");
//             until PostedWhseShptLine.Next() = 0;

//         if ShipmentNos.Count() = 0 then begin
//             DebugInfo := 'No sales shipment found from the posted whse. shipment lines (Posted Source No.)';
//             exit;
//         end;

//         foreach ShipmentNo in ShipmentNos do begin
//             Clear(L1List);
//             Clear(L2List);
//             Clear(L3List);

//             SalesShptHeader.Get(ShipmentNo);
//             AddDistinct(ShipToCities, SalesShptHeader."Ship-to City");

//             // L1
//             SalesInvLine.Reset();
//             SalesInvLine.SetRange("Shipment No.", ShipmentNo);
//             if SalesInvLine.FindSet() then
//                 repeat
//                     AddInvoice(InvoiceNos, ShipToNames, WorkDescriptions, L1List, SalesInvLine."Document No.");
//                 until SalesInvLine.Next() = 0;

//             // L2
//             ItemLedgEntry.Reset();
//             ItemLedgEntry.SetRange("Document Type", ItemLedgEntry."Document Type"::"Sales Shipment");
//             ItemLedgEntry.SetRange("Document No.", ShipmentNo);
//             if ItemLedgEntry.FindSet() then
//                 repeat
//                     ValueEntry.Reset();
//                     ValueEntry.SetRange("Item Ledger Entry No.", ItemLedgEntry."Entry No.");
//                     ValueEntry.SetRange("Document Type", ValueEntry."Document Type"::"Sales Invoice");
//                     if ValueEntry.FindSet() then
//                         repeat
//                             AddInvoice(InvoiceNos, ShipToNames, WorkDescriptions, L2List, ValueEntry."Document No.");
//                         until ValueEntry.Next() = 0;
//                 until ItemLedgEntry.Next() = 0;

//             // L3 (fallback)
//             if (L1List.Count() = 0) and (L2List.Count() = 0) and (SalesShptHeader."Order No." <> '') then begin
//                 SalesInvHeader.Reset();
//                 SalesInvHeader.SetRange("Order No.", SalesShptHeader."Order No.");
//                 if SalesInvHeader.FindSet() then
//                     repeat
//                         AddInvoice(InvoiceNos, ShipToNames, WorkDescriptions, L3List, SalesInvHeader."No.");
//                     until SalesInvHeader.Next() = 0;
//             end;

//             DebugInfo += StrSubstNo('%1 [L1=%2 L2=%3 L3=%4]  ', ShipmentNo, L1List.Count(), L2List.Count(), L3List.Count());
//         end;
//     end;

//     local procedure AddInvoice(var InvoiceNos: List of [Text]; var ShipToNames: List of [Text]; var WorkDescriptions: List of [Text]; var LinkList: List of [Text]; InvoiceNo: Code[20])
//     var
//         SalesInvHeader: Record "Sales Invoice Header";
//     begin
//         if not SalesInvHeader.Get(InvoiceNo) then
//             exit;

//         AddDistinct(LinkList, InvoiceNo);
//         if InvoiceNos.Contains(InvoiceNo) then
//             exit;

//         InvoiceNos.Add(InvoiceNo);
//         AddDistinct(ShipToNames, CleanText(SalesInvHeader."Ship-to Name"));
//         AddDistinct(WorkDescriptions, CleanText(SalesInvHeader.GetWorkDescription()));
//     end;

//     // ------------------------------------------------------------------
//     // PCS: split Label by comma; "HCP-2608378-8384" = 7 labels; anything else = 1;
//     // count DISTINCT labels over all parts.
//     // ------------------------------------------------------------------
//     local procedure CountDistinctLabels(LabelText: Text): Integer
//     var
//         Labels: List of [Text];
//         Part: Text;
//     begin
//         foreach Part in LabelText.Split(',') do begin
//             Part := DelChr(CleanText(Part), '<>', ' ');
//             if Part <> '' then
//                 ExpandLabelPart(Part, Labels);
//         end;
//         exit(Labels.Count());
//     end;

//     local procedure ExpandLabelPart(Part: Text; var Labels: List of [Text])
//     var
//         DashPos: Integer;
//         Head: Text;
//         Tail: Text;
//         Prefix: Text;
//         StartDigits: Text;
//         EndDigits: Text;
//         StartNo: Integer;
//         EndNo: Integer;
//         N: Integer;
//         Width: Integer;
//         NumTxt: Text;
//         Expanded: Boolean;
//     begin
//         Part := UpperCase(Part);
//         DashPos := LastIndexOf(Part, '-');

//         if DashPos > 1 then begin
//             Head := CopyStr(Part, 1, DashPos - 1);
//             Tail := CopyStr(Part, DashPos + 1);
//             StartDigits := TrailingDigits(Head);

//             if IsDigits(Tail) and (StartDigits <> '') then begin
//                 Prefix := CopyStr(Head, 1, StrLen(Head) - StrLen(StartDigits));
//                 if StrLen(Tail) >= StrLen(StartDigits) then
//                     EndDigits := Tail
//                 else
//                     // short end number replaces the last digits of the start number
//                     EndDigits := CopyStr(StartDigits, 1, StrLen(StartDigits) - StrLen(Tail)) + Tail;

//                 if Evaluate(StartNo, StartDigits) and Evaluate(EndNo, EndDigits) then
//                     if (EndNo >= StartNo) and (EndNo - StartNo < 1000) then begin
//                         Width := StrLen(StartDigits);
//                         for N := StartNo to EndNo do begin
//                             NumTxt := Format(N, 0, 9);
//                             if StrLen(NumTxt) < Width then
//                                 NumTxt := PadStr('', Width - StrLen(NumTxt), '0') + NumTxt;
//                             AddDistinct(Labels, Prefix + NumTxt);
//                         end;
//                         Expanded := true;
//                     end;
//             end;
//         end;

//         if not Expanded then
//             AddDistinct(Labels, Part); // single label or non-label text such as 雪貨 = 1
//     end;

//     // ------------------------------------------------------------------
//     // Helpers
//     // ------------------------------------------------------------------
//     local procedure AddDistinct(var List: List of [Text]; Value: Text)
//     begin
//         if Value = '' then
//             exit;
//         if not List.Contains(Value) then
//             List.Add(Value);
//     end;

//     local procedure JoinList(List: List of [Text]) Result: Text
//     var
//         Value: Text;
//     begin
//         foreach Value in List do begin
//             if Result <> '' then
//                 Result += Separator;
//             Result += Value;
//         end;
//     end;

//     local procedure CleanText(Value: Text): Text
//     var
//         Whitespace: Text;
//         Chr13: char;
//         Chr10: char;
//         Chr9: char;
//     begin
//         // flatten line breaks / tabs so each report line stays on one row
//         Chr13 := 13;
//         Chr10 := 10;
//         Chr9 := 9;
//         Whitespace := Format(Chr13) + Format(Chr10) + Format(Chr9);
//         //Whitespace := Format(Chr(13)) + Format(Chr(10)) + Format(Chr(9));
//         exit(DelChr(ConvertStr(Value, Whitespace, '   '), '<>', ' '));
//     end;

//     local procedure LastIndexOf(Value: Text; Char: Text): Integer
//     var
//         i: Integer;
//     begin
//         for i := StrLen(Value) downto 1 do
//             if CopyStr(Value, i, 1) = Char then
//                 exit(i);
//         exit(0);
//     end;

//     local procedure IsDigits(Value: Text): Boolean
//     begin
//         exit((Value <> '') and (DelChr(Value, '=', '0123456789') = ''));
//     end;

//     local procedure TrailingDigits(Value: Text) Digits: Text
//     var
//         i: Integer;
//     begin
//         for i := StrLen(Value) downto 1 do
//             if IsDigits(CopyStr(Value, i, 1)) then
//                 Digits := CopyStr(Value, i, 1) + Digits
//             else
//                 exit;
//     end;
// }
