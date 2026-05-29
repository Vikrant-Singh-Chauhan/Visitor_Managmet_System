codeunit 50121 "VMS Management"
{
    procedure DoCheckIn(var Visitor: Record "VMS Visitor")
    var
        VisitLog: Record "VMS Visit Log";
    begin
        Visitor.TestField(Name);
        Visitor.TestField("Mobile No.");
        Visitor.TestField("Purpose of Visit");
        Visitor.TestField("Person to Meet");

        Visitor."Check-In DateTime" := CurrentDateTime();
        Visitor."Check-Out DateTime" := 0DT;
        Visitor.Modify(true);

        VisitLog.Init();
        VisitLog."Visitor No." := Visitor."Visitor No.";
        VisitLog."Visitor Name" := Visitor.Name;
        VisitLog."Purpose of Visit" := Visitor."Purpose of Visit";
        VisitLog."Person to Meet" := Visitor."Person to Meet";
        VisitLog."Check-In DateTime" := Visitor."Check-In DateTime";
        VisitLog.Status := VisitLog.Status::"Checked In";
        VisitLog.Insert(true);

        Message('Check-in recorded for %1 at %2.',
            Visitor.Name,
            Format(Visitor."Check-In DateTime", 0, '<Day,2>-<Month,2>-<Year4> <Hours24,2>:<Minutes,2>'));
    end;

    procedure DoCheckOut(var Visitor: Record "VMS Visitor")
    var
        VisitLog: Record "VMS Visit Log";
    begin
        VisitLog.SetRange("Visitor No.", Visitor."Visitor No.");
        VisitLog.SetRange(Status, VisitLog.Status::"Checked In");
        if not VisitLog.FindLast() then begin
            Message('No active check-in found for %1.', Visitor.Name);
            exit;
        end;

        VisitLog.DoCheckOut();

        Visitor."Check-Out DateTime" := VisitLog."Check-Out DateTime";
        Visitor.Modify(true);

        Message('Check-out recorded for %1 at %2.',
            Visitor.Name,
            Format(Visitor."Check-Out DateTime", 0, '<Day,2>-<Month,2>-<Year4> <Hours24,2>:<Minutes,2>'));
    end;
}