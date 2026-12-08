report 50010 "HCP Item Journal Memo"
{
    Caption = 'HCP Item Journal Memo';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    PreviewMode = PrintLayout;
    DefaultRenderingLayout = ItemJournalMemoRdlc;

    dataset
    {
        dataitem(Header; "Item Journal Line")
        {
            RequestFilterFields = "Journal Template Name", "Journal Batch Name", "Document No.", "Posting Date";

            column(CompanyInfo_Name; CompanyNameText)
            {
            }
            column(CompanyInfo_Name2; CompanyChineseNameText)
            {
            }
            column(CompanyInfo_AddressText; CompanyAddressText)
            {
            }
            column(CompanyInfo_Picture; CompanyInfo.Picture)
            {
            }
            column(Header_DocumentNo; Header."External Document No.")
            {
            }
            column(Header_PostingDate; DocPostingDate)
            {
            }
            column(Header_NoteText; NoteText)
            {
            }
            dataitem(LayoutInstance; Integer)
            {
                DataItemTableView = sorting(Number);

                column(LayoutInstance_SequenceNo; TempLayoutInstance."Sequence No.")
                {
                }
                column(LayoutInstance_LayoutNo; TempLayoutInstance."Layout No.")
                {
                }
                column(LayoutInstance_DocTitle; TempLayoutInstance."Document Title")
                {
                }
                column(LayoutInstance_StampNumber; TempLayoutInstance."Stamp Number")
                {
                }
                column(LayoutInstance_ShowPharma; TempLayoutInstance."Show Pharma Stamp")
                {
                }
                column(LayoutInstance_ShowPoison; TempLayoutInstance."Show Poison Block")
                {
                }
                column(LayoutInstance_ShowRecall; TempLayoutInstance."Show Recall Box")
                {
                }
                column(LayoutInstance_ShowChop; TempLayoutInstance."Show Chop Box")
                {
                }
                column(LayoutInstance_SuppressPageBreak; TempLayoutInstance."Suppress Page Break")
                {
                }
                dataitem(PrintLine; Integer)
                {
                    DataItemTableView = sorting(Number);

                    column(PrintLine_RowNo; TempPrintLine."Row No.")
                    {
                    }
                    column(PrintLine_RowType; TempPrintLine."Row Type")
                    {
                    }
                    column(PrintLine_IssueNo; TempPrintLine."Issue No.")
                    {
                    }
                    column(PrintLine_ProductCode; TempPrintLine."Product Code")
                    {
                    }
                    column(PrintLine_ProductCode2; TempPrintLine."Product Code 2")
                    {
                    }
                    column(PrintLine_Description; TempPrintLine.Description)
                    {
                    }
                    column(PrintLine_Quantity; TempPrintLine.Quantity)
                    {
                    }
                    column(PrintLine_Remarks; TempPrintLine.Remarks)
                    {
                    }

                    trigger OnPreDataItem()
                    begin
                        TempPrintLine.Reset();
                        SetRange(Number, 1, TempPrintLine.Count());
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if Number = 1 then
                            TempPrintLine.FindSet()
                        else
                            TempPrintLine.Next();
                    end;
                }

                trigger OnPreDataItem()
                begin
                    TempLayoutInstance.Reset();
                    SetRange(Number, 1, TempLayoutInstance.Count());
                end;

                trigger OnAfterGetRecord()
                begin
                    if Number = 1 then
                        TempLayoutInstance.FindSet()
                    else
                        TempLayoutInstance.Next();
                    BuildPrintLines();
                end;
            }

            trigger OnAfterGetRecord()
            var
                DocKey: Text;
            begin
                // One printed document per Journal Template + Batch + Document No.
                DocKey := Header."Journal Template Name" + '|' + Header."Journal Batch Name" + '|' + Header."Document No.";
                if ProcessedDocs.Contains(DocKey) then
                    CurrReport.Skip();
                ProcessedDocs.Add(DocKey);

                BuildDocumentTexts();
                BuildLayoutInstances();
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(PrintOptions)
                {
                    Caption = 'Print Options';

                    field(PrintLayoutSelectionCodeCtrl; PrintLayoutSelectionCode)
                    {
                        Caption = 'Memo Type';
                        ApplicationArea = All;
                        TableRelation = "Print Layout Selection".Code where("Report ID" = const(50010));
                        ToolTip = 'Specifies which layouts are printed for each document, and in what order.';

                        trigger OnValidate()
                        begin
                            DescribeSelection();
                        end;
                    }
                    field(SelectionDescriptionCtrl; SelectionDescription)
                    {
                        Caption = 'Description';
                        ApplicationArea = All;
                        Editable = false;
                    }
                    field(SelectionOrderingCtrl; SelectionOrdering)
                    {
                        Caption = 'Layout Ordering';
                        ApplicationArea = All;
                        Editable = false;
                        ToolTip = 'Specifies the layouts that will be printed, in print order.';
                    }
                    field(GenerateIssueNoCtrl; GenerateIssueNo)
                    {
                        Caption = 'Generate Issue No.';
                        ApplicationArea = All;
                        ToolTip = 'Specifies that an issue number is generated from the number series for every item journal line that does not have one yet.';

                        trigger OnValidate()
                        begin
                            IssueNoSeriesEnabled := GenerateIssueNo;
                        end;
                    }
                    field(IssueNoSeriesCtrl; IssueNoSeriesCode)
                    {
                        Caption = 'Issue No. Series';
                        ApplicationArea = All;
                        TableRelation = "No. Series".Code;
                        Enabled = IssueNoSeriesEnabled;
                        ToolTip = 'Specifies the number series that the issue numbers are taken from.';
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            GenerateIssueNo := true;
            IssueNoSeriesCode := 'ITEM_ISSUE';
            IssueNoSeriesEnabled := GenerateIssueNo;
        end;
    }

    rendering
    {
        layout(ItemJournalMemoRdlc)
        {
            Type = RDLC;
            LayoutFile = './src/ReportLayout/ItemJournalMemo.rdl';
            Caption = 'Item Journal Memo (RDLC)';
            Summary = 'Prints every selected layout for the item journal document in one job.';
        }
    }

    var
        CompanyInfo: Record "Company Information";
        TempLayoutInstance: Record "IJ Layout Buffer" temporary;
        TempPrintLine: Record "IJ Print Line Buffer" temporary;
        ProcessedDocs: List of [Text];
        PrintLayoutSelectionCode: Code[20];
        SelectionDescription: Text[100];
        SelectionOrdering: Text[50];
        GenerateIssueNo: Boolean;
        IssueNoSeriesCode: Code[20];
        IssueNoSeriesEnabled: Boolean;
        CompanyNameText: Text;
        CompanyChineseNameText: Text;
        CompanyAddressText: Text;
        NoteText: Text;
        DocPostingDate: Date;
        FirstCopyPrinted: Boolean;
        HCPSALocationCodeTxt: Label 'HK-HCPSA', Locked = true;
        SelectionRequiredErr: Label 'Choose a Memo Type before printing.';
        SelectionEmptyErr: Label 'Memo Type %1 has no layouts set up.', Comment = '%1 = selection code';
        IssueNoSeriesRequiredErr: Label 'Select an Issue No. Series when Generate Issue No. is enabled.';

    trigger OnInitReport()
    begin
        CompanyInfo.Get();
        CompanyInfo.CalcFields(Picture);
        CompanyAddressText := BuildCompanyAddress();
    end;

    trigger OnPreReport()
    var
        SelLine: Record "Print Layout Selection Line";
    begin
        if PrintLayoutSelectionCode = '' then
            Error(SelectionRequiredErr);
        SelLine.SetRange("Selection Code", PrintLayoutSelectionCode);
        if SelLine.IsEmpty() then
            Error(SelectionEmptyErr, PrintLayoutSelectionCode);
        if GenerateIssueNo and (IssueNoSeriesCode = '') then
            Error(IssueNoSeriesRequiredErr);
        Clear(ProcessedDocs);
    end;

    procedure SetPrintLayoutSelection(NewCode: Code[20])
    begin
        PrintLayoutSelectionCode := NewCode;
        DescribeSelection();
    end;

    procedure SetIssueNoOptions(NewGenerateIssueNo: Boolean; NewIssueNoSeriesCode: Code[20])
    begin
        GenerateIssueNo := NewGenerateIssueNo;
        IssueNoSeriesCode := NewIssueNoSeriesCode;
        IssueNoSeriesEnabled := GenerateIssueNo;
    end;

    local procedure DescribeSelection()
    var
        Sel: Record "Print Layout Selection";
    begin
        Clear(SelectionDescription);
        Clear(SelectionOrdering);
        if Sel.Get(PrintLayoutSelectionCode) then begin
            SelectionDescription := Sel.Description;
            SelectionOrdering := Sel."Layout Ordering";
        end;
    end;

    // ----------------------------------------------------------- document texts
    local procedure BuildCompanyAddress(): Text
    var
        Lines: List of [Text];
    begin
        AddIfNotBlank(Lines, CompanyInfo.Address);
        AddIfNotBlank(Lines, CompanyInfo."Address 2");
        AddIfNotBlank(Lines, CompanyInfo.City);
        if CompanyInfo."Phone No." <> '' then
            Lines.Add('Telephone: ' + CompanyInfo."Phone No.");
        if CompanyInfo."Fax No." <> '' then
            Lines.Add('Fax: ' + CompanyInfo."Fax No.");
        if CompanyInfo."E-Mail" <> '' then
            Lines.Add('E-mail: ' + CompanyInfo."E-Mail");
        exit(JoinLines(Lines));
    end;

    // All lines of the document that is being printed (same template / batch / document no. and the user's filters).
    local procedure SetDocumentLineFilters(var JnlLine: Record "Item Journal Line")
    begin
        JnlLine.Reset();
        JnlLine.CopyFilters(Header);
        JnlLine.SetRange("Journal Template Name", Header."Journal Template Name");
        JnlLine.SetRange("Journal Batch Name", Header."Journal Batch Name");
        JnlLine.SetRange("Document No.", Header."Document No.");
    end;

    local procedure BuildDocumentTexts()
    var
        JnlLine: Record "Item Journal Line";
        Location: Record Location;
    begin
        Clear(NoteText);
        Clear(DocPostingDate);
        CompanyNameText := CompanyInfo.Name;
        CompanyChineseNameText := CompanyInfo."Company chinese Name";

        SetDocumentLineFilters(JnlLine);
        if not JnlLine.FindSet() then
            exit;

        // The first line of the document decides the company name and the date.
        DocPostingDate := JnlLine."Posting Date";
        if IsHCPSALocation(JnlLine."Location Code") then
            if Location.Get(JnlLine."Location Code") then begin
                if Location."HCPSA English Name" <> '' then
                    CompanyNameText := Location."HCPSA English Name";
                if Location."HCPSA Chinese Name" <> '' then
                    CompanyChineseNameText := Location."HCPSA Chinese Name";
            end;

        // The note is printed once per document: the first line that has a note.
        repeat
            if NoteText = '' then
                NoteText := JnlLine.GetHCPNote();
        until (JnlLine.Next() = 0) or (NoteText <> '');
    end;

    local procedure IsHCPSALocation(LocationCode: Code[10]): Boolean
    begin
        exit(UpperCase(DelChr(LocationCode, '<>', ' ')) = HCPSALocationCodeTxt);
    end;

    // ----------------------------------------------------------- copies (same concept as Combined Sales Invoice)
    local procedure BuildLayoutInstances()
    var
        SelLine: Record "Print Layout Selection Line";
        SeqNo: Integer;
    begin
        TempLayoutInstance.Reset();
        TempLayoutInstance.DeleteAll();
        SelLine.SetCurrentKey("Selection Code", "Line No.");
        SelLine.SetRange("Selection Code", PrintLayoutSelectionCode);
        if SelLine.FindSet() then
            repeat
                SeqNo += 1;
                TempLayoutInstance.Init();
                TempLayoutInstance."Sequence No." := SeqNo;
                TempLayoutInstance."Layout No." := SelLine."Layout No.";
                TempLayoutInstance."Suppress Page Break" := not FirstCopyPrinted;
                FirstCopyPrinted := true;
                SetLayoutFlags(TempLayoutInstance);
                TempLayoutInstance.Insert();
            until SelLine.Next() = 0;
    end;

    // Layout No. follows the Layout Ordering of the print layout selection:
    // 1 EGM | 2-5 WOS1-WOS4 | 6-9 WOE1-WOE4
    local procedure SetLayoutFlags(var Buf: Record "IJ Layout Buffer" temporary)
    begin
        Buf."Document Title" := 'WRITTEN OFF MEMO';
        case Buf."Layout No." of
            7: // EGM - Exchange Goods Memo
                Buf."Document Title" := 'EXCHANGE GOODS MEMO';
            8: // WOS1 - Pharmaceutical Product
                begin
                    Buf."Show Pharma Stamp" := true;
                    Buf."Show Chop Box" := true;
                    Buf."Stamp Number" := '1';
                end;
            9: // WOS2 - POISON + doctor / pharmacist block
                begin
                    Buf."Show Poison Block" := true;
                    Buf."Show Chop Box" := true;
                    Buf."Stamp Number" := '2';
                end;
            10, 11: // WOS3, WOS4 - plain
                ;
            12: // WOE1 - recall box + Pharmaceutical Product
                begin
                    Buf."Show Recall Box" := true;
                    Buf."Show Pharma Stamp" := true;
                    Buf."Show Chop Box" := true;
                    Buf."Stamp Number" := '1';
                end;
            13: // WOE2 - recall box + POISON + doctor / pharmacist block
                begin
                    Buf."Show Recall Box" := true;
                    Buf."Show Poison Block" := true;
                    Buf."Show Chop Box" := true;
                    Buf."Stamp Number" := '2';
                end;
            14, 15: // WOE3, WOE4 - plain
                ;
        end;
    end;

    // ----------------------------------------------------------- printed lines
    local procedure BuildPrintLines()
    var
        JnlLine: Record "Item Journal Line";
        JnlRemarks: Record "Item Journal Remarks";
        RowNo: Integer;
    begin
        TempPrintLine.Reset();
        TempPrintLine.DeleteAll();
        SetDocumentLineFilters(JnlLine);
        if not JnlLine.FindSet() then
            exit;

        repeat
            RowNo += 1;
            TempPrintLine.Init();
            TempPrintLine."Row No." := RowNo;
            TempPrintLine."Row Type" := 1;
            TempPrintLine."Issue No." := GetIssueNo(JnlLine);
            TempPrintLine."Product Code" := CopyStr(JnlLine."Item No.", 1, MaxStrLen(TempPrintLine."Product Code"));
            if JnlLine."Location Code" <> '' then
                TempPrintLine."Product Code 2" := CopyStr(StrSubstNo('( %1 )', JnlLine."Location Code"), 1, MaxStrLen(TempPrintLine."Product Code 2"));
            TempPrintLine.Description := CopyStr(JnlLine.Description, 1, MaxStrLen(TempPrintLine.Description));
            TempPrintLine.Quantity := JnlLine.Quantity;
            if JnlLine."HCP Remarks" <> '' then
                if JnlRemarks.Get(JnlLine."HCP Remarks") then
                    TempPrintLine.Remarks := JnlRemarks.Description;
            TempPrintLine.Insert();

            AddTrackingRows(RowNo, JnlLine);
        until JnlLine.Next() = 0;
    end;

    // Keeps the number on the line, so every copy of the memo and every reprint shows the same issue no.
    local procedure GetIssueNo(var JnlLine: Record "Item Journal Line"): Code[20]
    var
        NoSeries: Codeunit "No. Series";
        UsageDate: Date;
    begin
        if JnlLine."HCP Issue No." <> '' then
            exit(JnlLine."HCP Issue No.");
        if not GenerateIssueNo then
            exit('');
        UsageDate := JnlLine."Posting Date";
        if UsageDate = 0D then
            UsageDate := WorkDate();
        JnlLine."HCP Issue No." := NoSeries.GetNextNo(IssueNoSeriesCode, UsageDate);
        JnlLine.Modify(false);
        exit(JnlLine."HCP Issue No.");
    end;

    local procedure AddTrackingRows(var RowNo: Integer; JnlLine: Record "Item Journal Line")
    var
        ReservEntry: Record "Reservation Entry";
        LotKeys: List of [Text];
        SerialNos: List of [Text];
        LotQty: Dictionary of [Text, Decimal];
        LotExpiry: Dictionary of [Text, Date];
        LotSN: Text;
        QtyPerUoM: Decimal;
        i: Integer;
    begin
        if JnlLine."Item No." = '' then
            exit;
        ReservEntry.SetRange("Source Type", Database::"Item Journal Line");
        ReservEntry.SetRange("Source ID", JnlLine."Journal Template Name");
        ReservEntry.SetRange("Source Batch Name", JnlLine."Journal Batch Name");
        ReservEntry.SetRange("Source Ref. No.", JnlLine."Line No.");
        QtyPerUoM := JnlLine."Qty. per Unit of Measure";
        if QtyPerUoM = 0 then
            QtyPerUoM := 1;

        if ReservEntry.FindSet() then
            repeat
                // Lot and serial no. are printed on separate lines.
                if (ReservEntry."Serial No." <> '') and not SerialNos.Contains(ReservEntry."Serial No.") then
                    SerialNos.Add(ReservEntry."Serial No.");
                LotSN := ReservEntry."Lot No.";
                if LotSN <> '' then begin
                    if not LotQty.ContainsKey(LotSN) then begin
                        LotKeys.Add(LotSN);
                        LotQty.Add(LotSN, 0);
                        LotExpiry.Add(LotSN, GetLotExpirationDate(JnlLine, LotSN, ReservEntry."Expiration Date"));
                    end;
                    LotQty.Set(LotSN, LotQty.Get(LotSN) + Abs(ReservEntry."Quantity (Base)") / QtyPerUoM);
                end;
            until ReservEntry.Next() = 0;

        for i := 1 to LotKeys.Count() do begin
            LotSN := LotKeys.Get(i);
            RowNo += 1;
            TempPrintLine.Init();
            TempPrintLine."Row No." := RowNo;
            TempPrintLine."Row Type" := 2;
            TempPrintLine.Description := CopyStr(BuildTrackingText(LotSN, LotExpiry.Get(LotSN), LotQty.Get(LotSN), LotKeys.Count() > 1), 1, MaxStrLen(TempPrintLine.Description));
            TempPrintLine.Insert();
        end;

        // Row Type 3 = Serial no. line (printed in bold under the lot line)
        if SerialNos.Count() > 0 then begin
            RowNo += 1;
            TempPrintLine.Init();
            TempPrintLine."Row No." := RowNo;
            TempPrintLine."Row Type" := 3;
            TempPrintLine.Description := CopyStr('Serial no. : ' + JoinText(SerialNos, ', '), 1, MaxStrLen(TempPrintLine.Description));
            TempPrintLine.Insert();
        end;
    end;

    local procedure JoinText(Values: List of [Text]; Separator: Text): Text
    var
        Result: Text;
        Value: Text;
    begin
        foreach Value in Values do begin
            if Result <> '' then
                Result += Separator;
            Result += Value;
        end;
        exit(Result);
    end;

    local procedure BuildTrackingText(LotSN: Text; ExpirationDate: Date; Qty: Decimal; ShowQty: Boolean): Text
    var
        Result: Text;
    begin
        Result := 'Lot / SN : ' + LotSN;
        if ExpirationDate <> 0D then
            Result += '   Expiry : ' + Format(ExpirationDate, 0, '<Day> <Month Text> <Year4>');
        if ShowQty then
            Result += '   X ' + Format(Qty, 0, '<Precision,0:2><Standard Format,0>');
        exit(Result);
    end;

    // ----------------------------------------------------------- helpers
    local procedure AddIfNotBlank(var Lines: List of [Text]; Value: Text)
    begin
        if Value <> '' then
            Lines.Add(Value);
    end;

    local procedure JoinLines(Lines: List of [Text]): Text
    var
        Builder: TextBuilder;
        i: Integer;
    begin
        for i := 1 to Lines.Count() do begin
            if i > 1 then
                Builder.AppendLine();
            Builder.Append(Lines.Get(i));
        end;
        exit(Builder.ToText());
    end;
    // Outbound item tracking lines (exchange / write-off) often have no expiration date on the reservation entry,
    // so fall back to the expiration date recorded on the item ledger entries of the same lot.
    local procedure GetLotExpirationDate(JnlLine: Record "Item Journal Line"; LotNo: Text; ReservExpiry: Date): Date
    var
        ItemLedgEntry: Record "Item Ledger Entry";
    begin
        if ReservExpiry <> 0D then
            exit(ReservExpiry);
        ItemLedgEntry.SetRange("Item No.", JnlLine."Item No.");
        ItemLedgEntry.SetRange("Variant Code", JnlLine."Variant Code");
        ItemLedgEntry.SetRange("Lot No.", CopyStr(LotNo, 1, MaxStrLen(ItemLedgEntry."Lot No.")));
        ItemLedgEntry.SetFilter("Expiration Date", '<>%1', 0D);
        if ItemLedgEntry.FindFirst() then
            exit(ItemLedgEntry."Expiration Date");
        exit(0D);
    end;
}
