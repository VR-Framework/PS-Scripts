<#
.SYNOPSIS
    Master Search - a menu-driven file finder.

.DESCRIPTION
    Asks where to look, whether to search by file name or file type,
    and what time frame to use, then lists every match by full path.
    Dates are based on "Date modified" (LastWriteTime).

    Time frame formats:
        L90                 Last 90 days (any number: L30, L365, L90days)
        20251201-NOW        From a date up to now
        B-20251130          On or before a date
        20250101-20251130   Between two dates (both days included)
        SBT                 Since the beginning of time (no date filter)

.EXAMPLE
    .\MasterSearch.ps1
#>

$ErrorActionPreference = 'Stop'

# ---------------------------------------------------------------------------
# File type presets
# ---------------------------------------------------------------------------
$TypePresets = [ordered]@{
    '1' = @{ Name = 'Word documents';  Ext = @('.doc', '.docx', '.docm', '.dot', '.dotx', '.rtf') }
    '2' = @{ Name = 'Excel workbooks'; Ext = @('.xls', '.xlsx', '.xlsm', '.csv') }
    '3' = @{ Name = 'PowerPoint';      Ext = @('.ppt', '.pptx', '.pptm') }
    '4' = @{ Name = 'PDF files';       Ext = @('.pdf') }
    '5' = @{ Name = 'Images';          Ext = @('.jpg', '.jpeg', '.png', '.gif', '.bmp', '.heic', '.tif', '.tiff') }
    '6' = @{ Name = 'Text files';      Ext = @('.txt', '.md', '.log') }
}

function Write-Warn([string]$Text) { Write-Host $Text -ForegroundColor Yellow }
function Write-Good([string]$Text) { Write-Host $Text -ForegroundColor Green }

function ConvertTo-SearchDate([string]$Text) {
    try {
        return [datetime]::ParseExact($Text, 'yyyyMMdd', [Globalization.CultureInfo]::InvariantCulture)
    } catch {
        throw "'$Text' is not a real date in YYYYMMDD format."
    }
}

# ---------------------------------------------------------------------------
# Questions
# ---------------------------------------------------------------------------
function Read-SearchRoot {
    while ($true) {
        $in = (Read-Host 'What directory? (C:\, E:\, or type the full path here)').Trim().Trim('"')
        # Turn "C" or "C:" into "C:\"
        if ($in -match '^[A-Za-z]:?$') { $in = $in.Substring(0, 1) + ':\' }
        if ($in -and (Test-Path -LiteralPath $in -PathType Container)) {
            $full = (Resolve-Path -LiteralPath $in).ProviderPath
            Write-Good "Great, we will search $full"
            return $full
        }
        Write-Warn "Can't find a folder at '$in'. Try again."
    }
}

function Read-SearchTarget($Cfg) {
    while ($true) {
        $m = (Read-Host 'Do you want to look for a (1) file name or a (2) file type?').Trim()
        if ($m -in '1', '2') { break }
        Write-Warn 'Please enter 1 or 2.'
    }

    if ($m -eq '1') {
        Write-Good "Okay, a file name on $($Cfg.Root)"
        while ($true) {
            $p = (Read-Host 'What is the file name? (use * for wildcards)').Trim().Trim('"')
            if ($p) { break }
            Write-Warn 'Please type a name or pattern.'
        }
        # No wildcard typed? Treat it as "contains".
        if ($p -notmatch '[\*\?]') { $p = "*$p*" }
        $Cfg.Mode     = 'Name'
        $Cfg.Pattern  = $p
        $Cfg.Exts     = $null
        $Cfg.WhatText = "a file name '$p'"
        return
    }

    Write-Good "Okay, a file type on $($Cfg.Root)"
    Write-Host 'Which type?'
    foreach ($k in $TypePresets.Keys) {
        Write-Host ("  ({0}) {1}  [{2}]" -f $k, $TypePresets[$k].Name, ($TypePresets[$k].Ext -join ' '))
    }
    Write-Host '  (7) Custom - type your own extensions'
    while ($true) {
        $t = (Read-Host 'Type').Trim()
        if ($TypePresets.Contains($t)) {
            $Cfg.Exts     = $TypePresets[$t].Ext
            $Cfg.WhatText = "$($TypePresets[$t].Name) ($($Cfg.Exts -join ' '))"
            break
        }
        if ($t -eq '7') {
            $raw = Read-Host 'Extensions, separated by commas (example: docx, pdf, txt)'
            $list = $raw -split '[,\s;]+' | Where-Object { $_ } |
                    ForEach-Object { '.' + $_.Trim().TrimStart('*').TrimStart('.').ToLower() } |
                    Select-Object -Unique
            if ($list) {
                $Cfg.Exts     = @($list)
                $Cfg.WhatText = "file type ($($Cfg.Exts -join ' '))"
                break
            }
        }
        Write-Warn 'Please pick 1-7.'
    }
    $Cfg.Mode    = 'Type'
    $Cfg.Pattern = $null
}

function Read-TimeFrame($Cfg) {
    Write-Host ''
    Write-Host 'When in time do you want to look? (based on Date modified)'
    Write-Host '  L90                 Last 90 days (any number: L30, L365)'
    Write-Host '  20251201-NOW        From a date to now'
    Write-Host '  B-20251130          On or before a date'
    Write-Host '  20250101-20251130   Between two dates'
    Write-Host '  SBT                 Since the beginning of time'

    while ($true) {
        $t = (Read-Host 'TimeFrame').Trim().ToUpper() -replace '\s', ''
        try {
            if ($t -match '^L(\d+)(DAYS?)?$') {
                $d = [int]$Matches[1]
                $Cfg.From = (Get-Date).Date.AddDays(-$d)
                $Cfg.To   = $null
                $Cfg.WhenText = "the last $d days"
                return
            }
            if ($t -match '^(\d{8})-NOW$') {
                $s = $Matches[1]
                $Cfg.From = ConvertTo-SearchDate $s
                $Cfg.To   = $null
                $Cfg.WhenText = "$s to NOW"
                return
            }
            if ($t -match '^B-?(\d{8})$') {
                $s = $Matches[1]
                $Cfg.From = $null
                $Cfg.To   = (ConvertTo-SearchDate $s).AddDays(1)   # include the whole day
                $Cfg.WhenText = "$s and before"
                return
            }
            if ($t -match '^(\d{8})-(\d{8})$') {
                $s1 = $Matches[1]; $s2 = $Matches[2]
                $a = ConvertTo-SearchDate $s1
                $b = ConvertTo-SearchDate $s2
                if ($a -gt $b) { $a, $b = $b, $a; $s1, $s2 = $s2, $s1 }
                $Cfg.From = $a
                $Cfg.To   = $b.AddDays(1)
                $Cfg.WhenText = "$s1 to $s2"
                return
            }
            if ($t -eq 'SBT') {
                $Cfg.From = $null
                $Cfg.To   = $null
                $Cfg.WhenText = 'since the beginning of time'
                return
            }
            Write-Warn "Didn't recognize '$t'. Use one of the formats above."
        } catch {
            Write-Warn $_.Exception.Message
        }
    }
}

function Show-Summary($Cfg) {
    Write-Host ''
    Write-Good "Great, $($Cfg.WhatText), from $($Cfg.WhenText), on $($Cfg.Root)"
}

function Edit-Config($Cfg) {
    while ($true) {
        $c = (Read-Host 'Change which? (1) Directory, (2) Name/type, (3) Time frame').Trim()
        switch ($c) {
            '1' { $Cfg.Root = Read-SearchRoot; return }
            '2' { Read-SearchTarget $Cfg; return }
            '3' { Read-TimeFrame $Cfg; return }
            default { Write-Warn 'Please enter 1, 2, or 3.' }
        }
    }
}

# ---------------------------------------------------------------------------
# The search
# ---------------------------------------------------------------------------
function Invoke-MasterSearch($Cfg) {
    $line = '-' * 100
    Write-Host ''
    Write-Good 'Here we go!  (Ctrl+C to stop)'
    Write-Host $line
    Write-Host $line

    $results = New-Object System.Collections.Generic.List[System.IO.FileInfo]
    $extSet  = $null
    if ($Cfg.Mode -eq 'Type') {
        $extSet = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
        foreach ($e in $Cfg.Exts) { [void]$extSet.Add($e) }
    }

    $gci = @{
        LiteralPath = $Cfg.Root
        Recurse     = $true
        File        = $true
        Force       = $true            # include hidden files
        ErrorAction = 'SilentlyContinue' # skip folders we can't open
    }
    if ($Cfg.Mode -eq 'Name') { $gci.Filter = $Cfg.Pattern }

    $checked  = 0
    $sw       = [Diagnostics.Stopwatch]::StartNew()
    $nextBeat = 5

    Get-ChildItem @gci | ForEach-Object {
        $checked++
        if ($sw.Elapsed.TotalSeconds -ge $nextBeat) {
            Write-Host ("Still working... {0:N0} files checked, {1:N0} matches so far ({2:mm\:ss})" -f $checked, $results.Count, $sw.Elapsed)
            $nextBeat += 5
        }
        $f = $_
        if ($extSet -and -not $extSet.Contains($f.Extension)) { return }
        if ($Cfg.From -and $f.LastWriteTime -lt $Cfg.From) { return }
        if ($Cfg.To   -and $f.LastWriteTime -ge $Cfg.To)   { return }
        $results.Add($f)
    }

    $sw.Stop()
    Write-Host $line
    Write-Host $line
    Write-Good ("DONE! {0:N0} match(es) in {1:mm\:ss}" -f $results.Count, $sw.Elapsed)
    Write-Host ''

    if ($results.Count -gt 0) {
        Write-Host 'LIST: (Date modified, Full path)'
        $results | Sort-Object LastWriteTime | ForEach-Object {
            Write-Host ("{0:yyyy-MM-dd}  {1}" -f $_.LastWriteTime, $_.FullName)
        }
    } else {
        Write-Warn 'No files matched.'
    }
    return ,$results
}

function Save-Results($Results) {
    $ans = (Read-Host 'Save the list to a CSV on your Desktop? (Y/N)').Trim()
    if ($ans -notmatch '^[Yy]') { return }
    $desktop = [Environment]::GetFolderPath('Desktop')
    $out = Join-Path $desktop ('MasterSearch_{0:yyyyMMdd_HHmmss}.csv' -f (Get-Date))
    $Results |
        Sort-Object LastWriteTime |
        Select-Object FullName, Name, Extension,
            @{ n = 'SizeKB'; e = { [math]::Round($_.Length / 1KB, 1) } },
            LastWriteTime, CreationTime |
        Export-Csv -LiteralPath $out -NoTypeInformation -Encoding UTF8
    Write-Good "Saved: $out"
}

# ---------------------------------------------------------------------------
# Main menu
# ---------------------------------------------------------------------------
Write-Host ''
Write-Host "'Welcome to Master Search'" -ForegroundColor Cyan

:main while ($true) {
    $cfg = @{}
    $cfg.Root = Read-SearchRoot
    Read-SearchTarget $cfg
    Read-TimeFrame $cfg

    :confirm while ($true) {
        Show-Summary $cfg
        $c = (Read-Host 'Ready? (1) Yes, (2) No - change an answer, (3) Start over, (4) Cancel').Trim()
        switch ($c) {
            '1' { break confirm }
            '2' { Edit-Config $cfg }
            '3' { Write-Host ''; continue main }
            '4' { Write-Host 'Cancelled. Bye!'; return }
            default { Write-Warn 'Please enter 1, 2, 3, or 4.' }
        }
    }

    $found = Invoke-MasterSearch $cfg
    if ($found.Count -gt 0) { Save-Results $found }

    $again = (Read-Host 'Run another search? (Y/N)').Trim()
    if ($again -notmatch '^[Yy]') { Write-Host 'Bye!'; break main }
    Write-Host ''
}
