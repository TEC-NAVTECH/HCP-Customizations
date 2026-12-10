pageextension 50110 "Approval Entries Reason Ext" extends "Approval Entries"
{
    layout
    {
        addafter(Details)
        {
            field("Approval Reason"; Rec."Approval Reason")
            {
                ApplicationArea = All;
            }
        }
    }
}