page 50111 "VMS Visitor Card"
{
    Caption = 'Visitor Card';
    PageType = Card;
    SourceTable = "VMS Visitor";
    UsageCategory = Documents;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'Visitor Details';

                field("Visitor No."; Rec."Visitor No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                }
                field("Mobile No."; Rec."Mobile No.")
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
                field("Check-In DateTime"; Rec."Check-In DateTime")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Check-Out DateTime"; Rec."Check-Out DateTime")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Total Visits"; Rec."Total Visits")
                {
                    ApplicationArea = All;
                    Editable = false;
                    DrillDown = true;

                    trigger OnDrillDown()
                    var
                        VisitLog: Record "VMS Visit Log";
                    begin
                        VisitLog.SetRange("Visitor No.", Rec."Visitor No.");
                        Page.Run(Page::"VMS Visit Log List", VisitLog);
                    end;
                }
                field(PhotoUploaded; PhotoUploadedTxt)
                {
                    ApplicationArea = All;
                    Caption = 'Photo';
                    Editable = false;
                    StyleExpr = PhotoStyle;
                }
            }
        }

        area(FactBoxes)
        {
            part(VisitHistory; "VMS Visit History FactBox")
            {
                ApplicationArea = All;
                SubPageLink = "Visitor No." = field("Visitor No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ImportPhoto)
            {
                Caption = 'Import Photo';
                Image = Picture;
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    IStream: InStream;
                    OStream: OutStream;
                    FileName: Text;
                begin
                    if not UploadIntoStream('Select Visitor Photo', '', 'Images|*.jpg;*.jpeg;*.png', FileName, IStream) then
                        exit;

                    Rec."Photo Blob".CreateOutStream(OStream);
                    CopyStream(OStream, IStream);
                    Rec.Modify(true);

                    PhotoUploadedTxt := 'Photo uploaded: ' + FileName;
                    PhotoStyle := 'Favorable';
                    CurrPage.Update(false);
                    Message('Photo saved successfully.');
                end;
            }

            action(CheckIn)
            {
                Caption = 'Check In';
                Image = Approve;
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    VMSMgt: Codeunit "VMS Management";
                begin
                    VMSMgt.DoCheckIn(Rec);
                    CurrPage.Update(false);
                end;
            }

            action(CheckOut)
            {
                Caption = 'Check Out';
                Image = ReleaseDoc;
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    VMSMgt: Codeunit "VMS Management";
                begin
                    VMSMgt.DoCheckOut(Rec);
                    CurrPage.Update(false);
                end;
            }

            action(RegisterFace)
            {
                Caption = 'Register Face (Azure)';
                Image = Camera;
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    AzureFace: Codeunit "VMS Azure Face API";
                begin
                    AzureFace.RegisterFace(Rec);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    var
        PhotoUploadedTxt: Text;
        PhotoStyle: Text;

    trigger OnAfterGetRecord()
    begin
        Rec.CalcFields("Photo Blob");
        if Rec."Photo Blob".HasValue() then begin
            PhotoUploadedTxt := '✓ Photo uploaded';
            PhotoStyle := 'Favorable';
        end else begin
            PhotoUploadedTxt := '✗ No photo uploaded';
            PhotoStyle := 'Unfavorable';
        end;
    end;
}