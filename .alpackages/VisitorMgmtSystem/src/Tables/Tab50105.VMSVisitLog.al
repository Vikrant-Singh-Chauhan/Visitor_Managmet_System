table 50105 "VMS Visit Log"
{
    Caption = 'VMS Visit Log';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            DataClassification = CustomerContent;
        }
        field(2; "Visitor No."; Code[20])
        {
            Caption = 'Visitor No.';
            DataClassification = CustomerContent;
            TableRelation = "VMS Visitor"."Visitor No.";
        }
        field(3; "Visitor Name"; Text[100])
        {
            Caption = 'Visitor Name';
            DataClassification = CustomerContent;
        }
        field(4; "Purpose of Visit"; Text[250])
        {
            Caption = 'Purpose of Visit';
            DataClassification = CustomerContent;
        }
        field(5; "Person to Meet"; Text[100])
        {
            Caption = 'Person to Meet';
            DataClassification = CustomerContent;
        }
        field(6; "Check-In DateTime"; DateTime)
        {
            Caption = 'Check-In Date/Time';
            DataClassification = CustomerContent;
        }
        field(7; "Check-Out DateTime"; DateTime)
        {
            Caption = 'Check-Out Date/Time';
            DataClassification = CustomerContent;
        }
        field(8; "Status"; Option)
        {
            Caption = 'Status';
            OptionMembers = "Checked In","Checked Out";
            OptionCaption = 'Checked In,Checked Out';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(Visitor; "Visitor No.", "Check-In DateTime") { }
    }

    procedure DoCheckOut()
    begin
        "Check-Out DateTime" := CurrentDateTime();
        Status := Status::"Checked Out";
        Modify(true);
    end;
}