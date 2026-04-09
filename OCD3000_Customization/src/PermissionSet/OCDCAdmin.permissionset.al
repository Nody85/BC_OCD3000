namespace OCDC;
using OCD;

permissionset 95001 "OCDC Admin"
{
    Assignable = true;
    IncludedPermissionSets = "OCD Admin";
    Permissions = codeunit "OCDC Install" = X;
}