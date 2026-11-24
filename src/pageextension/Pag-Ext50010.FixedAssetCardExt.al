pageextension 50010 "Fixed Asset Card Ext" extends "Fixed Asset Card"
{
    layout
    {
        addafter(Description)
        {
            field("Description 2"; Rec."Description 2")
            {
                ApplicationArea = All;
                Caption = 'Description 2';
                ToolTip = 'Specifies the Description 2';
            }
        }
    }
}
