<#
.SYNOPSIS
  Create an ePHI DLP policy and two rules in SIMULATION mode (TestWithoutNotifications by default).
.NOTES
  Install-Module ExchangeOnlineManagement; Connect-IPPSSession -UserPrincipalName admin@contoso.com
  SIT names must match the names in your tenant (Get-DlpSensitiveInformationType | Select Name).
.EXAMPLE
  .\New-EphiDlpPolicy.ps1 -IncidentMailbox compliance@contoso.com -CustomMrnSit 'Contoso MRN' -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string] $PolicyName = 'ePHI - Simulation',
    [Parameter(Mandatory)] [string] $IncidentMailbox,
    [string] $CustomMrnSit,
    [ValidateSet('TestWithoutNotifications', 'TestWithNotifications', 'Enable')] [string] $Mode = 'TestWithoutNotifications'
)
$sits = @(
    'U.S. Social Security Number (SSN)',
    'International Classification of Diseases (ICD-10-CM)',
    'International Classification of Diseases (ICD-9-CM)',
    'U.S. Drug Enforcement Agency (DEA) Number'
)
if ($CustomMrnSit) { $sits += $CustomMrnSit }
$available = (Get-DlpSensitiveInformationType).Name
$missing = $sits | Where-Object { $_ -notin $available }
if ($missing) { throw "These SITs aren't in the tenant: $($missing -join ', ')" }

function Get-SitSet([int] $Min, [int] $Max) {
    foreach ($s in $sits) { @{ Name = $s; minCount = "$Min"; maxCount = "$Max"; confidencelevel = 'Medium' } }
}

if ($PSCmdlet.ShouldProcess($PolicyName, "Create DLP policy ($Mode)")) {
    $policy = @{
        Name               = $PolicyName
        Mode               = $Mode
        ExchangeLocation   = 'All'
        SharePointLocation = 'All'
        OneDriveLocation   = 'All'
        TeamsLocation      = 'All'
        Comment            = 'ePHI discovery. Created in simulation; review weekly before enforcing.'
    }
    New-DlpCompliancePolicy @policy | Out-Null

    $low = @{
        Name                                = "$PolicyName - low volume"
        Policy                              = $PolicyName
        ContentContainsSensitiveInformation = @(Get-SitSet 1 9)
        AccessScope                         = 'NotInOrganization'
        GenerateIncidentReport              = $IncidentMailbox
        ReportSeverityLevel                 = 'Low'
    }
    New-DlpComplianceRule @low | Out-Null

    $high = @{
        Name                                = "$PolicyName - high volume"
        Policy                              = $PolicyName
        ContentContainsSensitiveInformation = @(Get-SitSet 10 -1)
        AccessScope                         = 'NotInOrganization'
        GenerateIncidentReport              = $IncidentMailbox
        ReportSeverityLevel                 = 'High'
        GenerateAlert                       = $IncidentMailbox
    }
    New-DlpComplianceRule @high | Out-Null

    Get-DlpCompliancePolicy -Identity $PolicyName | Select-Object Name, Mode, DistributionStatus
    'Distribution can take a while; wait for DistributionStatus = Success before reading simulation results.'
}
