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
        }
    }
}
