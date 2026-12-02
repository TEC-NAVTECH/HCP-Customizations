tableextension 50011 "ValueEntryExt" extends "Value Entry"
{
    keys
    {
        key(Key50000; "Source Type", "Source No.", "Posting Date", "Item Ledger Entry Type")
        {
            SumIndexFields = "Cost Amount (Actual)", "Sales Amount (Actual)", "Cost Amount (Expected)";
        }
    }
}
