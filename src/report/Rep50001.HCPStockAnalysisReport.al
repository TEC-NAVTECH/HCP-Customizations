report 50001 "HCP StockAnalysisReport"
{
    Caption = 'HCP Stock Analysis Report';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = StockAnalysisReport;
    PreviewMode = PrintLayout;

    dataset
    {
        dataitem(Vendor; Vendor)
        {
            DataItemTableView = sorting("No.");
            RequestFilterFields = "No.";

            column(Name_CompanyInformation; CompanyInformation.Name) { }
            column(ReportTitle; ReportTitle) { }
            column(No_Vendor; "No.") { }
            column(Name_Vendor; Name) { }
            column(OpeningStockValue; OpeningStockValue) { }
            column(PurchaseValue; PurchaseValue) { }
            column(CostValue; CostValue) { }
            column(AdjustmentValue; AdjustmentValue) { }
            column(ClosingValue; ClosingValue) { }
            column(SalesValue; SalesValue) { }
            column(GrossProfitValue; GrossProfitValue) { }
            column(GrossProfitPct; GrossProfitPct) { }
            column(BookInValue; BookInValue) { }
            column(EstCostValue; EstCostValue) { }
            column(YTDCostValue; YTDCostValue) { }
            column(YTDSalesValue; YTDSalesValue) { }
            column(YTDGPValue; YTDGPValue) { }
            column(YTDPct; YTDPct) { }

            trigger OnAfterGetRecord()
            begin
                fInitValue;

                ValueEntry.Reset();
                ValueEntry.SetCurrentKey("Source Type", "Source No.", "Posting Date", "Item Ledger Entry Type");
                ValueEntry.SetRange("Source Type", ValueEntry."Source Type"::Vendor);
                ValueEntry.SetRange("Source No.", "No.");

                // OPENING STOCK
                ValueEntry.SetRange("Posting Date", 0D, PeriodStart - 1);
                ValueEntry.CalcSums("Cost Amount (Actual)");
                OpeningStockValue := ValueEntry."Cost Amount (Actual)";


                // PURCHASE
                ValueEntry.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Purchase);
                ValueEntry.SetRange("Posting Date", PeriodStart, PeriodEnd);
                ValueEntry.CalcSums("Cost Amount (Actual)");
                PurchaseValue := ValueEntry."Cost Amount (Actual)";


                // COST
                ValueEntry.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Sale);
                ValueEntry.SetRange("Posting Date", PeriodStart, PeriodEnd);
                ValueEntry.CalcSums("Cost Amount (Actual)");
                CostValue := ValueEntry."Cost Amount (Actual)";


                // ADJUSTMENT            
                ValueEntry.SetFilter("Item Ledger Entry Type", '%1|%2|%3',
                        ValueEntry."Item Ledger Entry Type"::"Negative Adjmt.",
                        ValueEntry."Item Ledger Entry Type"::"Positive Adjmt.",
                        ValueEntry."Item Ledger Entry Type"::Transfer);
                ValueEntry.SetRange("Posting Date", PeriodStart, PeriodEnd);
                ValueEntry.CalcSums("Cost Amount (Actual)");
                AdjustmentValue := ValueEntry."Cost Amount (Actual)";


                // CLOSING
                ValueEntry.SetRange("Item Ledger Entry Type");
                ValueEntry.SetRange("Posting Date", 0D, PeriodEnd);
                ValueEntry.CalcSums("Cost Amount (Actual)");
                ClosingValue := ValueEntry."Cost Amount (Actual)";


                // SALES
                ValueEntry.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Sale);
                ValueEntry.SetRange("Posting Date", PeriodStart, PeriodEnd);
                ValueEntry.CalcSums("Sales Amount (Actual)");
                SalesValue := ValueEntry."Sales Amount (Actual)";


                // GROSS PROFIT
                GrossProfitValue := SalesValue + CostValue;


                // GROSS PROFIT %
                if SalesValue <> 0 then
                    GrossProfitPct := GrossProfitValue / SalesValue * 100;


                // BOOK IN / WRITTEN OFF


                // ESTIMATE COST
                ValueEntry.SetRange("Item Ledger Entry Type");
                ValueEntry.SetRange("Posting Date");
                ValueEntry.CalcSums("Cost Amount (Expected)");
                EstCostValue := ValueEntry."Cost Amount (Expected)";


                // YTD COST

                // YTD SALES

                // YTD GP
                YTDGPValue := YTDSalesValue - YTDCostValue;

                // YTD %
                if YTDSalesValue <> 0 then
                    YTDPct := YTDGPValue / YTDSalesValue * 100;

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
                    field(PeriodStart; PeriodStart)
                    {
                        ApplicationArea = All;
                        Caption = 'Period Start';

                        trigger OnValidate()
                        begin
                            if PeriodStart <> 0D then
                                PeriodEnd := CalcDate('<CM>', PeriodStart)
                            else
                                PeriodEnd := 0D;
                        end;
                    }
                    field(PeriodEnd; PeriodEnd)
                    {
                        ApplicationArea = All;
                        Caption = 'Period End';
                    }
                }
            }
        }
    }

    rendering
    {
        layout(StockAnalysisReport)
        {
            type = RDLC;
            Caption = 'HCP Stock Analysis Report';
            LayoutFile = './src/ReportLayout/50001.StockAnalysisReport.rdlc';
        }
    }


    trigger OnPreReport()
    begin
        CompanyInformation.Get();
        if PeriodStart = 0D then error('Please input Period Start Date');
        if PeriodEnd = 0D then error('Please input Period End Date');

        ReportTitle := 'Stock Analysis Report - ' + Format(PeriodStart, 0, '<Month Text,3> <Year4>');
    end;

    local procedure fInitValue()
    begin
        Clear(OpeningStockValue);
        Clear(PurchaseValue);
        Clear(CostValue);
        Clear(AdjustmentValue);
        Clear(ClosingValue);
        Clear(SalesValue);
        Clear(GrossProfitValue);
        Clear(GrossProfitPct);
        Clear(BookInValue);
        Clear(EstCostValue);
        Clear(YTDCostValue);
        Clear(YTDSalesValue);
        Clear(YTDGPValue);
        Clear(YTDPct);
    end;

    var
        CompanyInformation: Record "Company Information";
        ValueEntry: Record "Value Entry";
        PeriodEnd: Date;
        PeriodStart: Date;
        AdjustmentValue: Decimal;
        BookInValue: Decimal;
        ClosingValue: Decimal;
        CostValue: Decimal;
        EstCostValue: Decimal;
        GrossProfitPct: Decimal;
        GrossProfitValue: Decimal;
        OpeningStockValue: Decimal;
        PurchaseValue: Decimal;
        SalesValue: Decimal;
        YTDCostValue: Decimal;
        YTDGPValue: Decimal;
        YTDPct: Decimal;
        YTDSalesValue: Decimal;
        ReportTitle: text;
}