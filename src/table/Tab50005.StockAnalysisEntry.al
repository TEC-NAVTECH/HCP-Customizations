table 50005 "HCP Stock Analysis Entry"
{
    fields
    {
        field(1; "Vendor No."; Code[20])
        {
            DataClassification = CustomerContent;
            TableRelation = Vendor;
        }
        field(2; "Period Start Date"; Date)
        {
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                if "Period Start Date" <> 0D then
                    "Period End Date" := CalcDate('CM', "Period Start Date")
                else
                    "Period End Date" := 0D;
            end;
        }
        field(3; "Period End Date"; Date)
        {
            DataClassification = CustomerContent;
        }
        field(4; Adjustment; Decimal)
        {
            DataClassification = CustomerContent;
        }
        field(5; "Book In / Written Off"; Decimal)
        {
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PrimaryKey; "Vendor No.", "Period Start Date", "Period End Date") { Clustered = true; }
    }
}