pageextension 50111 "Requests to Approve Reason Ext" extends "Requests to Approve"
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