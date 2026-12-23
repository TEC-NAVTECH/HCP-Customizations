report 50004 "HCP PoisonList"
{
    Caption = 'HCP Poison List';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = HCPPoisonList;
    PreviewMode = PrintLayout;

    dataset
    {
        dataitem(Item; Item)
        {
            DataItemTableView = sorting("No.");
            RequestFilterFields = "No.";
            PrintOnlyIfDetail = true;

            column(No_Item; "No.") { }
            column(name_Item; ItemNoName) { }
            column(UOMText; UOMText) { }
            column(OpeningBalanceQty; OpeningBalanceQty) { }
            column(Name_CompanyInformation; CompanyInformation.Name) { }
            column(PostingDateText; PostingDateText) { }

            dataitem("Item Ledger Entry"; "Item Ledger Entry")
            {
                DataItemLink = "Item No." = field("No.");
                DataItemLinkReference = Item;
                DataItemTableView = SORTING("Item No.", "Posting Date");
                CalcFields = "HCP Note";

                column(Posting_Date; "Posting Date") { }
                column(NatureTransaction; NatureTransaction) { }
                column(SupplierName; SupplierName) { }
                column(InvoiceNo; InvoiceNo) { }
                column(LotSerialNo; LotSerialNo) { }
                column(QtyIn; QtyIn) { }
                column(QtyOut; QtyOut) { }
                column(BalanceQty; BalanceQty) { }
                column(OrderNo; OrderNo) { }

                trigger OnAfterGetRecord()
                begin
                    Clear(QtyIn);
                    Clear(QtyOut);

                    if Quantity > 0 then
                        QtyIn := Quantity
                    else
                        QtyOut := abs(Quantity);

                    BalanceQty += Quantity;

                    Clear(NatureTransaction);
                    Case "Entry Type" of
                        "Entry Type"::Purchase:
                            NatureTransaction := 'PURCHASE';
                        "Entry Type"::Sale:
                            begin
                                if ("Document Type" = "Document Type"::"Sales Invoice") or ("Document Type" = "Document Type"::"Sales Shipment") then
                                    NatureTransaction := 'SALES'
                                else if ("Document Type" = "Document Type"::"Sales Credit Memo") or ("Document Type" = "Document Type"::"Sales Return Receipt") then
                                    NatureTransaction := 'C/N';

                                if ("Source Type" = "Source Type"::Customer) and ("Source No." = 'VH001') then
                                    NatureTransaction := 'SALES-EXPORT';
                            end;
                    End;

                    if StrPos("External Document No.", 'WOM') > 0 then
                        NatureTransaction := 'WOM'
                    else if StrPos("External Document No.", 'EGM') > 0 then
                        NatureTransaction := 'EGM';


                    Clear(SupplierName);
                    if (NatureTransaction = 'WOM') or (NatureTransaction = 'EGM') then begin
                        if "HCP Note".HasValue then begin
                            "HCP Note".CreateInStream(InStr, TextEncoding::UTF8);
                            SupplierName := TypeHelper.ReadAsTextWithSeparator(InStr, TypeHelper.CRLFSeparator());
                        end;
                    end else
                        if ("Source Type" = "Source Type"::Customer) and ("Source No." <> '') then begin
                            if recCustomer.Get("Source No.") then
                                SupplierName := recCustomer.Name;
                        end else if ("Source Type" = "Source Type"::Vendor) and ("Source No." <> '') then
                                if recVendor.Get("Source No.") then
                                    SupplierName := recVendor.Name;


                    Clear(LotSerialNo);
                    if "Lot No." <> '' then
                        LotSerialNo := "Lot No."
                    else if "Serial No." <> '' then
                        LotSerialNo := "Serial No.";


                    Clear(InvoiceNo);
                    ValueEntry.Reset();
                    ValueEntry.SetCurrentKey("Item Ledger Entry No.", "Entry Type");
                    ValueEntry.SetRange("Item Ledger Entry No.", "Entry No.");
                    ValueEntry.SetFilter("Document Type", '%1|%2|%3|%4', ValueEntry."Document Type"::"Sales Invoice",
                                                                         ValueEntry."Document Type"::"Sales Credit Memo",
                                                                         ValueEntry."Document Type"::"Purchase Invoice",
                                                                         ValueEntry."Document Type"::"Purchase Credit Memo");
                    if ValueEntry.FindFirst() then
                        InvoiceNo := ValueEntry."Document No."
                    else
                        InvoiceNo := "External Document No.";


                    Clear(OrderNo);
                    Case "Document Type" of
                        "Document Type"::"Sales Shipment":
                            begin
                                SalesShptHeader.Reset();
                                SalesShptHeader.SetRange("No.", "Document No.");
                                if SalesShptHeader.FindFirst() then
                                    OrderNo := SalesShptHeader."Order No.";
                            end;

                        "Document Type"::"Purchase Receipt":
                            begin
                                PurchRcptHeader.Reset();
                                PurchRcptHeader.SetRange("No.", "Document No.");
                                if PurchRcptHeader.FindFirst() then
                                    OrderNo := PurchRcptHeader."Order No.";
                            end;
                    End;
                end;


                trigger OnPreDataItem()
                begin
                    if PostingDateFilter <> '' then
                        SetFilter("Posting Date", PostingDateFilter);

                    if LocationCodeFilter <> '' then
                        SetFilter("Location Code", LocationCodeFilter);

                    if DOHOption = DOHOption::DOH then
                        SetFilter("External Document No.", 'EDP*')
                    else
                        SetFilter("External Document No.", '<>%1*', 'EDP');
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Clear(OpeningBalanceQty);
                Clear(BalanceQty);

                if vStartDate <> 0D then begin
                    vItem.Reset;
                    vItem.SetRange("No.", "No.");
                    vItem.SetFilter("Date Filter", '..%1', vStartDate - 1);
                    if vItem.FindFirst() then begin
                        vItem.CalcFields(Inventory);
                        OpeningBalanceQty := vItem.Inventory;
                        BalanceQty := vItem.Inventory;
                    end;
                end;


                Clear(UOMText);
                if UnitOfMeasure.Get("Base Unit of Measure") then
                    UOMText := 'UNIT OF QTY - ' + UnitOfMeasure.Description;

                Clear(ItemNoName);
                ItemNoName := "No." + '  ' + Description;
            end;


            trigger OnPreDataItem()
            begin
                CompanyInformation.Get();
                ItemFilter := GetFilter("No.");

                if ItemFilter = '' then begin
                    if VetOption then
                        SetFilter("No.", 'D3300010|D3300011|D3300021|D3300040')
                    else
                        SetFilter("No.", '<>D3300010&<>D3300011&<>D3300021&<>D3300040');
                end else begin
                    if VetOption then begin
                        FilterGroup(2);
                        SetFilter("No.", 'D3300010|D3300011|D3300021|D3300040');
                        FilterGroup(0);
                    end else begin
                        FilterGroup(2);
                        SetFilter("No.", '<>D3300010&<>D3300011&<>D3300021&<>D3300040');
                        FilterGroup(0);
                    end;
                end;


                if PoisonOption = PoisonOption::Poison then
                    SetRange("Item Category Code", 'POISON')
                else
                    SetFilter("Item Category Code", '<>%1', 'POISON');

                if PostingDateFilter <> '' then
                    PostingDateText := '( ' + Format(PostingDateFilter) + ' )'
            end;
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field(LocationCode; LocationCodeFilter)
                    {
                        ApplicationArea = all;
                        TableRelation = Location;
                        Caption = 'Location Code';
                    }
                    field(PostingDateFilter; PostingDateFilter)
                    {
                        ApplicationArea = all;
                        Caption = 'Date From / To';

                        trigger OnValidate()
                        var
                            FilterTokens: Codeunit "Filter Tokens";
                            lvItem: Record Item;
                        begin
                            FilterTokens.MakeDateFilter(PostingDateFilter);
                            lvItem.SetFilter("Date Filter", PostingDateFilter);
                            PostingDateFilter := lvItem.GetFilter("Date Filter");
                            vStartDate := lvItem.GetRangeMin("Date Filter");
                        end;
                    }
                    field(vStartDate; vStartDate)
                    {
                        // DO NOT DELETE ALWAY THIS FIELD
                        ApplicationArea = all;
                        Visible = false;
                    }
                    field(PoisonOption; PoisonOption)
                    {
                        ApplicationArea = all;
                        Caption = 'Poison / Non-Poison';
                    }
                    field(DOHOption; DOHOption)
                    {
                        ApplicationArea = All;
                        Caption = 'DOH / Non-DOH';
                    }
                    field(VetOption; VetOption)
                    {
                        ApplicationArea = all;
                        Caption = 'Vet or Animal Hosp.';
                    }
                }
            }
        }
    }


    rendering
    {
        layout(HCPPoisonList)
        {
            type = RDLC;
            Caption = 'HCP Statement';
            LayoutFile = './src/ReportLayout/50004.HCPPoisonList.rdlc';
        }
    }

    var
        VetOption: Boolean;
        InvoiceNo: Code[35];
        LocationCodeFilter: Code[20];
        LotSerialNo: Code[30];
        NatureTransaction: Code[10];
        OrderNo: Code[20];
        BalanceQty: Decimal;
        OpeningBalanceQty: Decimal;
        DOHOption: Option DOH,"Non-DOH";
        PoisonOption: Option Poison,"Non-Poison";
        SupplierName: Text;
        PostingDateFilter: Text;
        PostingDateText: Text;
        ItemFilter: Text;
        recVendor: Record Vendor;
        recCustomer: Record Customer;
        Instr: InStream;
        TypeHelper: Codeunit "Type Helper";
        QtyIn: Decimal;
        QtyOut: Decimal;
        vItem: Record Item;
        vStartDate: Date;
        ValueEntry: Record "Value Entry";
        SalesShptHeader: Record "Sales Shipment Header";
        PurchRcptHeader: Record "Purch. Rcpt. Header";
        CompanyInformation: Record "Company Information";
        UnitOfMeasure: Record "Unit of Measure";
        UOMText: Text;
        ItemNoName: Text;
}