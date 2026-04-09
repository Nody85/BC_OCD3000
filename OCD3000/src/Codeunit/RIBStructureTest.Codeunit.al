namespace RIB.STV.Test;

using OCD;
using System.Apps;
using System.Reflection;

codeunit 90000 "RIB Structure Test"
{
    Subtype = Test;

    var
        AppViolationErr: Label 'App "%1": %2 Objekte without Prefix\', Comment = '%1 = App Name, %2 = Number of Objects';
        CaptionMismatchErr: Label '- Caption-Abweichung bei "%1": Liste="%2", Karte="%3"', Comment = '%1 = Action Name, %2 = List Caption, %3 = Card Caption';
        InconsistencyFoundErr: Label 'Aktions-Inkonsistenzen gefunden:\';
        OrderMismatchErr: Label '- Reihenfolge-Abweichung (Index %1): Liste hat "%2", Karte hat "%3"', Comment = '%1 = Index, %2 = List Action, %3 = Card Action';
        PromotedMismatchErr: Label '- Promoted-Abweichung bei "%1": Liste=%2, Karte=%3', Comment = '%1 = Action Name, %2 = List Promoted, %3 = Card Promoted';
        RIBPrefixViolationsErr: Label 'RIB Prefix Violations found:\';
        RunObjectIDMismatchErr: Label '- RunObjectID-Abweichung bei "%1"', Comment = '%1 = Action Name';
        RunObjectTypeMismatchErr: Label '- RunObjectType-Abweichung bei "%1"', Comment = '%1 = Action Name';
        InconsistencyHeaderErr: Label '--- Inkonsistenzen bei Page %1 (Liste) und %2 (Karte) ---', Comment = '%1 = ListPageID, %2 = CardPageID';

    [Test]
    procedure TestPageActionsConsistency()
    var
        AllObjWithCaption: Record AllObjWithCaption;
        NavAppInstalledApp: Record "NAV App Installed App";
        PageMetadata: Record "Page Metadata";
        i: Integer;
        ErrorList: List of [Text];
        IgnoredActions: List of [Text];
        ErrorMessage: Text;
        TargetPublisher: Text;
    begin
        // Ausnahmen geleert - können bei Bedarf app-spezifisch gefüllt werden
        Clear(IgnoredActions);
        OnBeforeGetIgnoredActions(IgnoredActions);

        TargetPublisher := GetTargetPublisher();
        OnBeforeGetTargetPublisher(TargetPublisher);

        // 1. Automatische Ermittlung aller List- und Card-Paare für eigene Apps
        NavAppInstalledApp.SetRange(Publisher, TargetPublisher);
        if NavAppInstalledApp.FindSet() then
            repeat
                AllObjWithCaption.SetRange("Object Type", AllObjWithCaption."Object Type"::Page);
                AllObjWithCaption.SetRange("App Package ID", NavAppInstalledApp."Package ID");
                if AllObjWithCaption.FindSet() then
                    repeat
                        if PageMetadata.Get(AllObjWithCaption."Object ID") then
                            // Nur Listen prüfen, die eine verbundene Karte (CardPageID) haben
                            if (PageMetadata.PageType = PageMetadata.PageType::List) and (PageMetadata.CardPageID <> 0) then
                                // Kein Prefix nötig, da die Page selbst aus der eigenen App stammt
                                ComparePageActions(PageMetadata.ID, PageMetadata.CardPageID, '', IgnoredActions, ErrorList);
                    until AllObjWithCaption.Next() = 0;
            until NavAppInstalledApp.Next() = 0;

        // 2. Optional: Standard-Pages mit Prefix testen (z.B. Posted Sales Invoices)
        // ComparePageActions(Page::"Posted Sales Invoices", Page::"Posted Sales Invoice", '@RIB*|@GOB*', IgnoredActions, ErrorList);

        // Fehler auswerten
        if ErrorList.Count() > 0 then begin
            ErrorMessage := InconsistencyFoundErr;
            for i := 1 to ErrorList.Count() do
                ErrorMessage += ErrorList.Get(i) + '\';
            Error(ErrorMessage);
        end;
    end;

    [Test]
    procedure TestRIBAllApps()
    var
        NavAppInstalledApp: Record "NAV App Installed App";
        AllViolations: Dictionary of [Text, List of [Text]];
        ViolationList: List of [Text];
        AppName: Text;
        ErrorMessage: Text;
        TargetPublisher: Text;
    begin
        TargetPublisher := GetTargetPublisher();
        OnBeforeGetTargetPublisher(TargetPublisher);

        NavAppInstalledApp.SetRange(Publisher, TargetPublisher);
        if NavAppInstalledApp.FindSet() then
            repeat
                ViolationList := CheckRIBPrefixInApp(NavAppInstalledApp);
                if ViolationList.Count() > 0 then
                    AllViolations.Add(NavAppInstalledApp.Name, ViolationList);
            until NavAppInstalledApp.Next() = 0;

        // Evaluate all violations at the end
        if AllViolations.Count() > 0 then begin
            ErrorMessage := RIBPrefixViolationsErr;
            foreach AppName in AllViolations.Keys() do begin
                ViolationList := AllViolations.Get(AppName);
                ErrorMessage += StrSubstNo(AppViolationErr, AppName, ViolationList.Count());
            end;
            Error(ErrorMessage);
        end;
    end;

    local procedure CheckActionOrder(CardPageID: Integer; CommonActionsList: List of [Text]; var ErrorList: List of [Text])
    var
        PageActionCard: Record "Page Action";
        i: Integer;
        CommonActionsCard: List of [Text];
    begin
        PageActionCard.Reset();
        PageActionCard.SetRange("Page ID", CardPageID);
        PageActionCard.SetFilter(Name, '<>%1', '');
        if PageActionCard.FindSet() then
            repeat
                if CommonActionsList.Contains(PageActionCard.Name) then
                    CommonActionsCard.Add(PageActionCard.Name);
            until PageActionCard.Next() = 0;

        if CommonActionsList.Count() = CommonActionsCard.Count() then
            for i := 1 to CommonActionsList.Count() do
                if CommonActionsList.Get(i) <> CommonActionsCard.Get(i) then
                    ErrorList.Add(StrSubstNo(OrderMismatchErr, i, CommonActionsList.Get(i), CommonActionsCard.Get(i)));
    end;

    local procedure CheckActionProperties(PageActionList: Record "Page Action"; PageActionCard: Record "Page Action"; var ErrorList: List of [Text])
    begin
        if PageActionList.Caption <> PageActionCard.Caption then
            ErrorList.Add(StrSubstNo(CaptionMismatchErr, PageActionList.Name, PageActionList.Caption, PageActionCard.Caption));
        if PageActionList.RunObjectType <> PageActionCard.RunObjectType then
            ErrorList.Add(StrSubstNo(RunObjectTypeMismatchErr, PageActionList.Name));
        if PageActionList.RunObjectID <> PageActionCard.RunObjectID then
            ErrorList.Add(StrSubstNo(RunObjectIDMismatchErr, PageActionList.Name));
        if PageActionList.Promoted <> PageActionCard.Promoted then
            ErrorList.Add(StrSubstNo(PromotedMismatchErr, PageActionList.Name, PageActionList.Promoted, PageActionCard.Promoted));
    end;

    local procedure CheckRIBPrefixInApp(NavAppInstalledApp: Record "NAV App Installed App"): List of [Text]
    var
        AllObjWithCaption: Record AllObjWithCaption;
        ViolationList: List of [Text];
        PrefixFilter: Text;
        ViolationText: Text;
    begin
        PrefixFilter := '@RIB*';
        OnBeforeGetPrefixFilter(PrefixFilter);

        // Filter objects by app ID that don't start with RIB
        AllObjWithCaption.SetRange("App Package ID", NavAppInstalledApp."Package ID");
        AllObjWithCaption.SetFilter("Object Name", '<>%1', PrefixFilter);

        if AllObjWithCaption.FindSet() then
            repeat
                ViolationText := StrSubstNo('%1: %2', AllObjWithCaption."Object Type", AllObjWithCaption."Object Name");
                ViolationList.Add(ViolationText);
            until AllObjWithCaption.Next() = 0;

        exit(ViolationList);
    end;

    local procedure ComparePageActions(ListPageID: Integer; CardPageID: Integer; ActionPrefixFilter: Text; IgnoredActions: List of [Text]; var ErrorList: List of [Text])
    var
        PageActionCard: Record "Page Action";
        PageActionList: Record "Page Action";
        StartErrorCount: Integer;
        CommonActionsList: List of [Text];
    begin
        StartErrorCount := ErrorList.Count();

        // 1. Eigenschaften von Aktionen vergleichen, die auf beiden Pages existieren
        PageActionList.SetRange("Page ID", ListPageID);
        PageActionList.SetFilter(Name, '<>%1', ''); // Leere Namen (wie Separatoren ohne Name) ignorieren

        // Falls gesetzt, nur Aktionen der eigenen App (anhand des Namens-Prefix) filtern
        if ActionPrefixFilter <> '' then
            PageActionList.SetFilter(Name, ActionPrefixFilter);

        if PageActionList.FindSet() then
            repeat
                if not IgnoredActions.Contains(PageActionList.Name) then begin
                    PageActionCard.SetRange("Page ID", CardPageID);
                    PageActionCard.SetRange(Name, PageActionList.Name);
                    if PageActionCard.FindFirst() then begin
                        CheckActionProperties(PageActionList, PageActionCard, ErrorList);
                        // Gemeinsame Aktionen für den Reihenfolge-Check merken
                        CommonActionsList.Add(PageActionList.Name);
                    end;
                end;
            until PageActionList.Next() = 0;

        // 2. Relative Reihenfolge abgleichen
        CheckActionOrder(CardPageID, CommonActionsList, ErrorList);

        // Wenn bei diesem Page-Paar Fehler gefunden wurden, fügen wir eine Überschrift ein
        if ErrorList.Count() > StartErrorCount then
            ErrorList.Insert(StartErrorCount + 1, StrSubstNo(InconsistencyHeaderErr, ListPageID, CardPageID));
    end;

    local procedure GetTargetPublisher(): Text
    var
        Setup: Record "OCD Setup";
    begin
        if Setup.FindFirst() and (Setup.Publisher <> '') then
            exit(Setup.Publisher);
        exit('RIB Cosinus GmbH');
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeGetIgnoredActions(var IgnoredActions: List of [Text])
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeGetTargetPublisher(var TargetPublisher: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeGetPrefixFilter(var PrefixFilter: Text)
    begin
    end;
}
