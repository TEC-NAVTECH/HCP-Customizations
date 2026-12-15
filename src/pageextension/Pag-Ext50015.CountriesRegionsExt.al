pageextension 50015 "Countries/RegionsExt" extends "Countries/Regions"
{
    layout
    {
        addafter(Name)
        {
            field("HCP Local/Overseas"; Rec."HCP Local/Overseas")
            {
                ApplicationArea = all;
            }
        }
    }
}