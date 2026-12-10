

tableextension 50111 "Approval Entry Reason Ext" extends "Approval Entry"
{
    fields
    {
        field(50110; "Approval Reason"; Text[100])
        {
            Caption = 'Approval Reason';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }
}




