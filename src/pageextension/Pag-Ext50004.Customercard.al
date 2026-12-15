pageextension 50004 "Customer card" extends "Customer Card"
{
    layout
    {
        addlast(General)
        {
            field("Overdue Days Tolerance"; Rec."Overdue Days Tolerance")
            {
                ApplicationArea = All;
            }
        }
        addafter(city)
        {
            field(Territorycode; Rec."Territory Code")
            {
                ApplicationArea = All;
            }
        }
        addafter(Name)
        {
            field(Name2; Rec."Name 2")
            {
                ApplicationArea = All;
            }
        }

        addafter("Country/Region Code")
        {
            field("HCP Local/Overseas"; Rec."HCP Local/Overseas")
            {
                ApplicationArea = all;
                Editable = false;
            }
        }
    }
}
