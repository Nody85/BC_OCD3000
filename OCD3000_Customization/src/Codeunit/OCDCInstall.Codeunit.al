namespace OCDC;
using OCD;

codeunit 95001 "OCDC Install"
{
    Subtype = Install;

    /// <summary>
    /// Triggered when the extension is installed for a company. Initializes the OCD setup if it does not exist.
    /// </summary>
    trigger OnInstallAppPerCompany()
    var
        OCDSetupRec: Record "OCD Setup";
    begin
        if OCDSetupRec.Get() then
            exit;

        OCDSetupRec.Init();
        OCDSetupRec.Validate(Prefix, 'RIB');
        OCDSetupRec.Validate(Publisher, 'RIB Software GmbH');
        OCDSetupRec.Insert(true);
    end;
}

