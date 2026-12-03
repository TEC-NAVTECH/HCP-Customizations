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
//             begin
//                 LineCounter += 1;

//                 CollectRelatedDocuments(InvoiceNos, ShipToNames, ShipToCities, WorkDescriptions);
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
//         Separator: Label ' / ', Locked = true;

//     // ------------------------------------------------------------------
//     // Related documents of the current posted warehouse shipment
//     // Posted Whse. Shipment Line -> Posted Sales Shipment No.
//     //   -> Sales Invoice Line "Shipment No." -> Sales Invoice Header
//     // ------------------------------------------------------------------
//     local procedure CollectRelatedDocuments(var InvoiceNos: List of [Text]; var ShipToNames: List of [Text]; var ShipToCities: List of [Text]; var WorkDescriptions: List of [Text])
//     var
//         PostedWhseShptLine: Record "Posted Whse. Shipment Line";
//         SalesShptHeader: Record "Sales Shipment Header";
//         SalesInvLine: Record "Sales Invoice Line";
//         SalesInvHeader: Record "Sales Invoice Header";
//         ShipmentNos: List of [Code[20]];
//         ShipmentNo: Code[20];
//     begin
//         PostedWhseShptLine.SetRange("No.", PostedWhseShipmentHeader."No.");
//         PostedWhseShptLine.SetRange("Source Type", Database::"Sales Line");
//         PostedWhseShptLine.SetRange("Posted Source Document", PostedWhseShptLine."Posted Source Document"::"Posted Shipment");
//         if PostedWhseShptLine.FindSet() then
//             repeat
//                 if not ShipmentNos.Contains(PostedWhseShptLine."Posted Source No.") then
//                     ShipmentNos.Add(PostedWhseShptLine."Posted Source No.");
//             until PostedWhseShptLine.Next() = 0;

//         foreach ShipmentNo in ShipmentNos do begin
//             if SalesShptHeader.Get(ShipmentNo) then
//                 AddDistinct(ShipToCities, SalesShptHeader."Ship-to City");

//             SalesInvLine.Reset();
//             SalesInvLine.SetRange("Shipment No.", ShipmentNo);
//             if SalesInvLine.FindSet() then
//                 repeat
//                     if not InvoiceNos.Contains(SalesInvLine."Document No.") then begin
//                         InvoiceNos.Add(SalesInvLine."Document No.");
//                         if SalesInvHeader.Get(SalesInvLine."Document No.") then begin
//                             AddDistinct(ShipToNames, CleanText(SalesInvHeader."Ship-to Name"));
//                             AddDistinct(WorkDescriptions, CleanText(SalesInvHeader.GetWorkDescription()));
//                         end;
//                     end;
//                 until SalesInvLine.Next() = 0;
//         end;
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
