pageextension 50120 "HCP Item Journal Ext" extends "Item Journal"
{
    layout
    {
        addafter(Description)
        {
            field("HCP Remarks"; Rec."HCP Remarks")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the remarks code. Its description is printed in the Remarks column of the item journal memo.';
            }
            field("HCP Issue No."; Rec."HCP Issue No.")
            {
                ApplicationArea = All;
                Editable = false;
                ToolTip = 'Specifies the issue number that was generated when the item journal memo was printed.';
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action("HCP Note")
            {
                ApplicationArea = All;
                Caption = 'Note';
                Image = Notes;
                ToolTip = 'Enter a note (up to 500 characters) for this line. It is printed on the item journal memo.';

                trigger OnAction()
                var
                    ItemJnlLine: Record "Item Journal Line";
                    NotePage: Page "Item Journal Note";
                begin
                    if not ItemJnlLine.Get(Rec."Journal Template Name", Rec."Journal Batch Name", Rec."Line No.") then
                        Error(SaveLineFirstErr);

                    NotePage.SetNote(ItemJnlLine.GetHCPNote());
                    if NotePage.RunModal() = Action::OK then begin
                        ItemJnlLine.SetHCPNote(NotePage.GetNote());
                        ItemJnlLine.Modify(false);
                        CurrPage.Update(false);
                    end;
                end;
            }
            action("HCP Print Memo")
            {
                ApplicationArea = All;
                Caption = 'Print Memo';
                Image = Print;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Print the item journal memo (Exchange Goods Memo / Written Off Memo) for the document of the selected line. You choose the memo type and the issue no. option on the request page.';

                trigger OnAction()
                var
                    ItemJnlLine: Record "Item Journal Line";
                    ItemJnlMemo: Report "HCP Item Journal Memo";
                begin
                    ItemJnlLine.SetRange("Journal Template Name", Rec."Journal Template Name");
                    ItemJnlLine.SetRange("Journal Batch Name", Rec."Journal Batch Name");
                    if Rec."Document No." <> '' then
                        ItemJnlLine.SetRange("Document No.", Rec."Document No.");
                    //ItemJnlMemo.SetTableView(ItemJnlLine);
                    //ItemJnlMemo.RunModal();
                    if ItemJnlLine.FindFirst() then
                        Report.RunModal(Report::"HCP Item Journal Memo", true, false, ItemJnlLine);
                end;
            }
        }
    }

    var
        SaveLineFirstErr: Label 'Fill in the item journal line first, then add the note.';
}
