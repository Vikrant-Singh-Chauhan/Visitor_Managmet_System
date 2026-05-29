// page 50112 "VMS Visitor List"
// {
//     Caption = 'Visitors';
//     PageType = List;
//     SourceTable = "VMS Visitor";
//     CardPageId = "VMS Visitor Card";
//     UsageCategory = Lists;
//     ApplicationArea = All;

//     layout
//     {
//         area(Content)
//         {
//             group(Search)
//             {
//                 ShowCaption = false;
//                 field(MobileSearch; MobileSearchTxt)
//                 {
//                     ApplicationArea = All;
//                     Caption = 'Search by Mobile No.';
//                     ToolTip = 'Enter mobile number and press Enter.';

//                     trigger OnValidate()
//                     begin
//                         SearchByMobile();
//                     end;
//                 }
//             }

//             repeater(Lines)
//             {
//                 field("Visitor No."; Rec."Visitor No.") { ApplicationArea = All; }
//                 field(Name; Rec.Name) { ApplicationArea = All; }
//                 field("Mobile No."; Rec."Mobile No.") { ApplicationArea = All; }
//                 field("Person to Meet"; Rec."Person to Meet") { ApplicationArea = All; }
//                 field("Check-In DateTime"; Rec."Check-In DateTime") { ApplicationArea = All; }
//                 field("Total Visits"; Rec."Total Visits") { ApplicationArea = All; }
//             }
//         }
//     }

//     actions
//     {
//         area(Processing)
//         {
//             action(NewVisitor)
//             {
//                 Caption = 'Register New Visitor';
//                 Image = NewCustomer;
//                 ApplicationArea = All;
//                 Promoted = true;
//                 PromotedCategory = New;

//                 trigger OnAction()
//                 var
//                     Visitor: Record "VMS Visitor";
//                 begin
//                     Visitor.Init();
//                     Visitor.Insert(true);
//                     Page.Run(Page::"VMS Visitor Card", Visitor);
//                 end;
//             }

//             action(IdentifyFace)
//             {
//                 Caption = 'Identify by Face (Azure)';
//                 Image = Camera;
//                 ApplicationArea = All;
//                 Promoted = true;
//                 PromotedCategory = Process;

//                 trigger OnAction()
//                 var
//                     AzureFace: Codeunit "VMS Azure Face API";
//                 begin
//                     AzureFace.IdentifyAndOpen();
//                 end;
//             }
//         }
//     }

//     var
//         MobileSearchTxt: Text[20];

//     local procedure SearchByMobile()
//     var
//         Visitor: Record "VMS Visitor";
//         NewVisitor: Record "VMS Visitor";
//     begin
//         if MobileSearchTxt = '' then exit;

//         Visitor.SetRange("Mobile No.", MobileSearchTxt);
//         if Visitor.FindFirst() then begin
//             Message('Returning visitor: %1', Visitor.Name);
//             Page.Run(Page::"VMS Visitor Card", Visitor);
//         end else
//             if Confirm('No visitor found for %1. Create new record?', true, MobileSearchTxt) then begin
//                 NewVisitor.Init();
//                 NewVisitor."Mobile No." := MobileSearchTxt;
//                 NewVisitor.Insert(true);
//                 Page.Run(Page::"VMS Visitor Card", NewVisitor);
//             end;
//     end;
// }


page 50112 "VMS Visitor List"
{
    Caption = 'Visitors';
    PageType = List;
    SourceTable = "VMS Visitor";
    CardPageId = "VMS Visitor Card";
    UsageCategory = Lists;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Search)
            {
                ShowCaption = false;
                field(MobileSearch; MobileSearchTxt)
                {
                    ApplicationArea = All;
                    Caption = 'Search by Mobile No.';
                    ToolTip = 'Enter mobile number and press Enter.';

                    trigger OnValidate()
                    begin
                        SearchByMobile();
                    end;
                }
            }

            repeater(Lines)
            {
                field("Visitor No."; Rec."Visitor No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field("Mobile No."; Rec."Mobile No.") { ApplicationArea = All; }
                field("Person to Meet"; Rec."Person to Meet") { ApplicationArea = All; }
                field("Check-In DateTime"; Rec."Check-In DateTime") { ApplicationArea = All; }
                field("Total Visits"; Rec."Total Visits") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(NewVisitor)
            {
                Caption = 'Register New Visitor';
                Image = NewCustomer;
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = New;

                trigger OnAction()
                var
                    Visitor: Record "VMS Visitor";
                begin
                    Visitor.Init();
                    Visitor.Insert(true);
                    Page.Run(Page::"VMS Visitor Card", Visitor);
                end;
            }

            action(IdentifyFace)
            {
                Caption = 'Identify by Face (AWS)';
                Image = Camera;
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    AWSFace: Codeunit "VMS Azure Face API";
                begin
                    AWSFace.IdentifyAndOpen();
                end;
            }
        }
    }

    var
        MobileSearchTxt: Text[20];

    local procedure SearchByMobile()
    var
        Visitor: Record "VMS Visitor";
        NewVisitor: Record "VMS Visitor";
    begin
        if MobileSearchTxt = '' then exit;

        Visitor.SetRange("Mobile No.", MobileSearchTxt);
        if Visitor.FindFirst() then begin
            Message('Returning visitor: %1', Visitor.Name);
            Page.Run(Page::"VMS Visitor Card", Visitor);
        end else
            if Confirm('No visitor found for %1. Create new record?', true, MobileSearchTxt) then begin
                NewVisitor.Init();
                NewVisitor."Mobile No." := MobileSearchTxt;
                NewVisitor.Insert(true);
                Page.Run(Page::"VMS Visitor Card", NewVisitor);
            end;
    end;
}