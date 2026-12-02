pageextension 50013 "CustomerList" extends "Customer List"
{
    actions
    {
        addafter("Customer - Order Summary_Promoted")
        {
            actionref(HCPStatement_Promoted; HCPStatement) { }
        }

        addafter("Customer - Order Summary")
        {
            action(HCPStatement)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'HCP Statement';
                Image = "Report";
                RunObject = Report "HCP Statement";
            }
        }
    }
}