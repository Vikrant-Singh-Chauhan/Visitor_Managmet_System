codeunit 50101 "VMS Azure Face API"
{
    procedure CreatePersonGroup()
    var
        Setup: Record "VMS Setup";
        Client: HttpClient;
        Req: HttpRequestMessage;
        Resp: HttpResponseMessage;
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
        Body: Text;
        RespTxt: Text;
    begin


        GetSetup(Setup);
        Body := '{"CollectionId":"' + Setup."AWS Collection ID" + '"}';
        Content.WriteFrom(Body);
        Content.GetHeaders(ContentHeaders);
        if ContentHeaders.Contains('Content-Type') then
            ContentHeaders.Remove('Content-Type');
        ContentHeaders.Add('Content-Type', 'application/json');
        Req.Method := 'POST';
        Req.SetRequestUri(Setup."Middleware URL" + '/create-collection');
        Req.Content := Content;
        AddMiddlewareHeaders(Client, Setup);
        Client.Send(Req, Resp);
        RespTxt := GetRespText(Resp);
        if Resp.HttpStatusCode() = 200 then
            Message('AWS Collection "%1" is ready.', Setup."AWS Collection ID")
        else
            Error('Error: %1', RespTxt);
    end;

    procedure RegisterFace(var Visitor: Record "VMS Visitor")
    var
        Setup: Record "VMS Setup";
        Client: HttpClient;
        Req: HttpRequestMessage;
        Resp: HttpResponseMessage;
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
        Body: Text;
        RespTxt: Text;
        JObj: JsonObject;
        JTok: JsonToken;
        FaceId: Text;
    begin
        GetSetup(Setup);
        Visitor.CalcFields("Photo Blob");
        if not Visitor."Photo Blob".HasValue() then
            Error('Please import a photo first.');
        Body := '{"CollectionId":"' + Setup."AWS Collection ID" + '",' + '"VisitorNo":"' + Visitor."Visitor No." + '",' + '"ImageBase64":"' + PhotoBase64(Visitor) + '"}';
        Content.WriteFrom(Body);
        Content.GetHeaders(ContentHeaders);
        if ContentHeaders.Contains('Content-Type') then
            ContentHeaders.Remove('Content-Type');
        ContentHeaders.Add('Content-Type', 'application/json');
        Req.Method := 'POST';
        Req.SetRequestUri(Setup."Middleware URL" + '/register-face');
        Req.Content := Content;
        AddMiddlewareHeaders(Client, Setup);
        Client.Send(Req, Resp);
        RespTxt := GetRespText(Resp);
        if Resp.HttpStatusCode() <> 200 then
            Error('Register failed: %1', RespTxt);
        if JObj.ReadFrom(RespTxt) then
            if JObj.Get('FaceId', JTok) then begin
                FaceId := JTok.AsValue().AsText();
                if FaceId <> '' then begin
                    Visitor."Azure Person ID" := FaceId;
                    Visitor.Modify(true);
                end;
            end;
        Message('Face registered for "%1" successfully.', Visitor.Name);
    end;

    procedure TrainPersonGroup()
    begin
        Message('AWS Rekognition does not need training. Faces are ready immediately.');
    end;

    procedure IdentifyAndOpen()
    var
        Setup: Record "VMS Setup";
        Client: HttpClient;
        Req: HttpRequestMessage;
        Resp: HttpResponseMessage;
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
        IStream: InStream;
        FileName: Text;
        Base64: Codeunit "Base64 Convert";
        ImageBase64: Text;
        Body: Text;
        RespTxt: Text;
        JObj: JsonObject;
        JTok: JsonToken;
        Found: Boolean;
        VisitorNo: Code[20];
        Visitor: Record "VMS Visitor";
        NewVisitor: Record "VMS Visitor";
        MobileNo: Text[20];
        FoundByMobile: Boolean;
        Success: Boolean;
    begin
        GetSetup(Setup);

        if not UploadIntoStream('Select Visitor Photo', '',
            'Images|*.jpg;*.jpeg;*.png', FileName, IStream) then
            exit;

        ImageBase64 := Base64.ToBase64(IStream);

        if ImageBase64 = '' then begin
            Message('Could not read photo. Please try again.');
            exit;
        end;

        Body := '{"CollectionId":"' + Setup."AWS Collection ID" + '",' +
                '"ImageBase64":"' + ImageBase64 + '"}';

        Content.WriteFrom(Body);
        Content.GetHeaders(ContentHeaders);
        if ContentHeaders.Contains('Content-Type') then
            ContentHeaders.Remove('Content-Type');
        ContentHeaders.Add('Content-Type', 'application/json');

        Req.Method := 'POST';
        Req.SetRequestUri(Setup."Middleware URL" + '/search-face');
        Req.Content := Content;
        AddMiddlewareHeaders(Client, Setup);



        // Try to send - catch timeout
        Success := false;
        if Client.Send(Req, Resp) then begin
            if Resp.HttpStatusCode() = 200 then
                Success := true;
        end;



        // If timeout or failed
        if not Success then begin
            Message('Face recognition is taking too long.\Please search by mobile number instead.');
            SearchByMobileNumber();
            exit;
        end;

        RespTxt := GetRespText(Resp);

        Found := false;
        if JObj.ReadFrom(RespTxt) then
            if JObj.Get('found', JTok) then
                Found := JTok.AsValue().AsBoolean();

        if Found then begin
            if JObj.Get('VisitorNo', JTok) then
                VisitorNo := CopyStr(JTok.AsValue().AsText(), 1, 20);
            if Visitor.Get(VisitorNo) then begin
                Message('Welcome back, %1!', Visitor.Name);
                Page.Run(Page::"VMS Visitor Card", Visitor);
                exit;
            end;
        end;


        // Face not matched
        Message('Face not recognised.\Please try searching by mobile number.');
        SearchByMobileNumber();
    end;

    local procedure SearchByMobileNumber()
    var
        Visitor: Record "VMS Visitor";
        NewVisitor: Record "VMS Visitor";
        MobileNo: Text[20];
        FoundByMobile: Boolean;
    begin
        FoundByMobile := false;
        MobileNo := '';


        // Ask for mobile number
        if not InputDialog('Search by Mobile Number',
            'Enter mobile number to find visitor:', MobileNo) then
            exit;

        if MobileNo = '' then
            exit;

        Visitor.Reset();
        Visitor.SetRange("Mobile No.", MobileNo);
        if Visitor.FindFirst() then begin
            FoundByMobile := true;
            Message('Visitor found: %1', Visitor.Name);
            Page.Run(Page::"VMS Visitor Card", Visitor);
            exit;
        end;

        if not FoundByMobile then
            if Confirm('No visitor found for mobile %1.\Create a new visitor record?',
                true, MobileNo) then begin
                NewVisitor.Init();
                if MobileNo <> '' then
                    NewVisitor."Mobile No." := MobileNo;
                NewVisitor.Insert(true);
                Page.Run(Page::"VMS Visitor Card", NewVisitor);
            end;
    end;


    local procedure InputDialog(Title: Text; Prompt: Text; var Value: Text[20]): Boolean
    var
        SearchPage: Page "VMS Mobile Search Dialog";
    begin
        SearchPage.SetPrompt(Prompt);
        if SearchPage.RunModal() = Action::OK then begin
            Value := SearchPage.GetMobileNo();
            exit(true);
        end;
        exit(false);
    end;

    local procedure AddMiddlewareHeaders(var Client: HttpClient; Setup: Record "VMS Setup")
    begin
        Client.DefaultRequestHeaders().Add('x-aws-key', Setup."AWS Access Key ID");
        Client.DefaultRequestHeaders().Add('x-aws-secret', Setup."AWS Secret Access Key");
        Client.DefaultRequestHeaders().Add('x-aws-region', Setup."AWS Region");
    end;


    local procedure PhotoBase64(Visitor: Record "VMS Visitor"): Text
    var
        IStream: InStream;
        Base64: Codeunit "Base64 Convert";
    begin
        Visitor.CalcFields("Photo Blob");
        if not Visitor."Photo Blob".HasValue() then
            Error('No photo found. Please import a photo first.');
        Visitor."Photo Blob".CreateInStream(IStream);
        exit(Base64.ToBase64(IStream));
    end;


    local procedure GetRespText(Resp: HttpResponseMessage): Text
    var
        Txt: Text;
    begin
        Resp.Content().ReadAs(Txt);
        exit(Txt);
    end;


    local procedure GetSetup(var Setup: Record "VMS Setup")
    begin
        if not Setup.Get() then
            Error('VMS Setup not configured.');
        Setup.TestField("AWS Access Key ID");
        Setup.TestField("AWS Secret Access Key");
        Setup.TestField("AWS Region");
        Setup.TestField("AWS Collection ID");
        Setup.TestField("Middleware URL");
    end;

    local procedure EscJson(Input: Text): Text
    begin
        exit(Input.Replace('\', '\\').Replace('"', '\"'));
    end;
}