namespace RIB.OCD3000.Setup;
using OCD;

tableextension 95001 "OCDC Setup" extends "OCD Setup"
{
    fields
    {
        field(95001; "RIB Custom Field"; Code[20])
        {
            Caption = 'Custom Field';
            DataClassification = CustomerContent;
            ToolTip = 'Specifies the custom field.';
        }
    }
}
