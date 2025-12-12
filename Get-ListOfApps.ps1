function Get-ListOfApps {
    [CmdletBinding()]
    param(
        [Parameter(
            Mandatory = $true,
            Position = 0,
            ValueFromPipeline = $true,
            ValueFromPipelineByPropertyName = $true
        )]
        [string[]]$ComputerName,

        [switch]$ExcludeMicrosoft,

        # Wildcard filter for DisplayName (supports multiple values)
        [string[]]$NameLike,

        # Path to export results as CSV
        [string]$ExportCsv,

        # Show interactive grid window
        [switch]$GridView,

        # Output raw JSON instead of a table
        [switch]$AsJson
    )

    begin {
        $allResults = @()
    }

    process {
        foreach ($comp in $ComputerName) {
            try {
                $results = Invoke-Command -ComputerName $comp -ScriptBlock {
                    Get-ItemProperty "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*",
                                     "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*" |
                        Where-Object DisplayName |
                        Select-Object DisplayName, DisplayVersion, Publisher, InstallDate
                } -ErrorAction Stop

                $allResults += $results
            }
            catch {
                Write-Warning "Failed to query $comp : $($_.Exception.Message)"
            }
        }
    }

    end {
        if (-not $allResults) {
            Write-Verbose "No results returned."
            return
        }

        # Optional: filter out Microsoft publishers
        if ($ExcludeMicrosoft) {
            $allResults = $allResults | Where-Object {
                $_.Publisher -notmatch 'Microsoft Corporation|Microsoft'
            }
        }

        # New optional DisplayName wildcard filter
        if ($NameLike) {
            $filtered = @()
            foreach ($pattern in $NameLike) {
                $filtered += $allResults | Where-Object {
                    $_.DisplayName -like $pattern
                }
            }
            $allResults = $filtered | Sort-Object DisplayName -Unique
        }

        # Normalize InstallDate to MMDDYYYY and add ComputerName
        $allResults = $allResults | Select-Object `
            @{Name = 'ComputerName'; Expression = { $_.PSComputerName } },
            DisplayName,
            DisplayVersion,
            Publisher,
            @{Name = 'InstallDate'; Expression = {
                if ($_.InstallDate -and $_.InstallDate -is [string] -and $_.InstallDate -match '^\d{8}$') {
                    try {
                        [datetime]::ParseExact($_.InstallDate, 'yyyyMMdd', $null).ToString('MMddyyyy')
                    }
                    catch { $_.InstallDate }
                }
                elseif ($_.InstallDate -is [datetime]) {
                    $_.InstallDate.ToString('MMddyyyy')
                }
                else {
                    $_.InstallDate
                }
            } } |
            Sort-Object ComputerName, DisplayName

        # CSV export if requested
        if ($ExportCsv) {
            $allResults | Export-Csv -Path $ExportCsv -NoTypeInformation
        }

        # Output modes
        if ($AsJson) {
            $allResults | ConvertTo-Json -Depth 4
        }
        elseif ($GridView) {
            $allResults | Out-GridView -Title "Installed Applications"
        }
        else {
            $allResults | Format-Table -AutoSize
        }
    }
}
