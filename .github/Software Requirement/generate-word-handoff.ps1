param(
    [Parameter(Mandatory = $true)]
    [string]$SourceMarkdown,
    [Parameter(Mandatory = $true)]
    [string]$OutputRtf,
    [Parameter(Mandatory = $true)]
    [string]$DocumentTitle,
    [Parameter(Mandatory = $true)]
    [string]$Version,
    [Parameter(Mandatory = $true)]
    [string]$Date,
    [Parameter(Mandatory = $true)]
    [string]$State,
    [Parameter(Mandatory = $true)]
    [string]$SuggestedDocxPath,
    [Parameter(Mandatory = $true)]
    [string]$SuggestedFileName
)

$lines = Get-Content -Path $SourceMarkdown

function Escape-Rtf([string]$text) {
    if ($null -eq $text) { return '' }
    $safe = $text.Replace('\\', '\\\\').Replace('{', '\\{').Replace('}', '\\}')
    return $safe.Replace("`t", '\\tab ')
}

function Add-Paragraph([System.Collections.Generic.List[string]]$out, [string]$text, [string]$fmt='\\f0\\fs20') {
    $safe = Escape-Rtf $text
    [void]$out.Add("{\\pard\\sa80 $fmt $safe\\par}")
}

function Add-Heading([System.Collections.Generic.List[string]]$out, [int]$level, [string]$text) {
    $safe = Escape-Rtf $text
    switch ($level) {
        1 { [void]$out.Add("{\\pard\\sb220\\sa100\\b\\f1\\fs30 $safe\\par}") }
        2 { [void]$out.Add("{\\pard\\sb180\\sa80\\b\\f1\\fs26 $safe\\par}") }
        3 { [void]$out.Add("{\\pard\\sb140\\sa60\\b\\f1\\fs23 $safe\\par}") }
        4 { [void]$out.Add("{\\pard\\sb120\\sa50\\b\\f1\\fs21 $safe\\par}") }
        default { [void]$out.Add("{\\pard\\sb100\\sa40\\b\\f1\\fs20 $safe\\par}") }
    }
}

function Add-Table([System.Collections.Generic.List[string]]$out, [string[]]$tableLines) {
    if ($tableLines.Count -lt 1) { return }

    $rows = @()
    foreach ($l in $tableLines) {
        $trim = $l.Trim()
        if (-not $trim.StartsWith('|')) { continue }
        if ($trim -match '^\|(?:\s*:?-+:?\s*\|)+\s*$') { continue }
        $inner = $trim.Trim('|')
        $cells = $inner.Split('|') | ForEach-Object { $_.Trim() }
        $rows += ,$cells
    }

    if ($rows.Count -eq 0) { return }

    $maxCols = ($rows | ForEach-Object { $_.Count } | Measure-Object -Maximum).Maximum
    if ($maxCols -lt 1) { return }

    $left = 300
    $right = 9500
    $width = [int](($right - $left) / $maxCols)

    for ($r = 0; $r -lt $rows.Count; $r++) {
        $cells = $rows[$r]
        [void]$out.Add('{\\trowd\\trgaph108\\trleft0')
        for ($c = 1; $c -le $maxCols; $c++) {
            $cellx = $left + ($width * $c)
            [void]$out.Add("\\clbrdrt\\brdrw10\\brdrs\\clbrdrl\\brdrw10\\brdrs\\clbrdrb\\brdrw10\\brdrs\\clbrdrr\\brdrw10\\brdrs\\cellx$cellx")
        }
        for ($c = 0; $c -lt $maxCols; $c++) {
            $txt = if ($c -lt $cells.Count) { $cells[$c] } else { '' }
            $safe = Escape-Rtf $txt
            if ($r -eq 0) {
                [void]$out.Add("\\pard\\intbl\\b\\f0\\fs18 $safe\\cell")
            }
            else {
                [void]$out.Add("\\pard\\intbl\\f0\\fs18 $safe\\cell")
            }
        }
        [void]$out.Add('\\row}')
    }
}

$out = New-Object 'System.Collections.Generic.List[string]'
[void]$out.Add('{\\rtf1\\ansi\\deff0')
[void]$out.Add('{\\fonttbl{\\f0\\froman\\fcharset0 Times New Roman;}{\\f1\\fswiss\\fcharset0 Arial;}{\\f2\\fmodern\\fcharset0 Courier New;}}')
[void]$out.Add('{\\colortbl;\\red0\\green0\\blue0;\\red0\\green70\\blue127;}')
[void]$out.Add('\\paperw12240\\paperh15840\\margl1440\\margr1440\\margt1440\\margb1440')
[void]$out.Add('')

$escapedTitle = Escape-Rtf $DocumentTitle
[void]$out.Add("{\\pard\\sb240\\sa120\\b\\f1\\fs32\\cf2 $escapedTitle\\par}")
Add-Paragraph $out "Version: $Version | Date: $Date | State: $State" '\\f1\\fs20'
Add-Paragraph $out "Source: $SourceMarkdown" '\\f0\\fs18'
Add-Paragraph $out 'Note: Open this .rtf in Microsoft Word and save as .docx if required.' '\\f0\\fs18'

$inCode = $false
$pendingTable = New-Object System.Collections.Generic.List[string]

for ($i = 0; $i -lt $lines.Count; $i++) {
    $line = [string]$lines[$i]
    $trim = $line.Trim()

    if ($trim.StartsWith('```')) {
        if ($pendingTable.Count -gt 0) {
            Add-Table $out ([string[]]$pendingTable)
            $pendingTable.Clear()
        }

        if (-not $inCode) {
            $inCode = $true
            if ($trim.Length -gt 3) {
                Add-Paragraph $out ("Code Block (" + $trim.Substring(3).Trim() + ")") '\\b\\f0\\fs18'
            }
            else {
                Add-Paragraph $out 'Code Block' '\\b\\f0\\fs18'
            }
        }
        else {
            $inCode = $false
        }
        continue
    }

    if ($inCode) {
        Add-Paragraph $out $line '\\f2\\fs18'
        continue
    }

    if ($trim.StartsWith('|')) {
        [void]$pendingTable.Add($line)
        continue
    }
    else {
        if ($pendingTable.Count -gt 0) {
            Add-Table $out ([string[]]$pendingTable)
            $pendingTable.Clear()
        }
    }

    if ([string]::IsNullOrWhiteSpace($trim)) {
        [void]$out.Add('{\\pard\\sa60\\f0\\fs20 \\par}')
        continue
    }

    if ($trim -eq '---') {
        [void]$out.Add('{\\pard\\sa120\\f0\\fs20 \\par}')
        continue
    }

    if ($trim -match '^(#{1,6})\s+(.+)$') {
        $level = $Matches[1].Length
        $text = $Matches[2]
        Add-Heading $out $level $text
        continue
    }

    if ($trim -match '^-\s+\*\*([^*]+)\*\*\s*:\s*(.+)$') {
        $k = Escape-Rtf $Matches[1]
        $v = Escape-Rtf $Matches[2]
        [void]$out.Add("{\\pard\\sa60\\f0\\fs20 \\bullet \\b ${k}:\\b0  $v\\par}")
        continue
    }

    if ($trim -match '^-\s+(.+)$') {
        $v = Escape-Rtf $Matches[1]
        [void]$out.Add("{\\pard\\sa60\\f0\\fs20 \\bullet $v\\par}")
        continue
    }

    Add-Paragraph $out $line
}

if ($pendingTable.Count -gt 0) {
    Add-Table $out ([string[]]$pendingTable)
    $pendingTable.Clear()
}

Add-Paragraph $out 'Word Document Output' '\\b\\f0\\fs18'
Add-Paragraph $out "Source markdown path: $SourceMarkdown" '\\f0\\fs18'
Add-Paragraph $out "Generated .docx path: $SuggestedDocxPath" '\\f0\\fs18'
Add-Paragraph $out "Suggested file name: $SuggestedFileName" '\\f0\\fs18'
[void]$out.Add('}')

$rtf = $out -join "`r`n"
$rtf = $rtf.Replace('\\', '\')
Set-Content -Path $OutputRtf -Value $rtf -Encoding ASCII

$len = (Get-Item $OutputRtf).Length
Write-Output "OUTPUT=$OutputRtf"
Write-Output "SIZE=$len"
Write-Output "NON_EMPTY=$([bool]($len -gt 0))"