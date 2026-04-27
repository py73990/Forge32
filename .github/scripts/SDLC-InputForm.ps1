#Requires -Version 5.1
<#
.SYNOPSIS
    SDLC Developer Input Form
    Tabbed Windows Forms dialog that writes all UserInput markdown files for
    the Copilot SDLC agent pipeline from a single GUI.

.DESCRIPTION
    Covers all 7 agent input files:
      1. SDLC Orchestrator
      2. System Requirements
      3. Software Requirements
      4. Embedded C Coding
      5. Unit Testing
      6. Functional Test Plan
      7. Documentation

    Launch from repo root:
      powershell -ExecutionPolicy Bypass -File ".github\scripts\SDLC-InputForm.ps1"

    Keyboard shortcut:  Ctrl+S = Save All
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ─────────────────────────────────────────────────────────────────────────────
# Colour palette — dark navy / electric-blue professional theme
# ─────────────────────────────────────────────────────────────────────────────
$clrFormBg     = [System.Drawing.Color]::FromArgb(10,  16,  34)   # deep navy      — form / panels
$clrPanelBg    = [System.Drawing.Color]::FromArgb(18,  26,  50)   # slightly lighter— scroll panels
$clrLabelFg    = [System.Drawing.Color]::FromArgb(195, 210, 235)  # soft blue-white — normal labels
$clrSectionFg  = [System.Drawing.Color]::FromArgb(110, 200, 255)  # bright cyan-blue— section headings
$clrSepColor   = [System.Drawing.Color]::FromArgb(55,  115, 210)  # vivid blue      — section separator
$clrTbBg       = [System.Drawing.Color]::FromArgb(20,  32,  60)   # dark input bg   — textbox / combo
$clrTbFg       = [System.Drawing.Color]::FromArgb(215, 232, 255)  # near white      — textbox text
$clrTbHint     = [System.Drawing.Color]::FromArgb(75,  105, 148)  # muted blue      — placeholder text
$clrChkFg      = [System.Drawing.Color]::FromArgb(195, 210, 235)  # soft blue-white — checkbox labels
$clrBottomBg   = [System.Drawing.Color]::FromArgb(6,   10,  22)   # near black      — bottom / toolbar
$clrBtnPrimary = [System.Drawing.Color]::FromArgb(0,   145, 255)  # vivid blue      — Save All
$clrBtnRun     = [System.Drawing.Color]::FromArgb(18,  175, 88)   # bright green    — Run Orchestrator
$clrBtnMuted   = [System.Drawing.Color]::FromArgb(28,  48,  88)   # dark navy btn   — other buttons
$clrStatusFg   = [System.Drawing.Color]::FromArgb(100, 155, 210)  # muted blue      — status bar idle
$clrStatusOk   = [System.Drawing.Color]::FromArgb(80,  220, 130)  # bright green    — status bar ok
$clrStatusInfo = [System.Drawing.Color]::FromArgb(110, 200, 255)  # electric blue   — status bar info
$clrHeaderBg   = [System.Drawing.Color]::FromArgb(6,   10,  24)   # darkest navy    — top banner bg
$clrHeaderFg   = [System.Drawing.Color]::FromArgb(110, 200, 255)  # bright cyan-blue— top banner text
$clrAccentLine = [System.Drawing.Color]::FromArgb(0,   160, 255)  # glowing blue    — accent bars/strips

# ─────────────────────────────────────────────────────────────────────────────
# Path resolution
# PSCommandPath = <repo>\.github\scripts\SDLC-InputForm.ps1
# ─────────────────────────────────────────────────────────────────────────────
$Script:Repo = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSCommandPath))

$Script:Paths = @{
    OrchestratorJson = ''
    SysReq           = ''
    SwReq            = ''
    Coding           = ''
    UnitTest         = ''
    FTP              = ''
    Docs             = ''
    CodeReview       = ''
}
$Script:SuppressFolderReload = $false  # guard: prevents SelectedIndexChanged from triggering load during programmatic folder changes

# ─────────────────────────────────────────────────────────────────────────────
# Update all per-feature paths when a feature folder is selected
# ─────────────────────────────────────────────────────────────────────────────
function Set-FeatureFolder {
    param([string]$FolderName)
    if (-not $FolderName) { return }
    $base = Join-Path $Script:Repo ".github\UserInputs\$FolderName"
    $Script:Paths.OrchestratorJson = Join-Path $base 'sdlc-orchestrator-input.json'
    $Script:Paths.SysReq     = Join-Path $base 'system-requirements-agent-input.json'
    $Script:Paths.SwReq      = Join-Path $base 'software-requirements-agent-input.json'
    $Script:Paths.Coding     = Join-Path $base 'embedded-c-feature-input.json'
    $Script:Paths.UnitTest   = Join-Path $base 'embedded-c-unit-testing-input.json'
    $Script:Paths.FTP        = Join-Path $base 'functional-test-plan-input.json'
    $Script:Paths.Docs       = Join-Path $base 'documentation-agent-input.json'
    $Script:Paths.CodeReview = Join-Path $base 'embedded-c-code-review-input.json'
}

# ─────────────────────────────────────────────────────────────────────────────
# Helper factory functions
# ─────────────────────────────────────────────────────────────────────────────
function New-Lbl {
    param($Text, $X, $Y, [int]$W = 215, [switch]$Bold, [switch]$Section)
    $l           = New-Object System.Windows.Forms.Label
    $l.Text      = $Text
    $l.Location  = [System.Drawing.Point]::new($X, ($Y + 3))
    $l.Size      = [System.Drawing.Size]::new($W, 18)
    $style       = if ($Bold -or $Section) { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
    $l.Font      = [System.Drawing.Font]::new('Segoe UI', 11, $style)
    $l.ForeColor = if ($Section) { $clrSectionFg } else { $clrLabelFg }
    $l.BackColor = [System.Drawing.Color]::Transparent
    return $l
}

function New-TB {
    param([int]$X, [int]$Y, [int]$W = 560, [int]$H = 22, [switch]$Multi, [string]$Hint = '')
    $t           = New-Object System.Windows.Forms.TextBox
    $t.Location  = [System.Drawing.Point]::new($X, $Y)
    $t.Size      = [System.Drawing.Size]::new($W, $H)
    $t.Multiline = $Multi
    if ($Multi) { $t.ScrollBars = 'Vertical'; $t.AcceptsReturn = $true }
    $t.Font      = [System.Drawing.Font]::new('Consolas', 11)
    $t.BackColor = $clrTbBg
    $t.ForeColor = $clrTbFg
    $t.BorderStyle = 'FixedSingle'
    if ($Hint) {
        $t.Tag       = $Hint
        $t.ForeColor = $clrTbHint
        $t.Text      = $Hint
        $t.Add_Enter(({ if ($t.ForeColor -eq $clrTbHint) { $t.Text = ''; $t.ForeColor = $clrTbFg } }).GetNewClosure())
        $t.Add_Leave(({ if ($t.Text -eq '') { $t.ForeColor = $clrTbHint; $t.Text = $Hint } }).GetNewClosure())
    }
    return $t
}

function New-CB {
    param([int]$X, [int]$Y, [string[]]$Items, [int]$W = 310)
    $c               = New-Object System.Windows.Forms.ComboBox
    $c.Location      = [System.Drawing.Point]::new($X, $Y)
    $c.Size          = [System.Drawing.Size]::new($W, 22)
    $c.DropDownStyle = 'DropDownList'
    $c.Font          = [System.Drawing.Font]::new('Segoe UI', 11)
    $c.BackColor     = $clrTbBg
    $c.ForeColor     = $clrTbFg
    foreach ($i in $Items) { [void]$c.Items.Add($i) }
    if ($c.Items.Count -gt 0) { $c.SelectedIndex = 0 }
    return $c
}

function New-Chk {
    param($Text, [int]$X, [int]$Y, [bool]$Chk = $false)
    $c           = New-Object System.Windows.Forms.CheckBox
    $c.Text      = $Text
    $c.Location  = [System.Drawing.Point]::new($X, $Y)
    $c.Size      = [System.Drawing.Size]::new(340, 20)
    $c.Checked   = $Chk
    $c.Font      = [System.Drawing.Font]::new('Segoe UI', 11)
    $c.ForeColor = $clrChkFg
    $c.BackColor = [System.Drawing.Color]::Transparent
    return $c
}

function New-ScrollPanel {
    $p             = New-Object System.Windows.Forms.Panel
    $p.AutoScroll  = $true
    $p.Dock        = 'Fill'
    $p.Padding     = [System.Windows.Forms.Padding]::new(6)
    $p.BackColor   = $clrPanelBg
    return $p
}

# Composite helpers — add controls to panel plus advance Y counter
$LX  = 10   # label X
$TX  = 235  # textbox X
$TW  = 570  # textbox width

function Add-Section { param($Panel, $Yh, $Title)
    $Yh.v += 8
    # Left accent bar
    $bar           = New-Object System.Windows.Forms.Label
    $bar.Location  = [System.Drawing.Point]::new($LX, ($Yh.v + 3))
    $bar.Size      = [System.Drawing.Size]::new(4, 18)
    $bar.BackColor = $clrAccentLine
    $Panel.Controls.Add($bar)
    $Panel.Controls.Add((New-Lbl $Title ($LX + 8) $Yh.v -W 775 -Section))
    $Yh.v += 4
    $sep            = New-Object System.Windows.Forms.Label
    $sep.Location   = [System.Drawing.Point]::new($LX, ($Yh.v + 16))
    $sep.Size       = [System.Drawing.Size]::new(790, 2)
    $sep.BackColor  = $clrSepColor
    $Panel.Controls.Add($sep)
    $Yh.v += 22
}

function Add-Field { param($Panel, $Yh, $Label, [switch]$Multi, [string]$Hint = '')
    $h = if ($Multi) { 72 } else { 22 }
    $Panel.Controls.Add((New-Lbl $Label $LX $Yh.v))
    $tb = New-TB $TX $Yh.v $TW $h -Multi:$Multi -Hint:$Hint
    $Panel.Controls.Add($tb)
    $Yh.v += $h + 8
    return $tb
}

function Add-Combo { param($Panel, $Yh, $Label, [string[]]$Items, [int]$W = 310)
    $Panel.Controls.Add((New-Lbl $Label $LX $Yh.v))
    $cb = New-CB $TX $Yh.v $Items $W
    $Panel.Controls.Add($cb)
    $Yh.v += 30
    return $cb
}

function Add-Chk { param($Panel, $Yh, $Text, [bool]$Chk = $false, [int]$IndentX = 0)
    $c = New-Chk $Text ($TX + $IndentX) $Yh.v $Chk
    $Panel.Controls.Add($c)
    $Yh.v += 24
    return $c
}

# ─────────────────────────────────────────────────────────────────────────────
# TAB 1 — SDLC Orchestrator
# ─────────────────────────────────────────────────────────────────────────────
$p1  = New-ScrollPanel
$t1  = New-Object System.Windows.Forms.TabPage ; $t1.Text = '1 - Orchestrator' ; $t1.Controls.Add($p1)
$y1  = @{v=10}

Add-Section $p1 $y1 'Feature Selection'
$f1_Folder     = Add-Combo  $p1 $y1 'Feature Folder  *'  @()  -W 310
$f1_FeatName   = Add-Field  $p1 $y1 'Feature Name'
$f1_Summary    = Add-Field  $p1 $y1 'Feature Summary'    -Multi
$f1_References = Add-Field  $p1 $y1 'References  (Title | Path | Notes - one per line)' -Multi

Add-Section $p1 $y1 'Pipeline Stages  (select the outputs to generate)'
$f1_cSysReq     = Add-Chk   $p1 $y1 'Stage 1   - System Requirement'           $true
$f1_cSysWord    = Add-Chk   $p1 $y1 'Stage 2   - System Requirement in Word'   $false
$f1_cSwReq      = Add-Chk   $p1 $y1 'Stage 3   - Software Requirement'         $true
$f1_cSwWord     = Add-Chk   $p1 $y1 'Stage 4   - Software Requirement in Word' $false
$f1_cCoding     = Add-Chk   $p1 $y1 'Stage 5   - Embedded C Code'              $true
$f1_cCodeReview = Add-Chk   $p1 $y1 'Stage 5.1 - Code Review'                  $true  -IndentX 24
$f1_cPcLint     = Add-Chk   $p1 $y1 'Stage 5.2 - PC-Lint'                      $true  -IndentX 24
$f1_cCmake      = Add-Chk   $p1 $y1 'Stage 5.3 - CMake Build'                  $true  -IndentX 24
$f1_cUT         = Add-Chk   $p1 $y1 'Stage 5.4 - Unit Testing'                 $false -IndentX 24
$f1_cFTP        = Add-Chk   $p1 $y1 'Stage 6   - Functional Test Plan'         $false
$f1_cDocs       = Add-Chk   $p1 $y1 'Stage 7   - Documentation'                $false

# ─────────────────────────────────────────────────────────────────────────────
# TAB 2 — System Requirements
# ─────────────────────────────────────────────────────────────────────────────
$p2  = New-ScrollPanel
$t2  = New-Object System.Windows.Forms.TabPage ; $t2.Text = '2 - System Req' ; $t2.Controls.Add($p2)
$y2  = @{v=10}

Add-Section $p2 $y2 'Requirement Action'
$f2_Action     = Add-Combo  $p2 $y2 'Action  *' @('Create New Requirement','Update Existing Requirement')
$f2_ExistDoc   = Add-Field  $p2 $y2 'Existing Document Path'   -Hint '(only for Update)'
$f2_ExistIDs   = Add-Field  $p2 $y2 'Req IDs to Update'        -Hint 'SR-001, SR-002'
$f2_UpdateScope= Add-Field  $p2 $y2 'Update Scope Summary'

Add-Section $p2 $y2 'Feature Summary'
$f2_Name       = Add-Field  $p2 $y2 'Feature Name  *'
$f2_Details    = Add-Field  $p2 $y2 'Details'                  -Multi
$f2_Product    = Add-Field  $p2 $y2 'Product / Program'
$f2_System     = Add-Field  $p2 $y2 'System Name'
$f2_Objective  = Add-Field  $p2 $y2 'Objective'                -Multi
$f2_InScope    = Add-Field  $p2 $y2 'In Scope'                 -Multi
$f2_OutScope   = Add-Field  $p2 $y2 'Out of Scope'             -Multi

Add-Section $p2 $y2 'Use Cases  (format: UC-001 | Use Case Name | Actor | Description)'
$f2_UseCases   = Add-Field  $p2 $y2 'Use Cases'                -Multi

Add-Section $p2 $y2 'Physical Constraints'
$f2_PhysCon    = Add-Field  $p2 $y2 'Platform / HW / Memory / IO' -Multi

Add-Section $p2 $y2 'Timing Constraints'
$f2_TimeCon    = Add-Field  $p2 $y2 'Periodicity / Response / Timeouts' -Multi

Add-Section $p2 $y2 'Power Management'
$f2_Power      = Add-Field  $p2 $y2 'Power Modes / Transitions' -Multi

Add-Section $p2 $y2 'Diagnostics'
$f2_Diag       = Add-Field  $p2 $y2 'DTC / Fault Detection / Recovery' -Multi

Add-Section $p2 $y2 'Reprogramming'
$f2_RepReq     = Add-Combo  $p2 $y2 'Reprogramming Required' @('No','Yes')
$f2_RepProto   = Add-Field  $p2 $y2 'Protocol / Method'

# ─────────────────────────────────────────────────────────────────────────────
# TAB 3 — Software Requirements
# ─────────────────────────────────────────────────────────────────────────────
$p3  = New-ScrollPanel
$t3  = New-Object System.Windows.Forms.TabPage ; $t3.Text = '3 - Software Req' ; $t3.Controls.Add($p3)
$y3  = @{v=10}

Add-Section $p3 $y3 'Requirement Action'
$f3_Action     = Add-Combo  $p3 $y3 'Action  *' @('Create New Requirement','Update Existing Requirement')
$f3_ExistDoc   = Add-Field  $p3 $y3 'Existing Document Path'   -Hint '(only for Update)'
$f3_ExistIDs   = Add-Field  $p3 $y3 'Req IDs to Update'        -Hint 'FR-001, FR-002'
$f3_UpdateScope= Add-Field  $p3 $y3 'Update Scope Summary'

Add-Section $p3 $y3 'Feature Summary'
$f3_Name       = Add-Field  $p3 $y3 'Feature Name  *'
$f3_Details    = Add-Field  $p3 $y3 'Details'                  -Multi
$f3_Product    = Add-Field  $p3 $y3 'Product / Program'
$f3_Module     = Add-Field  $p3 $y3 'System / Module'
$f3_Objective  = Add-Field  $p3 $y3 'Objective'                -Multi
$f3_InScope    = Add-Field  $p3 $y3 'In Scope'                 -Multi
$f3_OutScope   = Add-Field  $p3 $y3 'Out of Scope'             -Multi

Add-Section $p3 $y3 'Use Cases'
$f3_UseCases   = Add-Field  $p3 $y3 'Use Cases'                -Multi

Add-Section $p3 $y3 'Physical Constraints'
$f3_PhysCon    = Add-Field  $p3 $y3 'HW / MCU / Memory / IO'  -Multi

Add-Section $p3 $y3 'Timing Constraints'
$f3_TimeCon    = Add-Field  $p3 $y3 'Periodicity / Response / Timeouts' -Multi

Add-Section $p3 $y3 'Power Management'
$f3_Power      = Add-Field  $p3 $y3 'Power States / Wake-up Sources' -Multi

Add-Section $p3 $y3 'Diagnostics'
$f3_Diag       = Add-Field  $p3 $y3 'DTC / Fault / Recovery'  -Multi

Add-Section $p3 $y3 'Reprogramming'
$f3_RepReq     = Add-Combo  $p3 $y3 'Reprogramming Required' @('No','Yes')
$f3_RepProto   = Add-Field  $p3 $y3 'Protocol / Preconditions'

# ─────────────────────────────────────────────────────────────────────────────
# TAB 4 — Embedded C Coding
# ─────────────────────────────────────────────────────────────────────────────
$p4  = New-ScrollPanel
$t4  = New-Object System.Windows.Forms.TabPage ; $t4.Text = '4 - Coding' ; $t4.Controls.Add($p4)
$y4  = @{v=10}

Add-Section $p4 $y4 'Feature Summary'
$f4_Name       = Add-Field  $p4 $y4 'Feature Name  *'
$f4_FeatID     = Add-Field  $p4 $y4 'Feature ID / Jira / ADO ID'
$f4_Product    = Add-Field  $p4 $y4 'Product / Program'
$f4_ECU        = Add-Field  $p4 $y4 'ECU / Variant'
$f4_Modules    = Add-Field  $p4 $y4 'Target Module File Paths'  -Multi  -Hint 'APP/App_UDS_ACU.c'
$f4_Objective  = Add-Field  $p4 $y4 'Objective  *'              -Multi
$f4_InScope    = Add-Field  $p4 $y4 'In Scope'                  -Multi
$f4_OutScope   = Add-Field  $p4 $y4 'Out of Scope'
$f4_Priority   = Add-Combo  $p4 $y4 'Priority' @('Medium','High','Low','Critical')

Add-Section $p4 $y4 'Functional Behavior'
$f4_Trigger    = Add-Field  $p4 $y4 'Trigger Conditions'        -Multi
$f4_Precond    = Add-Field  $p4 $y4 'Preconditions'
$f4_MainBeh    = Add-Field  $p4 $y4 'Main Behavior'             -Multi
$f4_AltBeh     = Add-Field  $p4 $y4 'Alternate / Error Behavior' -Multi

Add-Section $p4 $y4 'Interfaces and Data'
$f4_ExistAPI   = Add-Field  $p4 $y4 'Existing APIs Used'
$f4_NewAPI     = Add-Field  $p4 $y4 'New APIs Required'         -Multi
$f4_Inputs     = Add-Field  $p4 $y4 'Input Signals (name, type, range)' -Multi
$f4_Outputs    = Add-Field  $p4 $y4 'Output Signals (name, type, range)' -Multi

Add-Section $p4 $y4 'Constraints'
$f4_Period     = Add-Field  $p4 $y4 'Task / Call Periodicity'
$f4_RespTime   = Add-Field  $p4 $y4 'Worst-case Response Time'
$f4_MemBudget  = Add-Field  $p4 $y4 'Memory Budget (RAM / ROM)'
$f4_Safety     = Add-Field  $p4 $y4 'Safety / Security Constraints' -Multi

Add-Section $p4 $y4 'Diagnostics and Fault Handling'
$f4_DiagReq    = Add-Field  $p4 $y4 'Diagnostic Requirement Summary' -Multi

# ─────────────────────────────────────────────────────────────────────────────
# TAB 5 — Unit Testing
# ─────────────────────────────────────────────────────────────────────────────
$p5  = New-ScrollPanel
$t5  = New-Object System.Windows.Forms.TabPage ; $t5.Text = '6 - Unit Testing' ; $t5.Controls.Add($p5)
$y5  = @{v=10}

Add-Section $p5 $y5 'Work Mode'
$f5_Mode       = Add-Combo  $p5 $y5 'Work Mode  *' @('Develop From Scratch','Edit Existing Unit Tests')

Add-Section $p5 $y5 'Edit Existing  (complete only if editing)'
$f5_ExistFiles = Add-Field  $p5 $y5 'Existing UT File(s) to Modify' -Multi -Hint 'UnitTest/Tests/Module_UT/Module_UT/Module_UT.cpp'
$f5_Fixtures   = Add-Field  $p5 $y5 'Existing Fixture / Suite Names'
$f5_Gaps       = Add-Field  $p5 $y5 'Gaps to Fill'                  -Multi

Add-Section $p5 $y5 'Develop From Scratch  (complete only if new)'
$f5_NewPath    = Add-Field  $p5 $y5 'Preferred New UT File Path'   -Hint 'UnitTest/Tests/Module_UT/Module_UT/'
$f5_NewFix     = Add-Field  $p5 $y5 'Preferred Fixture / Suite Name'
$f5_WrapMode   = Add-Combo  $p5 $y5 'Need UT Wrapper / Helper Functions?' @('No','Yes')
$f5_WrapDetail = Add-Field  $p5 $y5 'Wrapper / Helper Details'     -Multi

Add-Section $p5 $y5 'Verification Plan'
$f5_Build      = Add-Field  $p5 $y5 'Build Command / Script'
$f5_Run        = Add-Field  $p5 $y5 'Run Command / Runner'
$f5_PassCrit   = Add-Field  $p5 $y5 'Pass Criteria'                -Multi
$f5_Risks      = Add-Field  $p5 $y5 'Open Risks / Assumptions'     -Multi

# ─────────────────────────────────────────────────────────────────────────────
# TAB 6 — Functional Test Plan
# ─────────────────────────────────────────────────────────────────────────────
$p6  = New-ScrollPanel
$t6  = New-Object System.Windows.Forms.TabPage ; $t6.Text = '7 - Func Test Plan' ; $t6.Controls.Add($p6)
$y6  = @{v=10}

Add-Section $p6 $y6 'Feature Under Test'
$f6_Name       = Add-Field  $p6 $y6 'Feature Name  *'
$f6_FeatID     = Add-Field  $p6 $y6 'Feature ID / Jira / ADO ID'
$f6_Product    = Add-Field  $p6 $y6 'Product / Program'
$f6_ECU        = Add-Field  $p6 $y6 'ECU / Variant'
$f6_Modules    = Add-Field  $p6 $y6 'Target Software Module(s)'   -Multi

Add-Section $p6 $y6 'Requirements Reference'
$f6_SwReqDoc   = Add-Field  $p6 $y6 'SW Requirement Document'
$f6_SysReqDoc  = Add-Field  $p6 $y6 'System Requirement Document'
$f6_ReqIDs     = Add-Field  $p6 $y6 'Key Requirement IDs to Cover' -Multi -Hint 'FR-001, FR-002'

Add-Section $p6 $y6 'Test Scope'
$f6_InScope    = Add-Field  $p6 $y6 'In Scope'                    -Multi
$f6_OutScope   = Add-Field  $p6 $y6 'Out of Scope'                -Multi
$f6_Env        = Add-Combo  $p6 $y6 'Test Environment' @('HIL','SIL','Bench','HIL + Bench')
$f6_HILCfg     = Add-Field  $p6 $y6 'Target HIL Config Folder'    -Hint 'HIL_Test/M2-501/501-C'

Add-Section $p6 $y6 'Signals and Interfaces'
$f6_InSig      = Add-Field  $p6 $y6 'Input Signals (name, type, range)'  -Multi
$f6_OutSig     = Add-Field  $p6 $y6 'Output Signals (name, type, range)' -Multi
$f6_CANUDS     = Add-Field  $p6 $y6 'CAN / UDS / Ethernet Interfaces'

Add-Section $p6 $y6 'Test Suite Classification'
$f6_cSmoke     = Add-Chk    $p6 $y6 'Smoke_Test'                  $true
$f6_cFull      = Add-Chk    $p6 $y6 'Complete_Test'
$f6_CustomSuite= Add-Field  $p6 $y6 'Custom Suite Name'            -Hint '(optional custom suite)'

Add-Section $p6 $y6 'Constraints'
$f6_Exclude    = Add-Field  $p6 $y6 'Signals / DIDs to Exclude'
$f6_Skip       = Add-Field  $p6 $y6 'Test Cases to Skip (with reason)'  -Multi
$f6_HWPre      = Add-Field  $p6 $y6 'Hardware Dependencies / Preconditions' -Multi

Add-Section $p6 $y6 'References'
$f6_Configs    = Add-Field  $p6 $y6 'Related Test Configs to Reuse'
$f6_Risks      = Add-Field  $p6 $y6 'Open Risks / Assumptions'    -Multi

# ─────────────────────────────────────────────────────────────────────────────
# TAB 7 — Documentation
# ─────────────────────────────────────────────────────────────────────────────
$p7  = New-ScrollPanel
$t7  = New-Object System.Windows.Forms.TabPage ; $t7.Text = '8 - Documentation' ; $t7.Controls.Add($p7)
$y7  = @{v=10}

Add-Section $p7 $y7 'Module'
$f7_ModName    = Add-Field  $p7 $y7 'Module Name  *'
$f7_DocType    = Add-Combo  $p7 $y7 'Documentation Type  *' @('API Documentation','User Manual','Configuration Guide','Test Documentation')

Add-Section $p7 $y7 'Source Files  (paths relative to workspace root)'
$f7_SrcFiles   = Add-Field  $p7 $y7 'Source Files  *'         -Multi -Hint "APP/App_Module.c`nAPPCFG/Module_Config.h"

Add-Section $p7 $y7 'Traceability'
$f7_ReqIDs     = Add-Field  $p7 $y7 'Requirement IDs'         -Multi -Hint "FR-001`nSS-UDS-004"

# ─────────────────────────────────────────────────────────────────────────────
# TAB 8 — Code Review
# ─────────────────────────────────────────────────────────────────────────────
$p_cr  = New-ScrollPanel
$t_cr  = New-Object System.Windows.Forms.TabPage ; $t_cr.Text = '5 - Code Review' ; $t_cr.Controls.Add($p_cr)
$y_cr  = @{v=10}

Add-Section $p_cr $y_cr 'Feature Identification'
$fcr_FeatID     = Add-Field  $p_cr $y_cr 'Feature ID Token'              -Hint 'Token or Jira/ADO ID for this change'

Add-Section $p_cr $y_cr 'Files to Review  (one per line: path | changeType)'
$fcr_Files      = Add-Field  $p_cr $y_cr 'Files  *'                      -Multi -Hint "APP/App_Module.c | New`nAPPCFG/Module_Config.h | Modified"

Add-Section $p_cr $y_cr 'Review Scope'
$fcr_Mode       = Add-Combo  $p_cr $y_cr 'Review Mode  *'                @('Full','Targeted')
$fcr_cS1        = Add-Chk    $p_cr $y_cr '1.  File and Module Structure'  $true
$fcr_cS2        = Add-Chk    $p_cr $y_cr '2.  Naming and Types'           $true
$fcr_cS3        = Add-Chk    $p_cr $y_cr '3.  Pointer and Memory Safety'  $true
$fcr_cS4        = Add-Chk    $p_cr $y_cr '4.  Control Flow'               $true
$fcr_cS5        = Add-Chk    $p_cr $y_cr '5.  Type Safety and Arithmetic' $true
$fcr_cS6        = Add-Chk    $p_cr $y_cr '6.  Function Quality'           $true
$fcr_cS7        = Add-Chk    $p_cr $y_cr '7.  MISRA C Compliance'         $true
$fcr_cS8        = Add-Chk    $p_cr $y_cr '8.  Coding Style'               $true
$fcr_cS9        = Add-Chk    $p_cr $y_cr '9.  Functional Safety'          $true
$fcr_cS10       = Add-Chk    $p_cr $y_cr '10. Integration Stability'      $true

Add-Section $p_cr $y_cr 'Context and Background'
$fcr_Summary    = Add-Field  $p_cr $y_cr 'Feature Summary'                -Multi
$fcr_SysReqDoc  = Add-Field  $p_cr $y_cr 'Related System Req Document'
$fcr_SwReqDoc   = Add-Field  $p_cr $y_cr 'Related Software Req Document'
$fcr_Deviations = Add-Field  $p_cr $y_cr 'Known Deviations / Waivers'     -Multi
$fcr_Safety     = Add-Combo  $p_cr $y_cr 'Safety Classification'          @('QM','ASIL-A','ASIL-B','ASIL-C','ASIL-D')

Add-Section $p_cr $y_cr 'Output Preferences'
$fcr_OutputName = Add-Field  $p_cr $y_cr 'Output File Name Override'      -Hint '(leave blank for default)'
$fcr_Notes      = Add-Field  $p_cr $y_cr 'Additional Notes'               -Multi

# ─────────────────────────────────────────────────────────────────────────────
# TAB 9 — Pipeline Output
# ─────────────────────────────────────────────────────────────────────────────
$t8             = New-Object System.Windows.Forms.TabPage
$t8.Text        = '9 - Pipeline Output'
$t8.BackColor   = $clrFormBg
$t8.Padding     = [System.Windows.Forms.Padding]::new(6)

# Output toolbar
$p8toolbar               = New-Object System.Windows.Forms.Panel
$p8toolbar.Dock          = 'Top'
$p8toolbar.Height        = 36
$p8toolbar.BackColor     = $clrBottomBg

$btnP8Refresh            = New-Object System.Windows.Forms.Button
$btnP8Refresh.Text       = 'Refresh'
$btnP8Refresh.Size       = [System.Drawing.Size]::new(80, 26)
$btnP8Refresh.Location   = [System.Drawing.Point]::new(6, 5)
$btnP8Refresh.BackColor  = $clrBtnMuted
$btnP8Refresh.ForeColor  = [System.Drawing.Color]::White
$btnP8Refresh.FlatStyle  = 'Flat'
$btnP8Refresh.FlatAppearance.BorderSize = 0

$btnP8Clear              = New-Object System.Windows.Forms.Button
$btnP8Clear.Text         = 'Clear'
$btnP8Clear.Size         = [System.Drawing.Size]::new(70, 26)
$btnP8Clear.Location     = [System.Drawing.Point]::new(92, 5)
$btnP8Clear.BackColor    = $clrBtnMuted
$btnP8Clear.ForeColor    = [System.Drawing.Color]::White
$btnP8Clear.FlatStyle    = 'Flat'
$btnP8Clear.FlatAppearance.BorderSize = 0

$lbl8Status              = New-Object System.Windows.Forms.Label
$lbl8Status.Text         = '  Watching for pipeline updates...'
$lbl8Status.Location     = [System.Drawing.Point]::new(170, 9)
$lbl8Status.Size         = [System.Drawing.Size]::new(500, 18)
$lbl8Status.ForeColor    = $clrStatusOk
$lbl8Status.Font         = [System.Drawing.Font]::new('Segoe UI', 10)
$p8toolbar.Controls.AddRange(@($btnP8Refresh, $btnP8Clear, $lbl8Status))

# Output richtext box
$Script:OutputBox               = New-Object System.Windows.Forms.RichTextBox
$Script:OutputBox.Dock          = 'Fill'
$Script:OutputBox.BackColor     = [System.Drawing.Color]::FromArgb(10, 16, 30)
$Script:OutputBox.ForeColor     = $clrTbFg
$Script:OutputBox.Font          = [System.Drawing.Font]::new('Consolas', 11)
$Script:OutputBox.ReadOnly      = $true
$Script:OutputBox.WordWrap      = $false
$Script:OutputBox.ScrollBars    = 'Both'
$Script:OutputBox.BorderStyle   = 'None'

$t8.Controls.Add($Script:OutputBox)
$t8.Controls.Add($p8toolbar)

# Helper: read a file safely with retry (file may be locked by another process)
function Read-FileSafe {
    param([string]$Path)
    $retries = 3
    while ($retries-- -gt 0) {
        try {
            return [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
        } catch {
            Start-Sleep -Milliseconds 200
        }
    }
    return $null
}

# Helper: refresh output box content
function Refresh-OutputPanel {
    $pipelineFile = Join-Path $Script:Repo '.github\SDLC\Output\sdlc-pipeline-state.md'
    $orchestFile  = Join-Path $Script:Repo '.github\SDLC\Output\sdlc-orchestrator-output.md'
    $sb = [System.Text.StringBuilder]::new()

    [void]$sb.AppendLine('=' * 90)
    [void]$sb.AppendLine('  SDLC PIPELINE STATE LOG')
    [void]$sb.AppendLine('  ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))
    [void]$sb.AppendLine('=' * 90)

    if (Test-Path $pipelineFile) {
        $content = Read-FileSafe $pipelineFile
        if ($content) { [void]$sb.AppendLine($content) }
    } else {
        [void]$sb.AppendLine('  [Pipeline state file not found yet - waiting for orchestrator to run]')
    }

    [void]$sb.AppendLine()
    [void]$sb.AppendLine('=' * 90)
    [void]$sb.AppendLine('  ORCHESTRATOR OUTPUT (latest entry)')
    [void]$sb.AppendLine('=' * 90)

    if (Test-Path $orchestFile) {
        $content = Read-FileSafe $orchestFile
        if ($content) {
            # Show only the last orchestrator run block (after the last ---)
            $blocks = $content -split '(?m)^---\s*$'
            $lastBlock = ($blocks | Where-Object { $_.Trim() -ne '' } | Select-Object -Last 1)
            if ($lastBlock) { [void]$sb.AppendLine($lastBlock.Trim()) }
        }
    } else {
        [void]$sb.AppendLine('  [Orchestrator output file not found yet]')
    }

    $Script:OutputBox.Invoke([Action]{
        $Script:OutputBox.Text = $sb.ToString()
        $Script:OutputBox.SelectionStart = $Script:OutputBox.Text.Length
        $Script:OutputBox.ScrollToCaret()
    })
    $lbl8Status.Invoke([Action]{ $lbl8Status.Text = '  Last refresh: ' + (Get-Date -Format 'HH:mm:ss') })
}

# FileSystemWatcher — watches both SDLC output files for changes
$Script:Watcher = New-Object System.IO.FileSystemWatcher
$Script:Watcher.Path   = Join-Path $Script:Repo '.github\SDLC\Output'
$Script:Watcher.Filter = '*.md'
$Script:Watcher.NotifyFilter = [System.IO.NotifyFilters]::LastWrite
$Script:Watcher.EnableRaisingEvents = $false

$watchAction = {
    # Post the refresh back onto the UI thread
    $Script:OutputBox.BeginInvoke([Action]{ Refresh-OutputPanel }) | Out-Null
}
Register-ObjectEvent -InputObject $Script:Watcher -EventName Changed -Action $watchAction | Out-Null
Register-ObjectEvent -InputObject $Script:Watcher -EventName Created -Action $watchAction | Out-Null

# Button wiring
$btnP8Refresh.Add_Click({ Refresh-OutputPanel })
$btnP8Clear.Add_Click({ $Script:OutputBox.Clear(); $lbl8Status.Text = '  Cleared.' })

# ─────────────────────────────────────────────────────────────────────────────
# Save functions — each generates the matching markdown template
# ─────────────────────────────────────────────────────────────────────────────
function chk { param($ctrl) if ($ctrl.Checked) { '[x]' } else { '[ ]' } }
function txt {
    param($ctrl)
    if ($null -eq $ctrl) { return '' }
    # Return empty string when the field is showing placeholder/hint text (silver foreground)
    if ($ctrl.ForeColor.ToArgb() -eq $clrTbHint.ToArgb()) { return '' }
    return $ctrl.Text.Trim()
}
function sel { param($ctrl) $ctrl.SelectedItem }
function Ensure-Dir { param($p) $d = Split-Path $p; if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null } }

# Sets text on a TextBox and resets ForeColor, handling hint (placeholder) textboxes correctly.
function Set-TBText {
    param($ctrl, [string]$value)
    if ($null -eq $ctrl) { return }
    if ([string]::IsNullOrWhiteSpace($value)) {
        $hint = if ($ctrl.Tag -is [string] -and $ctrl.Tag) { $ctrl.Tag } else { '' }
        if ($hint) { $ctrl.ForeColor = $clrTbHint; $ctrl.Text = $hint }
        else        { $ctrl.Text = '' }
    } else {
        $ctrl.ForeColor = $clrTbFg
        $ctrl.Text      = $value
    }
}

function Require-FeatureFolder {
    # Throws if no feature folder is selected so Save functions never write to wrong paths
    $folder = if ($f1_Folder.SelectedItem) { [string]$f1_Folder.SelectedItem } else { '' }
    if (-not $folder) { throw 'No Feature Folder selected. Choose a folder on the Orchestrator tab first.' }
    Set-FeatureFolder $folder
}

function txtlines {
    param($ctrl)
    $value = txt $ctrl
    if (-not $value) { return @() }
    return @(
        $value -split "`r?`n" |
        ForEach-Object { $_.Trim() } |
        Where-Object { $_ }
    )
}

function ConvertTo-ReferenceItems {
    param($ctrl)
    $items = [System.Collections.Generic.List[object]]::new()
    foreach ($line in (txtlines $ctrl)) {
        $parts = @($line -split '\s*\|\s*', 3)
        $title = if ($parts.Count -ge 1) { $parts[0].Trim() } else { '' }
        $path  = if ($parts.Count -ge 2) { $parts[1].Trim() } else { '' }
        $notes = if ($parts.Count -ge 3) { $parts[2].Trim() } else { '' }

        if ($parts.Count -eq 1) {
            $path = $title
            $title = [System.IO.Path]::GetFileNameWithoutExtension($path)
        }

        if ($title -or $path -or $notes) {
            $items.Add([ordered]@{
                title = $title
                path  = $path
                notes = $notes
            })
        }
    }
    return $items.ToArray()
}

function ConvertTo-UseCaseItems {
    param($ctrl)
    $items = [System.Collections.Generic.List[object]]::new()
    foreach ($line in (txtlines $ctrl)) {
        $parts = @($line -split '\s*\|\s*', 4)
        $id    = if ($parts.Count -ge 1) { $parts[0].Trim() } else { '' }
        $name  = if ($parts.Count -ge 2) { $parts[1].Trim() } else { '' }
        $actor = if ($parts.Count -ge 3) { $parts[2].Trim() } else { '' }
        $desc  = if ($parts.Count -ge 4) { $parts[3].Trim() } else { '' }
        if ($id -or $name -or $actor -or $desc) {
            $items.Add([ordered]@{
                id          = $id
                name        = $name
                actor       = $actor
                description = $desc
            })
        }
    }
    return $items.ToArray()
}

function Format-UseCaseItems {
    param($useCases)
    if ($null -eq $useCases) { return '' }
    $lines = [System.Collections.Generic.List[string]]::new()
    foreach ($uc in @($useCases)) {
        if ($null -eq $uc) { continue }
        if ($uc -is [string]) {
            if (-not [string]::IsNullOrWhiteSpace($uc)) { $lines.Add($uc.Trim()) }
            continue
        }
        $id    = if ($uc.PSObject.Properties['id'])          { [string]$uc.id }          else { '' }
        $name  = if ($uc.PSObject.Properties['name'])        { [string]$uc.name }        else { '' }
        $actor = if ($uc.PSObject.Properties['actor'])       { [string]$uc.actor }       else { '' }
        $desc  = if ($uc.PSObject.Properties['description']) { [string]$uc.description } else { '' }
        $segments = @($id, $name, $actor, $desc)
        $last = 3
        while ($last -ge 0 -and [string]::IsNullOrWhiteSpace($segments[$last])) { $last-- }
        if ($last -ge 0) { $lines.Add(($segments[0..$last] -join ' | ')) }
    }
    return ($lines -join "`r`n")
}

function Format-ReferenceItems {
    param($references)
    if ($null -eq $references) { return '' }

    $lines = [System.Collections.Generic.List[string]]::new()
    foreach ($reference in @($references)) {
        if ($null -eq $reference) { continue }

        if ($reference -is [string]) {
            if (-not [string]::IsNullOrWhiteSpace($reference)) { $lines.Add($reference.Trim()) }
            continue
        }

        $title = if ($reference.PSObject.Properties['title']) { [string]$reference.title } else { '' }
        $path  = if ($reference.PSObject.Properties['path']) { [string]$reference.path } else { '' }
        $notes = if ($reference.PSObject.Properties['notes']) { [string]$reference.notes } else { '' }

        $segments = @($title, $path, $notes)
        $last = 2
        while ($last -ge 0 -and [string]::IsNullOrWhiteSpace($segments[$last])) { $last-- }
        if ($last -ge 0) {
            $lines.Add(($segments[0..$last] -join ' | '))
        }
    }

    return ($lines -join "`r`n")
}

function Get-SharedReferences {
    return @(ConvertTo-ReferenceItems $f1_References)
}

function Save-Orchestrator {
    Require-FeatureFolder
    # ── JSON (orchestrator agent reads this) ─────────────────────────────────
    $obj = [ordered]@{
        featureFolder     = if ($f1_Folder.SelectedItem) { [string]$f1_Folder.SelectedItem } else { '' }
        featureName       = txt $f1_FeatName
        featureSummary    = txt $f1_Summary
        references        = @(Get-SharedReferences)
        desiredOutputType = [ordered]@{
            stage1_systemRequirement       = [bool]$f1_cSysReq.Checked
            stage2_systemRequirementInWord = [bool]$f1_cSysWord.Checked
            stage3_softwareRequirement     = [bool]$f1_cSwReq.Checked
            stage4_softwareRequirementInWord = [bool]$f1_cSwWord.Checked
            stage5_embeddedCCode           = [bool]$f1_cCoding.Checked
            stage5_1_codeReview            = [bool]$f1_cCodeReview.Checked
            stage5_2_pcLint                = [bool]$f1_cPcLint.Checked
            stage5_3_cmakeBuild            = [bool]$f1_cCmake.Checked
            stage5_4_unitTesting           = [bool]$f1_cUT.Checked
            stage6_functionalTestPlan      = [bool]$f1_cFTP.Checked
            stage7_documentation           = [bool]$f1_cDocs.Checked
        }
    }
    Ensure-Dir $Script:Paths.OrchestratorJson
    $obj | ConvertTo-Json -Depth 5 | Set-Content $Script:Paths.OrchestratorJson -Encoding UTF8
}

function Save-SysReq {
    Require-FeatureFolder
    $obj = [ordered]@{
        requirementAction = sel $f2_Action
        updateContext     = [ordered]@{
            existingDocumentPath   = txt $f2_ExistDoc
            requirementIdsToUpdate = txt $f2_ExistIDs
            updateScopeSummary     = txt $f2_UpdateScope
        }
        featureSummary = [ordered]@{
            featureName    = txt $f2_Name
            details        = txt $f2_Details
            productProgram = txt $f2_Product
            systemName     = txt $f2_System
            objective      = txt $f2_Objective
            inScope        = txt $f2_InScope
            outOfScope     = txt $f2_OutScope
        }
        useCases    = @(ConvertTo-UseCaseItems $f2_UseCases)
        constraints = [ordered]@{
            physicalConstraints = txt $f2_PhysCon
            timingConstraints   = txt $f2_TimeCon
        }
        powerManagement = txt $f2_Power
        diagnostics     = txt $f2_Diag
        reprogramming   = [ordered]@{
            required       = ((sel $f2_RepReq) -eq 'Yes')
            methodProtocol = txt $f2_RepProto
        }
    }
    Ensure-Dir $Script:Paths.SysReq
    $obj | ConvertTo-Json -Depth 5 | Set-Content $Script:Paths.SysReq -Encoding UTF8
}

function Save-SwReq {
    Require-FeatureFolder
    $obj = [ordered]@{
        requirementAction = sel $f3_Action
        updateContext     = [ordered]@{
            existingDocumentPath   = txt $f3_ExistDoc
            requirementIdsToUpdate = txt $f3_ExistIDs
            updateScopeSummary     = txt $f3_UpdateScope
        }
        featureSummary = [ordered]@{
            featureName    = txt $f3_Name
            details        = txt $f3_Details
            productProgram = txt $f3_Product
            systemModule   = txt $f3_Module
            objective      = txt $f3_Objective
            inScope        = txt $f3_InScope
            outOfScope     = txt $f3_OutScope
        }
        useCases    = @(ConvertTo-UseCaseItems $f3_UseCases)
        constraints = [ordered]@{
            physicalConstraints = txt $f3_PhysCon
            timingConstraints   = txt $f3_TimeCon
        }
        powerManagement = txt $f3_Power
        diagnostics     = txt $f3_Diag
        reprogramming   = [ordered]@{
            required       = ((sel $f3_RepReq) -eq 'Yes')
            methodProtocol = txt $f3_RepProto
        }
    }
    Ensure-Dir $Script:Paths.SwReq
    $obj | ConvertTo-Json -Depth 5 | Set-Content $Script:Paths.SwReq -Encoding UTF8
}

function Save-Coding {
    Require-FeatureFolder
    $obj = [ordered]@{
        featureSummary = [ordered]@{
            featureName      = txt $f4_Name
            featureIdJiraAdo = txt $f4_FeatID
            productProgram   = txt $f4_Product
            ecuVariant       = txt $f4_ECU
            targetModules    = txt $f4_Modules
            objective        = txt $f4_Objective
            inScope          = txt $f4_InScope
            outOfScope       = txt $f4_OutScope
            priority         = sel $f4_Priority
        }
        functionalBehavior = [ordered]@{
            triggerConditions      = txt $f4_Trigger
            preconditions          = txt $f4_Precond
            mainBehavior           = txt $f4_MainBeh
            alternateErrorBehavior = txt $f4_AltBeh
        }
        interfacesAndData = [ordered]@{
            apis = [ordered]@{
                existingApisUsed = txt $f4_ExistAPI
                newApisRequired  = txt $f4_NewAPI
            }
            signalsAndData = [ordered]@{
                inputs  = txt $f4_Inputs
                outputs = txt $f4_Outputs
            }
        }
        constraints = [ordered]@{
            timing = [ordered]@{
                taskCallPeriodicity   = txt $f4_Period
                worstCaseResponseTime = txt $f4_RespTime
            }
            resourceAndPlatform = [ordered]@{
                memoryBudget = txt $f4_MemBudget
            }
            safetyAndSecurity = txt $f4_Safety
        }
        diagnosticsAndFaultHandling = [ordered]@{
            diagnosticRequirementSummary = txt $f4_DiagReq
        }
    }
    Ensure-Dir $Script:Paths.Coding
    $obj | ConvertTo-Json -Depth 5 | Set-Content $Script:Paths.Coding -Encoding UTF8
}

function Save-UnitTest {
    Require-FeatureFolder
    $obj = [ordered]@{
        workMode   = sel $f5_Mode
        editExistingTests = [ordered]@{
            existingUtFiles               = txt $f5_ExistFiles
            existingFixtureTestSuiteNames = txt $f5_Fixtures
            gapsToFill                    = txt $f5_Gaps
        }
        developFromScratch = [ordered]@{
            preferredNewUtFilePath        = txt $f5_NewPath
            preferredFixtureTestSuiteName = txt $f5_NewFix
            needWrapperHelperFunctions    = ((sel $f5_WrapMode) -eq 'Yes')
            wrapperHelperDetails          = txt $f5_WrapDetail
        }
        verificationPlan = [ordered]@{
            buildCommandOrScript = txt $f5_Build
            runCommandOrRunner   = txt $f5_Run
            passCriteria         = txt $f5_PassCrit
            openRisksAssumptions = txt $f5_Risks
        }
    }
    Ensure-Dir $Script:Paths.UnitTest
    $obj | ConvertTo-Json -Depth 5 | Set-Content $Script:Paths.UnitTest -Encoding UTF8
}

function Save-FTP {
    Require-FeatureFolder
    $suites = [System.Collections.Generic.List[string]]::new()
    if ($f6_cSmoke.Checked) { $suites.Add('Smoke_Test') }
    if ($f6_cFull.Checked)  { $suites.Add('Complete_Test') }
    $custom = txt $f6_CustomSuite
    if ($custom -and $custom -ne '(optional custom suite)') { $suites.Add($custom) }

    $obj = [ordered]@{
        featureUnderTest = [ordered]@{
            featureName           = txt $f6_Name
            featureIdJiraAdo      = txt $f6_FeatID
            productProgram        = txt $f6_Product
            ecuVariant            = txt $f6_ECU
            targetSoftwareModules = txt $f6_Modules
        }
        requirementsReference = [ordered]@{
            softwareRequirementDocument = txt $f6_SwReqDoc
            systemRequirementDocument   = txt $f6_SysReqDoc
            keyRequirementIdsToCover    = txt $f6_ReqIDs
        }
        testScope = [ordered]@{
            inScope               = txt $f6_InScope
            outOfScope            = txt $f6_OutScope
            testEnvironment       = sel $f6_Env
            targetHilConfigFolder = txt $f6_HILCfg
        }
        signalsAndInterfaces = [ordered]@{
            inputSignals            = txt $f6_InSig
            outputSignals           = txt $f6_OutSig
            communicationInterfaces = txt $f6_CANUDS
        }
        testSuiteClassification = [ordered]@{
            selectedSuites = $suites.ToArray()
        }
        constraints = [ordered]@{
            knownSignalsOrDidsToExclude         = txt $f6_Exclude
            testCasesToSkip                     = txt $f6_Skip
            hardwareDependenciesOrPreconditions = txt $f6_HWPre
        }
        references = [ordered]@{
            relatedTestConfigs     = txt $f6_Configs
            openRisksOrAssumptions = txt $f6_Risks
        }
    }
    Ensure-Dir $Script:Paths.FTP
    $obj | ConvertTo-Json -Depth 5 | Set-Content $Script:Paths.FTP -Encoding UTF8
}

function Save-Docs {
    Require-FeatureFolder
    $srcRaw = txt $f7_SrcFiles
    $reqRaw = txt $f7_ReqIDs

    # Use ArrayList so PS 5.1 ConvertTo-Json always emits [] instead of null/{}
    $srcList = New-Object System.Collections.ArrayList
    $reqList = New-Object System.Collections.ArrayList
    foreach ($l in ($srcRaw -split "`r?`n" | Where-Object { $_.Trim() } | ForEach-Object { $_.Trim() })) { [void]$srcList.Add($l) }
    foreach ($l in ($reqRaw -split "`r?`n" | Where-Object { $_.Trim() } | ForEach-Object { $_.Trim() })) { [void]$reqList.Add($l) }

    $obj = [ordered]@{
        moduleName        = txt $f7_ModName
        documentationType = sel $f7_DocType
        sourceFiles       = $srcList
        requirementIds    = $reqList
    }
    Ensure-Dir $Script:Paths.Docs
    $obj | ConvertTo-Json -Depth 5 | Set-Content $Script:Paths.Docs -Encoding UTF8
}

function Save-CodeReview {
    Require-FeatureFolder
    $folder = if ($f1_Folder.SelectedItem) { [string]$f1_Folder.SelectedItem } else { '' }

    $sections = [System.Collections.Generic.List[string]]::new()
    if ($fcr_cS1.Checked)  { $sections.Add('1. File and Module Structure') }
    if ($fcr_cS2.Checked)  { $sections.Add('2. Naming and Types') }
    if ($fcr_cS3.Checked)  { $sections.Add('3. Pointer and Memory Safety') }
    if ($fcr_cS4.Checked)  { $sections.Add('4. Control Flow') }
    if ($fcr_cS5.Checked)  { $sections.Add('5. Type Safety and Arithmetic') }
    if ($fcr_cS6.Checked)  { $sections.Add('6. Function Quality') }
    if ($fcr_cS7.Checked)  { $sections.Add('7. MISRA C Compliance') }
    if ($fcr_cS8.Checked)  { $sections.Add('8. Coding Style') }
    if ($fcr_cS9.Checked)  { $sections.Add('9. Functional Safety') }
    if ($fcr_cS10.Checked) { $sections.Add('10. Integration Stability') }

    $filesToReview = [System.Collections.Generic.List[object]]::new()
    foreach ($line in (txtlines $fcr_Files)) {
        $parts = @($line -split '\s*\|\s*', 2)
        $fp = $parts[0].Trim()
        $ct = if ($parts.Count -ge 2) { $parts[1].Trim() } else { '' }
        if ($fp) { $filesToReview.Add([ordered]@{ filePath = $fp; changeType = $ct }) }
    }

    $obj = [ordered]@{
        featureIdentification = [ordered]@{
            featureIdToken = txt $fcr_FeatID
            featureFolder  = $folder
        }
        filesToReview = $filesToReview.ToArray()
        reviewScope   = [ordered]@{
            reviewMode      = sel $fcr_Mode
            focusedSections = $sections.ToArray()
        }
        contextAndBackground = [ordered]@{
            featureSummary                     = txt $fcr_Summary
            relatedSystemRequirementDocument   = txt $fcr_SysReqDoc
            relatedSoftwareRequirementDocument = txt $fcr_SwReqDoc
            knownDeviationsOrWaivers           = txt $fcr_Deviations
            safetyClassification               = sel $fcr_Safety
        }
        outputPreferences = [ordered]@{
            outputFileNameOverride = txt $fcr_OutputName
            additionalNotes        = txt $fcr_Notes
        }
    }
    Ensure-Dir $Script:Paths.CodeReview
    $obj | ConvertTo-Json -Depth 5 | Set-Content $Script:Paths.CodeReview -Encoding UTF8
}

function Save-All {
    $Script:SaveErrors = [System.Collections.Generic.List[string]]::new()
    try { Save-Orchestrator } catch { [void]$Script:SaveErrors.Add("Orchestrator: $($_.ToString().Split("`n")[0])") }
    try { Save-SysReq }       catch { [void]$Script:SaveErrors.Add("SysReq: $($_.ToString().Split("`n")[0])") }
    try { Save-SwReq }        catch { [void]$Script:SaveErrors.Add("SwReq: $($_.ToString().Split("`n")[0])") }
    try { Save-Coding }       catch { [void]$Script:SaveErrors.Add("Coding: $($_.ToString().Split("`n")[0])") }
    try { Save-UnitTest }     catch { [void]$Script:SaveErrors.Add("UnitTest: $($_.ToString().Split("`n")[0])") }
    try { Save-FTP }          catch { [void]$Script:SaveErrors.Add("FTP: $($_.ToString().Split("`n")[0])") }
    try { Save-Docs }         catch { [void]$Script:SaveErrors.Add("Docs: $($_.ToString().Split("`n")[0])") }
    try { Save-CodeReview }   catch { [void]$Script:SaveErrors.Add("CodeReview: $($_.ToString().Split("`n")[0])") }
    if ($Script:SaveErrors.Count -gt 0) {
        $Script:StatusBar.Text      = "  Save errors: " + ($Script:SaveErrors -join '  |  ')
        $Script:StatusBar.ForeColor = [System.Drawing.Color]::Red
    } else {
        $Script:StatusBar.Text      = "  All 8 input files saved  -  $(Get-Date -Format 'HH:mm:ss')"
        $Script:StatusBar.ForeColor = $clrStatusOk
    }
}

function Save-CurrentTab {
    try {
        $idx = $tabs.SelectedIndex
        switch ($idx) {
            0 { Save-Orchestrator; $msg = 'Orchestrator input saved' }
            1 { Save-SysReq;   $msg = 'System Requirement input saved' }
            2 { Save-SwReq;    $msg = 'Software Requirement input saved' }
            3 { Save-Coding;   $msg = 'Coding input saved' }
            4 { Save-CodeReview; $msg = 'Code Review input saved' }
            5 { Save-UnitTest;   $msg = 'Unit Testing input saved' }
            6 { Save-FTP;        $msg = 'Functional Test Plan input saved' }
            7 { Save-Docs;       $msg = 'Documentation input saved' }
            default { $msg = "Tab $idx has no save action" }
        }
        $Script:StatusBar.Text      = "  $msg  -  $(Get-Date -Format 'HH:mm:ss')"
        $Script:StatusBar.ForeColor = $clrStatusOk
    } catch {
        $Script:StatusBar.Text      = "  ERROR: $_"
        $Script:StatusBar.ForeColor = [System.Drawing.Color]::Red
    }
}

# ─────────────────────────────────────────────────────────────────────────────
# Load existing values from orchestrator file on start
# ─────────────────────────────────────────────────────────────────────────────
function Load-Orchestrator {
    if (-not (Test-Path $Script:Paths.OrchestratorJson)) { return }
    $d = $null
    try { $d = Get-Content $Script:Paths.OrchestratorJson -Raw | ConvertFrom-Json } catch { return }

    # Load Orchestrator tab fields
    try {
        $featName = if ($d.featureName)    { [string]$d.featureName }    else { '' }
        $summary  = if ($d.featureSummary) { [string]$d.featureSummary } else { '' }
        Set-TBText $f1_FeatName  $featName
        Set-TBText $f1_Summary   $summary
        Set-TBText $f1_References (Format-ReferenceItems $d.references)
        $dt = $d.desiredOutputType
        if ($dt) {
            $f1_cSysReq.Checked      = [bool]$dt.stage1_systemRequirement
            $f1_cSysWord.Checked     = [bool]$dt.stage2_systemRequirementInWord
            $f1_cSwReq.Checked       = [bool]$dt.stage3_softwareRequirement
            $f1_cSwWord.Checked      = [bool]$dt.stage4_softwareRequirementInWord
            $f1_cCoding.Checked      = [bool]$dt.stage5_embeddedCCode
            $f1_cCodeReview.Checked  = [bool]$dt.stage5_1_codeReview
            $f1_cPcLint.Checked      = [bool]$dt.stage5_2_pcLint
            $f1_cCmake.Checked       = [bool]$dt.stage5_3_cmakeBuild
            $f1_cUT.Checked          = [bool]$dt.stage5_4_unitTesting
            $f1_cFTP.Checked         = [bool]$dt.stage6_functionalTestPlan
            $f1_cDocs.Checked        = [bool]$dt.stage7_documentation
        }
    } catch {
        $Script:StatusBar.Text      = "  Load error (Orchestrator fields): $_"
        $Script:StatusBar.ForeColor = [System.Drawing.Color]::Orange
    }
}

# ─────────────────────────────────────────────────────────────────────────────
# Load helpers — parse JSON field values back into form controls
# ─────────────────────────────────────────────────────────────────────────────
function Set-ComboVal {
    param($combo, [string]$value)
    $idx = $combo.Items.IndexOf($value)
    if ($idx -ge 0) { $combo.SelectedIndex = $idx }
}

function Load-SysReq {
    if (-not (Test-Path $Script:Paths.SysReq)) { return }
    $d = $null
    try { $d = Get-Content $Script:Paths.SysReq -Raw | ConvertFrom-Json } catch { return }

    try {
        Set-ComboVal $f2_Action $d.requirementAction
        Set-TBText $f2_Name       $d.featureSummary.featureName
        Set-TBText $f2_Details    $d.featureSummary.details
        Set-TBText $f2_Product    $d.featureSummary.productProgram
        Set-TBText $f2_System     $d.featureSummary.systemName
        Set-TBText $f2_Objective  $d.featureSummary.objective
        Set-TBText $f2_InScope    $d.featureSummary.inScope
        Set-TBText $f2_OutScope   $d.featureSummary.outOfScope
        Set-TBText $f2_UseCases   (Format-UseCaseItems $d.useCases)
        Set-TBText $f2_PhysCon    $d.constraints.physicalConstraints
        Set-TBText $f2_TimeCon    $d.constraints.timingConstraints
        Set-TBText $f2_Power      $d.powerManagement
        Set-TBText $f2_Diag       $d.diagnostics
    } catch {
        $Script:StatusBar.Text      = "  Load error (SysReq fields): $_"
        $Script:StatusBar.ForeColor = [System.Drawing.Color]::Orange
    }

    # Reprogramming — independent block, always executes
    $f2_RepReq.SelectedIndex = if ($d.reprogramming.required -eq $true) { 1 } else { 0 }
    Set-TBText $f2_RepProto $d.reprogramming.methodProtocol

    try {
        Set-TBText $f2_ExistDoc    $d.updateContext.existingDocumentPath
        Set-TBText $f2_ExistIDs    $d.updateContext.requirementIdsToUpdate
        Set-TBText $f2_UpdateScope $d.updateContext.updateScopeSummary
    } catch { }
}

function Load-SwReq {
    if (-not (Test-Path $Script:Paths.SwReq)) { return }
    $d = $null
    try { $d = Get-Content $Script:Paths.SwReq -Raw | ConvertFrom-Json } catch { return }

    try {
        Set-ComboVal $f3_Action $d.requirementAction
        Set-TBText $f3_Name       $d.featureSummary.featureName
        Set-TBText $f3_Details    $d.featureSummary.details
        Set-TBText $f3_Product    $d.featureSummary.productProgram
        Set-TBText $f3_Module     $d.featureSummary.systemModule
        Set-TBText $f3_Objective  $d.featureSummary.objective
        Set-TBText $f3_InScope    $d.featureSummary.inScope
        Set-TBText $f3_OutScope   $d.featureSummary.outOfScope
        Set-TBText $f3_UseCases   (Format-UseCaseItems $d.useCases)
        Set-TBText $f3_PhysCon    $d.constraints.physicalConstraints
        Set-TBText $f3_TimeCon    $d.constraints.timingConstraints
        Set-TBText $f3_Power      $d.powerManagement
        Set-TBText $f3_Diag       $d.diagnostics
    } catch {
        $Script:StatusBar.Text      = "  Load error (SwReq fields): $_"
        $Script:StatusBar.ForeColor = [System.Drawing.Color]::Orange
    }

    # Reprogramming — independent block, always executes
    $f3_RepReq.SelectedIndex = if ($d.reprogramming.required -eq $true) { 1 } else { 0 }
    Set-TBText $f3_RepProto $d.reprogramming.methodProtocol

    try {
        Set-TBText $f3_ExistDoc    $d.updateContext.existingDocumentPath
        Set-TBText $f3_ExistIDs    $d.updateContext.requirementIdsToUpdate
        Set-TBText $f3_UpdateScope $d.updateContext.updateScopeSummary
    } catch { }
}

function Load-Coding {
    if (-not (Test-Path $Script:Paths.Coding)) { return }
    $d = $null
    try { $d = Get-Content $Script:Paths.Coding -Raw | ConvertFrom-Json } catch { return }
    try {
        Set-TBText $f4_Name      $d.featureSummary.featureName
        Set-TBText $f4_FeatID    $d.featureSummary.featureIdJiraAdo
        Set-TBText $f4_Product   $d.featureSummary.productProgram
        Set-TBText $f4_ECU       $d.featureSummary.ecuVariant
        Set-TBText $f4_Modules   $d.featureSummary.targetModules
        Set-TBText $f4_Objective $d.featureSummary.objective
        Set-TBText $f4_InScope   $d.featureSummary.inScope
        Set-TBText $f4_OutScope  $d.featureSummary.outOfScope
        Set-ComboVal $f4_Priority $d.featureSummary.priority
        Set-TBText $f4_Trigger   $d.functionalBehavior.triggerConditions
        Set-TBText $f4_Precond   $d.functionalBehavior.preconditions
        Set-TBText $f4_MainBeh   $d.functionalBehavior.mainBehavior
        Set-TBText $f4_AltBeh    $d.functionalBehavior.alternateErrorBehavior
        Set-TBText $f4_ExistAPI  $d.interfacesAndData.apis.existingApisUsed
        Set-TBText $f4_NewAPI    $d.interfacesAndData.apis.newApisRequired
        Set-TBText $f4_Inputs    $d.interfacesAndData.signalsAndData.inputs
        Set-TBText $f4_Outputs   $d.interfacesAndData.signalsAndData.outputs
        Set-TBText $f4_Period    $d.constraints.timing.taskCallPeriodicity
        Set-TBText $f4_RespTime  $d.constraints.timing.worstCaseResponseTime
        Set-TBText $f4_MemBudget $d.constraints.resourceAndPlatform.memoryBudget
        Set-TBText $f4_Safety    $d.constraints.safetyAndSecurity
        Set-TBText $f4_DiagReq   $d.diagnosticsAndFaultHandling.diagnosticRequirementSummary
    } catch {
        $Script:StatusBar.Text      = "  Load error (Coding fields): $_"
        $Script:StatusBar.ForeColor = [System.Drawing.Color]::Orange
    }
}

function Load-UnitTest {
    if (-not (Test-Path $Script:Paths.UnitTest)) { return }
    $d = $null
    try { $d = Get-Content $Script:Paths.UnitTest -Raw | ConvertFrom-Json } catch { return }
    try {
        Set-ComboVal $f5_Mode $d.workMode
        Set-TBText $f5_ExistFiles $d.editExistingTests.existingUtFiles
        Set-TBText $f5_Fixtures   $d.editExistingTests.existingFixtureTestSuiteNames
        Set-TBText $f5_Gaps       $d.editExistingTests.gapsToFill
        Set-TBText $f5_NewPath    $d.developFromScratch.preferredNewUtFilePath
        Set-TBText $f5_NewFix     $d.developFromScratch.preferredFixtureTestSuiteName
        $wrapMode5 = if ($d.developFromScratch -and $d.developFromScratch.PSObject.Properties['needWrapperHelperFunctions'] -and [bool]$d.developFromScratch.needWrapperHelperFunctions) { 'Yes' } else { 'No' }
        Set-ComboVal $f5_WrapMode $wrapMode5
        Set-TBText $f5_WrapDetail $d.developFromScratch.wrapperHelperDetails
        Set-TBText $f5_Build      $d.verificationPlan.buildCommandOrScript
        Set-TBText $f5_Run        $d.verificationPlan.runCommandOrRunner
        Set-TBText $f5_PassCrit   $d.verificationPlan.passCriteria
        Set-TBText $f5_Risks      $d.verificationPlan.openRisksAssumptions
    } catch {
        $Script:StatusBar.Text      = "  Load error (UnitTest fields): $_"
        $Script:StatusBar.ForeColor = [System.Drawing.Color]::Orange
    }
}

function Load-FTP {
    if (-not (Test-Path $Script:Paths.FTP)) { return }
    $d = $null
    try { $d = Get-Content $Script:Paths.FTP -Raw | ConvertFrom-Json } catch { return }
    try {
        Set-TBText $f6_Name      $d.featureUnderTest.featureName
        Set-TBText $f6_FeatID    $d.featureUnderTest.featureIdJiraAdo
        Set-TBText $f6_Product   $d.featureUnderTest.productProgram
        Set-TBText $f6_ECU       $d.featureUnderTest.ecuVariant
        Set-TBText $f6_Modules   $d.featureUnderTest.targetSoftwareModules
        Set-TBText $f6_SwReqDoc  $d.requirementsReference.softwareRequirementDocument
        Set-TBText $f6_SysReqDoc $d.requirementsReference.systemRequirementDocument
        Set-TBText $f6_ReqIDs    $d.requirementsReference.keyRequirementIdsToCover
        Set-TBText $f6_InScope   $d.testScope.inScope
        Set-TBText $f6_OutScope  $d.testScope.outOfScope
        Set-ComboVal $f6_Env $d.testScope.testEnvironment
        Set-TBText $f6_HILCfg    $d.testScope.targetHilConfigFolder
        Set-TBText $f6_InSig     $d.signalsAndInterfaces.inputSignals
        Set-TBText $f6_OutSig    $d.signalsAndInterfaces.outputSignals
        Set-TBText $f6_CANUDS    $d.signalsAndInterfaces.communicationInterfaces
        $suites = @($d.testSuiteClassification.selectedSuites)
        $f6_cSmoke.Checked = $suites -contains 'Smoke_Test'
        $f6_cFull.Checked  = $suites -contains 'Complete_Test'
        $custom = $suites | Where-Object { $_ -notin @('Smoke_Test','Complete_Test') } | Select-Object -First 1
        if ($custom) { Set-TBText $f6_CustomSuite $custom }
        Set-TBText $f6_Exclude  $d.constraints.knownSignalsOrDidsToExclude
        Set-TBText $f6_Skip     $d.constraints.testCasesToSkip
        Set-TBText $f6_HWPre    $d.constraints.hardwareDependenciesOrPreconditions
        Set-TBText $f6_Configs  $d.references.relatedTestConfigs
        Set-TBText $f6_Risks    $d.references.openRisksOrAssumptions
    } catch {
        $Script:StatusBar.Text      = "  Load error (FTP fields): $_"
        $Script:StatusBar.ForeColor = [System.Drawing.Color]::Orange
    }
}

function Load-Docs {
    if (-not (Test-Path $Script:Paths.Docs)) { return }
    $d = $null
    try { $d = Get-Content $Script:Paths.Docs -Raw | ConvertFrom-Json } catch { return }
    try {
        Set-TBText $f7_ModName $d.moduleName
        Set-ComboVal $f7_DocType $d.documentationType
        $srcRaw = $d.sourceFiles
        $reqRaw = $d.requirementIds
        $srcText = if ($srcRaw -is [System.Array] -and $srcRaw.Count -gt 0) {
            ($srcRaw | Where-Object { $_ -is [string] -and $_ }) -join "`n"
        } else { '' }
        $reqText = if ($reqRaw -is [System.Array] -and $reqRaw.Count -gt 0) {
            ($reqRaw | Where-Object { $_ -is [string] -and $_ }) -join "`n"
        } else { '' }
        Set-TBText $f7_SrcFiles $srcText
        Set-TBText $f7_ReqIDs  $reqText
    } catch {
        $Script:StatusBar.Text      = "  Load error (Docs fields): $_"
        $Script:StatusBar.ForeColor = [System.Drawing.Color]::Orange
    }
}

function Load-CodeReview {
    if (-not (Test-Path $Script:Paths.CodeReview)) { return }
    $d = $null
    try { $d = Get-Content $Script:Paths.CodeReview -Raw | ConvertFrom-Json } catch { return }
    try {
        $crFeatId = if ($d.featureIdentification) { [string]$d.featureIdentification.featureIdToken } else { '' }
        Set-TBText $fcr_FeatID $crFeatId
        Set-ComboVal $fcr_Mode $d.reviewScope.reviewMode
        $secs = @($d.reviewScope.focusedSections)
        $fcr_cS1.Checked  = $secs -contains '1. File and Module Structure'
        $fcr_cS2.Checked  = $secs -contains '2. Naming and Types'
        $fcr_cS3.Checked  = $secs -contains '3. Pointer and Memory Safety'
        $fcr_cS4.Checked  = $secs -contains '4. Control Flow'
        $fcr_cS5.Checked  = $secs -contains '5. Type Safety and Arithmetic'
        $fcr_cS6.Checked  = $secs -contains '6. Function Quality'
        $fcr_cS7.Checked  = $secs -contains '7. MISRA C Compliance'
        $fcr_cS8.Checked  = $secs -contains '8. Coding Style'
        $fcr_cS9.Checked  = $secs -contains '9. Functional Safety'
        $fcr_cS10.Checked = $secs -contains '10. Integration Stability'
        $fileLines = @($d.filesToReview) | ForEach-Object {
            if ($_.filePath) {
                if ($_.changeType) { "$($_.filePath) | $($_.changeType)" }
                else { $_.filePath }
            }
        }
        Set-TBText $fcr_Files      (($fileLines | Where-Object { $_ }) -join "`r`n")
        Set-TBText $fcr_Summary    $d.contextAndBackground.featureSummary
        Set-TBText $fcr_SysReqDoc  $d.contextAndBackground.relatedSystemRequirementDocument
        Set-TBText $fcr_SwReqDoc   $d.contextAndBackground.relatedSoftwareRequirementDocument
        Set-TBText $fcr_Deviations $d.contextAndBackground.knownDeviationsOrWaivers
        Set-ComboVal $fcr_Safety $d.contextAndBackground.safetyClassification
        Set-TBText $fcr_OutputName $d.outputPreferences.outputFileNameOverride
        Set-TBText $fcr_Notes      $d.outputPreferences.additionalNotes
    } catch {
        $Script:StatusBar.Text      = "  Load error (CodeReview fields): $_"
        $Script:StatusBar.ForeColor = [System.Drawing.Color]::Orange
    }
}

function Load-All {
    $Script:LoadErrors = [System.Collections.Generic.List[string]]::new()

    $currentFolder = if ($f1_Folder.SelectedItem) { $f1_Folder.SelectedItem } else { '' }
    Set-FeatureFolder $currentFolder

    try { Load-Orchestrator } catch { [void]$Script:LoadErrors.Add("Orchestrator: $($_.ToString().Split("`n")[0])") }
    try { Load-SysReq }      catch { [void]$Script:LoadErrors.Add("SysReq: $($_.ToString().Split("`n")[0])") }
    try { Load-SwReq }       catch { [void]$Script:LoadErrors.Add("SwReq: $($_.ToString().Split("`n")[0])") }
    try { Load-Coding }      catch { [void]$Script:LoadErrors.Add("Coding: $($_.ToString().Split("`n")[0])") }
    try { Load-CodeReview }  catch { [void]$Script:LoadErrors.Add("CodeReview: $($_.ToString().Split("`n")[0])") }
    try { Load-UnitTest }    catch { [void]$Script:LoadErrors.Add("UnitTest: $($_.ToString().Split("`n")[0])") }
    try { Load-FTP }         catch { [void]$Script:LoadErrors.Add("FTP: $($_.ToString().Split("`n")[0])") }
    try { Load-Docs }        catch { [void]$Script:LoadErrors.Add("Docs: $($_.ToString().Split("`n")[0])") }

    if ($f2_Name.Text -and -not $f1_FeatName.Text) { $f1_FeatName.Text = $f2_Name.Text }
    $folderLabel = if ($currentFolder) { " from '$currentFolder'" } else { '' }

    if ($Script:LoadErrors.Count -gt 0) {
        $Script:StatusBar.Text      = "  Load error: " + ($Script:LoadErrors -join '  |  ')
        $Script:StatusBar.ForeColor = [System.Drawing.Color]::Red
    } else {
        $Script:StatusBar.Text      = "  Inputs refreshed$folderLabel  -  $(Get-Date -Format 'HH:mm:ss')"
        $Script:StatusBar.ForeColor = $clrStatusInfo
    }
}

# Refresh-Inputs: reloads all tab inputs for the currently-selected folder.
# Does NOT change the folder combo — always honours the user's current selection.
function Refresh-Inputs {
    $sel = if ($f1_Folder.SelectedItem) { [string]$f1_Folder.SelectedItem } else { '' }
    if (-not $sel) {
        $Script:StatusBar.Text      = '  Select a Feature Folder first (Orchestrator tab).'
        $Script:StatusBar.ForeColor = [System.Drawing.Color]::Orange
        return
    }
    Set-FeatureFolder $sel
    $errs = [System.Collections.Generic.List[string]]::new()
    try { Load-Orchestrator } catch { [void]$errs.Add("Orchestrator: $($_.ToString().Split("`n")[0])") }
    try { Load-SysReq    } catch { [void]$errs.Add("SysReq: $($_.ToString().Split("`n")[0])") }
    try { Load-SwReq     } catch { [void]$errs.Add("SwReq: $($_.ToString().Split("`n")[0])") }
    try { Load-Coding    } catch { [void]$errs.Add("Coding: $($_.ToString().Split("`n")[0])") }
    try { Load-CodeReview} catch { [void]$errs.Add("CodeReview: $($_.ToString().Split("`n")[0])") }
    try { Load-UnitTest  } catch { [void]$errs.Add("UnitTest: $($_.ToString().Split("`n")[0])") }
    try { Load-FTP       } catch { [void]$errs.Add("FTP: $($_.ToString().Split("`n")[0])") }
    try { Load-Docs      } catch { [void]$errs.Add("Docs: $($_.ToString().Split("`n")[0])") }
    if ($errs.Count -gt 0) {
        $Script:StatusBar.Text      = "  Load error: " + ($errs -join '  |  ')
        $Script:StatusBar.ForeColor = [System.Drawing.Color]::Red
    } else {
        $Script:StatusBar.Text      = "  Inputs refreshed for '$sel'  -  $(Get-Date -Format 'HH:mm:ss')"
        $Script:StatusBar.ForeColor = $clrStatusInfo
    }
}

# ─────────────────────────────────────────────────────────────────────────────
# Main Form
# ─────────────────────────────────────────────────────────────────────────────
$form                = New-Object System.Windows.Forms.Form
$form.Text           = "SDLC Developer Input Form  -  $($Script:Repo)"
$form.Size           = [System.Drawing.Size]::new(1050, 800)
$form.MinimumSize    = [System.Drawing.Size]::new(900, 660)
$form.StartPosition  = 'CenterScreen'
$form.BackColor      = $clrFormBg
$form.Font           = [System.Drawing.Font]::new('Segoe UI', 11)
$form.Icon           = [System.Drawing.SystemIcons]::Application

# Tab control
$tabs        = New-Object System.Windows.Forms.TabControl
$tabs.Dock   = 'Fill'
$tabs.Font   = [System.Drawing.Font]::new('Segoe UI', 11, [System.Drawing.FontStyle]::Bold)
$tabs.Padding= [System.Drawing.Point]::new(14, 6)
$tabs.TabPages.AddRange(@($t1, $t2, $t3, $t4, $t_cr, $t5, $t6, $t7, $t8))

# Bottom bar
$bottomBar                  = New-Object System.Windows.Forms.Panel
$bottomBar.Dock             = 'Bottom'
$bottomBar.Height           = 62
$bottomBar.BackColor        = $clrBottomBg

# Top accent strip
$bottomAccent               = New-Object System.Windows.Forms.Panel
$bottomAccent.Dock          = 'Top'
$bottomAccent.Height        = 2
$bottomAccent.BackColor     = $clrAccentLine
$bottomBar.Controls.Add($bottomAccent)

$btnAccent  = $clrBtnPrimary
$btnFont    = [System.Drawing.Font]::new('Segoe UI', 11, [System.Drawing.FontStyle]::Bold)

$btnSaveAll = New-Object System.Windows.Forms.Button
$btnSaveAll.Text      = 'Save All  (Ctrl+S)'
$btnSaveAll.Size      = [System.Drawing.Size]::new(148, 36)
$btnSaveAll.Location  = [System.Drawing.Point]::new(10, 13)
$btnSaveAll.BackColor = $btnAccent
$btnSaveAll.ForeColor = [System.Drawing.Color]::White
$btnSaveAll.Font      = $btnFont
$btnSaveAll.FlatStyle = 'Flat'
$btnSaveAll.FlatAppearance.BorderSize  = 1
$btnSaveAll.FlatAppearance.BorderColor = $clrAccentLine
$btnSaveAll.FlatAppearance.MouseOverBackColor = [System.Drawing.Color]::FromArgb(30, 168, 255)
$btnSaveAll.Add_Click({ Save-All })

$btnRun = New-Object System.Windows.Forms.Button
$btnRun.Text      = 'Run Orchestrator'
$btnRun.Size      = [System.Drawing.Size]::new(153, 36)
$btnRun.Location  = [System.Drawing.Point]::new(166, 13)
$btnRun.BackColor = $clrBtnRun
$btnRun.ForeColor = [System.Drawing.Color]::White
$btnRun.Font      = $btnFont
$btnRun.FlatStyle = 'Flat'
$btnRun.FlatAppearance.BorderSize  = 1
$btnRun.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(0, 210, 90)
$btnRun.FlatAppearance.MouseOverBackColor = [System.Drawing.Color]::FromArgb(38, 200, 108)
$btnRun.Add_Click({
    Save-All
    if ($Script:StatusBar.ForeColor -ne [System.Drawing.Color]::Red) {
        # Copy agent invocation to clipboard
        Set-Clipboard -Value '@sdlc-orchestrator'
        # Open the orchestrator input JSON in VS Code for context
        Start-Process 'code' -ArgumentList "`"$($Script:Paths.OrchestratorJson)`"" -ErrorAction SilentlyContinue
        # Minimize form so VS Code can receive focus
        $form.WindowState = [System.Windows.Forms.FormWindowState]::Minimized
        # Wait for VS Code to come to foreground
        Start-Sleep -Milliseconds 2500
        # Open GitHub Copilot Chat (Ctrl+Alt+I)
        [System.Windows.Forms.SendKeys]::SendWait('%^i')
        Start-Sleep -Milliseconds 1500
        # Paste @sdlc-orchestrator and submit
        [System.Windows.Forms.SendKeys]::SendWait('^v')
        Start-Sleep -Milliseconds 400
        [System.Windows.Forms.SendKeys]::SendWait('{ENTER}')
        $Script:StatusBar.Text = 'Orchestrator prompt sent to Copilot Chat'
        # Restore form and switch to Pipeline Output tab
        $form.WindowState = [System.Windows.Forms.FormWindowState]::Normal
        $tabs.SelectedTab = $t8
        # Enable watcher to catch file changes written by the orchestrator
        $Script:Watcher.EnableRaisingEvents = $true
        # Do an immediate refresh so existing content is visible right away
        Refresh-OutputPanel
    }
})

$btnSaveCur = New-Object System.Windows.Forms.Button
$btnSaveCur.Text      = 'Save Current Tab'
$btnSaveCur.Size      = [System.Drawing.Size]::new(140, 36)
$btnSaveCur.Location  = [System.Drawing.Point]::new(327, 13)
$btnSaveCur.BackColor = $clrBtnMuted
$btnSaveCur.ForeColor = [System.Drawing.Color]::White
$btnSaveCur.Font      = $btnFont
$btnSaveCur.FlatStyle = 'Flat'
$btnSaveCur.FlatAppearance.BorderSize  = 0
$btnSaveCur.FlatAppearance.MouseOverBackColor = [System.Drawing.Color]::FromArgb(45, 72, 120)
$btnSaveCur.Add_Click({ Save-CurrentTab })

$btnClear = New-Object System.Windows.Forms.Button
$btnClear.Text      = 'Clear Tab'
$btnClear.Size      = [System.Drawing.Size]::new(90, 36)
$btnClear.Location  = [System.Drawing.Point]::new(475, 13)
$btnClear.BackColor = $clrBtnMuted
$btnClear.ForeColor = [System.Drawing.Color]::White
$btnClear.Font      = $btnFont
$btnClear.FlatStyle = 'Flat'
$btnClear.FlatAppearance.BorderSize  = 0
$btnClear.FlatAppearance.MouseOverBackColor = [System.Drawing.Color]::FromArgb(45, 72, 120)
$btnClear.Add_Click({
    $panel = $tabs.SelectedTab.Controls[0]
    foreach ($ctrl in $panel.Controls) {
        if ($ctrl -is [System.Windows.Forms.TextBox])  { $ctrl.Text  = '' }
        if ($ctrl -is [System.Windows.Forms.CheckBox]) { $ctrl.Checked = $false }
    }
    $Script:StatusBar.Text      = '  Current tab cleared.'
    $Script:StatusBar.ForeColor = $clrStatusFg
})

$btnRefresh = New-Object System.Windows.Forms.Button
$btnRefresh.Text      = 'Refresh Inputs'
$btnRefresh.Size      = [System.Drawing.Size]::new(122, 36)
$btnRefresh.Location  = [System.Drawing.Point]::new(573, 13)
$btnRefresh.BackColor = $clrBtnMuted
$btnRefresh.ForeColor = [System.Drawing.Color]::White
$btnRefresh.Font      = $btnFont
$btnRefresh.FlatStyle = 'Flat'
$btnRefresh.FlatAppearance.BorderSize  = 0
$btnRefresh.FlatAppearance.MouseOverBackColor = [System.Drawing.Color]::FromArgb(45, 72, 120)
$btnRefresh.Add_Click({
    Refresh-Inputs
})

$btnClose = New-Object System.Windows.Forms.Button
$btnClose.Text      = 'Close'
$btnClose.Size      = [System.Drawing.Size]::new(75, 36)
$btnClose.Location  = [System.Drawing.Point]::new(703, 13)
$btnClose.BackColor = [System.Drawing.Color]::FromArgb(100, 30, 30)
$btnClose.ForeColor = [System.Drawing.Color]::White
$btnClose.Font      = $btnFont
$btnClose.FlatStyle = 'Flat'
$btnClose.FlatAppearance.BorderSize  = 0
$btnClose.FlatAppearance.MouseOverBackColor = [System.Drawing.Color]::FromArgb(180, 40, 40)
$btnClose.Add_Click({ $form.Close() })

$Script:StatusBar = New-Object System.Windows.Forms.Label
$Script:StatusBar.Text      = '  Fill in the fields and click Save.'
$Script:StatusBar.Location  = [System.Drawing.Point]::new(790, 20)
$Script:StatusBar.Size      = [System.Drawing.Size]::new(250, 22)
$Script:StatusBar.ForeColor = $clrStatusFg
$Script:StatusBar.Font      = [System.Drawing.Font]::new('Segoe UI', 11)

$bottomBar.Controls.AddRange(@($btnSaveAll, $btnRun, $btnSaveCur, $btnClear, $btnRefresh, $btnClose, $Script:StatusBar))

$form.Controls.Add($tabs)
$form.Controls.Add($bottomBar)

# ─────────────────────────────────────────────────────────────────────────────
# Top heading banner
# ─────────────────────────────────────────────────────────────────────────────
$headerPanel                = New-Object System.Windows.Forms.Panel
$headerPanel.Dock           = 'Top'
$headerPanel.Height         = 58
$headerPanel.BackColor      = $clrHeaderBg

$lblHeading                 = New-Object System.Windows.Forms.Label
$lblHeading.Text            = 'Forge32 - AI Orchestrated Platform'
$lblHeading.Dock            = 'Fill'
$lblHeading.TextAlign       = [System.Drawing.ContentAlignment]::MiddleCenter
$lblHeading.Font            = [System.Drawing.Font]::new('Segoe UI', 17, [System.Drawing.FontStyle]::Bold)
$lblHeading.ForeColor       = $clrHeaderFg

# Bottom accent strip on header
$headerAccent               = New-Object System.Windows.Forms.Panel
$headerAccent.Dock          = 'Bottom'
$headerAccent.Height        = 3
$headerAccent.BackColor     = $clrAccentLine

$headerPanel.Controls.Add($lblHeading)
$headerPanel.Controls.Add($headerAccent)

$form.Controls.Add($headerPanel)

# Keyboard shortcut Ctrl+S = Save All
$form.KeyPreview = $true
$form.Add_KeyDown({
    if ($_.Control -and $_.KeyCode -eq 'S') {
        Save-All
        $_.SuppressKeyPress = $true
    }
})

# Populate feature folder combo, wire change event, then load all inputs on open
$form.Add_Shown({
    $uiFolder = Join-Path $Script:Repo '.github\UserInputs'
    if (Test-Path $uiFolder) {
        $folders = Get-ChildItem -LiteralPath $uiFolder -Directory | Sort-Object Name
        foreach ($fd in $folders) { [void]$f1_Folder.Items.Add($fd.Name) }
        if ($f1_Folder.Items.Count -gt 0) { $f1_Folder.SelectedIndex = 0 }
    }
    $f1_Folder.Add_SelectedIndexChanged({
        $sel = if ($f1_Folder.SelectedItem) { $f1_Folder.SelectedItem } else { '' }
        if ($sel) {
            Set-FeatureFolder $sel
            if (-not $Script:SuppressFolderReload) {
                # User manually changed folder — reload all tab inputs from the new folder's JSON files
                try { Load-Orchestrator} catch {}
                try { Load-SysReq    } catch {}
                try { Load-SwReq     } catch {}
                try { Load-Coding    } catch {}
                try { Load-CodeReview} catch {}
                try { Load-UnitTest  } catch {}
                try { Load-FTP       } catch {}
                try { Load-Docs      } catch {}
                $Script:StatusBar.Text      = "  Loaded inputs for '$sel'  -  $(Get-Date -Format 'HH:mm:ss')"
                $Script:StatusBar.ForeColor = $clrStatusInfo
            }
        }
    })
    Load-All
    Refresh-OutputPanel
})

# Stop watcher when form closes
$form.Add_FormClosing({
    $Script:Watcher.EnableRaisingEvents = $false
    $Script:Watcher.Dispose()
    Get-EventSubscriber | Where-Object { $_.SourceObject -eq $Script:Watcher } | Unregister-Event -Force
})

[void]$form.ShowDialog()
$form.Dispose()
