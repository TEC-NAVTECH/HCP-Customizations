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
            column(City_Vendor; City) { }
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
                fCalculate(PeriodStart, PeriodEnd, OpeningStockValue,
                                                   PurchaseValue,
                                                   AdjustmentValue,
                                                   BookInValue,
                                                   ClosingValue,
                                                   SalesValue,
                                                   EstCostValue);


                // GROSS PROFIT
                GrossProfitValue := SalesValue + CostValue;

                // GROSS PROFIT %
                if SalesValue <> 0 then
                    GrossProfitPct := GrossProfitValue / SalesValue * 100;

                // COST
                CostValue := OpeningStockValue + PurchaseValue + AdjustmentValue - ClosingValue + BookInValue + EstCostValue;



                // CALCULATE PREVIOUS MONTH
                fCalculate(lastPeriodStart, lastPeriodEnd, LastOpeningStockValue,
                                                           LastPurchaseValue,
                                                           LastAdjustmentValue,
                                                           LastBookInValue,
                                                           LastClosingValue,
                                                           LastSalesValue,
                                                           LastEstCostValue);
                LastCostValue := lastOpeningStockValue + lastPurchaseValue + lastAdjustmentValue - lastClosingValue + lastBookInValue + lastEstCostValue;

                // YTD COST
                YTDCostValue := CostValue + LastCostValue;

                // YTD SALES
                YTDSalesValue := SalesValue + LastSalesValue;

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
            LayoutFile = './src/ReportLayout/50001.HCPStockAnalysisReport.rdlc';
        }
    }

    procedure fCalculate(pPeriodStart: Date; pPeriodEnd: Date; var pOpeningStockValue: Decimal;
                                                               var pPurchaseValue: Decimal;
                                                               var pAdjustmentValue: Decimal;
                                                               var pBookInValue: Decimal;
                                                               var pClosingValue: Decimal;
                                                               var pSalesValue: Decimal;
                                                               var pEstCostValue: Decimal)
    begin
        ValueEntry.Reset();
        ValueEntry.SetCurrentKey("Source Type", "Source No.", "Posting Date", "Item Ledger Entry Type");
        ValueEntry.SetRange("Source Type", ValueEntry."Source Type"::Vendor);
        ValueEntry.SetRange("Source No.", Vendor."No.");

        // OPENING STOCK
        ValueEntry.SetRange("Posting Date", 0D, pPeriodStart - 1);
        ValueEntry.CalcSums("Cost Amount (Actual)");
        pOpeningStockValue := ValueEntry."Cost Amount (Actual)";


        // PURCHASE
        ValueEntry.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Purchase);
        ValueEntry.SetRange("Posting Date", pPeriodStart, pPeriodEnd);
        ValueEntry.CalcSums("Cost Amount (Actual)");
        pPurchaseValue := ValueEntry."Cost Amount (Actual)";


        // ADJUSTMENT & BOOK IN / WRITTEN OFF
        StockAnalysisEntry.Reset();
        StockAnalysisEntry.SetRange("Vendor No.", Vendor."No.");
        StockAnalysisEntry.SetRange("Period Start Date", pPeriodStart);
        StockAnalysisEntry.SetRange("Period End Date", pPeriodEnd);
        if StockAnalysisEntry.FindFirst() then begin
            pAdjustmentValue := StockAnalysisEntry.Adjustment;
            pBookInValue := StockAnalysisEntry."Book In / Written Off";
        end;


        // CLOSING
        ValueEntry.SetRange("Item Ledger Entry Type");
        ValueEntry.SetRange("Posting Date", 0D, pPeriodEnd);
        ValueEntry.CalcSums("Cost Amount (Actual)");
        pClosingValue := ValueEntry."Cost Amount (Actual)";


        // SALES
        ValueEntry.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Sale);
        ValueEntry.SetRange("Posting Date", pPeriodStart, pPeriodEnd);
        ValueEntry.CalcSums("Sales Amount (Actual)");
        pSalesValue := ValueEntry."Sales Amount (Actual)";


        // ESTIMATE COST
        ValueEntry.SetRange("Item Ledger Entry Type");
        ValueEntry.SetRange("Posting Date");
        ValueEntry.CalcSums("Cost Amount (Expected)");
        pEstCostValue := ValueEntry."Cost Amount (Expected)";
    end;




    trigger OnPreReport()
    begin
        CompanyInformation.Get();
        if PeriodStart = 0D then error('Please input Period Start Date');
        if PeriodEnd = 0D then error('Please input Period End Date');

        ReportTitle := 'Stock Analysis Report - ' + Format(PeriodStart, 0, '<Month Text,3> <Year4>');

        lastPeriodStart := CalcDate('-1M', PeriodStart);
        lastPeriodEnd := CalcDate('<CM>', lastPeriodStart);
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

        Clear(LastOpeningStockValue);
        Clear(LastPurchaseValue);
        Clear(LastAdjustmentValue);
        Clear(LastBookInValue);
        Clear(LastClosingValue);
        Clear(LastSalesValue);
        Clear(LastEstCostValue);
        Clear(LastCostValue);
    end;

    var
        CompanyInformation: Record "Company Information";
        StockAnalysisEntry: Record "HCP Stock Analysis Entry";
        ValueEntry: Record "Value Entry";
        PeriodEnd: Date;
        PeriodStart: Date;
        lastPeriodEnd: Date;
        lastPeriodStart: Date;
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
        LastOpeningStockValue: Decimal;
        LastPurchaseValue: Decimal;
        LastAdjustmentValue: Decimal;
        LastBookInValue: Decimal;
        LastClosingValue: Decimal;
        LastSalesValue: Decimal;
        LastEstCostValue: Decimal;
        LastCostValue: Decimal;
}