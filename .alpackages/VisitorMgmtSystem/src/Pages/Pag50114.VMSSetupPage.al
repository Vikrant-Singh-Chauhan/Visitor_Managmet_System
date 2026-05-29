


page 50114 "VMS Setup Page"
{
    Caption = 'Visitor Management Setup';
    PageType = Card;
    SourceTable = "VMS Setup";
    UsageCategory = Administration;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';
                field("Visitor Nos."; Rec."Visitor Nos.")
                {
                    ApplicationArea = All;
                }
            }

            group(AWSGroup)
            {
                Caption = 'AWS Rekognition';

                field("Enable Face Recognition"; Rec."Enable Face Recognition")
                {
                    ApplicationArea = All;
                }
                field("AWS Access Key ID"; Rec."AWS Access Key ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Your AWS Access Key ID from Security Credentials.';
                }
                field("AWS Secret Access Key"; Rec."AWS Secret Access Key")
                {
                    ApplicationArea = All;
                    ToolTip = 'Your AWS Secret Access Key from Security Credentials.';
                }
                field("AWS Region"; Rec."AWS Region")
                {
                    ApplicationArea = All;
                    ToolTip = 'AWS Region e.g. ap-south-1 for Mumbai.';
                }
                field("AWS Collection ID"; Rec."AWS Collection ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Name for your face collection e.g. company-visitors';
                }
                field("Middleware URL"; Rec."Middleware URL")
                {
                    ApplicationArea = All;
                    ToolTip = 'e.g. http://localhost:3000';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(CreateCollection)
            {
                Caption = 'Create AWS Collection';
                Image = Add;
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    AWSFace: Codeunit "VMS Azure Face API";
                begin
                    AWSFace.CreatePersonGroup();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if not Rec.Get() then begin
            Rec.Init();
            Rec."Primary Key" := '';
            Rec.Insert();
        end;
    end;
}

page 50115 "VMS Visit History FactBox"
{
    Caption = 'Visit History';
    PageType = ListPart;
    SourceTable = "VMS Visit Log";
    Editable = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Check-In DateTime"; Rec."Check-In DateTime")
                {
                    ApplicationArea = All;
                }
                field("Purpose of Visit"; Rec."Purpose of Visit")
                {
                    ApplicationArea = All;
                }
                field("Person to Meet"; Rec."Person to Meet")
                {
                    ApplicationArea = All;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                    StyleExpr = StatusStyle;
                }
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




// page 50114 "VMS Setup Page"
// {
//     Caption = 'Visitor Management Setup';
//     PageType = Card;
//     SourceTable = "VMS Setup";
//     UsageCategory = Administration;
//     ApplicationArea = All;

//     layout
//     {
//         area(Content)
//         {
//             group(General)
//             {
//                 Caption = 'General';
//                 field("Visitor Nos."; Rec."Visitor Nos.") { ApplicationArea = All; }
//             }
//             group(AzureGroup)
//             {
//                 Caption = 'Azure Face API';
//                 field("Enable Face Recognition"; Rec."Enable Face Recognition") { ApplicationArea = All; }
//                 field("Azure API Endpoint"; Rec."Azure API Endpoint") { ApplicationArea = All; }
//                 field("Azure API Key"; Rec."Azure API Key") { ApplicationArea = All; }
//                 field("Azure Person Group ID"; Rec."Azure Person Group ID") { ApplicationArea = All; }
//             }
//         }
//     }

//     actions
//     {
//         area(Processing)
//         {
//             action(CreatePersonGroup)
//             {
//                 Caption = 'Create Person Group in Azure';
//                 Image = Add;
//                 ApplicationArea = All;
//                 Promoted = true;
//                 PromotedCategory = Process;

//                 trigger OnAction()
//                 var
//                     AzureFace: Codeunit "VMS Azure Face API";
//                 begin
//                     AzureFace.CreatePersonGroup();
//                 end;
//             }

//             action(TrainModel)
//             {
//                 Caption = 'Train Face Model';
//                 Image = Process;
//                 ApplicationArea = All;
//                 Promoted = true;
//                 PromotedCategory = Process;

//                 trigger OnAction()
//                 var
//                     AzureFace: Codeunit "VMS Azure Face API";
//                 begin
//                     AzureFace.TrainPersonGroup();
//                     Message('Training request sent to Azure.');
//                 end;
//             }
//         }
//     }

//     // FactBox for Visitor Card
//     trigger OnOpenPage()
//     begin
//         if not Rec.Get() then begin
//             Rec.Init();
//             Rec."Primary Key" := '';
//             Rec.Insert();
//         end;
//     end;
// }

// // ── Visit History FactBox ────────────────────────────────────────────
// page 50115 "VMS Visit History FactBox"
// {
//     Caption = 'Visit History';
//     PageType = ListPart;
//     SourceTable = "VMS Visit Log";
//     Editable = false;
//     ApplicationArea = All;

//     layout
//     {
//         area(Content)
//         {
//             repeater(Lines)
//             {
//                 field("Check-In DateTime"; Rec."Check-In DateTime") { ApplicationArea = All; }
//                 field("Purpose of Visit"; Rec."Purpose of Visit") { ApplicationArea = All; }
//                 field("Person to Meet"; Rec."Person to Meet") { ApplicationArea = All; }
//                 field(Status; Rec.Status)
//                 {
//                     ApplicationArea = All;
//                     StyleExpr = StatusStyle;
//                 }
//             }
//         }
//     }

//     var
//         StatusStyle: Text;

//     trigger OnAfterGetRecord()
//     begin
//         if Rec.Status = Rec.Status::"Checked In" then
//             StatusStyle := 'Favorable'
//         else
//             StatusStyle := 'Standard';
//     end;
// }


