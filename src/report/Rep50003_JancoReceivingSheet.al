// Janco Receiving Sheet (駿高收貨單)
// Exported to Excel in the layout of the sample sheet. Two sources:
//   1. POSTED warehouse shipments: one line per posted warehouse shipment.
//   2. UNPOSTED item journals (option on the request page): one line per item journal document.
//
// ASSUMPTIONS - please check against your extension before compiling:
//   1. "Posted Whse. Shipment Header" has the custom fields  Label  and  Quantity  (Text[100]),
//      copied from the Warehouse Shipment Header when posting. Label is confirmed to exist.
//      Item Journal Line has Label, "Quantity Text", Customer, Region, Remarks (table extension 50002).
//   2. Object ID 50003 is free in your app.
//   3. Excel Buffer (table 370) is available (Base Application).
report 50003 "Janco Receiving Sheet"
{
    Caption = 'Janco Receiving Sheet (駿高收貨單)';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;

    dataset
    {
        dataitem(PostedWhseShipmentHeader; "Posted Whse. Shipment Header")
        {
            RequestFilterFields = "Posting Date", "Location Code", "No.";

            trigger OnPreDataItem()
            begin
                if not IncludePostedShipments then
                    CurrReport.Break();
            end;

            trigger OnAfterGetRecord()
            var
                InvoiceNos: List of [Text];
                ShipToNames: List of [Text];
                ShipToCities: List of [Text];
                WorkDescriptions: List of [Text];
                DebugInfo: Text;
            begin
                DebugInfo := CollectRelatedDocuments(InvoiceNos, ShipToNames, ShipToCities, WorkDescriptions);

                WriteRow(
                  JoinList(InvoiceNos),              // B 發票號碼  (all related posted sales invoices)
                  PostedWhseShipmentHeader.Label,    // C BARCODE NBR  (Label of the posted warehouse shipment)
                  JoinList(ShipToNames),             // D 公司名 / 收件人  (Ship-to Name of the posted sales invoice(s))
                  JoinList(ShipToCities),            // E 地區  (Ship-to City of the posted sales shipment(s))
                  PostedWhseShipmentHeader.Quantity, // F 件數  (Quantity field of the posted warehouse shipment header)
                  JoinList(WorkDescriptions),        // G 備註  (Work Description of the posted sales invoice(s))
                  DebugInfo);
            end;
        }

        dataitem(ItemJournalLine; "Item Journal Line")
        {
            RequestFilterFields = "Journal Template Name", "Journal Batch Name", "Posting Date", "Document No.";

            trigger OnPreDataItem()
            begin
                if not IncludeItemJournal then
                    CurrReport.Break();
                Clear(ProcessedJournalDocs);
            end;

            trigger OnAfterGetRecord()
            var
                DocKey: Text;
                ExternalDocNo: Text;
                LabelTxt: Text;
                QuantityTxt: Text;
                CustomerTxt: Text;
                RegionTxt: Text;
                RemarksTxt: Text;
            begin
                // one report line per item journal document (template + batch + document no.)
                DocKey := ItemJournalLine."Journal Template Name" + '|' + ItemJournalLine."Journal Batch Name" + '|' + ItemJournalLine."Document No.";
                if ProcessedJournalDocs.Contains(DocKey) then
                    CurrReport.Skip();
                ProcessedJournalDocs.Add(DocKey);

                GetJournalDocumentValues(ItemJournalLine, ExternalDocNo, LabelTxt, QuantityTxt, CustomerTxt, RegionTxt, RemarksTxt);

                WriteRow(
                  ExternalDocNo, // B  External Document No. of the first journal line
                  LabelTxt,      // C  Label
                  CustomerTxt,   // D  Customer
                  RegionTxt,     // E  Region
                  QuantityTxt,   // F  Quantity (text)
                  RemarksTxt,    // G  Remarks
                  StrSubstNo('Item journal %1 / %2 / %3', ItemJournalLine."Journal Template Name", ItemJournalLine."Journal Batch Name", ItemJournalLine."Document No."));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field(IncludePostedShipmentsField; IncludePostedShipments)
                    {
                        ApplicationArea = All;
                        Caption = 'Include posted warehouse shipments';
                        ToolTip = 'Adds one line per posted warehouse shipment that matches the filters.';
                    }
                    field(IncludeItemJournalField; IncludeItemJournal)
                    {
                        ApplicationArea = All;
                        Caption = 'Include unposted item journals';
                        ToolTip = 'Adds one line per item journal document that matches the Item Journal Line filters.';
                    }
                    field(ShowDebugInfoField; ShowDebugInfo)
                    {
                        ApplicationArea = All;
                        Caption = 'Show debug column';
                        ToolTip = 'Adds a column H showing which sales shipments and which link found the invoices.';
                    }
                }
            }
        }
    }

    var
        ExcelBuf: Record "Excel Buffer" temporary;
        LineCounter: Integer;
        ShowDebugInfo: Boolean;
        IncludePostedShipments: Boolean;
        IncludeItemJournal: Boolean;
        ProcessedJournalDocs: List of [Text];
        Separator: Label ' / ', Locked = true;

    trigger OnInitReport()
    begin
        IncludePostedShipments := true;
        IncludeItemJournal := false;
    end;

    trigger OnPreReport()
    begin
        ExcelBuf.DeleteAll();
        LineCounter := 0;

        ExcelBuf.NewRow();
        ExcelBuf.AddColumn(CompanyName(), false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
        ExcelBuf.NewRow();
        ExcelBuf.AddColumn('駿高收貨單', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
        ExcelBuf.NewRow();
        ExcelBuf.AddColumn('出單日 :', false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);
        ExcelBuf.AddColumn(Format(Today(), 0, '<Day,2>/<Month,2>/<Year4>'), false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);

        ExcelBuf.NewRow();
        ExcelBuf.AddColumn('單數', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
        ExcelBuf.AddColumn('發票號碼', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
        ExcelBuf.AddColumn('BARCODE NBR', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
        ExcelBuf.AddColumn('公司名 / 收件人', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
        ExcelBuf.AddColumn('地區', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
        ExcelBuf.AddColumn('件數', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
        ExcelBuf.AddColumn('備註', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
        if ShowDebugInfo then
            ExcelBuf.AddColumn('Debug', false, '', true, false, false, '', ExcelBuf."Cell Type"::Text);
    end;

    trigger OnPostReport()
    begin
        ExcelBuf.CreateNewBook('收貨表');
        ExcelBuf.WriteSheet('駿高收貨單', CompanyName(), UserId());
        ExcelBuf.CloseBook();
        ExcelBuf.OpenExcel();
    end;

    // ------------------------------------------------------------------
    // Related documents of the current posted warehouse shipment
    //   Posted Whse. Shipment Line "Posted Source No." -> Sales Shipment Header  (ship-to city)
    //   Sales shipment -> posted sales invoice(s), found in three ways:
    //     L1. Sales Invoice Line "Shipment No."  (invoices made with Get Shipment Lines)
    //     L2. Item Ledger Entry (Sales Shipment) -> Value Entry (Sales Invoice)
    //     L3. Fallback only if L1 and L2 found nothing for that shipment:
    //         Sales Invoice Header "Order No." = Sales Shipment Header "Order No."
    //         (can also pick up invoices of other partial shipments of the same order)
    // Returns a debug text for column H.
    // ------------------------------------------------------------------
    local procedure CollectRelatedDocuments(var InvoiceNos: List of [Text]; var ShipToNames: List of [Text]; var ShipToCities: List of [Text]; var WorkDescriptions: List of [Text]) DebugInfo: Text
    var
        PostedWhseShptLine: Record "Posted Whse. Shipment Line";
        SalesShptHeader: Record "Sales Shipment Header";
        SalesInvLine: Record "Sales Invoice Line";
        SalesInvHeader: Record "Sales Invoice Header";
        ItemLedgEntry: Record "Item Ledger Entry";
        ValueEntry: Record "Value Entry";
        ShipmentNos: List of [Code[20]];
        ShipmentNo: Code[20];
        L1List: List of [Text];
        L2List: List of [Text];
        L3List: List of [Text];
    begin
        // Take every posted source no. of the lines that exists as a Sales Shipment Header
        PostedWhseShptLine.SetRange("No.", PostedWhseShipmentHeader."No.");
        if PostedWhseShptLine.FindSet() then
            repeat
                if (PostedWhseShptLine."Posted Source No." <> '') and
                   not ShipmentNos.Contains(PostedWhseShptLine."Posted Source No.")
                then
                    if SalesShptHeader.Get(PostedWhseShptLine."Posted Source No.") then
                        ShipmentNos.Add(PostedWhseShptLine."Posted Source No.");
            until PostedWhseShptLine.Next() = 0;

        if ShipmentNos.Count() = 0 then begin
            DebugInfo := 'No sales shipment found from the posted whse. shipment lines (Posted Source No.)';
            exit;
        end;

        foreach ShipmentNo in ShipmentNos do begin
            Clear(L1List);
            Clear(L2List);
            Clear(L3List);

            SalesShptHeader.Get(ShipmentNo);
            AddDistinct(ShipToCities, SalesShptHeader."Ship-to City");

            // L1
            SalesInvLine.Reset();
            SalesInvLine.SetRange("Shipment No.", ShipmentNo);
            if SalesInvLine.FindSet() then
                repeat
                    AddInvoice(InvoiceNos, ShipToNames, WorkDescriptions, L1List, SalesInvLine."Document No.");
                until SalesInvLine.Next() = 0;

            // L2
            ItemLedgEntry.Reset();
            ItemLedgEntry.SetRange("Document Type", ItemLedgEntry."Document Type"::"Sales Shipment");
            ItemLedgEntry.SetRange("Document No.", ShipmentNo);
            if ItemLedgEntry.FindSet() then
                repeat
                    ValueEntry.Reset();
                    ValueEntry.SetRange("Item Ledger Entry No.", ItemLedgEntry."Entry No.");
                    ValueEntry.SetRange("Document Type", ValueEntry."Document Type"::"Sales Invoice");
                    if ValueEntry.FindSet() then
                        repeat
                            AddInvoice(InvoiceNos, ShipToNames, WorkDescriptions, L2List, ValueEntry."Document No.");
                        until ValueEntry.Next() = 0;
                until ItemLedgEntry.Next() = 0;

            // L3 (fallback)
            if (L1List.Count() = 0) and (L2List.Count() = 0) and (SalesShptHeader."Order No." <> '') then begin
                SalesInvHeader.Reset();
                SalesInvHeader.SetRange("Order No.", SalesShptHeader."Order No.");
                if SalesInvHeader.FindSet() then
                    repeat
                        AddInvoice(InvoiceNos, ShipToNames, WorkDescriptions, L3List, SalesInvHeader."No.");
                    until SalesInvHeader.Next() = 0;
            end;

            DebugInfo += StrSubstNo('%1 [L1=%2 L2=%3 L3=%4]  ', ShipmentNo, L1List.Count(), L2List.Count(), L3List.Count());
        end;
    end;

    local procedure AddInvoice(var InvoiceNos: List of [Text]; var ShipToNames: List of [Text]; var WorkDescriptions: List of [Text]; var LinkList: List of [Text]; InvoiceNo: Code[20])
    var
        SalesInvHeader: Record "Sales Invoice Header";
    begin
        if not SalesInvHeader.Get(InvoiceNo) then
            exit;

        AddDistinct(LinkList, InvoiceNo);
        if InvoiceNos.Contains(InvoiceNo) then
            exit;

        InvoiceNos.Add(InvoiceNo);
        AddDistinct(ShipToNames, CleanText(SalesInvHeader."Ship-to Name"));
        AddDistinct(WorkDescriptions, CleanText(SalesInvHeader.GetWorkDescription()));
    end;

    // ------------------------------------------------------------------
    // One report line (columns A to G, plus H when the debug option is ticked)
    // ------------------------------------------------------------------
    local procedure WriteRow(InvoiceNoTxt: Text; LabelTxt: Text; CustomerTxt: Text; RegionTxt: Text; QuantityTxt: Text; RemarksTxt: Text; DebugInfo: Text)
    begin
        LineCounter += 1;

        ExcelBuf.NewRow();
        ExcelBuf.AddColumn(LineCounter, false, '', false, false, false, '0', ExcelBuf."Cell Type"::Number); // A 單數
        ExcelBuf.AddColumn(InvoiceNoTxt, false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);   // B
        ExcelBuf.AddColumn(LabelTxt, false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);       // C
        ExcelBuf.AddColumn(CustomerTxt, false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);    // D
        ExcelBuf.AddColumn(RegionTxt, false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);      // E
        ExcelBuf.AddColumn(QuantityTxt, false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);    // F
        ExcelBuf.AddColumn(RemarksTxt, false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);     // G
        if ShowDebugInfo then
            ExcelBuf.AddColumn(DebugInfo, false, '', false, false, false, '', ExcelBuf."Cell Type"::Text);  // H
    end;

    // ------------------------------------------------------------------
    // Values of one item journal document (all lines with the same template, batch and document no.)
    //   External Document No. = first journal line (lowest line no.)
    //   Label, Quantity, Customer, Region, Remarks = value of the first line that has one
    // ------------------------------------------------------------------
    local procedure GetJournalDocumentValues(CurrentLine: Record "Item Journal Line"; var ExternalDocNo: Text; var LabelTxt: Text; var QuantityTxt: Text; var CustomerTxt: Text; var RegionTxt: Text; var RemarksTxt: Text)
    var
        JnlLine: Record "Item Journal Line";
    begin
        JnlLine.SetRange("Journal Template Name", CurrentLine."Journal Template Name");
        JnlLine.SetRange("Journal Batch Name", CurrentLine."Journal Batch Name");
        JnlLine.SetRange("Document No.", CurrentLine."Document No.");
        if not JnlLine.FindSet() then
            exit;

        ExternalDocNo := JnlLine."External Document No.";
        repeat
            if LabelTxt = '' then
                LabelTxt := JnlLine."Janco Label";
            if QuantityTxt = '' then
                QuantityTxt := JnlLine."Janco Quantity (text)";
            if CustomerTxt = '' then
                CustomerTxt := JnlLine.Customer;
            if RegionTxt = '' then
                RegionTxt := JnlLine.Region;
            if RemarksTxt = '' then
                RemarksTxt := JnlLine.Remarks;
        until JnlLine.Next() = 0;
    end;

    // ------------------------------------------------------------------
    // Helpers
    // ------------------------------------------------------------------
    local procedure AddDistinct(var List: List of [Text]; Value: Text)
    begin
        if Value = '' then
            exit;
        if not List.Contains(Value) then
            List.Add(Value);
    end;

    local procedure JoinList(List: List of [Text]) Result: Text
    var
        Value: Text;
    begin
        foreach Value in List do begin
            if Result <> '' then
                Result += Separator;
            Result += Value;
        end;
    end;

    local procedure CleanText(Value: Text): Text
    var
        Whitespace: Text;
        Chr13: char;
        Chr10: char;
        Chr9: char;

    begin
        // flatten line breaks / tabs so each report line stays on one row
        Chr13 := 13;
        Chr10 := 10;
        Chr9 := 9;
        Whitespace := Format(Chr13) + Format(Chr10) + Format(Chr9);
        //Whitespace := Format(Char(13)) + Format(Char(10)) + Format(Char(9));
        exit(DelChr(ConvertStr(Value, Whitespace, '   '), '<>', ' '));
    end;
}
