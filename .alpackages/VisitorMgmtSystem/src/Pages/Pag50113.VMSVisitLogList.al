page 50113 "VMS Visit Log List"
{
    Caption = 'Visit Log';
    PageType = List;
    SourceTable = "VMS Visit Log";
    Editable = false;
    UsageCategory = Lists;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Check-In DateTime"; Rec."Check-In DateTime") { ApplicationArea = All; }
                field("Visitor Name"; Rec."Visitor Name") { ApplicationArea = All; }
                field("Purpose of Visit"; Rec."Purpose of Visit") { ApplicationArea = All; }
                field("Person to Meet"; Rec."Person to Meet") { ApplicationArea = All; }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                    StyleExpr = StatusStyle;
                }
                field("Check-Out DateTime"; Rec."Check-Out DateTime") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CheckOut)
            {
                Caption = 'Check Out';
                Image = ReleaseDoc;
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;
                Enabled = Rec.Status = Rec.Status::"Checked In";

                trigger OnAction()
                begin
                    Rec.DoCheckOut();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    var
        StatusStyle: Text;

    trigger OnAfterGetRecord()
    begin
        if Rec.Status = Rec.Status::"Checked In" then
            StatusStyle := 'Favorable'
        else
            StatusStyle := 'Standard';
    end;
}