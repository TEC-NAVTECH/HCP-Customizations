pageextension 50001 ItemLedgerEntriesExt extends "Item Ledger Entries"
{
    layout
    {
        modify("Lot No.")
        {
            visible = true;
        }
        addafter("Lot No.")
        {
            field("Packing Size"; Rec."Packing Size")
            {
                ApplicationArea = All;
            }
            field("Label"; Rec."Janco Label")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the label.';
            }
            field("Quantity Text"; Rec."Janco Quantity Text")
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
