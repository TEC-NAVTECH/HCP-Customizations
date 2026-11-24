pageextension 50012 "Fixed Asset GL Journal Ext" extends "Fixed Asset G/L Journal"
{
    layout
    {
        addafter("Account No.")
        {
            field(AccountName; AccName)
            {
                ApplicationArea = all;
            }
        }
    }
}
