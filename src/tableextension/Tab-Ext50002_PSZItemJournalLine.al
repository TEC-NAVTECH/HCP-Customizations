tableextension 50002 "PSZ Item Journal Line" extends "Item Journal Line"
{
    fields
    {
        field(50100; "Packing Size"; text[30])
        {
            Caption = 'Packing Size';
            DataClassification = CustomerContent;
        }

        // ---- Receiving sheet fields (IDs from 50023) ----
        field(50023; "Janco Label"; Text[100])
        {
            Caption = 'Janco Label';
            DataClassification = CustomerContent;
        }
        // Named "Quantity Text" because the base table already has a field called "Quantity".
        field(50024; "Janco Quantity (text)"; Text[100])
        {
            Caption = 'Janco Quantity (text)';
            DataClassification = CustomerContent;
        }
        // Text[100] to fit Customer.Name; free text is still accepted.
        field(50025; Customer; Text[100])
        {
            Caption = 'Customer';
            DataClassification = CustomerContent;
            TableRelation = Customer.Name;
            ValidateTableRelation = false;
        }
        field(50026; Region; Text[100])
        {
            Caption = 'Region';
            DataClassification = CustomerContent;
        }
        field(50027; Remarks; Text[250])
        {
            Caption = 'Remarks';
            DataClassification = CustomerContent;
        }

        // ---- Merged from tableextension 50120 "HCP Item Journal Line Ext" ----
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
