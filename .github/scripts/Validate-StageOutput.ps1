<#
.SYNOPSIS
    SDLC pipeline stage output validator.

.DESCRIPTION
    Runs as a PostToolUse hook. After any file-write tool call completes, this script
    reads the written file from disk and checks stage-specific acceptance criteria.
    If a check fails, it outputs a blocking JSON decision and exits with code 2,
    which halts the agent pipeline before the orchestrator can advance to the next stage.

    Checked stages and their gate conditions:
      Stage 1 — System Requirement .md     : no [BLOCKING] items in Open Questions
      Stage 2 — System Requirement .rtf    : file is non-empty
      Stage 3 — Software Requirement .md   : no [BLOCKING] items in Open Questions
      Stage 4 — Software Requirement .docx : file is non-empty
      Stage 5 — Coding .c / .h             : file is non-empty
      Stage 6 — Unit Test .cpp             : contains at least one GTest test case
      Stage 7 — Functional Test Plan .md   : contains Section 5 (Detailed Test Cases)
      Stage 8 — Documentation .md          : file is non-empty

.NOTES
    Hook event : PostToolUse
    Exit codes : 0 = pass (no action), 2 = blocking gate failure
    Output     : JSON { "decision": "block", "reason": "<message>" } on stdout when blocking
#>

param()

Set-StrictMode -Off
$ErrorActionPreference = 'SilentlyContinue'

# ---------------------------------------------------------------------------
# 1. Read the PostToolUse JSON payload from stdin
# ---------------------------------------------------------------------------
$raw = ''
try { $raw = [Console]::In.ReadToEnd() } catch { exit 0 }
if ([string]::IsNullOrWhiteSpace($raw)) { exit 0 }

$evt = $null
try { $evt = $raw | ConvertFrom-Json } catch { exit 0 }

# ---------------------------------------------------------------------------
# 2. Only process file-write tool calls
#    Include apply_patch because it is the primary edit path in this workspace.
# ---------------------------------------------------------------------------
$writeTools = @('create_file', 'apply_patch', 'replace_string_in_file', 'multi_replace_string_in_file')
if ($evt.tool_name -notin $writeTools) { exit 0 }

# ---------------------------------------------------------------------------
# 3. Collect all file paths touched by this tool call
#    - multi_replace_string_in_file carries an array of replacements
#    - apply_patch carries a unified patch string with "*** <Action> File:" headers
# ---------------------------------------------------------------------------
$paths = @()
if ($evt.tool_name -eq 'multi_replace_string_in_file') {
    foreach ($r in $evt.tool_input.replacements) {
        if ($r.filePath) { $paths += $r.filePath }
    }
} elseif ($evt.tool_name -eq 'apply_patch') {
    $patchText = [string]$evt.tool_input.input
    if (-not [string]::IsNullOrWhiteSpace($patchText)) {
        $pathRegex = [regex]'(?im)^\*\*\*\s+(?:Add|Update|Delete)\s+File:\s+(.+?)\s*$'
        $matches = $pathRegex.Matches($patchText)
        foreach ($m in $matches) {
            if ($m.Groups.Count -gt 1) {
                $candidate = $m.Groups[1].Value.Trim()
                if (-not [string]::IsNullOrWhiteSpace($candidate)) {
                    $paths += $candidate
                }
            }
        }
    }
} else {
    if ($evt.tool_input.filePath) { $paths += $evt.tool_input.filePath }
}
if ($paths.Count -eq 0) { exit 0 }

# ---------------------------------------------------------------------------
# 4. Helpers
# ---------------------------------------------------------------------------
function Stop-Pipeline([string]$reason) {
    @{ decision = 'block'; reason = $reason } | ConvertTo-Json -Compress | Write-Output
    exit 2
}

function Get-SdlcStageFromPath([string]$normalizedPath) {
    if ($normalizedPath -match 'System Requirement/Output/.+\.md$') { return 1 }
    if ($normalizedPath -match 'System Requirement/Output/.+\.rtf$') { return 2 }
    if ($normalizedPath -match 'Software Requirement/Output/.+\.md$') { return 3 }
    if ($normalizedPath -match 'Software Requirement/Output/.+\.docx$') { return 4 }
    if ($normalizedPath -match '/(APP|APPCFG)/.+\.(c|h)$') { return 5 }
    if ($normalizedPath -match 'UnitTest/Tests/.+\.cpp$') { return 6 }
    if ($normalizedPath -match 'Functional Test/Output/.+\.md$') { return 7 }
    if ($normalizedPath -match 'Documentation/Output/.+\.md$') { return 8 }
    return $null
}

function Add-SdlcRetryRequest {
    param(
        [Parameter(Mandatory = $true)][string]$FilePath,
        [Parameter(Mandatory = $true)][string]$Reason
    )

    try {
        $scriptRoot = Split-Path -Parent $PSCommandPath
        $repoRoot = Split-Path -Parent (Split-Path -Parent $scriptRoot)
        $normalized = $FilePath.Replace('\\', '/')
        $stage = Get-SdlcStageFromPath -normalizedPath $normalized

        $retryDir = Join-Path $repoRoot '.github/SDLC/Output'
        if (-not (Test-Path -LiteralPath $retryDir)) {
            New-Item -ItemType Directory -Path $retryDir -Force | Out-Null
        }

        $retryQueue = Join-Path $retryDir 'sdlc-stage-retry-requests.jsonl'
        $entry = [PSCustomObject]@{
            timestamp = (Get-Date).ToUniversalTime().ToString('o')
            trigger = 'stage-output-validator'
            stage = $stage
            filePath = $FilePath
            reason = $Reason
            action = 'retry-stage'
        }

        ($entry | ConvertTo-Json -Compress) | Add-Content -LiteralPath $retryQueue -Encoding UTF8
    }
    catch {
        # Retry request logging must never break gate enforcement.
    }
}

function Stop-PipelineWithRetry {
    param(
        [Parameter(Mandatory = $true)][string]$FilePath,
        [Parameter(Mandatory = $true)][string]$Reason
    )

    Add-SdlcRetryRequest -FilePath $FilePath -Reason $Reason
    Stop-Pipeline $Reason
}

function Read-FileContent([string]$path) {
    if (-not (Test-Path $path)) { return '' }
    $c = Get-Content $path -Raw -ErrorAction SilentlyContinue
    if ($null -eq $c) { return '' }
    return $c
}

function Test-Regex([string]$content, [string]$pattern) {
    if ([string]::IsNullOrWhiteSpace($content)) { return $false }
    return ($content -match $pattern)
}

function Get-MissingSoftwareRequirementChecks([string]$content) {
    $missing = New-Object System.Collections.Generic.List[string]

    # Required sections from software-requirements-generator.instructions.md and template.
    $requiredSections = @(
        '(?im)^\s*####\s+1\.1\.4\s+Use Cases\b',
        '(?im)^\s*###\s+1\.3\.1\s+Common Requirements\b',
        '(?im)^\s*###\s+1\.3\.2\s+Functional Requirements\b',
        '(?im)^\s*###\s+1\.3\.3\s+Interface Requirements\b',
        '(?im)^\s*####\s+1\.3\.3\.1\s+Function Interface Requirement\b',
        '(?im)^\s*####\s+1\.3\.3\.2\s+Interface Prototypes Draft\b',
        '(?im)^\s*###\s+1\.3\.4\s+Performance Requirements\b',
        '(?im)^\s*###\s+1\.3\.5\s+User Allowed Configurations\b',
        '(?im)^\s*##\s+1\.4\s+Design Decisions\b',
        '(?im)^\s*##\s+1\.5\s+Software Implementation and Expectations\b',
        '(?im)^\s*##\s+1\.6\s+Reference Usage Matrix\b',
        '(?im)^\s*##\s+1\.7\s+Verification\b',
        '(?im)^\s*##\s+1\.8\s+Appendices\b'
    )

    foreach ($sectionPattern in $requiredSections) {
        if (-not (Test-Regex -content $content -pattern $sectionPattern)) {
            $missing.Add("missing section matching pattern: $sectionPattern")
        }
    }

    # Interface section requires Mermaid flowchart diagram.
    if (-not (Test-Regex -content $content -pattern '(?is)```\s*mermaid\s+flowchart\s+LR')) {
        $missing.Add('missing required Mermaid interface diagram (```mermaid + flowchart LR)')
    }

    # Field-based format checks required by instructions.
    $requiredFieldLabels = @(
        '(?im)^\s*-\s*ID\s*:',
        '(?im)^\s*-\s*Statement\s*:',
        '(?im)^\s*-\s*Rationale\s*:',
        '(?im)^\s*-\s*Requirement Type\s*:',
        '(?im)^\s*-\s*Safety Type\s*:',
        '(?im)^\s*-\s*Verification Method\s*:',
        '(?im)^\s*-\s*Acceptance Criteria\s*:',
        '(?im)^\s*-\s*State\s*:'
    )

    foreach ($fieldPattern in $requiredFieldLabels) {
        if (-not (Test-Regex -content $content -pattern $fieldPattern)) {
            $missing.Add("missing required field label matching pattern: $fieldPattern")
        }
    }

    return @($missing)
}

function Get-MissingSystemRequirementChecks([string]$content) {
    $missing = New-Object System.Collections.Generic.List[string]

    # Mandatory sections from system-requirements-generator.instructions.md and template.
    $requiredSections = @(
        '(?im)^\s*###\s+1\.1\.1\s+Purpose\b',
        '(?im)^\s*###\s+1\.1\.2\s+Scope\b',
        '(?im)^\s*####\s+1\.1\.3\.1\s+System Perspective\b',
        '(?im)^\s*####\s+1\.1\.3\.5\s+System-Level Diagram\b',
        '(?im)^\s*####\s+1\.1\.3\.6\s+ConOps Diagram\b',
        '(?im)^\s*####\s+1\.1\.3\.7\s+System Boundaries\b',
        '(?im)^\s*####\s+1\.1\.3\.8\s+System Level Use Cases\b',
        '(?im)^\s*###\s+1\.3\.1\s+Common System Requirements\b',
        '(?im)^\s*###\s+1\.3\.2\s+System Functional Requirements\b',
        '(?im)^\s*###\s+1\.3\.3\s+Interface Requirements\b',
        '(?im)^\s*####\s+1\.3\.3\.1\s+External System Interfaces\b',
        '(?im)^\s*####\s+1\.3\.3\.2\s+Subsystem Interfaces\b',
        '(?im)^\s*###\s+1\.3\.4\s+Performance Requirements\b',
        '(?im)^\s*##\s+1\.4\s+Verification\b',
        '(?im)^\s*##\s+1\.5\s+Appendices\b'
    )

    foreach ($sectionPattern in $requiredSections) {
        if (-not (Test-Regex -content $content -pattern $sectionPattern)) {
            $missing.Add("missing section matching pattern: $sectionPattern")
        }
    }

    # Required diagrams.
    if (-not (Test-Regex -content $content -pattern '(?is)```\s*mermaid\s+flowchart\s+LR')) {
        $missing.Add('missing required System-Level Mermaid diagram (```mermaid + flowchart LR)')
    }
    if (-not (Test-Regex -content $content -pattern '(?is)```\s*mermaid\s+sequenceDiagram')) {
        $missing.Add('missing required ConOps Mermaid diagram (```mermaid + sequenceDiagram)')
    }

    # Core field-based format checks.
    $requiredFieldLabels = @(
        '(?im)^\s*-\s*ID\s*:',
        '(?im)^\s*-\s*Statement\s*:',
        '(?im)^\s*-\s*Rationale\s*:',
        '(?im)^\s*-\s*Verification Method\s*:',
        '(?im)^\s*-\s*Acceptance Criteria\s*:',
        '(?im)^\s*-\s*State\s*:'
    )

    foreach ($fieldPattern in $requiredFieldLabels) {
        if (-not (Test-Regex -content $content -pattern $fieldPattern)) {
            $missing.Add("missing required field label matching pattern: $fieldPattern")
        }
    }

    # Interface sections need interface-specific field labels.
    $requiredInterfaceFieldLabels = @(
        '(?im)^\s*-\s*Interface Name\s*:',
        '(?im)^\s*-\s*Connected Systems\s*:',
        '(?im)^\s*-\s*Connected Subsystems\s*:',
        '(?im)^\s*-\s*Interface Type\s*:',
        '(?im)^\s*-\s*Protocol\s*/\s*Standard\s*:',
        '(?im)^\s*-\s*Data Exchanged\s*:',
        '(?im)^\s*-\s*Direction\s*:',
        '(?im)^\s*-\s*Timing\s*/\s*Rate\s*:'
    )

    foreach ($fieldPattern in $requiredInterfaceFieldLabels) {
        if (-not (Test-Regex -content $content -pattern $fieldPattern)) {
            $missing.Add("missing required interface field label matching pattern: $fieldPattern")
        }
    }

    return @($missing)
}

# ---------------------------------------------------------------------------
# 5. Evaluate each written file against its stage gate
# ---------------------------------------------------------------------------
foreach ($fp in $paths) {

    # Normalize separators for consistent pattern matching
    $norm = $fp.Replace('\', '/')

    # ------------------------------------------------------------------
    # Stage 1 Gate — System Requirement markdown
    # Block if Open Questions section contains [BLOCKING] items.
    # ------------------------------------------------------------------
    if ($norm -match 'System Requirement/Output/.+\.md$') {
        $c = Read-FileContent $fp
        if ($c -match '\[BLOCKING\]') {
            $reason = (
                "Stage 1 gate failed: '$fp' contains [BLOCKING] open questions. " +
                "Resolve all blocking items before the Software Requirement stage can proceed."
            )
            Stop-PipelineWithRetry -FilePath $fp -Reason $reason
        }

        $missingChecks = Get-MissingSystemRequirementChecks -content $c
        if ($missingChecks.Count -gt 0) {
            $preview = ($missingChecks | Select-Object -First 6) -join '; '
            $suffix = if ($missingChecks.Count -gt 6) { ' ...' } else { '' }
            $reason = (
                "Stage 1 gate failed: '$fp' does not conform to system requirement template/field rules. " +
                "Missing checks: $preview$suffix"
            )
            Stop-PipelineWithRetry -FilePath $fp -Reason $reason
        }
    }

    # ------------------------------------------------------------------
    # Stage 2 Gate — System Requirement Word export (.rtf)
    # Block if the exported file is empty (conversion failure).
    # ------------------------------------------------------------------
    if ($norm -match 'System Requirement/Output/.+\.rtf$') {
        $c = Read-FileContent $fp
        if ([string]::IsNullOrWhiteSpace($c)) {
            $reason = (
                "Stage 2 gate failed: Word export '$fp' is empty. " +
                "Verify RTF generation before continuing to Software Requirement stage."
            )
            Stop-PipelineWithRetry -FilePath $fp -Reason $reason
        }
    }

    # ------------------------------------------------------------------
    # Stage 3 Gate — Software Requirement markdown
    # Block if Open Questions contains [BLOCKING] OR if template/field checks fail.
    # ------------------------------------------------------------------
    if ($norm -match 'Software Requirement/Output/.+\.md$') {
        $c = Read-FileContent $fp
        if ($c -match '\[BLOCKING\]') {
            $reason = (
                "Stage 3 gate failed: '$fp' contains [BLOCKING] open questions. " +
                "Resolve all blocking items before the Coding stage can proceed."
            )
            Stop-PipelineWithRetry -FilePath $fp -Reason $reason
        }

        $missingChecks = Get-MissingSoftwareRequirementChecks -content $c
        if ($missingChecks.Count -gt 0) {
            $preview = ($missingChecks | Select-Object -First 6) -join '; '
            $suffix = if ($missingChecks.Count -gt 6) { ' ...' } else { '' }
            $reason = (
                "Stage 3 gate failed: '$fp' does not conform to software requirement template/field rules. " +
                "Missing checks: $preview$suffix"
            )
            Stop-PipelineWithRetry -FilePath $fp -Reason $reason
        }
    }

    # ------------------------------------------------------------------
    # Stage 4 Gate — Software Requirement Word export (.docx)
    # Block if the exported file is empty (conversion failure).
    # ------------------------------------------------------------------
    if ($norm -match 'Software Requirement/Output/.+\.docx$') {
        $c = Read-FileContent $fp
        if ([string]::IsNullOrWhiteSpace($c)) {
            $reason = (
                "Stage 4 gate failed: Word export '$fp' is empty. " +
                "Verify DOCX generation before continuing to Coding stage."
            )
            Stop-PipelineWithRetry -FilePath $fp -Reason $reason
        }
    }

    # ------------------------------------------------------------------
    # Stage 5 Gate — Coding: source files (.c / .h)
    # Block if a source file written by the coding agent is empty.
    # (Implementation Status = Blocked is handled by the orchestrator using
    #  the agent response text; this gate catches empty-file writes only.)
    # ------------------------------------------------------------------
    if ($norm -match '/(APP|APPCFG)/.+\.(c|h)$') {
        $c = Read-FileContent $fp
        if ([string]::IsNullOrWhiteSpace($c)) {
            $reason = (
                "Stage 5 gate failed: Coding agent produced empty source file '$fp'. " +
                "Verify implementation before Unit Testing stage can proceed."
            )
            Stop-PipelineWithRetry -FilePath $fp -Reason $reason
        }
    }

    # ------------------------------------------------------------------
    # Stage 6 Gate — Unit Test (.cpp)
    # Block if the file is empty or contains no GTest test cases.
    # ------------------------------------------------------------------
    if ($norm -match 'UnitTest/Tests/.+\.cpp$') {
        $c = Read-FileContent $fp
        if ([string]::IsNullOrWhiteSpace($c)) {
            $reason = (
                "Stage 6 gate failed: Unit Test file '$fp' is empty. " +
                "Verify test generation before Functional Test Plan stage can proceed."
            )
            Stop-PipelineWithRetry -FilePath $fp -Reason $reason
        }
        if ($c -notmatch 'TEST_F\s*\(|TEST\s*\(') {
            $reason = (
                "Stage 6 gate failed: Unit Test file '$fp' contains no GTest test cases " +
                "(expected TEST_F or TEST macro). Verify test case generation before proceeding."
            )
            Stop-PipelineWithRetry -FilePath $fp -Reason $reason
        }
    }

    # ------------------------------------------------------------------
    # Stage 7 Gate — Functional Test Plan markdown
    # Block if Section 5 (Detailed Test Cases) is absent.
    # ------------------------------------------------------------------
    if ($norm -match 'Functional Test/Output/.+\.md$') {
        $c = Read-FileContent $fp
        if ($c -notmatch '(?i)##\s+(Section\s+5|5\.?\s+(Detailed\s+)?Test\s+Cases|Detailed\s+Test\s+Cases)') {
            $reason = (
                "Stage 7 gate failed: FTP output '$fp' is missing Section 5 (Detailed Test Cases). " +
                "Verify generation before Documentation stage can proceed."
            )
            Stop-PipelineWithRetry -FilePath $fp -Reason $reason
        }
    }

    # ------------------------------------------------------------------
    # Stage 8 Gate — Documentation markdown
    # Block if the output file is empty.
    # ------------------------------------------------------------------
    if ($norm -match 'Documentation/Output/.+\.md$') {
        $c = Read-FileContent $fp
        if ([string]::IsNullOrWhiteSpace($c)) {
            $reason = (
                "Stage 8 gate failed: Documentation output '$fp' is empty. " +
                "Verify documentation generation is complete."
            )
            Stop-PipelineWithRetry -FilePath $fp -Reason $reason
        }
    }
}

exit 0
