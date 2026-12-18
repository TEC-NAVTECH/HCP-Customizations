pageextension 50011 "Item Journal Ext" extends "Item Journal"
{
    layout
    {
        addafter("Applies-to Entry")
        {
            field("GenProdPostingGroup"; Rec."Gen. Prod. Posting Group")
            {
                ApplicationArea = all;
            }
            field("Janco Label"; Rec."Janco Label")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the label.';
            }
            field("Janco Quantity Text"; Rec."Janco Quantity (text)")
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
