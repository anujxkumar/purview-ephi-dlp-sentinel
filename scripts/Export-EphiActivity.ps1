<#
.SYNOPSIS
  Export Activity explorer events (e.g. DLP rule matches) for a period to CSV, following the paging watermark.
.NOTES
  Connect-IPPSSession first. Needs Activity explorer permissions.
.EXAMPLE
  .\Export-EphiActivity.ps1 -Days 7 -Activity DLPRuleMatch -OutFile ephi-dlp-7d.csv
#>
param(
    [int] $Days = 7,
    [string] $Activity = 'DLPRuleMatch',
    [string] $OutFile = '.\activity-export.csv'
)
$start = (Get-Date).AddDays(-$Days).ToUniversalTime().ToString('MM/dd/yyyy HH:mm:ss')
$end   = (Get-Date).ToUniversalTime().ToString('MM/dd/yyyy HH:mm:ss')
$req = @{ StartTime = $start; EndTime = $end; Filter1 = @('Activity', $Activity); OutputFormat = 'Json'; PageSize = 5000 }
$all = [System.Collections.Generic.List[object]]::new()
$page = Export-ActivityExplorerData @req
while ($page) {
    if ($page.ResultData) { ($page.ResultData | ConvertFrom-Json) | ForEach-Object { $all.Add($_) } }
    if ($page.LastPage) { break }
    $page = Export-ActivityExplorerData @req -PageCookie $page.WaterMark
}
$all | Select-Object Happened, Activity, Workload, User, FilePath, PolicyName, RuleName, EmailSubject, TargetDomain |
    Export-Csv $OutFile -NoTypeInformation
"$($all.Count) events exported to $OutFile"
