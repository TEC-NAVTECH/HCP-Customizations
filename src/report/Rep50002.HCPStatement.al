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
            column(EndDate; Format(EndDate, 0, '<Day,2>/<Month,2>/<Year4>')) { }

            dataitem(CustomerLedgerEntry; "Cust. Ledger Entry")
            {
                DataItemLink = "Customer No." = field("No.");
                DataItemLinkReference = Customer;
                DataItemTableView = SORTING("Customer No.", "Posting Date", "Applies-to ID");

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
                column(OverDueAmt5; Format(OverDueAmt[5], 0, '<Precision,2:2><Standard Format,0>')) { }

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

                    SumRemainingAmount += "Remaining Amount";

                    if "Due Date" <= AgingDate[5] then
                        OverDueAmt[5] += "Remaining Amount"
                    else
                        if "Due Date" <= AgingDate[4] then
                            OverDueAmt[4] += "Remaining Amount"
                        else
                            if "Due Date" <= AgingDate[3] then
                                OverDueAmt[3] += "Remaining Amount"
                            else
                                if "Due Date" <= AgingDate[2] then
                                    OverDueAmt[2] += "Remaining Amount"
                                else
                                    OverDueAmt[1] += "Remaining Amount";
                end;
            }


            trigger OnAfterGetRecord()
            begin
                Clear(CustAddr);
                FormatAddr.Customer(CustAddr, Customer);

                Clear(SumRemainingAmount);
                Clear(OverDueAmt);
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
                    field(StartDate; StartDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Start Date';

                        trigger OnValidate()
                        begin
                            if (StartDate > EndDate) and (EndDate <> 0D) then
                                EndDate := CalcDate('<CM>', StartDate);

                            if StartDate <> 0D then
                                EndDate := CalcDate('<CM>', StartDate)
                            else
                                EndDate := 0D;
                        end;
                    }
                    field(EndDate; EndDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';

                        trigger OnValidate()
                        begin
                            if (EndDate < StartDate) and (StartDate <> 0D) then
                                Error('End Date cannot be less than Start Date.');
                        end;
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            AsOfDate := Today();
        end;
    }

    rendering
    {
        layout(HCPStatement)
        {
            type = RDLC;
            Caption = 'HCP Statement';
            LayoutFile = './src/ReportLayout/50002.Statement.rdlc';
        }
    }

    trigger OnPreReport()
    begin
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

        AgingDate[5] := AsOfDate;                           // NOT DUE
        AgingDate[4] := CalcDate('30D', AgingDate[5]);      // 0 - 30 CURRENT
        AgingDate[3] := CalcDate('30D', AgingDate[4]);      // 31 - 90D         
        AgingDate[2] := CalcDate('30D', AgingDate[3]);      // 91 - 120D
        AgingDate[1] := CalcDate('30D', AgingDate[2]);      // OVER 120D
    end;


    var
        CompanyInformation: Record "Company Information";
        CustAddr: array[8] of Text;
        CompanyAddr: array[8] of Text;
        Statement: Report Statement;
        FormatAddr: Codeunit "Format Address";
        StartDate: Date;
        EndDate: Date;
        AsOfDate: Date;
        DocTypeCode: Code[1];
        SumRemainingAmount: Decimal;
        AgingDate: array[5] of Date;
        OverDueAmt: array[5] of Decimal;
}