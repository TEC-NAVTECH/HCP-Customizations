page 50120 "Item Journal Remarks"
{
    Caption = 'Item Journal Remarks';
    PageType = List;
    SourceTable = "Item Journal Remarks";
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Code"; Rec."Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the remarks code that is selected on the item journal line.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the text that is printed in the Remarks column of the item journal memo.';
                }
            }
        }
    }
}
