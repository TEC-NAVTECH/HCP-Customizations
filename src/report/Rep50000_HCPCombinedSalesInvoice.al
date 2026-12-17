report 50000 "HCP Combined Sales Invoice"
{
    Caption = 'HCP Combined Sales Invoice';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    PreviewMode = PrintLayout;
    DefaultRenderingLayout = CombinedInvoiceRdlc;

    dataset
    {
        dataitem(Header; "Sales Invoice Header")
        {
            RequestFilterFields = "No.", "Sell-to Customer No.", "Posting Date";

            column(CompanyInfo_Name; CompanyInfo.Name)
            {
            }
            column(CompanyInfo_Name2; CompanyInfo."Company chinese Name")
            {
            }
            column(CompanyInfo_AddressText; CompanyAddressText)
            {
            }
            column(CompanyInfo_Picture; CompanyInfo.Picture)
            {
            }
            column(Header_No; "No.")
            {
            }
            column(Header_DocumentDate; "Document Date")
            {
            }
            column(Header_SoldToText; SoldToText)
            {
            }
            column(Header_ShipToText; ShipToText)
            {
            }
            column(Header_SoldToName; SoldToName)
            {
            }
            column(Header_SoldToChinese; SoldToChinese)
            {
            }
            column(Header_SoldToRest; SoldToRest)
            {
            }
            column(Header_ShipToName; ShipToName)
            {
            }
            column(Header_ShipToChinese; ShipToChinese)
            {
            }
            column(Header_ShipToRest; ShipToRest)
            {
            }
            column(Header_PhoneNo; PhoneNoText)
            {
            }
            column(Header_OrderNo; OrderNoText)
            {
            }
            column(Header_CustomerNo; "Sell-to Customer No.")
            {
            }
            column(Header_SalespersonCode; "Salesperson Code")
            {
            }
            column(Header_PORef; "External Document No.")
            {
            }
            column(Header_ShipmentDate; "Shipment Date")
            {
            }
            column(Header_PaymentTerms; PaymentTermsText)
            {
            }
            column(Header_DueDate; "Due Date")
            {
            }
            column(Header_CurrencyCode; CurrencySymbolText)
            {
            }
            column(Header_WorkDescription; WorkDescriptionText)
            {
            }
            column(Cargo_Receipt_Remarks; RemarksRec.Description)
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
                column(LayoutInstance_SoldToLabel; TempLayoutInstance."Sold-To Label")
                {
                }
                column(LayoutInstance_StampCaption; TempLayoutInstance."Stamp Caption")
                {
                }
                column(LayoutInstance_StampNumber; TempLayoutInstance."Stamp Number")
                {
                }
                column(LayoutInstance_TotalAmount; TempLayoutInstance."Total Amount")
                {
                }
                column(LayoutInstance_ShowPricing; TempLayoutInstance."Show Pricing")
                {
                }
                column(LayoutInstance_ShowOrderForm; TempLayoutInstance."Show Order Form Style")
                {
                }
                column(LayoutInstance_ShowSignature; TempLayoutInstance."Show Signature Block")
                {
                }
                column(LayoutInstance_ShowTotalBox; TempLayoutInstance."Show Total Box")
                {
                }
                column(LayoutInstance_ShowTotalValue; TempLayoutInstance."Show Total Value")
                {
                }
                column(LayoutInstance_StampBoxed; TempLayoutInstance."Stamp Boxed")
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
                    column(PrintLine_LineNoText; TempPrintLine."Line No. Text")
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
                    column(PrintLine_UnitPrice; TempPrintLine."Unit Price")
                    {
                    }
                    column(PrintLine_UomText; TempPrintLine."UOM Text")
                    {
                    }
                    column(PrintLine_Quantity; TempPrintLine.Quantity)
                    {
                    }
                    column(PrintLine_Amount; TempPrintLine.Amount)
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
                    BuildPrintLines(TempLayoutInstance."Layout No.");
                end;
            }
            trigger OnAfterGetRecord()
            var

            begin
                BuildDocumentTexts();
                BuildLayoutInstances();
                Clear(RemarksRec);
                if Header.Remarks <> '' then
                    if RemarksRec.Get(Header.Remarks) then;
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
                        Caption = 'Invoice Type';
                        ApplicationArea = All;
                        TableRelation = "Print Layout Selection".Code where("Report ID" = const(50000));
                        ToolTip = 'Specifies which layouts are printed for each invoice, and in what order.';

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
                    field(GovernmentTypeCtrl; GovernmentType)
                    {
                        Caption = 'Gov''t / Non-Gov''t';
                        ApplicationArea = All;
                        OptionCaption = 'Non-Gov''t,Gov''t';
                        ToolTip = 'Specifies whether this is a government invoice. Item comments are printed only when Gov''t is selected.';
                    }
                }
            }
        }
    }
    rendering
    {
        layout(CombinedInvoiceRdlc)
        {
            Type = RDLC;
            LayoutFile = './src/ReportLayout/CombinedSalesInvoice7_1_1.rdl';
            Caption = 'Combined Sales Invoice (RDLC)';
            Summary = 'Prints every selected layout for the document in one job.';
        }
    }
    var
        CompanyInfo: Record "Company Information";
        TempLayoutInstance: Record "Layout Instance Buffer" temporary;
        TempPrintLine: Record "Invoice Print Line Buffer" temporary;
        FormatAddr: Codeunit "Format Address";
        PrintLayoutSelectionCode: Code[20];
        SelectionDescription: Text[100];
        SelectionOrdering: Text[50];
        GovernmentType: Option NonGov,Gov;   // default: Non-Gov't
        CompanyAddressText: Text;
        SoldToText: Text;
        ShipToText: Text;
        SoldToName: Text;
        SoldToChinese: Text;
        SoldToRest: Text;
        ShipToName: Text;
        ShipToChinese: Text;
        ShipToRest: Text;
        PhoneNoText: Text[30];
        OrderNoText: Text[35];
        PaymentTermsText: Text[100];
        CurrencySymbolText: Text[20];
        WorkDescriptionText: Text;
        FirstCopyPrinted: Boolean;
        SelectionRequiredErr: Label 'Choose an Invoice Type before printing.';
        SelectionEmptyErr: Label 'Invoice Type %1 has no layouts set up.', Comment = '%1 = selection code';
        RemarksRec: record Remarks;

    trigger OnInitReport()
    begin
        CompanyInfo.Get();
        // NOTE: Company Information."Picture" is a Media field in current BC, so it
        // loads without CalcFields. If your version still has it as a BLOB, add
        CompanyInfo.CalcFields(Picture);
        // here or the logo prints blank.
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
    end;

    procedure SetPrintLayoutSelection(NewCode: Code[20])
    begin
        PrintLayoutSelectionCode := NewCode;
        DescribeSelection();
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

    local procedure BuildDocumentTexts()
    var
        PaymentTerms: Record "Payment Terms";
    begin
        SoldToText := BuildSoldToText();
        ShipToText := BuildShipToText();
        BuildAddressParts();
        // The ship-to phone no. is already printed in the Ship To block, so do not print it a second time.
        if Header."Ship-to Phone No." <> '' then
            PhoneNoText := ''
        else
            PhoneNoText := GetPhoneNo();
        OrderNoText := Header."Order No.";
        Clear(PaymentTermsText);
        if PaymentTerms.Get(Header."Payment Terms Code") then
            PaymentTermsText := PaymentTerms.Description;
        CurrencySymbolText := GetCurrencySymbol(Header."Currency Code");
        WorkDescriptionText := GetWorkDescription();
    end;

    local procedure GetPhoneNo(): Text[30]
    var
        ShipToAddress: Record "Ship-to Address";
        Cust: Record Customer;
    begin
        if Header."Ship-to Code" <> '' then
            if ShipToAddress.Get(Header."Sell-to Customer No.", Header."Ship-to Code") then
                if ShipToAddress."Phone No." <> '' then
                    exit(ShipToAddress."Phone No.");
        if Cust.Get(Header."Sell-to Customer No.") then
            exit(Cust."Phone No.");
        exit('');
    end;

    local procedure GetCurrencySymbol(CurrencyCode: Code[10]): Text[20]
    var
        Currency: Record Currency;
        GLSetup: Record "General Ledger Setup";
    begin
        if CurrencyCode = '' then begin
            GLSetup.Get();
            if GLSetup."LCY Print Symbol" <> '' then
                exit(GLSetup."LCY Print Symbol");
            exit(GLSetup."LCY Code");
        end;
        if Currency.Get(CurrencyCode) then
            if Currency."Print Symbol" <> '' then
                exit(Currency."Print Symbol");
        exit(CurrencyCode);
    end;

    local procedure GetWorkDescription(): Text
    var
        TypeHelper: Codeunit "Type Helper";
        InStr: InStream;
    begin
        Header.CalcFields("Work Description");
        if not Header."Work Description".HasValue() then
            exit('');
        Header."Work Description".CreateInStream(InStr, TextEncoding::UTF8);
        exit(TypeHelper.ReadAsTextWithSeparator(InStr, ' '));
    end;
    // ----------------------------------------------------------- copies
    local procedure BuildLayoutInstances()
    var
        SelLine: Record "Print Layout Selection Line";
        SeqNo: Integer;
    begin
        TempLayoutInstance.Reset();
        TempLayoutInstance.DeleteAll();
        Header.CalcFields(Amount);
        SelLine.SetCurrentKey("Selection Code", "Line No.");
        SelLine.SetRange("Selection Code", PrintLayoutSelectionCode);
        if SelLine.FindSet() then
            repeat
                SeqNo += 1;
                TempLayoutInstance.Init();
                TempLayoutInstance."Sequence No." := SeqNo;
                TempLayoutInstance."Layout No." := SelLine."Layout No.";
                TempLayoutInstance."Total Amount" := Header.Amount;
                TempLayoutInstance."Suppress Page Break" := not FirstCopyPrinted;
                FirstCopyPrinted := true;
                SetLayoutFlags(TempLayoutInstance);
                TempLayoutInstance.Insert();
            until SelLine.Next() = 0;
    end;

    local procedure SetLayoutFlags(var Buf: Record "Layout Instance Buffer" temporary)
    begin
        // Defaults shared by layouts 1-5 (the INVOICE family).
        Buf."Document Title" := 'INVOICE';
        Buf."Sold-To Label" := 'SOLD TO :';
        Buf."Show Pricing" := true;
        Buf."Show Total Box" := true;
        Buf."Show Total Value" := true;
        case Buf."Layout No." of
            1: // Cargo Receipt
                begin
                    Buf."Stamp Caption" := 'CARGO RECEIPT';
                    Buf."Stamp Number" := '(1)';
                end;
            2: // Pharmaceutical Product - no prices, no TOTAL box
                begin
                    Buf."Stamp Caption" := 'Pharmaceutical Product';
                    Buf."Stamp Number" := '(2)';
                    Buf."Show Pricing" := false;
                    Buf."Show Total Box" := false;
                    Buf."Show Total Value" := false;
                end;
            3: // Poison - no prices, boxed stamp, doctor/pharmacist signature block
                begin
                    Buf."Stamp Caption" := 'POISON';
                    Buf."Stamp Number" := '(3)';
                    Buf."Show Pricing" := false;
                    Buf."Show Total Box" := false;
                    Buf."Show Total Value" := false;
                    Buf."Show Signature Block" := true;
                    Buf."Stamp Boxed" := true;
                end;
            4: // Original
                begin
                    Buf."Stamp Caption" := 'ORIGINAL';
                    Buf."Stamp Number" := '(4)';
                end;
            5: // Warehouse - no ship date / terms / due date, no prices, no total, no footer wording (RDL: layout 5)
                begin
                    Buf."Stamp Caption" := '';
                    Buf."Stamp Number" := '(5)';
                    Buf."Show Pricing" := false;
                    Buf."Show Total Box" := false;
                    Buf."Show Total Value" := false;
                end;
            6: // Order Form - different document altogether
                begin
                    Buf."Document Title" := 'ORDER FORM';
                    Buf."Sold-To Label" := 'Order by :';
                    Buf."Stamp Caption" := 'Order Form';
                    Buf."Stamp Number" := '';
                    Buf."Show Pricing" := false;
                    Buf."Show Order Form Style" := true;
                    Buf."Show Total Box" := false;
                    Buf."Show Total Value" := false;
                end;
        end;
    end;
    // ----------------------------------------------------------- printed lines
    local procedure BuildPrintLines(LayoutNo: Integer)
    var
        InvLine: Record "Sales Invoice Line";
        RowNo: Integer;
        DisplayLineNo: Integer;


        DescriptionText: Text;
    begin
        TempPrintLine.Reset();
        TempPrintLine.DeleteAll();
        InvLine.SetRange("Document No.", Header."No.");
        // InvLine.SetFilter(Type, '<>%1', InvLine.Type::" ");
        if not InvLine.FindSet() then
            exit;

        repeat
            RowNo += 1;
            DescriptionText := InvLine.Description;
            if InvLine."Description 2" <> '' then
                DescriptionText += ' ' + InvLine."Description 2";

            TempPrintLine.Init();
            TempPrintLine."Row No." := RowNo;
            TempPrintLine."Row Type" := 1;
            if InvLine.Type <> InvLine.Type::" " then begin
                DisplayLineNo += 1;
                TempPrintLine."Line No. Text" := Format(DisplayLineNo);
            end;
            TempPrintLine."Product Code" := CopyStr(InvLine."No.", 1, MaxStrLen(TempPrintLine."Product Code"));
            if (LayoutNo <> 6) and (InvLine."Location Code" <> '') then
                TempPrintLine."Product Code 2" := CopyStr(StrSubstNo('( %1 )', InvLine."Location Code"), 1, MaxStrLen(TempPrintLine."Product Code 2"));
            TempPrintLine.Description := CopyStr(DescriptionText, 1, MaxStrLen(TempPrintLine.Description));
            TempPrintLine."Unit Price" := InvLine."Unit Price";
            if LayoutNo <> 6 then
                TempPrintLine."UOM Text" := CopyStr(InvLine."Unit of Measure", 1, 3);
            TempPrintLine.Quantity := InvLine.Quantity;
            TempPrintLine.Amount := InvLine.Amount;
            TempPrintLine.Insert();

            if LayoutNo <> 6 then begin
                // No item discount line on layout 2 (Pharmaceutical Product) and layout 3 (Poison).
                if (LayoutNo <> 2) and (LayoutNo <> 3) then
                    AddItemDiscountRow(RowNo, InvLine."Line No.", InvLine);
                AddTrackingRows(RowNo, InvLine);
                AddItemCommentRows(RowNo, InvLine."Line No.");
                AddItemCardCommentRows(RowNo, InvLine);

            end;
        until InvLine.Next() = 0;

    end;

    // local procedure BuildDiscountText(InvLine: Record "Sales Invoice Line"): Text
    // begin
    //     if InvLine."Line Discount %" <= 0 then
    //         exit('');

    //     exit('Item discount % ' + Format(InvLine."Line Discount %", 0, '<Precision,0:2><Standard Format,0>'));
    // end;

    // local procedure GetDiscountAmount(InvLine: Record "Sales Invoice Line"): Decimal
    // begin
    //     if InvLine."Line Discount %" <= 0 then
    //         exit(0);

    //     exit(InvLine."Line Discount Amount");
    // end;

    local procedure AddCommentRows(var RowNo: Integer; PreviousItemLineNo: Integer)
    var
        CommentLine: Record "Sales Invoice Line";
    begin
        CommentLine.Reset();
        CommentLine.SetRange("Document No.", Header."No.");
        CommentLine.SetFilter("Line No.", '>%1', PreviousItemLineNo);
        CommentLine.SetCurrentKey("Document No.", "Line No.");
        if not CommentLine.FindSet() then
            exit;
        repeat
            // ---------------------------------------------------
            // Only process Comment lines.
            // Stop when the next normal invoice line is reached.
            // ---------------------------------------------------
            if CommentLine.Type <> CommentLine.Type::" " then
                exit;
            if CommentLine.Description <> '' then begin
                RowNo += 1;
                TempPrintLine.Init();
                // Row Type 3 = Comment
                TempPrintLine."Row Type" := 3;
                TempPrintLine."Row No." := RowNo;
                TempPrintLine.Description := CopyStr(CommentLine.Description, 1,
                        MaxStrLen(
                            TempPrintLine.Description));
                TempPrintLine.Insert();
            end;
        until CommentLine.Next() = 0;
    end;

    local procedure AddItemCommentRows(var RowNo: Integer; PreviousItemLineNo: Integer)
    var
        CommentLine: Record "Sales Comment Line";
    begin

        CommentLine.Reset();
        CommentLine.SetRange(commentline."Document Type", commentline."Document Type"::"Posted Invoice");
        CommentLine.SetRange("No.", Header."No.");
        CommentLine.SetFilter("Document Line No.", '=%1', PreviousItemLineNo);
        //CommentLine.SetCurrentKey("Document No.", "Line No.");
        if not CommentLine.FindSet() then
            exit;
        repeat
            // ---------------------------------------------------
            // Only process Comment lines.
            // Stop when the next normal invoice line is reached.
            // ---------------------------------------------------

            if CommentLine.Comment <> '' then begin
                RowNo += 1;
                TempPrintLine.Init();
                // Row Type 3 = Comment
                TempPrintLine."Row Type" := 3;
                TempPrintLine."Row No." := RowNo;
                TempPrintLine.Description := CopyStr(CommentLine.Comment, 1,
                        MaxStrLen(
                            TempPrintLine.Description));
                TempPrintLine.Insert();
            end;
        until CommentLine.Next() = 0;
    end;

    // Comments entered on the item card (Comment Line, Table Name = Item), printed under the item line.
    local procedure AddItemCardCommentRows(var RowNo: Integer; InvLine: Record "Sales Invoice Line")
    var
        ItemCommentLine: Record "Comment Line";
    begin
        // Item comments are printed only for Gov't invoices.
        if GovernmentType <> GovernmentType::Gov then
            exit;
        if InvLine.Type <> InvLine.Type::Item then
            exit;
        if InvLine."No." = '' then
            exit;
        ItemCommentLine.SetRange("Table Name", ItemCommentLine."Table Name"::Item);
        ItemCommentLine.SetRange("No.", InvLine."No.");
        if ItemCommentLine.FindSet() then
            repeat
                if ItemCommentLine.Comment <> '' then begin
                    RowNo += 1;
                    TempPrintLine.Init();
                    // Row Type 3 = Comment (same style as the other comment rows)
                    TempPrintLine."Row No." := RowNo;
                    TempPrintLine."Row Type" := 3;
                    TempPrintLine.Description := CopyStr(ItemCommentLine.Comment, 1, MaxStrLen(TempPrintLine.Description));
                    TempPrintLine.Insert();
                end;
            until ItemCommentLine.Next() = 0;
    end;

    local procedure AddItemDiscountRow(var RowNo: Integer; PreviousItemLineNo: Integer; pInvLine: Record "Sales Invoice Line")
    begin
        if pInvLine."Line Discount %" <= 0 then
            exit;

        RowNo += 1;
        TempPrintLine.Init();
        TempPrintLine."Row No." := RowNo;
        TempPrintLine."Row Type" := 4;
        TempPrintLine.Description :=
            'Item discount %   ' + Format(pInvLine."Line Discount %", 0, '<Precision,0:2><Standard Format,0>') +
            '                 ( ' + Format(pInvLine."Line Discount Amount", 0, '<Precision,2:2><Standard Format,0>') + ')';
        TempPrintLine.Insert();
    end;

    local procedure AddTrackingRows(var RowNo: Integer; InvLine: Record "Sales Invoice Line")
    var
        ValueEntry: Record "Value Entry";
        ItemLedgEntry: Record "Item Ledger Entry";
        TempItemLedgEntry: Record "Item Ledger Entry" temporary;
        LotKeys: List of [Text];
        SerialNos: List of [Text];
        SerialExpiry: Dictionary of [Text, Date];
        LotQty: Dictionary of [Text, Decimal];
        LotExpiry: Dictionary of [Text, Date];
        LotSN: Text;
        i: Integer;
    begin
        if InvLine.Type <> InvLine.Type::Item then
            exit;
        ValueEntry.SetRange("Document No.", InvLine."Document No.");
        ValueEntry.SetRange("Document Line No.", InvLine."Line No.");
        ValueEntry.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Sale);
        valueEntry.SetRange("Document Type", valueEntry."Document Type"::"Sales Invoice");
        if ValueEntry.FindSet() then
            repeat
                if not TempItemLedgEntry.Get(ValueEntry."Item Ledger Entry No.") then
                    if ItemLedgEntry.Get(ValueEntry."Item Ledger Entry No.") then begin
                        TempItemLedgEntry := ItemLedgEntry;
                        TempItemLedgEntry.Insert();
                    end;
            until ValueEntry.Next() = 0;
        if TempItemLedgEntry.FindSet() then
            repeat
                // Lot and serial no. are printed on separate lines.
                if (TempItemLedgEntry."Serial No." <> '') and not SerialNos.Contains(TempItemLedgEntry."Serial No.") then begin
                    SerialNos.Add(TempItemLedgEntry."Serial No.");
                    SerialExpiry.Add(TempItemLedgEntry."Serial No.", TempItemLedgEntry."Expiration Date");
                end;
                LotSN := TempItemLedgEntry."Lot No.";
                if LotSN <> '' then begin
                    if not LotQty.ContainsKey(LotSN) then begin
                        LotKeys.Add(LotSN);
                        LotQty.Add(LotSN, 0);
                        LotExpiry.Add(LotSN, TempItemLedgEntry."Expiration Date");
                    end;
                    // Sales entries are stored with a negative quantity.
                    LotQty.Set(LotSN, LotQty.Get(LotSN) - TempItemLedgEntry.Quantity);
                end;
            until TempItemLedgEntry.Next() = 0;
        for i := 1 to LotKeys.Count() do begin
            LotSN := LotKeys.Get(i);
            RowNo += 1;
            TempPrintLine.Init();
            TempPrintLine."Row No." := RowNo;
            TempPrintLine."Row Type" := 2;
            TempPrintLine.Description := CopyStr(BuildTrackingText(LotSN, LotExpiry.Get(LotSN), LotQty.Get(LotSN)), 1, MaxStrLen(TempPrintLine.Description));
            TempPrintLine.Insert();
        end;

        // Serial no. rows follow the lot layout (row type 2); Exp is printed only when there is an expiry date.
        for i := 1 to SerialNos.Count() do begin
            RowNo += 1;
            TempPrintLine.Init();
            TempPrintLine."Row No." := RowNo;
            TempPrintLine."Row Type" := 2;
            TempPrintLine.Description := CopyStr(BuildSerialText(SerialNos.Get(i), SerialExpiry.Get(SerialNos.Get(i))), 1, MaxStrLen(TempPrintLine.Description));
            TempPrintLine.Insert();
        end;
    end;

    local procedure BuildSerialText(SerialNo: Text; ExpirationDate: Date): Text
    var
        Result: Text;
    begin
        Result := 'Serial no. : ' + SerialNo;
        if ExpirationDate <> 0D then
            Result += '   Exp : ' + Format(ExpirationDate, 0, '<Day> <Month Text,3> <Year4>');
        exit(Result);
    end;

    local procedure BuildTrackingText(LotSN: Text; ExpirationDate: Date; Qty: Decimal): Text
    var
        Result: Text;
    begin
        Result := 'Lot / SN : ' + LotSN;
        if ExpirationDate <> 0D then
            Result += '   Exp : ' + Format(ExpirationDate, 0, '<Day> <Month Text,3> <Year4>');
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

    // Sold To: name + Chinese name, name 2, address, address 2
    local procedure BuildSoldToText(): Text
    var
        Lines: List of [Text];
    begin
        AddIfNotBlank(Lines, NameWithChineseName(Header."Sell-to Customer Name", Header."Sell-to Chinese Name"));
        AddIfNotBlank(Lines, Header."Sell-to Customer Name 2");
        AddIfNotBlank(Lines, Header."Sell-to Address");
        AddIfNotBlank(Lines, Header."Sell-to Address 2");
        exit(JoinLines(Lines));
    end;

    // Ship To: name + Chinese name, name 2, address, address 2, contact, phone no.
    local procedure BuildShipToText(): Text
    var
        Lines: List of [Text];
    begin
        AddIfNotBlank(Lines, NameWithChineseName(Header."Ship-to Name", Header."Ship-to Chinese Name"));
        AddIfNotBlank(Lines, Header."Ship-to Name 2");
        AddIfNotBlank(Lines, Header."Ship-to Address");
        AddIfNotBlank(Lines, Header."Ship-to Address 2");
        AddIfNotBlank(Lines, Header."Ship-to Contact");
        AddIfNotBlank(Lines, Header."Ship-to Phone No.");
        exit(JoinLines(Lines));
    end;

    // Name, Chinese name and the remaining lines are separate so the Chinese name can use its own font size.
    local procedure BuildAddressParts()
    var
        Lines: List of [Text];
    begin
        SoldToName := Header."Sell-to Customer Name";
        SoldToChinese := Header."Sell-to Chinese Name";
        AddIfNotBlank(Lines, Header."Sell-to Customer Name 2");
        AddIfNotBlank(Lines, Header."Sell-to Address");
        AddIfNotBlank(Lines, Header."Sell-to Address 2");
        SoldToRest := JoinLines(Lines);

        Clear(Lines);
        ShipToName := Header."Ship-to Name";
        ShipToChinese := Header."Ship-to Chinese Name";
        AddIfNotBlank(Lines, Header."Ship-to Name 2");
        AddIfNotBlank(Lines, Header."Ship-to Address");
        AddIfNotBlank(Lines, Header."Ship-to Address 2");
        AddIfNotBlank(Lines, Header."Ship-to Contact");
        AddIfNotBlank(Lines, Header."Ship-to Phone No.");
        ShipToRest := JoinLines(Lines);
    end;

    local procedure NameWithChineseName(Name: Text; ChineseName: Text): Text
    begin
        if (Name <> '') and (ChineseName <> '') then
            exit(Name + '  ' + ChineseName);
        if Name <> '' then
            exit(Name);
        exit(ChineseName);
    end;
}
