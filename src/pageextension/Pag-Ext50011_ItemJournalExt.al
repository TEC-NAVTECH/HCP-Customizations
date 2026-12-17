pageextension 50011 "Item Journal Ext" extends "Item Journal"
{
    layout
    {
        addafter("Location Code")
        {
            field("GenProdPostingGroup"; Rec."Gen. Prod. Posting Group")
            {
                ApplicationArea = all;
            }
            field("Label"; Rec.Label)
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the label.';
            }
            field("Quantity Text"; Rec."Quantity Text")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the quantity as free text.';
            }
            field("Customer"; Rec.Customer)
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the customer.';
            }
            field("Region"; Rec.Region)
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the region.';
            }
            field("Remarks"; Rec.Remarks)
            {
                ApplicationArea = All;
                ToolTip = 'Specifies remarks.';
            }
        }
    }
}
