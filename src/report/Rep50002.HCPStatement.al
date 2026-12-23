report 50002 "HCP Statement"
{
    Caption = 'HCP Statement';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = HCPStatement;
    PreviewMode = PrintLayout;

    dataset
    {
        dataitem(Customer; Customer)
        {
            DataItemTableView = sorting("No.");
            RequestFilterFields = "No.", "Print Statements";
            PrintOnlyIfDetail = true;

            column(No_Customer; Customer."No.") { }
            column(Name_Customer; Customer.Name) { }
            column(CustAddr1; CustAddr[1]) { }
            column(CustAddr2; CustAddr[2]) { }
            column(CustAddr3; CustAddr[3]) { }
            column(CustAddr4; CustAddr[4]) { }
            column(CustAddr5; CustAddr[5]) { }
            column(CustAddr6; CustAddr[6]) { }
            column(CustAddr7; CustAddr[7]) { }
            column(CustAddr8; CustAddr[8]) { }
            column(CurrencyCode; CurrencyCode) { }

            column(CompanyInfoPicture; CompanyInformation.Picture) { }
            column(CompanyInfoName; CompanyInformation.Name) { }
            column(CompanyInfoChineseName; CompanyInformation."Company chinese Name") { }
            column(CompanyAddr1; CompanyAddr[1]) { }
            column(CompanyAddr2; CompanyAddr[2]) { }
            column(CompanyAddr3; CompanyAddr[3]) { }
            column(CompanyAddr4; CompanyAddr[4]) { }
            column(CompanyAddr5; CompanyAddr[5]) { }
            column(CompanyAddr6; CompanyAddr[6]) { }
            column(CompanyAddr7; CompanyAddr[7]) { }
            column(CompanyAddr8; CompanyAddr[8]) { }
            column(EndDate; Format(AsOfDate, 0, '<Day,2>/<Month,2>/<Year4>')) { }
            column(HideFooterMessage; HideFooterMessage) { }

            dataitem(CustomerLedgerEntry; "Cust. Ledger Entry")
            {
                DataItemLink = "Customer No." = field("No.");
                DataItemLinkReference = Customer;
                DataItemTableView = SORTING("Customer No.", Open, "Due Date") where(Open = const(true));
                CalcFields = "HCP Local/Overseas", "Remaining Amount";

                column(DocumentDate; Format("Document Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
                column(DocTypeCode; DocTypeCode) { }
                column(DocumentNo; "Document No.") { }
                column(RemainingAmount; "Remaining Amount") { }
                column(Amount; Amount) { }
                column(RemainingAmountLCY; "Remaining Amt. (LCY)") { }
                column(SumRemainingAmount; Format(SumRemainingAmount, 0, '<Precision,2:2><Standard Format,0>')) { }
                column(OverDueAmt1; Format(OverDueAmt[1], 0, '<Precision,2:2><Standard Format,0>')) { }
                column(OverDueAmt2; Format(OverDueAmt[2], 0, '<Precision,2:2><Standard Format,0>')) { }
                column(OverDueAmt3; Format(OverDueAmt[3], 0, '<Precision,2:2><Standard Format,0>')) { }
                column(OverDueAmt4; Format(OverDueAmt[4], 0, '<Precision,2:2><Standard Format,0>')) { }
                column(HideRecord; HideRecord) { }

                trigger OnAfterGetRecord()
                begin
                    Clear(DocTypeCode);
                    Case "Document Type" of
                        "Document Type"::Invoice:
                            DocTypeCode := 'I';
                        "Document Type"::"Credit Memo":
                            DocTypeCode := 'C';
                        "Document Type"::"Finance Charge Memo":
                            DocTypeCode := 'F';
                        "Document Type"::"Payment":
                            DocTypeCode := 'P';
                    End;

                    Clear(HideRecord);
                    if "Due Date" > DisplayDueDate then
                        HideRecord := true
                    else
                        SumRemainingAmount += "Remaining Amount";

                    if "Due Date" <= AgingDate[1] then
                        OverDueAmt[1] += "Remaining Amount"
                    else
                        if "Due Date" <= AgingDate[2] then
                            OverDueAmt[2] += "Remaining Amount"
                        else
                            if "Due Date" <= AgingDate[3] then
                                OverDueAmt[3] += "Remaining Amount"
                            else
                                if "Due Date" <= AgingDate[4] then
                                    OverDueAmt[4] += "Remaining Amount";

                    if (OverDueAmt[3] = 0) and (OverDueAmt[2] = 0) and (OverDueAmt[1] = 0) then
                        HideFooterMessage := true
                    else
                        HideFooterMessage := false;
                end;

                trigger OnPreDataItem()
                begin
                    if AsOfDate <> 0D then
                        SetRange("Due Date", 0D, AsOfDate);

                    case LocalOverseaOption of
                        LocalOverseaOption::Local:
                            SetRange("HCP Local/Overseas", "HCP Local/Overseas"::Local);
                        LocalOverseaOption::Overseas:
                            SetRange("HCP Local/Overseas", "HCP Local/Overseas"::Overseas);
                    end;
                End;
            }


            trigger OnAfterGetRecord()
            begin
                CustLedgerEntry.Reset();
                CustLedgerEntry.SetCurrentKey("Customer No.", Open, "Due Date");
                CustLedgerEntry.SetRange("Customer No.", Customer."No.");
                CustLedgerEntry.SetRange(Open, true);
                CustLedgerEntry.SetRange("Due Date", 0D, DisplayDueDate);
                if CustLedgerEntry.IsEmpty then
                    CurrReport.Skip();


                Clear(CustAddr);
                CustAddr[1] := Customer.Name;
                CustAddr[2] := Customer."Name 2";
                CustAddr[3] := Customer.Contact;
                CustAddr[4] := Customer.Address;
                CustAddr[5] := Customer."Address 2";
                CompressArray(CustAddr);

                //FormatAddr.Customer(CustAddr, Customer);

                Clear(HideFooterMessage);
                Clear(SumRemainingAmount);
                Clear(OverDueAmt);

                Clear(CurrencyCode);
                if "Currency Code" = '' then
                    CurrencyCode := GeneralLedgerSetup."LCY Code"
                else
                    CurrencyCode := "Currency Code";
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
                    field(AsOfDate; AsofDate)
                    {
                        ApplicationArea = All;
                        Caption = 'As of Date';
                    }

                    field(AgingPeriodDay; AgingPeriodDay)
                    {
                        ApplicationArea = all;
                        Caption = 'Enter Aging Period (0,30,60,90,120)';

                        trigger OnValidate()
                        begin
                            if not (AgingPeriodDay in [0, 30, 60, 90, 120]) then
                                Error('Aging Period Day must be 0, 30, 60, 90, or 120.')
                        end;
                    }

                    field(LocalOverseaOption; LocalOverseaOption)
                    {
                        ApplicationArea = all;
                        Caption = 'Local/Overseas';
                    }
                }
            }
        }
    }

    rendering
    {
        layout(HCPStatement)
        {
            type = RDLC;
            Caption = 'HCP Statement';
            LayoutFile = './src/ReportLayout/50002.HCPStatement.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        GeneralLedgerSetup.Get();

        CompanyInformation.Get();
        CompanyInformation.Calcfields(Picture);
        Clear(CompanyAddr);
        CompanyAddr[1] := CompanyInformation.Address;
        CompanyAddr[2] := CompanyInformation."Address 2";
        CompanyAddr[3] := CompanyInformation.City;
        CompanyAddr[4] := 'Telephone: ' + CompanyInformation."Phone No.";
        CompanyAddr[5] := 'Fax: ' + CompanyInformation."Fax No.";
        CompanyAddr[6] := 'Email: ' + CompanyInformation."E-Mail";
        CompressArray(CompanyAddr);

        AgingDate[4] := AsOfDate;                           // 0 - 30D
        AgingDate[3] := CalcDate('-30D', AsOfDate);         // 31 - 90D
        AgingDate[2] := CalcDate('-60D', AsOfDate);         // 91 - 120D
        AgingDate[1] := CalcDate('-120D', AsOfDate);        // OVER 120 DAYS 


        case AgingPeriodDay of
            0:
                DisplayDueDate := AsOfDate;
            30:
                DisplayDueDate := CalcDate('-30D', AsOfDate);
            60:
                DisplayDueDate := CalcDate('-60D', AsOfDate);
            90:
                DisplayDueDate := CalcDate('-90D', AsOfDate);
            120:
                DisplayDueDate := CalcDate('-120D', AsOfDate);
            else
                DisplayDueDate := AsOfDate;
        end;
    end;


    var
        CompanyInformation: Record "Company Information";
        CustLedgerEntry: Record "Cust. Ledger Entry";
        GeneralLedgerSetup: Record "General Ledger Setup";
        FormatAddr: Codeunit "Format Address";
        Statement: Report Statement;
        HideRecord: Boolean;
        CurrencyCode: Code[5];
        DocTypeCode: Code[1];
        AgingDate: array[4] of Date;
        AsOfDate: Date;
        DisplayDueDate: Date;
        OverDueAmt: array[4] of Decimal;
        SumRemainingAmount: Decimal;
        AgingPeriodDay: Integer;
        LocalOverseaOption: Option " ",Local,Overseas;
        CompanyAddr: array[8] of Text;
        CustAddr: array[8] of Text;
        HideFooterMessage: Boolean;
}