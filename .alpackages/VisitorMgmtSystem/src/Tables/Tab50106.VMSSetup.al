// table 50106 "VMS Setup"
// {
//     Caption = 'VMS Setup';
//     DataClassification = CustomerContent;

//     fields
//     {
//         field(1; "Primary Key"; Code[10])
//         {
//             Caption = 'Primary Key';
//             DataClassification = CustomerContent;
//         }
//         field(2; "Visitor Nos."; Code[20])
//         {
//             Caption = 'Visitor Nos.';
//             DataClassification = CustomerContent;
//             TableRelation = "No. Series".Code;
//         }
//         field(3; "Azure API Endpoint"; Text[250])
//         {
//             Caption = 'Azure Face API Endpoint';
//             DataClassification = CustomerContent;
//         }
//         field(4; "Azure API Key"; Text[250])
//         {
//             Caption = 'Azure Face API Key';
//             DataClassification = CustomerContent;
//             ExtendedDatatype = Masked;
//         }
//         field(5; "Azure Person Group ID"; Text[64])
//         {
//             Caption = 'Person Group ID';
//             DataClassification = CustomerContent;
//         }
//         field(6; "Enable Face Recognition"; Boolean)
//         {
//             Caption = 'Enable Face Recognition';
//             DataClassification = CustomerContent;
//         }
//     }

//     keys
//     {
//         key(PK; "Primary Key") { Clustered = true; }
//     }
// }




table 50106 "VMS Setup"
{
    Caption = 'VMS Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
            DataClassification = CustomerContent;
        }
        field(2; "Visitor Nos."; Code[20])
        {
            Caption = 'Visitor Nos.';
            DataClassification = CustomerContent;
            TableRelation = "No. Series".Code;
        }
        field(3; "Azure API Endpoint"; Text[250])
        {
            Caption = 'Azure Face API Endpoint';
            DataClassification = CustomerContent;
            ObsoleteState = Pending;
            ObsoleteReason = 'Replaced by AWS Rekognition';
        }
        field(4; "Azure API Key"; Text[250])
        {
            Caption = 'Azure Face API Key';
            DataClassification = CustomerContent;
            ExtendedDatatype = Masked;
            ObsoleteState = Pending;
            ObsoleteReason = 'Replaced by AWS Rekognition';
        }
        field(5; "Azure Person Group ID"; Text[64])
        {
            Caption = 'Person Group ID';
            DataClassification = CustomerContent;
            ObsoleteState = Pending;
            ObsoleteReason = 'Replaced by AWS Rekognition';
        }
        field(6; "Enable Face Recognition"; Boolean)
        {
            Caption = 'Enable Face Recognition';
            DataClassification = CustomerContent;
        }
        field(7; "AWS Access Key ID"; Text[250])
        {
            Caption = 'AWS Access Key ID';
            DataClassification = CustomerContent;
        }
        field(8; "AWS Secret Access Key"; Text[250])
        {
            Caption = 'AWS Secret Access Key';
            DataClassification = CustomerContent;
            ExtendedDatatype = Masked;
        }
        field(9; "AWS Region"; Text[50])
        {
            Caption = 'AWS Region';
            DataClassification = CustomerContent;
        }
        field(10; "AWS Collection ID"; Text[64])
        {
            Caption = 'AWS Collection ID';
            DataClassification = CustomerContent;
        }
        field(11; "Middleware URL"; Text[250])
        {
            Caption = 'Middleware URL';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Primary Key") { Clustered = true; }
    }
}