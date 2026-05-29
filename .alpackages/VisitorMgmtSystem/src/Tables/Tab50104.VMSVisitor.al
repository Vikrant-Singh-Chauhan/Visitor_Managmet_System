table 50104 "VMS Visitor"
{
    Caption = 'VMS Visitor';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Visitor No."; Code[20])
        {
            Caption = 'Visitor No.';
            DataClassification = CustomerContent;
        }
        field(2; "Name"; Text[100])
        {
            Caption = 'Name';
            DataClassification = CustomerContent;
            NotBlank = true;
        }
        field(3; "Mobile No."; Text[20])
        {
            Caption = 'Mobile No.';
            DataClassification = CustomerContent;
            NotBlank = true;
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
        field(6; "Photo"; Media)
        {
            Caption = 'Photo';
            DataClassification = CustomerContent;
        }
        field(11; "Visitor Photo"; MediaSet)
        {
            Caption = 'Visitor Photo';
            DataClassification = CustomerContent;
        }
        field(12; "Photo Blob"; Blob)
        {
            Caption = 'Photo Blob';
            DataClassification = CustomerContent;
        }
        field(7; "Check-In DateTime"; DateTime)
        {
            Caption = 'Check-In Date/Time';
            DataClassification = CustomerContent;
        }
        field(8; "Check-Out DateTime"; DateTime)
        {
            Caption = 'Check-Out Date/Time';
            DataClassification = CustomerContent;
        }
        field(9; "Azure Person ID"; Text[100])
        {
            Caption = 'Azure Person ID';
            DataClassification = CustomerContent;
        }
        field(10; "Total Visits"; Integer)
        {
            Caption = 'Total Visits';
            FieldClass = FlowField;
            CalcFormula = count("VMS Visit Log" where("Visitor No." = field("Visitor No.")));
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Visitor No.") { Clustered = true; }
        key(Mobile; "Mobile No.") { }
    }

    trigger OnInsert()
    var
        VMSSetup: Record "VMS Setup";
        NoSeries: Codeunit "No. Series";
    begin
        if "Visitor No." = '' then begin
            VMSSetup.Get();
            VMSSetup.TestField("Visitor Nos.");
            "Visitor No." := NoSeries.GetNextNo(VMSSetup."Visitor Nos.", Today());
        end;
        "Check-In DateTime" := CurrentDateTime();
    end;
}