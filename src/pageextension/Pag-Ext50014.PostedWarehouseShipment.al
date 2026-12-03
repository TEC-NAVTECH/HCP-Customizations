pageextension 50014 "Posted Warehouse Shipment" extends "Posted Whse. Shipment"
{
    layout
    {
        addlast(general)
        {



            field(Label; Rec.Label)
            {
                ApplicationArea = All;
            }
            field(Quantity; Rec.Quantity)
            {
                ApplicationArea = All;
            }
            field("Preorder Sales Order Status"; Rec."Preorder Sales Order Status")
            {
                ApplicationArea = All;
                editable = false;
            }
        }
    }
    actions
    {
        addlast(processing)
        {
            action(JancoPrintReceivingSheet)
            {
                ApplicationArea = All;
                Caption = 'Print Receiving Sheet';
                ToolTip = 'Export the Janco receiving sheet (駿高收貨單) for this posted warehouse shipment to Excel.';
                Image = Print;

                trigger OnAction()
                var
                    PostedWhseShptHeader: Record "Posted Whse. Shipment Header";
                begin
                    PostedWhseShptHeader.SetRange("No.", Rec."No.");
                    Report.Run(Report::"Janco Receiving Sheet", true, false, PostedWhseShptHeader);
                end;
            }
        }
    }
}
// List page: prints the selected shipments (select several lines to get one report with many lines).
pageextension 50102 "Janco Posted Whse. Shpt. List" extends "Posted Whse. Shipment List"
{
    actions
    {
        addlast(processing)
        {
            action(JancoPrintReceivingSheet)
            {
                ApplicationArea = All;
                Caption = 'Print Receiving Sheet';
                ToolTip = 'Export the Janco receiving sheet (駿高收貨單) for the selected posted warehouse shipments to Excel.';
                Image = Print;

                trigger OnAction()
                var
                    PostedWhseShptHeader: Record "Posted Whse. Shipment Header";
                begin
                    CurrPage.SetSelectionFilter(PostedWhseShptHeader);
                    Report.Run(Report::"Janco Receiving Sheet", true, false, PostedWhseShptHeader);
                end;
            }
        }
    }
}
