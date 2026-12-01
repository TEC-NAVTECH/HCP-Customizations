tableextension 50120 "HCP Item Journal Line Ext" extends "Item Journal Line"
{
    fields
    {
        field(50120; "HCP Remarks"; Code[20])
        {
            Caption = 'Remarks';
            DataClassification = CustomerContent;
            TableRelation = "Item Journal Remarks"."Code";
        }
        field(50121; "HCP Issue No."; Code[20])
        {
            Caption = 'Issue No.';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50122; "HCP Note"; Blob)
        {
            Caption = 'Note';
            DataClassification = CustomerContent;
        }
    }

    procedure GetHCPNote(): Text
    var
        TypeHelper: Codeunit "Type Helper";
        InStr: InStream;
    begin
        CalcFields("HCP Note");
        if not "HCP Note".HasValue() then
            exit('');
        "HCP Note".CreateInStream(InStr, TextEncoding::UTF8);
        exit(TypeHelper.ReadAsTextWithSeparator(InStr, TypeHelper.CRLFSeparator()));
    end;

    procedure SetHCPNote(NewNote: Text)
    var
        OutStr: OutStream;
    begin
        Clear("HCP Note");
        if NewNote = '' then
            exit;
        "HCP Note".CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.WriteText(NewNote);
    end;
}
