tableextension 50013 CustLedgerEntryExt extends "Cust. Ledger Entry"
{
    fields
    {
        field(50001; "HCP Local/Overseas"; Option)
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Customer."HCP Local/Overseas" where("No." = field("Customer No.")));
            Caption = 'Local/Overseas';
            OptionCaption = ' ,Local,Overseas';
            OptionMembers = " ",Local,Overseas;
        }
    }

    keys
    {
        key(Key50000; "Customer No.", Open, "Due Date") { }
    }
}