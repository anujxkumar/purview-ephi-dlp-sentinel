<#
.SYNOPSIS
  Assigned vs purchased for SKUs that matter to Purview / Sentinel / Entra (Graph).
.NOTES
  Connect-MgGraph -Scopes 'Organization.Read.All'
#>
$interesting = 'ENTERPRISEPACK|SPE_E3|SPE_E5|ENTERPRISEPREMIUM|EMS|EMSPREMIUM|INFORMATION_PROTECTION|PURVIEW|COMPLIANCE|AAD_PREMIUM|IDENTITY_THREAT|DEFENDER'
Get-MgSubscribedSku | Where-Object { $_.SkuPartNumber -match $interesting } | ForEach-Object {
    [pscustomobject]@{
        Sku       = $_.SkuPartNumber
        Assigned  = $_.ConsumedUnits
        Purchased = $_.PrepaidUnits.Enabled
        Free      = $_.PrepaidUnits.Enabled - $_.ConsumedUnits
    }
} | Sort-Object Sku | Format-Table -AutoSize
'Compare Assigned with the number of users each policy is scoped to.'
