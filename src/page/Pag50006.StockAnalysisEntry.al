Page 50006 "HCP Stock Analysis Entry"
{
    ApplicationArea = All;
    Caption = 'Stock Analysis Entry';
    UsageCategory = Lists;
    SourceTable = "HCP Stock Analysis Entry";
    DataCaptionFields = "Vendor No.", "Period Start Date", "Period End Date";
    PageType = List;
    RefreshOnActivate = true;
    DelayedInsert = true;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                ShowCaption = false;
                field("Vendor No."; Rec."Vendor No.")
                {
                    ApplicationArea = all;
                }
                field("Period Start Date"; Rec."Period Start Date")
                {
                    ApplicationArea = all;
                }
                field("Period End Date"; Rec."Period End Date")
                {
                    ApplicationArea = all;
                }
                field(Adjustment; Rec.Adjustment)
                {
                    ApplicationArea = all;
                }
                field("Book In / Written Off"; Rec."Book In / Written Off")
                {
                    ApplicationArea = all;
                }
            }
        }
    }
}