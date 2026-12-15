tableextension 50004 Customer extends Customer
{
    fields
    {
        modify("Country/Region Code")
        {
            trigger OnAfterValidate()
            var
                lvCountryRegion: Record "Country/Region";
            begin
                if lvCountryRegion.Get("Country/Region Code") then
                    "HCP Local/Overseas" := lvCountryRegion."HCP Local/Overseas";
            end;
        }

        field(50000; "Overdue Days Tolerance"; DateFormula)
        {
            Caption = 'Overdue Days Tolerance';
            DataClassification = CustomerContent;
        }
        field(50001; "HCP Local/Overseas"; Option)
        {
            Caption = 'Local/Overseas';
            OptionCaption = ' ,Local,Overseas';
            OptionMembers = " ",Local,Overseas;
        }
    }
}
