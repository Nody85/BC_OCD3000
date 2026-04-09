namespace OCD;

using RIB.STV.Test;

permissionset 90000 "OCD Admin"
{
    Assignable = true;
    Permissions = tabledata "OCD Setup" = RIMD,
        table "OCD Setup" = X,
        codeunit "RIB Structure Test" = X;
}