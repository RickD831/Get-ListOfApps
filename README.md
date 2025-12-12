# Get-ListOfApps PowerShell Function

`Get-ListOfApps` is a PowerShell function that remotely retrieves installed applications from Windows computers. It reads both 32-bit and 64-bit software registry locations, normalizes install dates, supports filtering, and outputs results in table, CSV, JSON, or GridView formats.

This tool provides a safe and efficient alternative to `Win32_Product`, avoiding the repair actions that class can trigger.

---

## Features

- Query installed applications from **remote Windows machines**
- Reads both **HKLM\Software** and **HKLM\Software\WOW6432Node** uninstall keys
- **No Win32_Product usage** (avoids MSI repair scans)
- Supports multiple remote hosts via array or pipeline
- Optional filtering:
  - `-ExcludeMicrosoft` to remove Microsoft-published applications
  - `-NameLike` wildcard search (supports multiple patterns)
- Multiple output modes:
  - Table view (default)
  - CSV export
  - JSON output
  - GUI GridView
- Normalizes `InstallDate` to **MMDDYYYY**
- Warning messages for unreachable systems

---

## Installation

Place the function into a `.ps1` file such as:

Get-ListOfApps.ps1

Import it with:

```powershell
. .\Get-ListOfApps.ps1
```

To load automatically, add the function to your PowerShell profile:

```powershell
notepad $PROFILE
```

Paste the function, save, and restart PowerShell.

---

## Parameters

| Parameter          | Type     | Description                                                                 |
|-------------------|----------|-----------------------------------------------------------------------------|
| `ComputerName`     | string[] | One or more remote computers to query. Required.                            |
| `ExcludeMicrosoft` | switch   | Removes applications where Publisher contains “Microsoft” or “Microsoft Corporation”. |
| `NameLike`         | string[] | Wildcard patterns for filtering DisplayName. Supports multiple entries.     |
| `ExportCsv`        | string   | Path to save results as a CSV file.                                         |
| `GridView`         | switch   | Displays results in an Out-GridView window.                                 |
| `AsJson`           | switch   | Outputs JSON instead of table formatting.                                   |

---

## Output Columns

| Column           | Description                                           |
|------------------|-------------------------------------------------------|
| `ComputerName`   | The remote system queried                             |
| `DisplayName`    | Application name                                      |
| `DisplayVersion` | Version number                                        |
| `Publisher`      | Software publisher                                    |
| `InstallDate`    | Installation date (formatted MMDDYYYY if available)   |

---

# Usage Examples

## Query a single computer

```powershell
Get-ListOfApps SERVER01
```

## Query multiple computers

```powershell
Get-ListOfApps SERVER01, SERVER02, SQL01
```

Or via pipeline:

```powershell
Get-Content servers.txt | Get-ListOfApps
```

## Exclude Microsoft software

```powershell
Get-ListOfApps SERVER01 -ExcludeMicrosoft
```

## Filter by app name

### Find Chrome
```powershell
Get-ListOfApps SERVER01 -NameLike "*chrome*"
```

### SQL tools
```powershell
Get-ListOfApps SERVER01 -NameLike "SQL*"
```

### Multiple wildcard filters
```powershell
Get-ListOfApps SERVER01 -NameLike "*chrome*", "*adobe*", "*java*"
```

## Export results to CSV

```powershell
Get-ListOfApps SERVER01, SERVER02 -ExcludeMicrosoft -ExportCsv "C:\Reports\InstalledApps.csv"
```

## Output as JSON

```powershell
Get-ListOfApps SERVER01 -AsJson
```

## GUI view with filtering/search

```powershell
Get-ListOfApps SERVER01 -GridView
```

## Full example combining filters and export

```powershell
Get-ListOfApps SERVER01, SERVER02 `
    -ExcludeMicrosoft `
    -NameLike "*viewer*" `
    -ExportCsv "C:\Reports\Viewers.csv"
```

---

## Requirements

- PowerShell remoting enabled on remote systems
- Admin privileges on the computers being queried
- PowerShell 5.1 or later recommended

---

## License

MIT License
