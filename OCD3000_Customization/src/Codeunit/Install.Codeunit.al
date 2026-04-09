codeunit 95001 Install
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    var
        OCDSetup: Record "OCD Setup";
    begin
        if not OCDSetup.Get() then begin
            OCDSetup.Init();
            OCDSetup.Validate(Prefix, 'RIB');
            OCDSetup.Validate(Publisher, 'RIB Software GmbH');
            OCDSetup.Insert(true);
        end;
    end;
}