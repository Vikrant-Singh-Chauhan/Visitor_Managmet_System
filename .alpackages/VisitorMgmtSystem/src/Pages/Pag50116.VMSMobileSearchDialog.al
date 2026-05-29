page 50116 "VMS Mobile Search Dialog"
{
    Caption = 'Search by Mobile Number';
    PageType = StandardDialog;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = '';
                ShowCaption = false;

                field(PromptTxt; PromptText)
                {
                    ApplicationArea = All;
                    Editable = false;
                    ShowCaption = false;
                    Style = Strong;
                }
                field(MobileNo; MobileNoValue)
                {
                    ApplicationArea = All;
                    Caption = 'Mobile Number';
                    ToolTip = 'Enter the visitor mobile number.';
                }
            }
        }
    }

    var
        PromptText: Text;
        MobileNoValue: Text[20];

    procedure SetPrompt(Txt: Text)
    begin
        PromptText := Txt;
    end;

    procedure GetMobileNo(): Text[20]
    begin
        exit(MobileNoValue);
    end;
}