page 50121 "Item Journal Note"
{
    Caption = 'Item Journal Note';
    PageType = StandardDialog;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(NoteTextCtrl; NoteText)
            {
                ApplicationArea = All;
                Caption = 'Note';
                MultiLine = true;
                ToolTip = 'Specifies the note (up to 500 characters) that is printed on the item journal memo.';
            }
        }
    }

    var
        NoteText: Text[500];

    procedure SetNote(NewNote: Text)
    begin
        NoteText := CopyStr(NewNote, 1, MaxStrLen(NoteText));
    end;

    procedure GetNote(): Text
    begin
        exit(NoteText);
    end;
}
