' WinSlim RestorePageFile 0.3.0 (restore role of WinSlim SmartPageFile, G1+ Adaptive Boot) - silent, self-contained VBScript. Maintainer: CLAUDE-OPUS55.
' ROLE "apply" (WinSlim_SmartPageFile.vbs): run with no arguments to set C:\pagefile.sys to a fixed size
'   (InitialSize = MaximumSize = P) computed by formula G1+, with every abstention guard of the VM-validated candidate,
'   and to install Adaptive Boot: one ONSTART task (SYSTEM) that runs a protected copy of this file with --boot-check.
' ROLE "restore" (WinSlim_RestorePageFile.vbs): run with no arguments to disable Adaptive Boot (policy off, task and
'   protected copies removed) and restore AutomaticManagedPagefile = False, PagingFiles = "C:\pagefile.sys 0 0".
' Neither role restarts Windows. Both need administrator rights: when started without them, a write run asks once for
' the standard UAC consent (never bypassed) and continues silently in the elevated instance. --boot-check never asks.
' Optional arguments (not needed for normal use):
'   apply role:   --dry-run | --verify BACKUP | --restore BACKUP | --plan-json INPUT | --capture-json FILE | --selftest
'                 | --boot-check [--dry-run]   [--reserve-mib N] [--context CleanInstall|OTA] [--out FILE]
'   restore role: --dry-run (preview, no writes) [--out FILE]
' Silent by design: no MsgBox, no WScript.Echo, no console. Results go to --out (if given) and to the diagnostic log in
' %ProgramData%\WinSlim\SmartPageFile\ (elevated write runs) or %TEMP%. Exit codes: 0 verified/no change needed,
' 10 persisted (restart required) or no change, 30 safe abstention, 40 busy/changed meanwhile, 50 failed and rolled
' back, 51 recovery required, 1 error. Formula: P = ceil_MiB(max(min(max(3R, 4096), 32768, V/8), D)), D = 0 | 2 | R + 257.
Option Explicit
SetLocale 1033

Const PRODUCT_ROLE = "restore"
Const MANAGED_DRIVE = "C:"
Const TOOL_VERSION = "0.3.0"
Const ADAPTIVE_POLICY = "G1+/1"
Const STATE_NAME = "adaptive-boot.state"
Const TASK_FOLDER = "\WinSlim"
Const TASK_NAME = "SmartPageFile Adaptive Boot"
Const TASK_VERSION = "WinSlim.SmartPageFile.AdaptiveBoot/1"
Const SID_TRUSTED = "|S-1-5-18|S-1-5-32-544|S-1-5-80-956008885-3418522649-1831038044-1853292631-2271478464|"
Const HKLM = &H80000002
Const MM_KEY = "SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"
Const CC_KEY = "SYSTEM\CurrentControlSet\Control\CrashControl"
Const ENV_KEY = "SYSTEM\CurrentControlSet\Control\Session Manager\Environment"
Const CRYPTO_KEY = "SOFTWARE\Microsoft\Cryptography"
Const MIB = 1048576
Const UINT32_MAX = 4294967295
Const DEFAULT_RESERVE_MIB = 16384
Dim gFso, gSh, gCim, gReg, gRegCtx, gK(63), gP2(32), gJ, gJP, gLockPath, gLockToken, gStateDir, gOutPath, gMode, gLockError
Dim TECH_MAX_MIB, gEngineSource, gLockWaitSeconds
gEngineSource = WScript.ScriptFullName: gLockWaitSeconds = 30
' Technical bound for every MiB input (COORD-0009; CHATGPT-CODEX-GPT6-0056): (2^53 - 1) / 2^20, so that the byte count
' of any accepted MiB value is exact in a Double. A representation limit, not a sizing margin or a hardware maximum.
TECH_MAX_MIB = 9007199254740991 / 1048576
gOutPath = "": gMode = "": gLockError = ""
Set gFso = CreateObject("Scripting.FileSystemObject")
Set gSh = CreateObject("WScript.Shell")
Set gCim = Nothing: Set gReg = Nothing: Set gRegCtx = Nothing
gLockPath = "": gLockToken = "": gStateDir = ""

Dim gExit: gExit = 1
On Error Resume Next
gExit = Main()
If Err.Number <> 0 Then
    Dim errMsg: errMsg = "Error " & Err.Number & ": " & Err.Description
    Err.Clear
    Dim er: Set er = NewDict()
    er("Decision") = "ERROR": er("ExitCode") = 1: er("CanApply") = False: er("Reasons") = Array(errMsg): er("Implementation") = "vbs"
    ' --out stays create-new: an existing output is never overwritten by the error JSON.
    If WriteRequestedOutput(er) <> "" Then WriteDiagnostic er, True Else WriteDiagnostic er, False
    gExit = 1
End If
ReleaseLock
On Error GoTo 0
WScript.Quit gExit

' ============================================================ main / arguments
Function Main()
    Dim args, n, i, a, mode, selected, backupPath, reserve, context, planIn, captureOut, res, elevated, flagName, bootCheck
    Set args = WScript.Arguments
    n = args.Count
    ' With no arguments the action is the role of the file (COORD-0013): fixed size, or the WinSlim restore policy.
    If PRODUCT_ROLE = "restore" Then mode = "PolicyRestore" Else mode = "Apply"
    selected = False: backupPath = "": reserve = DEFAULT_RESERVE_MIB: context = "OTA": elevated = False: bootCheck = False
    planIn = "": captureOut = ""
    i = 0
    Do While i < n
        a = args(i)
        If a = "--elevated" Then
            ' Internal marker of the single UAC relaunch: it prevents a second elevation request (no loop).
            elevated = True
        ElseIf PRODUCT_ROLE = "restore" And a <> "--dry-run" And a <> "--out" Then
            Err.Raise vbObjectError + 8, "args", "Unknown argument: " & a
        ElseIf PRODUCT_ROLE = "restore" And a = "--dry-run" Then
            If selected Then Err.Raise vbObjectError + 1, "args", "Choose exactly one operation"
            selected = True: mode = "PolicyRestorePreview"
        ElseIf a = "--boot-check" Then
            ' Internal mode of the ONSTART task (apply role only). It never asks for UAC.
            bootCheck = True
        ElseIf a = "--dry-run" Or a = "--apply" Or a = "--restore" Or a = "--verify" Or a = "--plan-json" Or a = "--capture-json" Or a = "--selftest" Or a = "--help" Then
            If selected Then Err.Raise vbObjectError + 1, "args", "Choose exactly one operation"
            selected = True
            Select Case a
                Case "--dry-run": mode = "DryRun"
                Case "--apply": mode = "Apply"
                Case "--restore": mode = "Restore"
                Case "--verify": mode = "Verify"
                Case "--plan-json": mode = "PlanJson"
                Case "--capture-json": mode = "CaptureJson"
                Case "--selftest": mode = "SelfTest"
                Case "--help": mode = "Help"
            End Select
            If mode = "Restore" Or mode = "Verify" Or mode = "PlanJson" Or mode = "CaptureJson" Then
                If i + 1 >= n Then Err.Raise vbObjectError + 2, "args", "Path argument required"
                i = i + 1
                If mode = "PlanJson" Then
                    planIn = args(i)
                ElseIf mode = "CaptureJson" Then
                    captureOut = args(i)
                Else
                    backupPath = args(i)
                End If
            End If
        ElseIf a = "--reserve-mib" Then
            If i + 1 >= n Then Err.Raise vbObjectError + 3, "args", "Reserve value required"
            i = i + 1
            If Not IsDigits(args(i)) Then Err.Raise vbObjectError + 4, "args", "Reserve must be a nonnegative integer MiB value"
            If Len(args(i)) > 10 Then Err.Raise vbObjectError + 4, "args", "Reserve must be a nonnegative integer MiB value"
            reserve = CDbl(args(i))
            If reserve > UINT32_MAX Then Err.Raise vbObjectError + 4, "args", "Reserve must be a nonnegative integer MiB value"
        ElseIf a = "--context" Then
            If i + 1 >= n Then Err.Raise vbObjectError + 5, "args", "Context required"
            i = i + 1
            context = args(i)
            If context <> "CleanInstall" And context <> "OTA" Then Err.Raise vbObjectError + 6, "args", "Context must be CleanInstall or OTA"
        ElseIf a = "--out" Then
            If i + 1 >= n Then Err.Raise vbObjectError + 7, "args", "Output path required"
            i = i + 1
            gOutPath = args(i)
        Else
            Err.Raise vbObjectError + 8, "args", "Unknown argument: " & a
        End If
        i = i + 1
    Loop
    If bootCheck Then
        If mode = "Apply" Then
            mode = "BootCheck"
        ElseIf mode = "DryRun" Then
            mode = "BootCheckPreview"
        Else
            Err.Raise vbObjectError + 11, "args", "--boot-check can only be combined with --dry-run"
        End If
    End If

    gMode = mode
    ' Explicit data exports are create-new (as the .cmd): an input, script or backup is never overwritten.
    If gOutPath <> "" Then
        If gFso.FileExists(gOutPath) Or gFso.FolderExists(gOutPath) Then Err.Raise vbObjectError + 9, "args", "Data output already exists; choose a new filename"
    End If
    If captureOut <> "" Then
        If gFso.FileExists(captureOut) Or gFso.FolderExists(captureOut) Then Err.Raise vbObjectError + 9, "args", "Data output already exists; choose a new filename"
    End If
    ' Write runs need administrator rights. Without them, ask once for the standard UAC consent (never a bypass) and
    ' stop here: this process writes no --out (the elevated instance owns it) and only a %TEMP% diagnostic.
    If (mode = "Apply" Or mode = "Restore" Or mode = "PolicyRestore") And Not elevated Then
        If Not IsAdmin() Then
            If mode = "Apply" Then flagName = "Applied" Else flagName = "Restored"
            Set res = RequestElevation(flagName)
            res("Implementation") = "vbs"
            WriteDiagnostic res, True
            Main = res("ExitCode"): Exit Function
        End If
    End If
    Select Case mode
        Case "Help"
            Set res = NewDict()
            res("Decision") = "HELP": res("ExitCode") = 0
            res("Usage") = "wscript //B WinSlim_SmartPageFile.vbs [no arguments = apply and install Adaptive Boot | --dry-run | --verify BACKUP | --restore BACKUP | --plan-json INPUT | --capture-json OUT | --selftest | --boot-check [--dry-run]] [--reserve-mib N] [--context CleanInstall|OTA] [--out FILE]"
        Case "BootCheck"
            Set res = InvokeBootCheck(False)
        Case "BootCheckPreview"
            Set res = InvokeBootCheck(True)
        Case "PolicyRestore"
            Set res = InvokePolicyRestore(False)
        Case "PolicyRestorePreview"
            Set res = InvokePolicyRestore(True)
        Case "SelfTest"
            Set res = SelfTest()
        Case "PlanJson"
            Set res = GetPlan(ReadJsonFile(planIn))
        Case "CaptureJson"
            Dim snapC: Set snapC = ReadSnapshot(reserve, context)
            WriteTextFile captureOut, ToJson(snapC("Input")), False
            Set res = NewDict()
            res("Mode") = "CaptureJson": res("Decision") = snapC("Plan")("Decision"): res("ExitCode") = snapC("Plan")("ExitCode")
            res("PCalculadoMiB") = snapC("Plan")("PCalculadoMiB"): res("CanApply") = False
        Case "DryRun"
            Dim snapD: Set snapD = ReadSnapshot(reserve, context)
            Set res = NewDict()
            res("Mode") = "DryRun": res("Decision") = snapD("Plan")("Decision"): res("ExitCode") = snapD("Plan")("ExitCode")
            res("PCalculadoMiB") = snapD("Plan")("PCalculadoMiB"): res("CanApply") = False: res("Applied") = False
            res("ReservePolicy") = "Candidate product default 16384 MiB; --reserve-mib overrides; final product approval pending"
            Set res("Snapshot") = snapD
        Case "Apply"
            Set res = InvokeApply(reserve, context, "Install", Nothing)
        Case "Restore"
            Set res = InvokeRestore(backupPath)
        Case "Verify"
            Set res = InvokeVerify(backupPath)
    End Select
    res("Implementation") = "vbs"
    ' A requested --out that cannot be written is an error (exit 1), never a silent success (CHATGPT-CODEX-GPT6-0039).
    ' The underlying result (e.g. a configuration already persisted by --apply) is kept in the diagnostic file,
    ' together with the backup and journal, so the distinction is not lost.
    Dim outErr: outErr = WriteRequestedOutput(res)
    If outErr <> "" Then
        Dim oe: Set oe = NewDict()
        oe("Decision") = "ERROR": oe("ExitCode") = 1: oe("CanApply") = False
        oe("Reasons") = Array("Requested --out could not be written: " & outErr)
        Set oe("UnderlyingResult") = res: oe("Implementation") = "vbs"
        WriteDiagnostic oe, True
        Main = 1: Exit Function
    End If
    WriteDiagnostic res, False
    Main = res("ExitCode")
End Function

Function WriteRequestedOutput(res)
    ' Returns "" on success (or when no --out was requested), otherwise the error text. Create-new only.
    WriteRequestedOutput = ""
    If gOutPath = "" Then Exit Function
    On Error Resume Next
    WriteTextFile gOutPath, ToJson(res), False
    If Err.Number <> 0 Then WriteRequestedOutput = "Error " & Err.Number & ": " & Err.Description: Err.Clear
    On Error GoTo 0
End Function

Sub WriteDiagnostic(res, force)
    ' Best-effort silent diagnostics (same policy as the .cmd Get-SpfDiagnosticDirectory, CHATGPT-CODEX-GPT6-0035/0036):
    '   elevated --apply/--restore -> %ProgramData%\WinSlim\SmartPageFile\ (persistent, exact DACL);
    '   anything else -> %TEMP%. Pure test modes (--plan-json, --selftest, --help) write none unless forced.
    ' A successful --out replaces the %TEMP% diagnostic for non-elevated runs; force=True when --out failed.
    Dim json, dir, prefix
    json = ToJson(res)
    On Error Resume Next
    If Not force And (gMode = "PlanJson" Or gMode = "SelfTest" Or gMode = "Help") Then Exit Sub
    ' 0.3.0 boot check: silent and without repetitive files. Only a run that attempted a pagefile transaction (whose
    ' backup and journal exist anyway) keeps a diagnostic; the exit code is the task's Last Run Result.
    If Not force And gMode = "BootCheck" And Not res.Exists("Transaction") Then Exit Sub
    dir = ""
    If (gMode = "Apply" Or gMode = "Restore" Or gMode = "PolicyRestore" Or gMode = "BootCheck") And IsAdmin() Then
        dir = NewStateDirectory()
        If Err.Number <> 0 Then dir = "": Err.Clear
    End If
    If dir = "" And (gOutPath = "" Or force) Then dir = gSh.ExpandEnvironmentStrings("%TEMP%")
    If PRODUCT_ROLE = "restore" Then prefix = "\WinSlim_RestorePageFile-vbs-" Else prefix = "\WinSlim_SmartPageFile-vbs-"
    If dir <> "" Then WriteTextFile dir & prefix & NewRunId() & ".json", json, False
    Err.Clear
End Sub

Function RequestElevation(flagName)
    ' Standard UAC consent through ShellExecute "runas" (no bypass): relaunch this same file once, hidden, with the same
    ' arguments plus the internal marker --elevated. This non-elevated process cannot wait for the elevated one, so it
    ' reports ELEVATION_REQUESTED (30: no change made by this process); the elevated run records its own result.
    Dim params, k, sa
    params = "//B //NoLogo " & QuoteArg(WScript.ScriptFullName) & " --elevated"
    For k = 0 To WScript.Arguments.Count - 1
        params = params & " " & QuoteArg(WScript.Arguments(k))
    Next
    On Error Resume Next
    Set sa = CreateObject("Shell.Application")
    If Err.Number = 0 Then sa.ShellExecute gSh.ExpandEnvironmentStrings("%SystemRoot%") & "\System32\wscript.exe", params, "", "runas", 0
    If Err.Number <> 0 Then
        Err.Clear
        On Error GoTo 0
        Set RequestElevation = SimpleResult("NO_CHANGE_ADMIN_REQUIRED", 30, flagName, False, Array("Administrator rights are required and the UAC consent could not be requested"))
        Exit Function
    End If
    On Error GoTo 0
    Set RequestElevation = SimpleResult("ELEVATION_REQUESTED", 30, flagName, False, Array("Standard UAC consent requested; the elevated instance records its own result in %ProgramData%\WinSlim\SmartPageFile"))
End Function

Function QuoteArg(s)
    ' Quotes one argument for the relaunch command line; trailing backslashes are doubled so the closing quote survives.
    Dim t, k
    If InStr(s, """") > 0 Then Err.Raise vbObjectError + 10, "args", "Quotes are not allowed inside arguments"
    t = s: k = Len(s)
    Do While k > 0
        If Mid(s, k, 1) <> "\" Then Exit Do
        t = t & "\": k = k - 1
    Loop
    QuoteArg = """" & t & """"
End Function

Function IsDigits(s)
    Dim k
    IsDigits = (Len(s) > 0)
    For k = 1 To Len(s)
        If Mid(s, k, 1) < "0" Or Mid(s, k, 1) > "9" Then IsDigits = False
    Next
End Function

' ============================================================ pure plan (port of Get-SpfPlan)
Function GetPlan(inp)
    Dim r, errs, key, v, context, topology, dump, ram, vol, allocated, free, reserve, dumpMiB, autoReference, cap, p, increment, reason, terms, initial, maximum
    Set r = NewDict()
    r("Schema") = "winslim.smartpagefile.plan.v1": r("ToolVersion") = TOOL_VERSION: r("SizingPolicy") = "G1+": r("Decision") = Null: r("ExitCode") = 1
    r("PCalculadoMiB") = Null: r("CanApply") = False: r("Reasons") = Array(): r("Terms") = Null
    Set errs = NewList()
    For Each key In Array("RamMiB", "VolumeTotalMiB", "CommitLimitMiB")
        v = GetVal(inp, key)
        If Not IsNum(v) Then
            ListAdd errs, key & " must be a finite positive number"
        ElseIf CDbl(v) <= 0 Then
            ListAdd errs, key & " must be a finite positive number"
        ElseIf CDbl(v) > TECH_MAX_MIB Then
            ListAdd errs, key & ": numeric input out of technical range"
        End If
    Next
    For Each key In Array("DiskFreeMiB", "DiskReserveMiB", "AllocatedMiB")
        v = GetVal(inp, key)
        If Not IsNum(v) Then
            ListAdd errs, key & " must be a finite nonnegative number"
        ElseIf CDbl(v) < 0 Then
            ListAdd errs, key & " must be a finite nonnegative number"
        ElseIf CDbl(v) > TECH_MAX_MIB Then
            ListAdd errs, key & ": numeric input out of technical range"
        End If
    Next
    For Each key In Array("Is64Bit", "TempPageFile", "DedicatedDumpVerified", "PagefileOnSystemVolume")
        If VarType(GetVal(inp, key)) <> vbBoolean Then ListAdd errs, key & " must be a boolean"
    Next
    context = GetVal(inp, "InstallationContext")
    If VarType(context) <> vbString Then
        ListAdd errs, "InstallationContext must be CleanInstall or OTA"
    ElseIf context <> "CleanInstall" And context <> "OTA" Then
        ListAdd errs, "InstallationContext must be CleanInstall or OTA"
    End If
    topology = GetVal(inp, "Topology")
    If VarType(topology) <> vbString Then ListAdd errs, "Topology must be known text"
    dump = GetVal(inp, "DumpSetting")
    If Not IsKnownDump(dump) Then
        ListAdd errs, "DumpSetting must be known: 0,1,2,3,7"
    ElseIf CDbl(dump) = 1 Then
        If VarType(GetVal(inp, "FilterPages")) <> vbBoolean Then ListAdd errs, "FilterPages must be a boolean for dump type 1"
    End If
    For Each key In Array("CurrentInitialMiB", "CurrentMaximumMiB")
        v = GetVal(inp, key)
        If Not IsNull(v) Then
            If Not IsNum(v) Then
                ListAdd errs, key & " must be an integer or null"
            ElseIf CDbl(v) <> Int(CDbl(v)) Then
                ListAdd errs, key & " must be an integer or null"
            ElseIf CDbl(v) < 0 Then
                ListAdd errs, key & " must be an integer or null"
            ElseIf CDbl(v) > UINT32_MAX Then
                ListAdd errs, key & ": numeric input out of technical range"
            End If
        End If
    Next
    If errs.Count > 0 Then
        r("Decision") = "ERROR_INPUT": r("Reasons") = errs.Items
        Set GetPlan = r: Exit Function
    End If
    ram = CDbl(inp("RamMiB")): vol = CDbl(inp("VolumeTotalMiB"))
    allocated = CDbl(inp("AllocatedMiB")): free = CDbl(inp("DiskFreeMiB")): reserve = CDbl(inp("DiskReserveMiB"))
    ' Coherence (COORD-0009; GEMINI-G4PRO-0022, CLAUDE-OPUS55-0048): the active size only occupies the measured volume when
    ' the pagefile lives on it. With a pagefile on another volume, A belongs to that volume and is not compared with V/F.
    Dim incoherent
    incoherent = (free > vol) Or (allocated > CDbl(inp("CommitLimitMiB")))
    If inp("PagefileOnSystemVolume") Then incoherent = incoherent Or (allocated > vol) Or (free + allocated > vol)
    If incoherent Then
        r("Decision") = "ERROR_INPUT": r("Reasons") = Array("Inconsistent volume, allocated size or commit limit")
        Set GetPlan = r: Exit Function
    End If
    dump = CDbl(dump)
    If inp("DedicatedDumpVerified") Or dump = 0 Then
        dumpMiB = 0
    ElseIf dump = 3 Then
        dumpMiB = 2
    Else
        dumpMiB = ram + 257
    End If
    autoReference = MinD(MaxD(3 * ram, 4096), vol / 8)
    cap = MinD(autoReference, 32768)
    p = CeilD(MaxD(cap, dumpMiB))
    r("PCalculadoMiB") = p
    increment = MaxD(0, p - allocated)
    Set terms = NewDict()
    terms("AutoReferenceMiB") = autoReference: terms("SizingReferenceMiB") = cap: terms("SizingPolicy") = "G1+": terms("ReferenceCapMiB") = 32768: terms("DumpBackingMiB") = dumpMiB: terms("IncrementMiB") = increment
    terms("FreeAfterIncrementMiB") = free - increment: terms("ReserveMiB") = reserve
    terms("DumpBoundEvidence") = "Complete documented; kernel/automatic/active conservative superset inference, VM verification pending"
    terms("HistoryUsed") = False
    Set r("Terms") = terms
    reason = ""
    If Not inp("Is64Bit") Then
        reason = "UNSUPPORTED_PLATFORM"
    ElseIf Not inp("PagefileOnSystemVolume") Then
        reason = "UNSUPPORTED_VOLUME"
    ElseIf inp("TempPageFile") Then
        reason = "TEMPORARY_PAGEFILE"
    ElseIf topology <> "GLOBAL_AUTO" And topology <> "VOLUME_AUTO" And topology <> "CUSTOM_FIXED" And topology <> "CUSTOM_EXPANDABLE" Then
        reason = "UNSUPPORTED_TOPOLOGY"
    ElseIf p <= 0 Or p > UINT32_MAX Then
        reason = "SIZE_OUT_OF_RANGE"
    End If
    If reason <> "" Then
        r("Decision") = "NO_CHANGE_" & reason: r("ExitCode") = 30: r("Reasons") = Array(reason)
        Set GetPlan = r: Exit Function
    End If
    initial = GetVal(inp, "CurrentInitialMiB"): maximum = GetVal(inp, "CurrentMaximumMiB")
    If Left(topology, 7) = "CUSTOM_" Then
        Dim badCustom: badCustom = False
        If IsNull(initial) Or IsNull(maximum) Then
            badCustom = True
        ElseIf CDbl(initial) <= 0 Or CDbl(initial) > CDbl(maximum) Then
            badCustom = True
        End If
        If badCustom Then
            r("Decision") = "ERROR_INPUT": r("Reasons") = Array("Invalid custom initial/maximum")
            Set GetPlan = r: Exit Function
        End If
        If topology = "CUSTOM_FIXED" And CDbl(initial) <> CDbl(maximum) Then
            r("Decision") = "ERROR_INPUT": r("Reasons") = Array("Fixed topology contradicts initial/maximum")
            Set GetPlan = r: Exit Function
        End If
        If CDbl(initial) = p And CDbl(maximum) = p Then
            r("Decision") = "NO_CHANGE_ALREADY_CONFIGURED": r("ExitCode") = 10
            r("Reasons") = Array("Persisted sizes already match; active state must be verified separately")
            Set GetPlan = r: Exit Function
        End If
        If CDbl(maximum) > p Then
            r("Decision") = "NO_CHANGE_PRESERVE_CUSTOM_MAXIMUM": r("ExitCode") = 10
            r("Reasons") = Array("Existing custom maximum is greater than target")
            Set GetPlan = r: Exit Function
        End If
    End If
    If allocated > p Then
        r("Decision") = "NO_CHANGE_PRESERVE_ACTIVE_CAPACITY": r("ExitCode") = 10: r("Reasons") = Array("Active allocation exceeds target")
        Set GetPlan = r: Exit Function
    End If
    If increment > free - reserve Then
        r("Decision") = "NO_CHANGE_INSUFFICIENT_DISK": r("ExitCode") = 30
        If dumpMiB > vol Then
            r("Reasons") = Array("Full increment does not fit with reserve; target is not truncated", "DUMP_EXCEEDS_VOLUME: freeing space cannot satisfy the dump backing")
        Else
            r("Reasons") = Array("Full increment does not fit with reserve; target is not truncated")
        End If
        Set GetPlan = r: Exit Function
    End If
    r("Decision") = "PLAN_FIXED": r("ExitCode") = 0: r("Reasons") = Array("Candidate fixed size; calculation does not authorize a write")
    Set GetPlan = r
End Function

Function IsKnownDump(v)
    IsKnownDump = False
    If Not IsNum(v) Then Exit Function
    If CDbl(v) <> Int(CDbl(v)) Then Exit Function
    Select Case CDbl(v)
        Case 0, 1, 2, 3, 7: IsKnownDump = True
    End Select
End Function

Function IsNum(v)
    Select Case VarType(v)
        Case vbInteger, vbLong, vbSingle, vbDouble, vbCurrency, vbDecimal, vbByte: IsNum = True
        Case Else: IsNum = False
    End Select
End Function

Function StrNe(a, b)
    ' Strict inequality for security checks: a missing (Null/Empty) or non-text value never compares equal.
    ' (In VBScript, Null <> "x" yields Null and If Null is False, which would silently pass a check.)
    If VarType(a) <> vbString Or VarType(b) <> vbString Then StrNe = True Else StrNe = (a <> b)
End Function

Function GetVal(d, key)
    If d.Exists(key) Then
        If IsObject(d(key)) Then GetVal = Null Else GetVal = d(key)
    Else
        GetVal = Null
    End If
End Function

Function MaxD(a, b)
    If a > b Then MaxD = a Else MaxD = b
End Function
Function MinD(a, b)
    If a < b Then MinD = a Else MinD = b
End Function
Function CeilD(x)
    CeilD = -Int(-x)
End Function

' ============================================================ PagingFiles parsing (port of ConvertFrom-SpfPagingSpec)
Function ParseSpec(values)
    ' Returns a list of dictionaries {Mode, Path, Initial, Maximum}; raises on invalid entries.
    Dim lst, raw, re, m, path, iv, mv, d, mode, pathRe
    Set lst = NewList()
    Set re = New RegExp: re.Pattern = "^(.+?)\s+(\d+)\s+(\d+)$": re.IgnoreCase = False
    Set pathRe = New RegExp: pathRe.Pattern = "^[a-zA-Z]:\\[^:*?""<>|]+$"
    For Each raw In values
        If LCase(raw) = "?:\pagefile.sys" Then ' case-insensitive, as the .cmd (-ieq)
            Set d = NewDict(): d("Mode") = "GLOBAL_AUTO": d("Path") = Null: d("Initial") = Null: d("Maximum") = Null
            ListAddObj lst, d
        Else
            If Not re.Test(raw) Then Err.Raise vbObjectError + 20, "spec", "Unparseable PagingFiles value"
            Set m = re.Execute(raw)(0)
            path = TrimQuotes(m.SubMatches(0))
            If Not pathRe.Test(path) Then Err.Raise vbObjectError + 21, "spec", "Unsupported pagefile path"
            If Len(m.SubMatches(1)) > 15 Or Len(m.SubMatches(2)) > 15 Then Err.Raise vbObjectError + 22, "spec", "Invalid PagingFiles sizes"
            iv = CDbl(m.SubMatches(1)): mv = CDbl(m.SubMatches(2))
            If iv > UINT32_MAX Or mv > UINT32_MAX Or iv > mv Or (iv = 0 And mv <> 0) Then Err.Raise vbObjectError + 22, "spec", "Invalid PagingFiles sizes"
            If iv = 0 And mv = 0 Then
                mode = "VOLUME_AUTO"
            ElseIf iv = mv Then
                mode = "CUSTOM_FIXED"
            Else
                mode = "CUSTOM_EXPANDABLE"
            End If
            Set d = NewDict(): d("Mode") = mode: d("Path") = path: d("Initial") = iv: d("Maximum") = mv
            ListAddObj lst, d
        End If
    Next
    Set ParseSpec = lst
End Function

Function TrimQuotes(s)
    Dim t: t = s
    Do While Len(t) > 0 And Left(t, 1) = """": t = Mid(t, 2): Loop
    Do While Len(t) > 0 And Right(t, 1) = """": t = Left(t, Len(t) - 1): Loop
    TrimQuotes = t
End Function

Function PagingSpecFromConfig(paging, issues, ByRef specErr)
    ' PagingFiles must be REG_MULTI_SZ. Any other kind is recorded as an issue, so the capture fails closed
    ' (NO_CHANGE_CAPTURE_UNSAFE) as in the .cmd. A non-text value (REG_BINARY, REG_QWORD, ...) reads as Null and is never
    ' passed to CStr (DEEPSEEK-V41FLASH-0001: CStr(Null) raised error 94 and ended the run with exit 1).
    Dim isText: isText = False
    If paging("Present") Then isText = (VarType(paging("Value")) = vbString)
    If Not paging("Present") Then
        ListAdd issues, "PagingFiles missing or not REG_MULTI_SZ"
    ElseIf paging("Kind") <> "MultiString" Then
        ListAdd issues, "PagingFiles missing or not REG_MULTI_SZ"
    End If
    If paging("Kind") = "MultiString" Then
        Set PagingSpecFromConfig = TryParseSpec(paging("Value"), specErr)
    ElseIf isText Then
        Set PagingSpecFromConfig = TryParseSpec(Array(paging("Value")), specErr)
    Else
        Set PagingSpecFromConfig = TryParseSpec(Array(), specErr)
    End If
End Function

Function TryParseSpec(values, ByRef errText)
    ' Wrapper with local error handling (VBScript has no try/catch).
    On Error Resume Next
    Dim lst
    errText = ""
    Set lst = ParseSpec(values)
    If Err.Number <> 0 Then
        errText = Err.Description: Err.Clear
        Set lst = NewList()
    End If
    On Error GoTo 0
    Set TryParseSpec = lst
End Function

' ============================================================ Windows capture (port of Read-SpfSnapshot)
Function Cim()
    If gCim Is Nothing Then Set gCim = GetObject("winmgmts:{impersonationLevel=impersonate}!\\.\root\cimv2")
    Set Cim = gCim
End Function

Function CimAll(cls, where)
    Dim q, col, o, lst
    q = "SELECT * FROM " & cls
    If where <> "" Then q = q & " WHERE " & where
    Set col = Cim().ExecQuery(q, "WQL", 48)
    Set lst = NewList()
    For Each o In col
        ListAddObj lst, o
    Next
    Set CimAll = lst
End Function

Function CimFirst(cls)
    Dim lst: Set lst = CimAll(cls, "")
    If lst.Count < 1 Then Err.Raise vbObjectError + 30, "cim", "Missing " & cls
    Set CimFirst = lst.Item(0)
End Function

Function RegProv()
    If gReg Is Nothing Then
        Dim loc, svc
        Set gRegCtx = CreateObject("WbemScripting.SWbemNamedValueSet")
        gRegCtx.Add "__ProviderArchitecture", 64
        gRegCtx.Add "__RequiredArchitecture", True
        Set loc = CreateObject("WbemScripting.SWbemLocator")
        Set svc = loc.ConnectServer(".", "root\default", "", "", "", "", 0, gRegCtx)
        Set gReg = svc.Get("StdRegProv")
    End If
    Set RegProv = gReg
End Function

Function RegCall(methodName, names, values)
    Dim inP, k
    Set inP = RegProv().Methods_(methodName).InParameters.SpawnInstance_()
    For k = 0 To UBound(names)
        inP.Properties_.Item(names(k)).Value = values(k)
    Next
    Set RegCall = RegProv().ExecMethod_(methodName, inP, 0, gRegCtx)
End Function

Function RegRead(key, name)
    ' Returns {Present, Kind, Value}. Kind names follow .NET RegistryValueKind (as in the PowerShell candidate).
    Dim res, outE, k, t, outV, d, found
    Set d = NewDict(): d("Present") = False: d("Kind") = Null: d("Value") = Null
    Set outE = RegCall("EnumValues", Array("hDefKey", "sSubKeyName"), Array(HKLM, key))
    If outE.ReturnValue <> 0 Then Err.Raise vbObjectError + 31, "reg", "Missing registry key: " & key
    found = -1
    If Not IsNull(outE.sNames) Then
        For k = 0 To UBound(outE.sNames)
            If LCase(outE.sNames(k)) = LCase(name) Then found = k
        Next
    End If
    If found < 0 Then Set RegRead = d: Exit Function
    t = outE.Types(found)
    d("Present") = True
    ' Every read must return 0 before its value is used (CHATGPT-CODEX-GPT6-0038): a failed or denied read raises and
    ' blocks; it is never turned into "absent" or into an empty list (which rollback treats as a known state).
    ' Distinct outcomes: absent (confirmed by enumeration), empty multi-string read correctly, failed read (error).
    Select Case t
        Case 1
            d("Kind") = "String"
            Set outV = RegGet("GetStringValue", key, name)
            If IsNull(outV.sValue) Then Err.Raise vbObjectError + 35, "reg", "Registry value unreadable: " & key & "\" & name
            d("Value") = outV.sValue
        Case 2
            d("Kind") = "ExpandString"
            Set outV = RegGet("GetExpandedStringValue", key, name)
            If IsNull(outV.sValue) Then Err.Raise vbObjectError + 35, "reg", "Registry value unreadable: " & key & "\" & name
            d("Value") = outV.sValue
        Case 4
            d("Kind") = "DWord"
            Set outV = RegGet("GetDWORDValue", key, name)
            If IsNull(outV.uValue) Then Err.Raise vbObjectError + 35, "reg", "Registry value unreadable: " & key & "\" & name
            d("Value") = CDbl(outV.uValue)
        Case 7
            d("Kind") = "MultiString"
            Set outV = RegGet("GetMultiStringValue", key, name)
            If IsNull(outV.sValue) Then d("Value") = Array() Else d("Value") = ToPlainArray(outV.sValue)
        Case Else
            d("Kind") = "Other" & t
    End Select
    Set RegRead = d
End Function

Function RegGet(methodName, key, name)
    Dim o
    Set o = RegCall(methodName, Array("hDefKey", "sSubKeyName", "sValueName"), Array(HKLM, key, name))
    If IsNull(o.ReturnValue) Then Err.Raise vbObjectError + 36, "reg", "Registry read failed: " & methodName & " " & key & "\" & name & " (no return value)"
    If o.ReturnValue <> 0 Then Err.Raise vbObjectError + 36, "reg", "Registry read failed: " & methodName & " " & key & "\" & name & " (" & o.ReturnValue & ")"
    Set RegGet = o
End Function

Function ToPlainArray(a)
    Dim r(), k
    If UBound(a) < 0 Then ToPlainArray = Array(): Exit Function
    ReDim r(UBound(a))
    For k = 0 To UBound(a): r(k) = CStr(a(k)): Next
    ToPlainArray = r
End Function

Function GetConfig()
    Dim cs, d, auto
    Set cs = CimFirst("Win32_ComputerSystem")
    auto = cs.AutomaticManagedPagefile
    If VarType(auto) <> vbBoolean Then Err.Raise vbObjectError + 32, "cim", "Global pagefile management is unknown"
    Set d = NewDict()
    d("Auto") = auto
    Set d("Paging") = RegRead(MM_KEY, "PagingFiles")
    Set GetConfig = d
End Function

Function ConfigCanon(c)
    ' Canonical text of a configuration (digest input), like Get-SpfConfigDigest.
    Dim d: Set d = NewDict()
    d("Auto") = c("Auto"): d("Present") = c("Paging")("Present"): d("Kind") = c("Paging")("Kind")
    If c("Paging")("Present") Then d("Value") = c("Paging")("Value") Else d("Value") = Array()
    ConfigCanon = ToJson(d)
End Function

Function ReadNative()
    ' Port of Read-SpfMemory (consolidated .cmd): built-in CIM only.
    ' RAM = Win32_OperatingSystem.TotalVisibleMemorySize * 1024; limit/commit = Win32_PerfRawData_PerfOS_Memory.
    Dim os, perf, d, ram, limit, commit
    Set os = CimFirst("Win32_OperatingSystem")
    Set perf = CimFirst("Win32_PerfRawData_PerfOS_Memory")
    If IsNull(os.TotalVisibleMemorySize) Or IsNull(perf.CommitLimit) Or IsNull(perf.CommittedBytes) Then Err.Raise vbObjectError + 33, "mem", "Essential memory metrics unavailable"
    ram = CDbl(os.TotalVisibleMemorySize) * 1024
    limit = CDbl(perf.CommitLimit): commit = CDbl(perf.CommittedBytes)
    If ram <= 0 Or limit <= 0 Or commit < 0 Or commit > limit Then Err.Raise vbObjectError + 34, "mem", "Inconsistent current memory metrics"
    Set d = NewDict()
    d("CommitBytes") = commit: d("LimitBytes") = limit: d("RamBytes") = ram
    Set ReadNative = d
End Function

Function ReadSnapshot(reserveMiB, context)
    Dim before, os, systemDrive, vols, vol, config, files, settings, issues, specErr, spec, topology, name, allocated, temp, initial, maximum
    Dim f, s, setting, dump, filter, dedicated, dumpFile, after, onSystem, inp, plan, dumpOutput, identity, snap, arch, sdRe
    Set before = ReadNative()
    Set os = CimFirst("Win32_OperatingSystem")
    systemDrive = CStr(os.SystemDrive)
    Set sdRe = New RegExp: sdRe.Pattern = "^[A-Za-z]:$"
    If Not sdRe.Test(systemDrive) Then Err.Raise vbObjectError + 40, "snap", "Invalid system drive"
    Set vols = CimAll("Win32_Volume", "DriveLetter='" & systemDrive & "'")
    If vols.Count <> 1 Then Err.Raise vbObjectError + 41, "snap", "System volume is not uniquely identified"
    Set vol = vols.Item(0)
    If IsNull(vol.Capacity) Or IsNull(vol.FreeSpace) Then Err.Raise vbObjectError + 42, "snap", "Volume capacity/free space unknown"
    Set config = GetConfig()
    Set files = CimAll("Win32_PageFileUsage", "")
    Set settings = CimAll("Win32_PageFileSetting", "")
    Set issues = NewList()
    Set spec = PagingSpecFromConfig(config("Paging"), issues, specErr)
    If specErr <> "" Then ListAdd issues, specErr
    topology = "UNKNOWN": name = systemDrive & "\pagefile.sys": allocated = 0: temp = False: initial = Null: maximum = Null
    For Each f In files.Items
        If VarType(f.TempPageFile) <> vbBoolean Then Err.Raise vbObjectError + 43, "snap", "Unknown temporary-pagefile state"
        If f.TempPageFile Then temp = True
    Next
    If files.Count > 1 Or spec.Count > 1 Then
        topology = "MULTIPLE"
    ElseIf files.Count = 0 Then
        topology = "NONE"
    ElseIf spec.Count = 1 Then
        Set f = files.Item(0): name = CStr(f.Name)
        If IsNull(f.AllocatedBaseSize) Then Err.Raise vbObjectError + 44, "snap", "Active pagefile size unknown"
        allocated = CDbl(f.AllocatedBaseSize)
        Set s = spec.Item(0)
        If s("Mode") = "GLOBAL_AUTO" Then
            If config("Auto") Then topology = "GLOBAL_AUTO" Else ListAdd issues, "Global management contradicts PagingFiles"
        ElseIf config("Auto") Then
            ListAdd issues, "Global management contradicts explicit PagingFiles"
        ElseIf LCase(name) <> LCase(s("Path")) Then
            ListAdd issues, "Persisted and active pagefile paths differ"
        Else
            topology = s("Mode"): initial = s("Initial"): maximum = s("Maximum")
        End If
        For Each setting In settings.Items
            If Not IsNull(setting.Name) Then
                If CStr(setting.Name) <> "" And LCase(CStr(setting.Name)) = LCase(name) And s("Mode") <> "GLOBAL_AUTO" Then
                    ' Unknown (null) CIM sizes are rejected explicitly (CHATGPT-CODEX-GPT6-0036).
                    If IsNull(initial) Or IsNull(maximum) Or IsNull(setting.InitialSize) Or IsNull(setting.MaximumSize) Then
                        ListAdd issues, "CIM and registry settings disagree or are unknown"
                    ElseIf CDbl(setting.InitialSize) <> initial Or CDbl(setting.MaximumSize) <> maximum Then
                        ListAdd issues, "CIM and registry settings disagree or are unknown"
                    End If
                End If
            End If
        Next
    End If
    Dim tempReg: Set tempReg = RegRead(MM_KEY, "TempPageFile")
    If tempReg("Present") Then
        If tempReg("Kind") <> "DWord" Then
            ListAdd issues, "Invalid temporary-pagefile registry state"
        ElseIf CDbl(tempReg("Value")) <> 0 And CDbl(tempReg("Value")) <> 1 Then
            ListAdd issues, "Invalid temporary-pagefile registry state"
        ElseIf CDbl(tempReg("Value")) = 1 Then
            temp = True
        End If
    End If
    Set dump = RegRead(CC_KEY, "CrashDumpEnabled")
    Set filter = RegRead(CC_KEY, "FilterPages")
    Set dedicated = RegRead(CC_KEY, "DedicatedDumpFile")
    Set dumpFile = RegRead(CC_KEY, "DumpFile")
    If dump("Present") And dump("Kind") <> "DWord" Then ListAdd issues, "Invalid dump setting registry type"
    If filter("Present") And filter("Kind") <> "DWord" Then ListAdd issues, "Invalid FilterPages registry type"
    If dedicated("Present") Then
        If Trim(CStr(dedicated("Value") & "")) <> "" Then ListAdd issues, "DedicatedDumpFile configured: unsupported in v0.1; not changed"
    End If
    If CStr(vol.FileSystem & "") <> "NTFS" Then ListAdd issues, "Unsupported system-volume filesystem"
    Set after = ReadNative()
    If before("RamBytes") <> after("RamBytes") Or before("LimitBytes") <> after("LimitBytes") Then ListAdd issues, "RAM/commit limit changed during capture; retry later"
    If CLng(os.ProductType) <> 1 Or Left(CStr(os.Version), 3) <> "10." Then ListAdd issues, "Only Windows 10/11 client x64 is supported"
    Dim onRe: Set onRe = New RegExp: onRe.IgnoreCase = True: onRe.Pattern = "^" & systemDrive & "\\"
    onSystem = onRe.Test(name)
    Set arch = RegRead(ENV_KEY, "PROCESSOR_ARCHITECTURE")
    Set inp = NewDict()
    inp("InstallationContext") = context
    inp("Is64Bit") = (arch("Present") And UCase(CStr(arch("Value") & "")) = "AMD64")
    inp("RamMiB") = CeilD(after("RamBytes") / MIB)
    inp("VolumeTotalMiB") = CDbl(vol.Capacity) / MIB
    inp("DiskFreeMiB") = CDbl(vol.FreeSpace) / MIB
    inp("DiskReserveMiB") = CDbl(reserveMiB)
    inp("Topology") = topology
    inp("TempPageFile") = temp
    inp("CurrentInitialMiB") = initial
    inp("CurrentMaximumMiB") = maximum
    inp("AllocatedMiB") = CDbl(allocated)
    inp("CommitLimitMiB") = after("LimitBytes") / MIB
    If dump("Present") Then inp("DumpSetting") = dump("Value") Else inp("DumpSetting") = Null
    inp("FilterPages") = False
    If filter("Present") Then
        If filter("Kind") = "DWord" Then inp("FilterPages") = (CDbl(filter("Value")) = 1)
    End If
    inp("DedicatedDumpVerified") = False
    inp("PagefileOnSystemVolume") = onSystem
    Set plan = GetPlan(inp)
    If issues.Count > 0 Then
        plan("Decision") = "NO_CHANGE_CAPTURE_UNSAFE": plan("ExitCode") = 30: plan("Reasons") = issues.Items: plan("CanApply") = False
    End If
    dumpOutput = Null
    If dump("Present") And Not IsNull(plan("PCalculadoMiB")) Then
        If dump("Kind") = "DWord" Then
            If CDbl(dump("Value")) = 1 Or CDbl(dump("Value")) = 2 Or CDbl(dump("Value")) = 7 Then
                Dim dErr, dOut
                Set dOut = CheckDumpOutput(dumpFile, plan, systemDrive, reserveMiB, dErr)
                If dErr <> "" Then
                    plan("Decision") = "NO_CHANGE_DUMP_OUTPUT": plan("ExitCode") = 30
                    plan("Reasons") = AppendArr(plan("Reasons"), dErr)
                End If
                If Not dOut Is Nothing Then Set dumpOutput = dOut
            End If
        End If
    End If
    ' WinSlim manages exactly one pagefile, C:\pagefile.sys (COORD-0013 section 3): with Windows on another drive the
    ' plan abstains, whatever the other checks said. The pure formula (--plan-json) is unchanged.
    If UCase(systemDrive) <> MANAGED_DRIVE Then
        plan("Decision") = "NO_CHANGE_UNSUPPORTED_VOLUME": plan("ExitCode") = 30: plan("CanApply") = False
        plan("Reasons") = Array("WinSlim manages only C:\pagefile.sys; the Windows drive is " & UCase(systemDrive))
    ElseIf LCase(name) <> LCase(MANAGED_DRIVE & "\pagefile.sys") Then
        ' Same drive is not enough (CHATGPT-CODEX-GPT6-0071): a pagefile such as C:\other.sys is never retargeted.
        If LCase(Left(name, 2)) <> LCase(MANAGED_DRIVE) Then plan("Decision") = "NO_CHANGE_UNSUPPORTED_VOLUME" Else plan("Decision") = "NO_CHANGE_UNSUPPORTED_TOPOLOGY"
        plan("ExitCode") = 30: plan("CanApply") = False
        plan("Reasons") = Array("WinSlim manages only C:\pagefile.sys; the current pagefile is " & name)
    End If
    Set identity = NewDict()
    identity("Machine") = MachineHash(): identity("RamBytes") = after("RamBytes"): identity("Build") = CStr(os.BuildNumber)
    identity("SystemDrive") = systemDrive: identity("VolumeId") = CStr(vol.DeviceID): identity("VolumeBytes") = CDbl(vol.Capacity)
    Set identity("Dump") = dump: Set identity("Filter") = filter: Set identity("Dedicated") = dedicated: Set identity("DumpFile") = dumpFile
    Set snap = NewDict()
    snap("Schema") = "winslim.smartpagefile.snapshot.v1": snap("CapturedUtc") = UtcIso(): snap("BootId") = CStr(os.LastBootUpTime)
    snap("MachineHash") = identity("Machine"): snap("HardwareHash") = Sha256Hex(ToJson(identity))
    Set snap("Config") = config: snap("ConfigHash") = Sha256Hex(ConfigCanon(config))
    Set snap("Input") = inp: snap("TargetPath") = name
    Set snap("Plan") = plan: snap("CaptureIssues") = issues.Items
    If IsObject(dumpOutput) Then Set snap("DumpOutput") = dumpOutput Else snap("DumpOutput") = Null
    snap("IsAdministrator") = IsAdmin()
    snap("CommitMiB") = after("CommitBytes") / MIB
    Set snap("Fingerprint") = NewFingerprint(inp("RamMiB"), vol.Capacity, dump, dedicated)
    Set ReadSnapshot = snap
End Function

Function CheckDumpOutput(dumpFile, plan, systemDrive, reserveMiB, ByRef errText)
    ' Final MEMORY.DMP destination must have room for D (after the pagefile increment and reserve on the same drive).
    On Error Resume Next
    Dim dest, drive, needed, available, d, absRe
    errText = ""
    Set CheckDumpOutput = Nothing
    If Not dumpFile("Present") Then errText = "DumpFile destination unknown": Exit Function
    dest = gSh.ExpandEnvironmentStrings(CStr(dumpFile("Value") & ""))
    Set absRe = New RegExp: absRe.Pattern = "^[A-Za-z]:\\"
    If Not absRe.Test(dest) Then errText = "Unsupported dump destination": Exit Function
    Set drive = gFso.GetDrive(Left(dest, 2))
    If Err.Number <> 0 Then errText = "Dump destination drive unavailable: " & Err.Description: Err.Clear: Exit Function
    ' The final MEMORY.DMP must land on a fixed NTFS drive (COORD-0009; DEEPSEEK-V41FLASH-0001): removable, network,
    ' RAM-disk or FAT/exFAT destinations are not trusted for a large dump.
    Dim dtype, dfs
    dtype = drive.DriveType: dfs = UCase(CStr(drive.FileSystem & ""))
    If Err.Number <> 0 Then errText = "Dump destination type unknown: " & Err.Description: Err.Clear: Exit Function
    If dtype <> 2 Or dfs <> "NTFS" Then errText = "Dump destination must be a fixed NTFS drive": Exit Function
    available = CDbl(drive.AvailableSpace) / MIB
    If Err.Number <> 0 Then errText = "Dump destination free space unknown: " & Err.Description: Err.Clear: Exit Function
    needed = CDbl(plan("Terms")("DumpBackingMiB"))
    If LCase(Left(dest, 2)) = LCase(systemDrive) Then
        available = available - CDbl(plan("Terms")("IncrementMiB"))
        available = available - CDbl(reserveMiB)
    End If
    Set d = NewDict(): d("Path") = dest: d("AvailableAfterPagefileMiB") = available: d("RequiredMiB") = needed
    Set CheckDumpOutput = d
    If available < needed Then errText = "Insufficient additional free space for final dump output"
    On Error GoTo 0
End Function

Function MachineHash()
    Dim m: Set m = RegRead(CRYPTO_KEY, "MachineGuid")
    If Not m("Present") Then Err.Raise vbObjectError + 45, "snap", "Machine identity unavailable"
    If Trim(CStr(m("Value") & "")) = "" Then Err.Raise vbObjectError + 45, "snap", "Machine identity unavailable"
    MachineHash = Sha256Hex(JStr(CStr(m("Value"))))
End Function

Function IsAdmin()
    ' Elevated administrator (or SYSTEM): write access to the Memory Management key (KEY_SET_VALUE = 2).
    On Error Resume Next
    Dim outC
    IsAdmin = False
    Set outC = RegCall("CheckAccess", Array("hDefKey", "sSubKeyName", "uRequired"), Array(HKLM, MM_KEY, 2))
    If Err.Number = 0 Then
        If outC.ReturnValue = 0 Then IsAdmin = CBool(outC.bGranted)
    End If
    Err.Clear
    On Error GoTo 0
End Function

' ============================================================ backend writes (only from apply/restore transactions)
Sub SetAuto(value)
    Dim cs
    Set cs = CimFirst("Win32_ComputerSystem")
    If cs.AutomaticManagedPagefile <> value Then
        cs.AutomaticManagedPagefile = value
        cs.Put_
    End If
End Sub

Sub SetPagingRaw(paging)
    Dim o
    If Not paging("Present") Then
        Set o = RegCall("DeleteValue", Array("hDefKey", "sSubKeyName", "sValueName"), Array(HKLM, MM_KEY, "PagingFiles"))
        If o.ReturnValue <> 0 And o.ReturnValue <> 2 Then Err.Raise vbObjectError + 50, "reg", "PagingFiles delete failed: " & o.ReturnValue
    Else
        If paging("Kind") <> "MultiString" Then Err.Raise vbObjectError + 51, "reg", "Restore only supports REG_MULTI_SZ PagingFiles"
        Set o = RegCall("SetMultiStringValue", Array("hDefKey", "sSubKeyName", "sValueName", "sValue"), Array(HKLM, MM_KEY, "PagingFiles", paging("Value")))
        If o.ReturnValue <> 0 Then Err.Raise vbObjectError + 52, "reg", "PagingFiles write failed: " & o.ReturnValue
    End If
End Sub

' ============================================================ transaction (port of Invoke-SpfConfigTransaction)
Function MakeConfig(auto, present, kind, values)
    Dim c, p
    Set c = NewDict(): Set p = NewDict()
    p("Present") = present: p("Kind") = kind
    If present Then p("Value") = values Else p("Value") = Null
    c("Auto") = auto: Set c("Paging") = p
    Set MakeConfig = c
End Function

Function ConfigTransaction(original, target, journalPath)
    Dim st: Set st = NewDict()
    st("Writes") = 0
    st("OldCanon") = ConfigCanon(original): st("TargetCanon") = ConfigCanon(target)
    Dim owned: Set owned = NewDict()
    owned(st("OldCanon")) = True: owned(st("TargetCanon")) = True
    owned(ConfigCanon(MakeConfig(target("Auto"), original("Paging")("Present"), original("Paging")("Kind"), original("Paging")("Value")))) = True
    ' Known CIM normalizations when toggling system management (Paging part only; Auto is applied per use).
    Dim norms: Set norms = NewList()
    ListAddObj norms, MakeConfig(False, True, "MultiString", Array())("Paging")
    ListAddObj norms, MakeConfig(False, False, Null, Null)("Paging")
    ListAddObj norms, MakeConfig(False, True, "MultiString", Array("?:\pagefile.sys"))("Paging")
    Dim cfg, specs, sp, e, np
    For Each cfg In Array(original, target)
        If cfg("Paging")("Present") Then
            If cfg("Paging")("Kind") = "MultiString" Then
                Set specs = TryParseSpec(cfg("Paging")("Value"), e)
                For Each sp In specs.Items
                    If Not IsNull(sp("Path")) Then ListAddObj norms, MakeConfig(False, True, "MultiString", Array(sp("Path") & " 0 0"))("Paging")
                Next
            End If
        End If
    Next
    For Each np In norms.Items
        owned(ConfigCanon(MakeConfig(target("Auto"), np("Present"), np("Kind"), np("Value")))) = True
    Next
    Set st("Owned") = owned
    Set st("NormPagings") = norms

    Dim res, failure
    Set res = TxnBody(original, target, journalPath, st, failure)
    If failure = "" Then Set ConfigTransaction = res: Exit Function
    Set ConfigTransaction = TxnRecover(original, journalPath, st, failure)
End Function

Function TxnBody(original, target, journalPath, st, ByRef failure)
    ' Returns the result; on an unexpected error returns Nothing and sets failure (caught locally).
    On Error Resume Next
    failure = ""
    Set TxnBody = TxnSteps(original, target, journalPath, st)
    If Err.Number <> 0 Then
        failure = Err.Description: If failure = "" Then failure = "Error " & Err.Number
        Err.Clear
        Set TxnBody = Nothing
    End If
    On Error GoTo 0
End Function

Function TxnSteps(original, target, journalPath, st)
    Dim current
    Set current = GetConfig()
    If ConfigCanon(current) <> st("OldCanon") Then
        Set TxnSteps = TxnResult("PRECONDITION_CHANGED", 40, 0, False, "Configuration changed before first write"): Exit Function
    End If
    Journal journalPath, "BeforeTransaction", "{""Original"":" & ToJson(original) & ",""Target"":" & ToJson(target) & "}"
    If st("OldCanon") = st("TargetCanon") Then
        Set TxnSteps = TxnResult("ALREADY_PERSISTED", 0, 0, False, Null): Exit Function
    End If
    If current("Auto") <> target("Auto") Then
        Journal journalPath, "BeforeSetAuto", ToJson(target("Auto"))
        ' Re-read after recording intent and immediately before the write (CHATGPT-CODEX-GPT6-0036, case 1).
        If ConfigCanon(GetConfig()) <> ConfigCanon(current) Then Err.Raise vbObjectError + 65, "txn", "External configuration change before global-management write"
        st("Writes") = st("Writes") + 1
        SetAuto CBool(target("Auto"))
        Set current = GetConfig()
        If current("Auto") <> target("Auto") Or Not st("Owned").Exists(ConfigCanon(current)) Then Err.Raise vbObjectError + 60, "txn", "Unexpected configuration after global-management change"
        Journal journalPath, "AfterSetAuto", ToJson(current)
    End If
    Dim expected: expected = ConfigCanon(current)
    If ConfigCanon(GetConfig()) <> expected Then Err.Raise vbObjectError + 61, "txn", "External configuration change before PagingFiles write"
    Journal journalPath, "BeforeSetPaging", ToJson(target("Paging"))
    ' Re-read after recording intent and immediately before the write (CHATGPT-CODEX-GPT6-0036, case 2).
    If ConfigCanon(GetConfig()) <> expected Then Err.Raise vbObjectError + 61, "txn", "External configuration change before PagingFiles write"
    st("Writes") = st("Writes") + 1
    SetPagingRaw target("Paging")
    Set current = GetConfig()
    If ConfigCanon(current) <> st("TargetCanon") Then Err.Raise vbObjectError + 62, "txn", "Persisted configuration verification failed"
    Journal journalPath, "PersistedVerified", ToJson(current)
    Set TxnSteps = TxnResult("PERSISTED_VERIFIED", 10, st("Writes"), False, Null)
End Function

Function TxnRecover(original, journalPath, st, failure)
    ' Any error during recovery means RECOVERY_REQUIRED (51): never report a rollback that was not verified.
    On Error Resume Next
    Dim res, rmsg
    Set res = RecoverSteps(original, journalPath, st, failure)
    If Err.Number <> 0 Then
        rmsg = Err.Description: Err.Clear
        Set res = TxnResult("RECOVERY_REQUIRED", 51, st("Writes"), False, failure & "; recovery: " & rmsg)
    End If
    On Error GoTo 0
    Set TxnRecover = res
End Function

Function RecoverSteps(original, journalPath, st, failure)
    ' Port of the catch block of Invoke-SpfConfigTransaction (consolidated .cmd), with re-reads before each write.
    Dim current, canon, beforeRollback, allowed, np, rollbackExpected
    Set current = GetConfig(): canon = ConfigCanon(current)
    If canon = st("OldCanon") Then Set RecoverSteps = TxnResult("FAILED_ORIGINAL_PRESERVED", 50, st("Writes"), True, failure): Exit Function
    If st("Writes") = 0 Then Set RecoverSteps = TxnResult("PRECONDITION_CHANGED", 40, 0, False, failure): Exit Function
    If Not st("Owned").Exists(canon) Then Err.Raise vbObjectError + 63, "txn", "External/unrecognized state: rollback would overwrite another configuration"
    Journal journalPath, "BeforeRollback", "{""Failure"":" & JStr(failure) & ",""Observed"":" & ToJson(current) & "}"
    ' Re-read after recording intent (CHATGPT-CODEX-GPT6-0036, case 3).
    Set current = GetConfig()
    If Not st("Owned").Exists(ConfigCanon(current)) Then Err.Raise vbObjectError + 66, "txn", "External change before rollback"
    If current("Auto") <> original("Auto") Then
        Set beforeRollback = current
        SetAuto CBool(original("Auto"))
        Set current = GetConfig()
        Set allowed = NewDict()
        allowed(ConfigCanon(original)) = True
        allowed(ConfigCanon(MakeConfig(original("Auto"), beforeRollback("Paging")("Present"), beforeRollback("Paging")("Kind"), beforeRollback("Paging")("Value")))) = True
        For Each np In st("NormPagings").Items
            allowed(ConfigCanon(MakeConfig(original("Auto"), np("Present"), np("Kind"), np("Value")))) = True
        Next
        If Not allowed.Exists(ConfigCanon(current)) Then Err.Raise vbObjectError + 67, "txn", "External/unrecognized state during rollback"
    End If
    rollbackExpected = ConfigCanon(current)
    If ConfigCanon(GetConfig()) <> rollbackExpected Then Err.Raise vbObjectError + 68, "txn", "External change before restoring PagingFiles"
    SetPagingRaw original("Paging")
    If ConfigCanon(GetConfig()) <> st("OldCanon") Then Err.Raise vbObjectError + 64, "txn", "Original configuration not restored"
    Journal journalPath, "RollbackVerified", ToJson(original)
    Set RecoverSteps = TxnResult("FAILED_ROLLED_BACK", 50, st("Writes"), True, failure)
End Function

Function TxnResult(decision, code, writes, rollbackVerified, errText)
    Dim d: Set d = NewDict()
    d("Decision") = decision: d("ExitCode") = code: d("Writes") = writes: d("RollbackVerified") = rollbackVerified: d("Error") = errText
    Set TxnResult = d
End Function

Sub Journal(path, eventName, dataJson)
    AppendLine path, "{""Utc"":" & JStr(UtcIso()) & ",""Event"":" & JStr(eventName) & ",""Data"":" & dataJson & "}"
End Sub

' ============================================================ state directory, lock, backup
Function StateDirPath()
    StateDirPath = gSh.ExpandEnvironmentStrings("%ProgramData%") & "\WinSlim\SmartPageFile"
End Function

Function NewStateDirectory()
    ' Creates %ProgramData%\WinSlim\SmartPageFile and makes its DACL exactly SYSTEM + Administrators (CHATGPT-CODEX-GPT6-0037):
    ' owner -> Administrators (so a pre-creating user cannot re-open it), inheritance removed, both grants replaced,
    ' then the result is VERIFIED; any other ACE (e.g. explicit entries left by someone else) blocks its use.
    Dim root, base, ic, rc
    root = StateDirPath()
    base = gSh.ExpandEnvironmentStrings("%ProgramData%") & "\WinSlim"
    ' Refuse junctions/symbolic links BEFORE creating inside them or touching any ACL (CHATGPT-CODEX-GPT6-0040):
    ' otherwise icacls could change the permissions of a redirection target.
    If Not gFso.FolderExists(base) Then gFso.CreateFolder base
    If IsReparsePoint(base) Then Err.Raise vbObjectError + 72, "state", "State directory path is a junction or symbolic link (" & base & "); refusing to use it"
    If Not gFso.FolderExists(root) Then gFso.CreateFolder root
    If IsReparsePoint(root) Then Err.Raise vbObjectError + 72, "state", "State directory path is a junction or symbolic link (" & root & "); refusing to use it"
    ' 0.3.0: an already exact DACL is verified, not rewritten (no icacls processes or security writes on every run).
    If AclProblem(root, True) = "" Then NewStateDirectory = root: Exit Function
    ic = """" & gSh.ExpandEnvironmentStrings("%SystemRoot%") & "\System32\icacls.exe"" """ & root & """"
    rc = gSh.Run(ic & " /setowner *S-1-5-32-544 /q", 0, True)
    If rc <> 0 Then Err.Raise vbObjectError + 70, "state", "Cannot set state directory owner (icacls " & rc & ")"
    rc = gSh.Run(ic & " /inheritance:r /grant:r *S-1-5-18:(OI)(CI)F *S-1-5-32-544:(OI)(CI)F /q", 0, True)
    If rc <> 0 Then Err.Raise vbObjectError + 70, "state", "Cannot restrict state directory ACL (icacls " & rc & ")"
    If AclProblem(root, True) <> "" Then Err.Raise vbObjectError + 71, "state", "State directory has unexpected permissions (" & AclProblem(root, True) & "); refusing to use it"
    NewStateDirectory = root
End Function

Function IsReparsePoint(path)
    ' FILE_ATTRIBUTE_REPARSE_POINT = 1024 (junctions, symbolic links, mount points).
    IsReparsePoint = ((gFso.GetFolder(path).Attributes And 1024) <> 0)
End Function

Function AclProblem(path, requireOwner)
    ' Returns "" if the DACL is exactly: non-inherited ALLOW full control for SYSTEM and for Administrators, nothing else.
    Dim sec, sd, rc, ace, sid, hasSys, hasAdm
    Set sec = Cim().Get("Win32_LogicalFileSecuritySetting.Path='" & Replace(path, "\", "\\") & "'")
    rc = sec.GetSecurityDescriptor(sd)
    If rc <> 0 Then AclProblem = "security descriptor unreadable (" & rc & ")": Exit Function
    If requireOwner Then
        If StrNe(CStr(sd.Owner.SIDString & ""), "S-1-5-32-544") Then AclProblem = "owner is not Administrators": Exit Function
    End If
    If IsNull(sd.DACL) Then AclProblem = "no DACL": Exit Function
    hasSys = False: hasAdm = False
    For Each ace In sd.DACL
        sid = CStr(ace.Trustee.SIDString & "")
        If ace.AceType <> 0 Then AclProblem = "non-allow ACE for " & sid: Exit Function
        If (ace.AceFlags And 16) <> 0 Then AclProblem = "inherited ACE for " & sid: Exit Function
        If sid = "S-1-5-18" Then
            hasSys = True
        ElseIf sid = "S-1-5-32-544" Then
            hasAdm = True
        Else
            AclProblem = "extra ACE for " & sid: Exit Function
        End If
        If CDbl(ace.AccessMask) <> 2032127 Then AclProblem = "unexpected access mask for " & sid: Exit Function
    Next
    If Not (hasSys And hasAdm) Then AclProblem = "missing SYSTEM or Administrators": Exit Function
    AclProblem = ""
End Function

Function AcquireLock(root)
    ' Shared exclusion with the .cmd (CHATGPT-CODEX-GPT6-0035), deleted only by its owner, no automatic expiry: an existing
    ' lock (live run or orphan) means abstention (NO_CHANGE_BUSY) and manual, verified recovery.
    ' COORD-0009 / DEEPSEEK-V41FLASH-0002 / GEMINI-G4PRO-0024: a partial apply.lock is never published. The token is written
    ' to a unique temporary file in the same folder and published with a rename that never overwrites. Contention is
    ' decided by the rename's own error (58, "File already exists"), not by a later FileExists. Any other failure while
    ' creating, writing, closing or renaming the temporary file sets gLockError (caller -> ERROR, exit 1). Only this run's
    ' temporary file is ever deleted. Err.Number is captured immediately after each risky call: in VBScript any On Error
    ' statement (also inside a called procedure) clears Err.
    ' CHATGPT-CODEX-GPT6-0056: the temporary file is deleted only if this run created it (createdHere), and contention is
    ' recognised only from the publishing rename; a 58 while creating the temporary file is an I/O error, not contention.
    Dim t, p, tmp, token, en, ed, createdHere, busy
    AcquireLock = False: gLockError = "": createdHere = False: busy = False
    p = root & "\apply.lock"
    token = "vbs-" & NewRunId()
    tmp = root & "\apply.lock.tmp-" & token
    On Error Resume Next
    Set t = gFso.CreateTextFile(tmp, False, False)
    en = Err.Number: ed = Err.Description: Err.Clear
    If en = 0 Then
        createdHere = True
        t.WriteLine token
        en = Err.Number: ed = Err.Description: Err.Clear
        t.Close
        If en = 0 Then en = Err.Number: ed = Err.Description
        Err.Clear
        If en = 0 Then
            gFso.MoveFile tmp, p
            en = Err.Number: ed = Err.Description: Err.Clear
            If en = 0 Then
                gLockPath = p: gLockToken = token: AcquireLock = True
            ElseIf en = 58 Then
                busy = True
            End If
        End If
    End If
    On Error GoTo 0
    If AcquireLock Then Exit Function
    If Not busy Then gLockError = "Lock I/O error " & en & ": " & ed
    If createdHere Then DeleteOwnLockTemp tmp
End Function

Sub DeleteOwnLockTemp(tmp)
    ' Deletes only this run's temporary lock file (its name carries this run's unique token).
    On Error Resume Next
    If gFso.FileExists(tmp) Then gFso.DeleteFile tmp, True
    Err.Clear
    On Error GoTo 0
End Sub

Sub ReleaseLock()
    ' Deletes the lock only if it still holds this run's owner token.
    On Error Resume Next
    If gLockPath <> "" Then
        If gFso.FileExists(gLockPath) Then
            If Replace(Replace(ReadTextFile(gLockPath), vbCr, ""), vbLf, "") = gLockToken Then gFso.DeleteFile gLockPath, True
        End If
        gLockPath = "": gLockToken = ""
    End If
    Err.Clear
End Sub

Function NewRunId()
    On Error Resume Next
    Dim g
    g = CreateObject("Scriptlet.TypeLib").Guid
    If Err.Number <> 0 Or Len(g) < 38 Then
        Err.Clear: Randomize
        g = Hex(Int(Rnd * 65536)) & Hex(Int(Rnd * 65536)) & Hex(Int(Rnd * 65536)) & Hex(Int(Rnd * 65536)) & Hex(Int(Rnd * 65536)) & Hex(Int(Rnd * 65536)) & Hex(Int(Rnd * 65536)) & Hex(Int(Rnd * 65536))
    Else
        g = Mid(g, 2, 36)
    End If
    On Error GoTo 0
    NewRunId = LCase(Replace(g, "-", ""))
End Function

Function ReadBackup(path)
    Dim f, text, rec, p, c, v, specs
    If Not gFso.FileExists(path) Then Err.Raise vbObjectError + 80, "backup", "Invalid backup file size/type"
    Set f = gFso.GetFile(path)
    If f.Size > 4194304 Then Err.Raise vbObjectError + 80, "backup", "Invalid backup file size/type"
    text = ReadTextFile(path)
    Set rec = JsonParse(text)
    If StrNe(GetVal(rec, "Schema"), "winslim.smartpagefile.backup.v1") Then Err.Raise vbObjectError + 81, "backup", "Backup schema/checksum mismatch"
    If Not IsObject(rec("Payload")) Then Err.Raise vbObjectError + 81, "backup", "Backup schema/checksum mismatch"
    Set p = rec("Payload")
    ' Backups are not interchangeable between implementations: reject a foreign one clearly, before any change.
    If StrNe(GetVal(p, "Implementation"), "vbs") Then Err.Raise vbObjectError + 86, "backup", "Foreign backup format (not created by WinSlim_SmartPageFile.vbs); use the implementation that created it. No configuration was modified"
    If StrNe(GetVal(rec, "Checksum"), Sha256Hex(ToJson(p))) Then Err.Raise vbObjectError + 81, "backup", "Backup schema/checksum mismatch"
    If StrNe(GetVal(p, "MachineHash"), MachineHash()) Then Err.Raise vbObjectError + 82, "backup", "Backup belongs to another machine"
    For Each c In Array(p("Original"), p("Target"))
        If VarType(c("Auto")) <> vbBoolean Or VarType(c("Paging")("Present")) <> vbBoolean Then Err.Raise vbObjectError + 83, "backup", "Invalid backup boolean types"
        ' Each state must be exactly one REG_MULTI_SZ entry for C:\pagefile.sys (or the global "?:\pagefile.sys" entry)
        ' (CHATGPT-CODEX-GPT6-0071/0075): a backup can never delete PagingFiles, write several entries or point to another
        ' path or volume, because none of those is a state the final apply accepts as its source.
        If Not c("Paging")("Present") Then Err.Raise vbObjectError + 87, "backup", "Backup PagingFiles must be exactly one C:\pagefile.sys entry; refusing it"
        If c("Paging")("Kind") <> "MultiString" Then Err.Raise vbObjectError + 84, "backup", "Unsupported backup registry kind"
        For Each v In c("Paging")("Value")
            If VarType(v) <> vbString Then Err.Raise vbObjectError + 85, "backup", "Invalid backup PagingFiles data"
        Next
        Set specs = ParseSpec(c("Paging")("Value"))
        If specs.Count <> 1 Then Err.Raise vbObjectError + 87, "backup", "Backup PagingFiles must be exactly one C:\pagefile.sys entry; refusing it"
        For Each v In specs.Items
            If v("Mode") <> "GLOBAL_AUTO" Then
                If LCase(v("Path")) <> LCase(MANAGED_DRIVE & "\pagefile.sys") Then Err.Raise vbObjectError + 87, "backup", "Backup references a pagefile outside C:\pagefile.sys; refusing it"
            End If
        Next
    Next
    Set ReadBackup = rec
End Function

' ============================================================ apply / restore / verify
Function SimpleResult(decision, code, flagName, flagValue, reasons)
    Dim d: Set d = NewDict()
    d("Decision") = decision: d("ExitCode") = code: d(flagName) = flagValue
    If Not IsNull(reasons) Then d("Reasons") = reasons
    Set SimpleResult = d
End Function

' ============================================================ Adaptive Boot (0.3.0)
' One ONSTART task runs a protected copy of this engine once per boot, as SYSTEM, and exits. It compares a minimal
' fingerprint with the last processed state and only re-runs the G1+ apply path after a relevant change. No service,
' loop, timer, telemetry or usage history. The state is ASCII key=value text with a SHA-256 line, byte-compatible with
' the .cmd engine (both read and write the same file).
Function StateKeys()
    StateKeys = Array("Schema", "Enabled", "Policy", "Machine", "ReserveMiB", "Auto", "PagingKind", "Paging", "Owned", "NextPaging", "TargetMiB", "VisibleMiB", "InstalledMiB", "VolumeBytes", "Dump", "Dedicated", "UpdatedUtc", "Writer")
End Function

Function StateRule(k)
    Select Case k
        Case "Schema": StateRule = "^winslim\.smartpagefile\.adaptive\.v1$"
        Case "Enabled": StateRule = "^[01]$"
        Case "Policy": StateRule = "^[\x21-\x7E]{1,32}$"
        Case "Machine": StateRule = "^([0-9A-F]{64})?$"
        Case "ReserveMiB", "TargetMiB", "VisibleMiB", "InstalledMiB": StateRule = "^(\d{1,10})?$"
        Case "Auto", "Owned", "Dedicated": StateRule = "^[01]?$"
        Case "PagingKind": StateRule = "^(MultiString|String|-|\?)?$"
        Case "Paging", "NextPaging": StateRule = "^[\x20-\x7E]*$"
        Case "VolumeBytes": StateRule = "^(\d{1,16})?$"
        Case "Dump": StateRule = "^(\d{1,10}|-|x)?$"
        Case "UpdatedUtc": StateRule = "^[0-9TZ:\-]{0,20}$"
        Case "Writer": StateRule = "^[\x20-\x7E]{0,32}$"
        Case Else: Err.Raise vbObjectError + 130, "state", "Unknown adaptive state key " & k
    End Select
End Function

Function RuleMatch(pattern, value)
    Dim re
    RuleMatch = False
    If VarType(value) <> vbString Then Exit Function
    Set re = New RegExp: re.Pattern = pattern: re.IgnoreCase = False: re.Global = False
    RuleMatch = re.Test(value)
End Function

Function NewInvalidState(reason, text)
    Dim r: Set r = NewDict()
    r("Valid") = False: r("Reason") = reason: r("Text") = text: Set r("Fields") = Nothing
    Set NewInvalidState = r
End Function

Function ParseStateText(text)
    Dim re, m, body, lines, f, keys, i, k, v, r
    Set ParseStateText = NewInvalidState("STATE_CORRUPT", text)
    If VarType(text) <> vbString Then Exit Function
    Set re = New RegExp: re.Pattern = "^((?:[^\r\n]*\r\n){18})Checksum=([0-9A-F]{64})\r\n$": re.IgnoreCase = False
    If Not re.Test(text) Then Exit Function
    Set m = re.Execute(text)(0)
    body = m.SubMatches(0)
    If Sha256Hex(body) <> m.SubMatches(1) Then Set ParseStateText = NewInvalidState("STATE_CHECKSUM_MISMATCH", text): Exit Function
    lines = Split(Left(body, Len(body) - 2), vbCrLf)
    If UBound(lines) <> 17 Then Exit Function
    keys = StateKeys(): Set f = NewDict()
    For i = 0 To 17
        k = keys(i)
        If Left(lines(i), Len(k) + 1) <> k & "=" Then Exit Function
        v = Mid(lines(i), Len(k) + 2)
        If Not RuleMatch(StateRule(k), v) Then Exit Function
        f(k) = v
    Next
    If f("Enabled") = "1" Then
        If f("Machine") = "" Or f("Auto") = "" Or f("PagingKind") = "" Or f("Owned") = "" Then Exit Function
    End If
    Set r = NewDict()
    r("Valid") = True: r("Reason") = Null: r("Text") = text: Set r("Fields") = f
    Set ParseStateText = r
End Function

Function StateText(f)
    Dim k, v, body
    body = ""
    For Each k In StateKeys()
        v = f(k)
        If IsNull(v) Or IsEmpty(v) Then v = ""
        If Not RuleMatch(StateRule(k), v) Then Err.Raise vbObjectError + 131, "state", "Invalid adaptive state value: " & k
        body = body & k & "=" & v & vbCrLf
    Next
    StateText = body & "Checksum=" & Sha256Hex(body) & vbCrLf
End Function

Function StateSemantic(f)
    Dim k, s
    s = ""
    For Each k In StateKeys()
        If k <> "UpdatedUtc" And k <> "Writer" Then s = s & k & "=" & f(k) & vbLf
    Next
    StateSemantic = s
End Function

Function ReadRawText(path)
    ' Exact ASCII-mode read (no BOM stripping), so that the .cmd and .vbs engines judge the same bytes the same way.
    Dim t
    Set t = gFso.OpenTextFile(path, 1, False, 0)
    If t.AtEndOfStream Then ReadRawText = "" Else ReadRawText = t.ReadAll
    t.Close
End Function

Sub DeleteIfExists(path)
    On Error Resume Next
    If gFso.FileExists(path) Then gFso.DeleteFile path, True
    Err.Clear
    On Error GoTo 0
End Sub

Sub ReplaceWithTemp(tmp, path)
    ' FSO has no atomic replace: the old file is removed and the complete, verified temporary file renamed. A failure in
    ' between leaves no state, which every reader treats as "missing" (never as "configured").
    Dim en, ed
    On Error Resume Next
    If gFso.FileExists(path) Then gFso.DeleteFile path, True
    If Err.Number = 0 Then gFso.MoveFile tmp, path
    en = Err.Number: ed = Err.Description: Err.Clear
    On Error GoTo 0
    If en <> 0 Then DeleteIfExists tmp: Err.Raise vbObjectError + 134, "file", "Could not replace " & path & ": " & ed
End Sub

Function ReadAdaptiveState(root)
    Dim path, fo
    path = root & "\" & STATE_NAME
    If Not gFso.FileExists(path) Then Set ReadAdaptiveState = NewInvalidState("STATE_MISSING", Null): Exit Function
    Set fo = gFso.GetFile(path)
    If fo.Size > 65536 Or (fo.Attributes And 1024) <> 0 Then Set ReadAdaptiveState = NewInvalidState("STATE_CORRUPT", Null): Exit Function
    Set ReadAdaptiveState = ParseStateText(ReadRawText(path))
End Function

Sub WriteAdaptiveState(root, f)
    ' Complete temporary file, verified, then the replace; the result is read back and verified again.
    Dim text, path, tmp
    text = StateText(f)
    path = root & "\" & STATE_NAME: tmp = path & ".tmp-" & NewRunId()
    WriteTextFile tmp, text, False
    If ReadRawText(tmp) <> text Then DeleteIfExists tmp: Err.Raise vbObjectError + 132, "state", "Adaptive state re-read mismatch"
    ReplaceWithTemp tmp, path
    If StrNe(ReadAdaptiveState(root)("Text"), text) Then Err.Raise vbObjectError + 133, "state", "Adaptive state verification failed"
End Sub

Function SaveAdaptiveState(root, f, current)
    ' Writes only when the meaningful content differs: an unchanged state is never rewritten.
    SaveAdaptiveState = False
    If current("Valid") Then
        If StateSemantic(current("Fields")) = StateSemantic(f) Then Exit Function
    End If
    WriteAdaptiveState root, f
    SaveAdaptiveState = True
End Function

Function ConfigFields(c)
    Dim d, kind, pg, vals, v, ok, first
    Set d = NewDict()
    If c("Auto") Then d("Auto") = "1" Else d("Auto") = "0"
    kind = "?": pg = ""
    If Not c("Paging")("Present") Then
        kind = "-"
    ElseIf c("Paging")("Kind") = "MultiString" Or c("Paging")("Kind") = "String" Then
        If c("Paging")("Kind") = "MultiString" Then vals = c("Paging")("Value") Else vals = Array(c("Paging")("Value"))
        ok = True: first = True
        ' Printable ASCII without "|" only; anything else can never match and is therefore treated as external.
        For Each v In vals
            If Not RuleMatch("^[\x20-\x7B\x7D\x7E]*$", v) Then
                ok = False
            Else
                If Not first Then pg = pg & "|"
                pg = pg & v: first = False
            End If
        Next
        If ok Then kind = c("Paging")("Kind") Else pg = ""
    End If
    d("PagingKind") = kind: d("Paging") = pg
    Set ConfigFields = d
End Function

Function ConfigKey(c)
    Dim d: Set d = ConfigFields(c)
    ConfigKey = d("Auto") & "|" & d("PagingKind") & "|" & d("Paging")
End Function

Function StateConfigKey(f)
    StateConfigKey = f("Auto") & "|" & f("PagingKind") & "|" & f("Paging")
End Function

Function NextConfigKey(f)
    ' "" when no intent is recorded (a real key always contains "|").
    If f("NextPaging") = "" Then NextConfigKey = "" Else NextConfigKey = "0|MultiString|" & f("NextPaging")
End Function

Function OwnedConfig(f, c)
    ' Evidence that the persisted configuration is WinSlim's own G1+ write (recorded value or recorded intent).
    Dim key: key = ConfigKey(c)
    OwnedConfig = False
    If f("Owned") = "1" And key = StateConfigKey(f) Then OwnedConfig = True
    If NextConfigKey(f) <> "" And key = NextConfigKey(f) Then OwnedConfig = True
End Function

Function InstalledMiB()
    ' SMBIOS module capacity. "0" means unknown and is then ignored by the comparison.
    Dim lst, m, s, en
    s = 0
    On Error Resume Next
    Set lst = CimAll("Win32_PhysicalMemory", "")
    If Err.Number = 0 Then
        For Each m In lst.Items
            If Not IsNull(m.Capacity) Then s = s + CDbl(m.Capacity)
        Next
    End If
    en = Err.Number: Err.Clear
    On Error GoTo 0
    If en <> 0 Then InstalledMiB = "0" Else InstalledMiB = JNum(Int(s / MIB))
End Function

Function DumpCode(reg)
    If Not reg("Present") Then
        DumpCode = "-"
    ElseIf reg("Kind") = "DWord" Then
        DumpCode = JNum(reg("Value"))
    Else
        DumpCode = "x"
    End If
End Function

Function DedicatedCode(reg)
    DedicatedCode = "0"
    If reg("Present") Then
        DedicatedCode = "1"
        If VarType(reg("Value")) = vbString Then
            If Trim(reg("Value")) = "" Then DedicatedCode = "0"
        End If
    End If
End Function

Function NewFingerprint(visibleMiB, volumeBytes, dumpReg, dedReg)
    Dim d: Set d = NewDict()
    d("VisibleMiB") = JNum(visibleMiB): d("InstalledMiB") = InstalledMiB(): d("VolumeBytes") = JNum(CDbl(volumeBytes))
    d("Dump") = DumpCode(dumpReg): d("Dedicated") = DedicatedCode(dedReg)
    Set NewFingerprint = d
End Function

Function ReadQuickInputs()
    ' Boot fast path: only what can change the G1+ result or WinSlim's ownership. No pagefile usage, counters or backups.
    Dim os, drive, vols, d, sdRe
    Set os = CimFirst("Win32_OperatingSystem")
    drive = CStr(os.SystemDrive & "")
    Set sdRe = New RegExp: sdRe.Pattern = "^[A-Za-z]:$"
    If Not sdRe.Test(drive) Then Err.Raise vbObjectError + 135, "quick", "System drive unknown"
    If IsNull(os.TotalVisibleMemorySize) Then Err.Raise vbObjectError + 135, "quick", "Visible memory unknown"
    Set vols = CimAll("Win32_Volume", "DriveLetter='" & drive & "'")
    If vols.Count <> 1 Then Err.Raise vbObjectError + 136, "quick", "System volume is not uniquely identified"
    If IsNull(vols.Item(0).Capacity) Then Err.Raise vbObjectError + 136, "quick", "System volume capacity unknown"
    Set d = NewDict()
    d("Machine") = MachineHash(): Set d("Config") = GetConfig()
    Set d("Fingerprint") = NewFingerprint(CeilD(CDbl(os.TotalVisibleMemorySize) * 1024 / MIB), vols.Item(0).Capacity, RegRead(CC_KEY, "CrashDumpEnabled"), RegRead(CC_KEY, "DedicatedDumpFile"))
    Set ReadQuickInputs = d
End Function

Function NumOrZero(s)
    If s = "" Then NumOrZero = 0 Else NumOrZero = CDbl(s)
End Function

Function FingerprintChanged(f, now)
    ' Visible-RAM drifts below 256 MiB (firmware or reserved memory) are not a reason to rewrite the pagefile, except an
    ' increase when the dump backing is R + 257 MiB. Installed capacity is compared only when both values are known.
    Dim k, oldI, newI, delta
    FingerprintChanged = True
    If f("Policy") <> ADAPTIVE_POLICY Or f("VisibleMiB") = "" Then Exit Function
    For Each k In Array("VolumeBytes", "Dump", "Dedicated")
        If f(k) <> now(k) Then Exit Function
    Next
    oldI = NumOrZero(f("InstalledMiB")): newI = NumOrZero(now("InstalledMiB"))
    If oldI > 0 And newI > 0 And oldI <> newI Then Exit Function
    delta = NumOrZero(now("VisibleMiB")) - NumOrZero(f("VisibleMiB"))
    If delta > 0 And (f("Dump") = "1" Or f("Dump") = "2" Or f("Dump") = "7") Then Exit Function
    If Abs(delta) >= 256 Then Exit Function
    FingerprintChanged = False
End Function

Function NewStateFields(enabled, machine, reserve, config, owned, nextPaging, target, fp)
    ' config and fp may be Nothing; reserve and target may be "" (unknown).
    Dim f, c, k
    Set f = NewDict()
    f("Schema") = "winslim.smartpagefile.adaptive.v1": f("Enabled") = enabled: f("Policy") = ADAPTIVE_POLICY: f("Machine") = machine
    If CStr(reserve & "") = "" Then f("ReserveMiB") = "" Else f("ReserveMiB") = JNum(CDbl(reserve))
    If config Is Nothing Then
        f("Auto") = "": f("PagingKind") = "": f("Paging") = ""
    Else
        Set c = ConfigFields(config): f("Auto") = c("Auto"): f("PagingKind") = c("PagingKind"): f("Paging") = c("Paging")
    End If
    f("Owned") = owned: f("NextPaging") = nextPaging
    If CStr(target & "") = "" Then f("TargetMiB") = "" Else f("TargetMiB") = JNum(CDbl(target))
    For Each k In Array("VisibleMiB", "InstalledMiB", "VolumeBytes", "Dump", "Dedicated")
        If fp Is Nothing Then f(k) = "" Else f(k) = fp(k)
    Next
    f("UpdatedUtc") = UtcIso(): f("Writer") = "vbs/" & TOOL_VERSION
    Set NewStateFields = f
End Function

Function StateRecordable(decision, mode)
    ' Plan results stored without a pagefile write. Boot re-evaluates the others at the next boot (no write now).
    Select Case decision
        Case "NO_CHANGE_ALREADY_CONFIGURED", "NO_CHANGE_PRESERVE_CUSTOM_MAXIMUM", "NO_CHANGE_PRESERVE_ACTIVE_CAPACITY"
            StateRecordable = True
        Case "NO_CHANGE_UNSUPPORTED_PLATFORM", "NO_CHANGE_UNSUPPORTED_VOLUME", "NO_CHANGE_UNSUPPORTED_TOPOLOGY", "NO_CHANGE_SIZE_OUT_OF_RANGE"
            StateRecordable = (mode = "Boot")
        Case "NO_CHANGE_INSUFFICIENT_DISK", "NO_CHANGE_DUMP_OUTPUT"
            StateRecordable = (mode <> "Boot")
        Case Else
            StateRecordable = False
    End Select
End Function

Function ResolveAdaptivePlan(snap, mode, state)
    ' The pure plan never shrinks a size. Only the boot check may shrink, and only WinSlim's own recorded size, when the
    ' full increment still fits and the projected commit limit keeps headroom over the current commit charge. This is a
    ' check of the present load, not a guarantee for future loads.
    Dim plan, inp, p, commit, projected, required, red
    Set plan = snap("Plan")
    Set ResolveAdaptivePlan = plan
    If mode <> "Boot" Then Exit Function
    If state Is Nothing Then Exit Function
    If Not state("Valid") Then Exit Function
    If plan("Decision") <> "NO_CHANGE_PRESERVE_CUSTOM_MAXIMUM" And plan("Decision") <> "NO_CHANGE_PRESERVE_ACTIVE_CAPACITY" Then Exit Function
    If Not OwnedConfig(state("Fields"), snap("Config")) Then Exit Function
    Set inp = snap("Input"): p = CDbl(plan("PCalculadoMiB")): commit = CDbl(snap("CommitMiB"))
    projected = CDbl(inp("CommitLimitMiB")) - CDbl(inp("AllocatedMiB")) + p
    required = MaxD(4096, 0.5 * commit)
    Set red = NewDict()
    red("ProjectedCommitLimitMiB") = projected: red("CommitMiB") = commit: red("HeadroomMiB") = projected - commit
    red("RequiredHeadroomMiB") = required: red("Scope") = "Current commit only; future loads are not guaranteed"
    Set plan("Terms")("Reduction") = red
    If CDbl(plan("Terms")("IncrementMiB")) > CDbl(inp("DiskFreeMiB")) - CDbl(inp("DiskReserveMiB")) Then
        plan("Decision") = "NO_CHANGE_INSUFFICIENT_DISK": plan("ExitCode") = 30
        plan("Reasons") = AppendArr(plan("Reasons"), "Full increment does not fit with reserve; target is not truncated")
        Exit Function
    End If
    If projected - commit < required Then
        plan("Decision") = "NO_CHANGE_REDUCTION_UNSAFE": plan("ExitCode") = 30
        plan("Reasons") = AppendArr(plan("Reasons"), "Projected commit limit would be too close to the current commit charge; WinSlim size kept")
        Exit Function
    End If
    plan("Decision") = "PLAN_FIXED_REDUCTION": plan("ExitCode") = 0
    plan("Reasons") = AppendArr(plan("Reasons"), "WinSlim-owned fixed size reduced to the G1+ target after disk and commit checks")
End Function

Function TrustedSid(sid)
    ' SYSTEM, Administrators, TrustedInstaller, or a built-in Administrator account (RID 500, always an administrator).
    TrustedSid = False
    If sid = "" Then Exit Function
    If InStr(SID_TRUSTED, "|" & sid & "|") > 0 Then TrustedSid = True: Exit Function
    TrustedSid = RuleMatch("^S-1-5-21-\d+-\d+-\d+-500$", sid)
End Function

Function LocationProblem(root)
    ' A SYSTEM task must run only code that standard users cannot replace. The protected state directory is verified
    ' exactly; its parents must not let non-administrators delete, rename or re-permission it.
    ' Mask 1343029312 = DELETE | WRITE_DAC | WRITE_OWNER | FILE_DELETE_CHILD | GENERIC_ALL | GENERIC_WRITE.
    Dim d, sec, sd, rc, ace, sid, owner, mask, p
    LocationProblem = ""
    For Each d In Array(gSh.ExpandEnvironmentStrings("%ProgramData%"), gFso.GetParentFolderName(root))
        If Not gFso.FolderExists(d) Then LocationProblem = "Missing folder: " & d: Exit Function
        If IsReparsePoint(d) Then LocationProblem = "Junction or symbolic link: " & d: Exit Function
        Set sec = Cim().Get("Win32_LogicalFileSecuritySetting.Path='" & Replace(d, "\", "\\") & "'")
        rc = sec.GetSecurityDescriptor(sd)
        If rc <> 0 Then LocationProblem = "Security descriptor unreadable (" & rc & ") on " & d: Exit Function
        owner = CStr(sd.Owner.SIDString & "")
        If Not TrustedSid(owner) Then LocationProblem = "Untrusted owner " & owner & " on " & d: Exit Function
        If IsNull(sd.DACL) Then LocationProblem = "No DACL on " & d: Exit Function
        For Each ace In sd.DACL
            sid = CStr(ace.Trustee.SIDString & "")
            If ace.AceType = 0 And (ace.AceFlags And 8) = 0 And Not TrustedSid(sid) Then
                mask = CDbl(ace.AccessMask): If mask < 0 Then mask = mask + 4294967296
                If AndU(mask, 1343029312) <> 0 Then LocationProblem = "Delete/permission rights for " & sid & " on " & d: Exit Function
            End If
        Next
    Next
    p = AclProblem(root, True)
    If p <> "" Then LocationProblem = "State directory permissions are not exactly SYSTEM and Administrators (" & p & ")"
End Function

Function InstallEngineCopy(root)
    ' The task never points to the delivery folder (C:\WSCore\... is writable by Authenticated Users): it runs a copy of
    ' this exact file inside the protected state directory. Rewritten only when the bytes differ.
    Dim r, src, dest, text, existed, tmp, re
    Set r = NewDict()
    src = gEngineSource: dest = root & "\WinSlim_SmartPageFile.vbs": r("Path") = dest
    If LCase(gFso.GetAbsolutePathName(src)) = LCase(gFso.GetAbsolutePathName(dest)) Then r("Status") = "RUNNING_FROM_PROTECTED_COPY": Set InstallEngineCopy = r: Exit Function
    If gFso.GetFile(src).Size > 4194304 Then Err.Raise vbObjectError + 140, "engine", "Engine file is too large"
    text = ReadRawText(src)
    Set re = New RegExp: re.Pattern = "[^\x09\x0A\x0D\x20-\x7E]"
    If re.Test(text) Then Err.Raise vbObjectError + 140, "engine", "Engine file is not plain ASCII; copy refused"
    existed = gFso.FileExists(dest)
    If existed Then
        If ReadRawText(dest) = text Then r("Status") = "UNCHANGED": Set InstallEngineCopy = r: Exit Function
    End If
    tmp = dest & ".tmp-" & NewRunId()
    WriteTextFile tmp, text, False
    If ReadRawText(tmp) <> text Then DeleteIfExists tmp: Err.Raise vbObjectError + 141, "engine", "Engine copy verification failed"
    ReplaceWithTemp tmp, dest
    If IsFileReparse(dest) Or ReadRawText(dest) <> text Then Err.Raise vbObjectError + 141, "engine", "Engine copy verification failed"
    If existed Then r("Status") = "UPDATED" Else r("Status") = "COPIED"
    Set InstallEngineCopy = r
End Function

Function IsFileReparse(path)
    IsFileReparse = ((gFso.GetFile(path).Attributes And 1024) <> 0)
End Function

Function TaskService()
    Dim s: Set s = CreateObject("Schedule.Service")
    s.Connect
    Set TaskService = s
End Function

Function IsMissingErr(n)
    IsMissingErr = (n = -2147024894 Or n = -2147024893) ' ERROR_FILE_NOT_FOUND, ERROR_PATH_NOT_FOUND
End Function

Function TaskFolderOrNothing(svc)
    Dim f, en, ed
    On Error Resume Next
    Set f = svc.GetFolder(TASK_FOLDER)
    en = Err.Number: ed = Err.Description: Err.Clear
    On Error GoTo 0
    If en = 0 Then Set TaskFolderOrNothing = f: Exit Function
    If Not IsMissingErr(en) Then Err.Raise vbObjectError + 150, "task", "Task Scheduler folder query failed: " & ed
    Set TaskFolderOrNothing = Nothing
End Function

Function BootTaskOrNothing(svc)
    Dim f, t, en, ed
    Set BootTaskOrNothing = Nothing
    Set f = TaskFolderOrNothing(svc)
    If f Is Nothing Then Exit Function
    On Error Resume Next
    Set t = f.GetTask(TASK_NAME)
    en = Err.Number: ed = Err.Description: Err.Clear
    On Error GoTo 0
    If en = 0 Then Set BootTaskOrNothing = t: Exit Function
    If Not IsMissingErr(en) Then Err.Raise vbObjectError + 151, "task", "Task Scheduler task query failed: " & ed
End Function

Function TaskAction(enginePath)
    Dim d: Set d = NewDict()
    If LCase(Right(enginePath, 4)) = ".vbs" Then
        d("Command") = gSh.ExpandEnvironmentStrings("%SystemRoot%") & "\System32\wscript.exe"
        d("Arguments") = "//B //NoLogo """ & enginePath & """ --boot-check"
    Else
        d("Command") = gSh.ExpandEnvironmentStrings("%SystemRoot%") & "\System32\cmd.exe"
        d("Arguments") = "/d /s /c """"" & enginePath & """ --boot-check"""
    End If
    Set TaskAction = d
End Function

Function ExpectedTaskSignature(act)
    ExpectedTaskSignature = "v=" & TASK_VERSION & "|on=1|act=1:0:" & LCase(act("Command")) & ":" & act("Arguments") & "|trg=1:8:1:PT45S|usr=SYSTEM:1:5|mi=2|bat=0:0|idle=0|wake=0|swa=0|net=0|hid=0|lim=PT10M|prio=7"
End Function

Function B01(v)
    If CBool(v) Then B01 = "1" Else B01 = "0"
End Function

Function TaskSignature(task)
    Dim d, s, p, a, t, act, trg, user
    Set d = task.Definition: Set s = d.Settings: Set p = d.Principal
    act = "0"
    If d.Actions.Count >= 1 Then
        Set a = d.Actions.Item(1)
        If a.Type = 0 Then act = d.Actions.Count & ":" & a.Type & ":" & LCase(CStr(a.Path & "")) & ":" & CStr(a.Arguments & "") Else act = d.Actions.Count & ":" & a.Type & ":?"
    End If
    trg = "0"
    If d.Triggers.Count >= 1 Then
        Set t = d.Triggers.Item(1)
        If t.Type = 8 Then trg = d.Triggers.Count & ":" & t.Type & ":" & B01(t.Enabled) & ":" & CStr(t.Delay & "") Else trg = d.Triggers.Count & ":" & t.Type & ":" & B01(t.Enabled) & ":?"
    End If
    user = CStr(p.UserId & "")
    If user = "S-1-5-18" Or UCase(user) = "SYSTEM" Or UCase(Right(user, 7)) = "\SYSTEM" Then user = "SYSTEM"
    TaskSignature = "v=" & CStr(d.RegistrationInfo.Version & "") & "|on=" & B01(CBool(task.Enabled) And CBool(s.Enabled)) & "|act=" & act & "|trg=" & trg & _
        "|usr=" & user & ":" & CLng(p.RunLevel) & ":" & CLng(p.LogonType) & "|mi=" & CLng(s.MultipleInstances) & _
        "|bat=" & B01(s.DisallowStartIfOnBatteries) & ":" & B01(s.StopIfGoingOnBatteries) & "|idle=" & B01(s.RunOnlyIfIdle) & "|wake=" & B01(s.WakeToRun) & _
        "|swa=" & B01(s.StartWhenAvailable) & "|net=" & B01(s.RunOnlyIfNetworkAvailable) & "|hid=" & B01(s.Hidden) & "|lim=" & CStr(s.ExecutionTimeLimit & "") & "|prio=" & CLng(s.Priority)
End Function

Function XmlEsc(s)
    XmlEsc = Replace(Replace(Replace(Replace(Replace(s, "&", "&amp;"), "<", "&lt;"), ">", "&gt;"), """", "&quot;"), "'", "&apos;")
End Function

Function TaskXml(act)
    ' ONSTART + 45 s, SYSTEM, one instance, no idle/battery/network conditions, no wake, no repetition, 10 min limit.
    TaskXml = "<?xml version=""1.0"" encoding=""UTF-16""?>" & vbCrLf & "<Task version=""1.3"" xmlns=""http://schemas.microsoft.com/windows/2004/02/mit/task"">" & vbCrLf & _
        "<RegistrationInfo><Author>WinSlim</Author><Version>" & TASK_VERSION & "</Version><Description>WinSlim SmartPageFile Adaptive Boot (G1+): one silent check per boot; recalculates the fixed C:\pagefile.sys only after a relevant change. Removed by WinSlim_RestorePageFile.</Description></RegistrationInfo>" & vbCrLf & _
        "<Triggers><BootTrigger><Enabled>true</Enabled><Delay>PT45S</Delay></BootTrigger></Triggers>" & vbCrLf & _
        "<Principals><Principal id=""Author""><UserId>S-1-5-18</UserId><LogonType>ServiceAccount</LogonType><RunLevel>HighestAvailable</RunLevel></Principal></Principals>" & vbCrLf & _
        "<Settings><MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy><DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries><StopIfGoingOnBatteries>false</StopIfGoingOnBatteries><AllowHardTerminate>true</AllowHardTerminate><StartWhenAvailable>false</StartWhenAvailable><RunOnlyIfNetworkAvailable>false</RunOnlyIfNetworkAvailable><IdleSettings><StopOnIdleEnd>false</StopOnIdleEnd><RestartOnIdle>false</RestartOnIdle></IdleSettings><AllowStartOnDemand>true</AllowStartOnDemand><Enabled>true</Enabled><Hidden>false</Hidden><RunOnlyIfIdle>false</RunOnlyIfIdle><WakeToRun>false</WakeToRun><ExecutionTimeLimit>PT10M</ExecutionTimeLimit><Priority>7</Priority></Settings>" & vbCrLf & _
        "<Actions Context=""Author""><Exec><Command>" & XmlEsc(act("Command")) & "</Command><Arguments>" & XmlEsc(act("Arguments")) & "</Arguments></Exec></Actions></Task>"
End Function

Function InstallBootTask(enginePath)
    ' Idempotent: an identical registration is left untouched; one fixed name means a second task can never exist.
    Dim act, expected, svc, task, folder, check, noPassword
    If Not gFso.FileExists(enginePath) Then Err.Raise vbObjectError + 152, "task", "Protected engine copy is missing; task not registered"
    Set act = TaskAction(enginePath): expected = ExpectedTaskSignature(act)
    Set svc = TaskService(): Set task = BootTaskOrNothing(svc)
    If Not task Is Nothing Then
        If TaskSignature(task) = expected Then InstallBootTask = "UNCHANGED": Exit Function
    End If
    Set folder = TaskFolderOrNothing(svc)
    If folder Is Nothing Then Set folder = svc.GetFolder("\").CreateFolder(Mid(TASK_FOLDER, 2))
    Call folder.RegisterTask(TASK_NAME, TaskXml(act), 6, "SYSTEM", noPassword, 5)
    Set check = BootTaskOrNothing(svc)
    If check Is Nothing Then Err.Raise vbObjectError + 153, "task", "Registered boot task could not be verified"
    If TaskSignature(check) <> expected Then Err.Raise vbObjectError + 153, "task", "Registered boot task could not be verified"
    If task Is Nothing Then InstallBootTask = "REGISTERED" Else InstallBootTask = "UPDATED"
End Function

Function RemoveBootTask()
    Dim svc, folder
    RemoveBootTask = "ABSENT"
    Set svc = TaskService(): Set folder = TaskFolderOrNothing(svc)
    If folder Is Nothing Then Exit Function
    If Not BootTaskOrNothing(svc) Is Nothing Then
        folder.DeleteTask TASK_NAME, 0
        RemoveBootTask = "REMOVED"
    End If
    If Not BootTaskOrNothing(svc) Is Nothing Then Err.Raise vbObjectError + 154, "task", "Boot task is still registered"
    ' The WinSlim task folder is removed only when empty, so other WinSlim tasks are never touched.
    On Error Resume Next
    If folder.GetTasks(1).Count = 0 And folder.GetFolders(0).Count = 0 Then svc.GetFolder("\").DeleteFolder Mid(TASK_FOLDER, 2), 0
    Err.Clear
    On Error GoTo 0
End Function

Sub InstallMechanismInner(root, info)
    Dim problem, copy
    problem = LocationProblem(root)
    If problem <> "" Then
        info("Location") = "UNSAFE: " & problem
        ' Never leave a SYSTEM task pointing to code that a standard user could replace.
        info("Task") = RemoveBootTask()
        Exit Sub
    End If
    info("Location") = "PROTECTED"
    Set copy = InstallEngineCopy(root)
    info("Engine") = copy("Path"): info("EngineCopy") = copy("Status")
    info("Task") = InstallBootTask(copy("Path"))
End Sub

Function InstallBootMechanism(root)
    Dim info
    Set info = NewDict()
    info("Location") = Null: info("Engine") = Null: info("EngineCopy") = Null: info("Task") = Null: info("Error") = Null
    On Error Resume Next
    InstallMechanismInner root, info
    If Err.Number <> 0 Then info("Error") = Err.Description: If info("Error") = "" Then info("Error") = "Error " & Err.Number
    Err.Clear
    On Error GoTo 0
    Set InstallBootMechanism = info
End Function

Sub CompleteStateInner(root, prev, snap, plan, mode, txn, reserve, target, info)
    ' Final state after the apply decision, under the lock. A failed write is never recorded as applied.
    Dim prevOwned, config, owned, fp, isTarget, applied, ownedText
    prevOwned = False
    If prev("Valid") Then
        If prev("Fields")("Enabled") = "1" Then prevOwned = OwnedConfig(prev("Fields"), snap("Config"))
    End If
    Set config = snap("Config"): owned = prevOwned: Set fp = Nothing
    If Not txn Is Nothing Then
        If txn("ExitCode") = 0 Or txn("ExitCode") = 10 Then
            Set config = target: owned = True: Set fp = snap("Fingerprint")
        ElseIf txn("ExitCode") = 50 And mode = "Boot" Then
            Set fp = snap("Fingerprint") ' no retry loop at every boot
        End If
    Else
        isTarget = (ConfigKey(config) = ConfigKey(target))
        owned = isTarget Or prevOwned
        If mode = "Boot" Or isTarget Then
            Set fp = snap("Fingerprint")
        ElseIf Left(plan("Decision"), 19) = "NO_CHANGE_PRESERVE_" And Not owned Then
            Set fp = snap("Fingerprint")
        End If
    End If
    ' TargetMiB is the last G1+ size that WinSlim applied or confirmed; a failed or foreign result keeps the previous one.
    If ConfigKey(config) = ConfigKey(target) Then
        applied = plan("PCalculadoMiB")
    ElseIf prev("Valid") Then
        applied = prev("Fields")("TargetMiB")
    Else
        applied = ""
    End If
    If owned Then ownedText = "1" Else ownedText = "0"
    If SaveAdaptiveState(root, NewStateFields("1", snap("MachineHash"), reserve, config, ownedText, "", applied, fp), ReadAdaptiveState(root)) Then info("State") = "WRITTEN" Else info("State") = "UNCHANGED"
    info("Owned") = owned
    If fp Is Nothing Then info("Fingerprint") = "REEVALUATE_AT_NEXT_BOOT" Else info("Fingerprint") = "RECORDED"
End Sub

Function CompleteAdaptive(root, prev, snap, plan, mode, txn, reserve, target)
    Dim info, errText, m
    Set info = NewDict()
    info("Mode") = mode: info("State") = Null: info("Owned") = Null: info("Fingerprint") = Null: info("Location") = Null
    info("Engine") = Null: info("EngineCopy") = Null: info("Task") = Null: info("Error") = Null
    If Not txn Is Nothing Then
        If txn("ExitCode") = 51 Then info("State") = "INTENT_KEPT_FOR_RECOVERY": Set CompleteAdaptive = info: Exit Function
    End If
    errText = ""
    On Error Resume Next
    CompleteStateInner root, prev, snap, plan, mode, txn, reserve, target, info
    If Err.Number <> 0 Then errText = Err.Description: If errText = "" Then errText = "Error " & Err.Number
    Err.Clear
    On Error GoTo 0
    If errText <> "" Then
        info("Error") = "State: " & errText
    ElseIf mode = "Install" Then
        Set m = InstallBootMechanism(root)
        info("Location") = m("Location"): info("Engine") = m("Engine"): info("EngineCopy") = m("EngineCopy"): info("Task") = m("Task")
        If Not IsNull(m("Error")) Then info("Error") = "Mechanism: " & m("Error")
    End If
    Set CompleteAdaptive = info
End Function

Sub WriteIntentInner(root, state, snap, target, reserveMiB)
    Dim owned, prevTarget
    owned = "0": prevTarget = ""
    If state("Valid") Then
        prevTarget = state("Fields")("TargetMiB")
        If state("Fields")("Enabled") = "1" Then
            If OwnedConfig(state("Fields"), snap("Config")) Then owned = "1"
        End If
    End If
    Call SaveAdaptiveState(root, NewStateFields("1", snap("MachineHash"), reserveMiB, snap("Config"), owned, target("Paging")("Value")(0), prevTarget, Nothing), state)
End Sub

Function TryWriteIntent(root, state, snap, target, reserveMiB)
    ' Adaptive intent before the first Windows write, so a crash right after it is recognised as WinSlim's own change.
    TryWriteIntent = ""
    On Error Resume Next
    WriteIntentInner root, state, snap, target, reserveMiB
    If Err.Number <> 0 Then TryWriteIntent = Err.Description: If TryWriteIntent = "" Then TryWriteIntent = "Error " & Err.Number
    Err.Clear
    On Error GoTo 0
End Function

Function BootStateChanged(state, bootState)
    ' Boot: the state read without the lock must be unchanged and still enabled (a restorer may have run meanwhile).
    BootStateChanged = True
    If Not state("Valid") Then Exit Function
    If StrNe(state("Text"), bootState("Text")) Then Exit Function
    If state("Fields")("Enabled") <> "1" Then Exit Function
    BootStateChanged = False
End Function

Function BootResult(mode, decision, code, fastPath)
    Dim d: Set d = NewDict()
    d("Mode") = mode: d("Decision") = decision: d("ExitCode") = code: d("Applied") = False: d("FastPath") = fastPath
    Set BootResult = d
End Function

Function InvokeStateRecovery(root, state, preview)
    ' Missing, corrupt or foreign state: nothing is assumed. The state is rebuilt only when the persisted configuration is
    ' already exactly the current G1+ size (no pagefile write); otherwise the boot check abstains without writing.
    Dim mode, snap, fresh, again, res
    If preview Then mode = "BootCheckPreview" Else mode = "BootCheck"
    If gFso.FileExists(root & "\pending.json") Then
        Set res = BootResult(mode, "RECOVERY_REQUIRED", 51, False): res("StateReason") = state("Reason"): res("Reasons") = Array("A previous transaction is unresolved")
        Set InvokeStateRecovery = res: Exit Function
    End If
    Set snap = ReadSnapshot(DEFAULT_RESERVE_MIB, "OTA")
    If snap("Plan")("Decision") <> "NO_CHANGE_ALREADY_CONFIGURED" Then
        Set res = BootResult(mode, "NO_CHANGE_STATE_UNVERIFIED", 30, False): res("StateReason") = state("Reason"): res("PlanDecision") = snap("Plan")("Decision")
        res("Reasons") = Array("Adaptive state is missing, corrupt or foreign and the persisted configuration is not the current G1+ size; nothing is assumed or changed")
        Set InvokeStateRecovery = res: Exit Function
    End If
    If preview Then
        Set res = BootResult(mode, "BOOT_PREVIEW_STATE_REBUILD", 0, False): res("StateReason") = state("Reason"): res("PCalculadoMiB") = snap("Plan")("PCalculadoMiB")
        Set InvokeStateRecovery = res: Exit Function
    End If
    root = NewStateDirectory()
    If Not AcquireLock(root) Then
        If gLockError <> "" Then Set res = BootResult(mode, "ERROR", 1, False): res("Reasons") = Array(gLockError) Else Set res = BootResult(mode, "NO_CHANGE_BUSY", 40, False)
        Set InvokeStateRecovery = res: Exit Function
    End If
    If gFso.FileExists(root & "\pending.json") Then Set InvokeStateRecovery = BootResult(mode, "RECOVERY_REQUIRED", 51, False): Exit Function
    Set again = ReadAdaptiveState(root)
    Set fresh = ReadSnapshot(DEFAULT_RESERVE_MIB, "OTA")
    If StrNe(NzText(again("Text")), NzText(state("Text"))) Or fresh("Plan")("Decision") <> "NO_CHANGE_ALREADY_CONFIGURED" Or fresh("ConfigHash") <> snap("ConfigHash") Or fresh("HardwareHash") <> snap("HardwareHash") Then
        Set InvokeStateRecovery = BootResult(mode, "NO_CHANGE_PRECONDITION_CHANGED", 40, False): Exit Function
    End If
    WriteAdaptiveState root, NewStateFields("1", fresh("MachineHash"), DEFAULT_RESERVE_MIB, fresh("Config"), "1", "", fresh("Plan")("PCalculadoMiB"), fresh("Fingerprint"))
    Set res = BootResult(mode, "BOOT_STATE_REBUILT", 0, False): res("StateReason") = state("Reason"): res("PCalculadoMiB") = fresh("Plan")("PCalculadoMiB")
    Set InvokeStateRecovery = res
End Function

Function NzText(v)
    If VarType(v) = vbString Then NzText = v Else NzText = ""
End Function

Function InvokeBootCheck(preview)
    ' Step A: minimal reads. Step B: unchanged -> exit with no write. Step C: relevant change -> the normal G1+ apply path
    ' (snapshot, guards, backup, transaction) under the shared lock. Step D: the process ends; nothing stays resident.
    Dim mode, root, state, quick, key, interrupted, reserve, snap, plan, r, res
    If preview Then mode = "BootCheckPreview" Else mode = "BootCheck"
    If Not IsAdmin() Then
        Set res = BootResult(mode, "NO_CHANGE_ADMIN_REQUIRED", 30, True): res("Reasons") = Array("The boot check runs as SYSTEM or as an elevated administrator")
        Set InvokeBootCheck = res: Exit Function
    End If
    root = StateDirPath()
    Set state = ReadAdaptiveState(root)
    If state("Valid") Then
        If state("Fields")("Enabled") = "0" Then Set InvokeBootCheck = BootResult(mode, "BOOT_POLICY_DISABLED", 0, True): Exit Function
    End If
    Set quick = ReadQuickInputs()
    If state("Valid") Then
        If state("Fields")("Machine") <> quick("Machine") Then Set state = NewInvalidState("STATE_FOREIGN_MACHINE", state("Text"))
    End If
    If Not state("Valid") Then Set InvokeBootCheck = InvokeStateRecovery(root, state, preview): Exit Function
    key = ConfigKey(quick("Config")): interrupted = False
    If key <> StateConfigKey(state("Fields")) Then
        If key = NextConfigKey(state("Fields")) Then
            interrupted = True
        Else
            Set res = BootResult(mode, "NO_CHANGE_EXTERNAL_CONFIGURATION", 30, True)
            res("Reasons") = Array("The persisted pagefile configuration is not the one WinSlim recorded; a manual or external change is never overwritten")
            Set InvokeBootCheck = res: Exit Function
        End If
    End If
    If Not interrupted Then
        If Not FingerprintChanged(state("Fields"), quick("Fingerprint")) Then Set InvokeBootCheck = BootResult(mode, "BOOT_NO_CHANGE", 0, True): Exit Function
    End If
    If state("Fields")("ReserveMiB") <> "" Then reserve = CDbl(state("Fields")("ReserveMiB")) Else reserve = DEFAULT_RESERVE_MIB
    If preview Then
        Set snap = ReadSnapshot(reserve, "OTA"): Set plan = ResolveAdaptivePlan(snap, "Boot", state)
        Set res = BootResult(mode, "BOOT_PREVIEW", plan("ExitCode"), False)
        res("PlanDecision") = plan("Decision"): res("PCalculadoMiB") = plan("PCalculadoMiB"): res("Interrupted") = interrupted: Set res("Snapshot") = snap
        Set InvokeBootCheck = res: Exit Function
    End If
    Set r = InvokeApply(reserve, "OTA", "Boot", state)
    r("Mode") = mode: r("FastPath") = False: r("Interrupted") = interrupted
    If r("Decision") = "NO_CHANGE_ALREADY_CONFIGURED" Then
        r("PlanDecision") = r("Decision"): r("ExitCode") = 0: r("Decision") = "BOOT_NO_CHANGE"
        If r.Exists("AdaptiveBoot") Then
            If r("AdaptiveBoot")("State") = "WRITTEN" Then r("Decision") = "BOOT_STATE_UPDATED"
        End If
    End If
    Set InvokeBootCheck = r
End Function

Function AcquireLockWait(root, seconds)
    ' The restorer waits briefly for a boot check in progress instead of failing at once.
    Dim i
    AcquireLockWait = False
    For i = 0 To seconds
        If AcquireLock(root) Then AcquireLockWait = True: Exit Function
        If gLockError <> "" Then Exit Function
        If i < seconds Then WScript.Sleep 1000
    Next
End Function

Sub DisableStateInner(root, locked, info)
    Dim st, machine
    root = NewStateDirectory()
    If Not AcquireLockWait(root, gLockWaitSeconds) Then
        If gLockError <> "" Then Err.Raise vbObjectError + 160, "disable", gLockError
        Err.Raise vbObjectError + 160, "disable", "Adaptive state is locked by another WinSlim operation"
    End If
    locked = True
    Set st = ReadAdaptiveState(root)
    If st("Valid") Then
        If st("Fields")("Enabled") = "0" Then info("State") = "ALREADY_DISABLED": Exit Sub
    End If
    machine = TryMachineHash()
    WriteAdaptiveState root, NewStateFields("0", machine, "", Nothing, "", "", "", Nothing)
    info("State") = "DISABLED"
End Sub

Function TryMachineHash()
    On Error Resume Next
    TryMachineHash = MachineHash()
    If Err.Number <> 0 Then TryMachineHash = ""
    Err.Clear
    On Error GoTo 0
End Function

Sub RemoveTaskInner(info)
    info("Task") = RemoveBootTask()
End Sub

Sub RemoveCopiesInner(copies, info)
    Dim c, n
    n = 0
    For Each c In copies
        If gFso.FileExists(c) Then gFso.DeleteFile c, True: n = n + 1
    Next
    If n > 0 Then info("EngineCopies") = "REMOVED" Else info("EngineCopies") = "ABSENT"
End Sub

Function DisableAdaptive()
    ' Restorer step, in this order: policy off (Enabled=0) under the shared lock, task removed, protected copies removed.
    ' A boot check already running re-reads the state under the same lock and stops on Enabled=0.
    Dim info, errs, root, copies, c, anyCopy, taskPresent, locked, en, ed
    Set info = NewDict(): info("State") = Null: info("Task") = Null: info("EngineCopies") = Null: info("Error") = Null
    errs = "": root = StateDirPath()
    copies = Array(root & "\WinSlim_SmartPageFile.vbs", root & "\WinSlim_SmartPageFile.cmd")
    taskPresent = True
    On Error Resume Next
    taskPresent = Not (BootTaskOrNothing(TaskService()) Is Nothing)
    en = Err.Number: ed = Err.Description: Err.Clear
    On Error GoTo 0
    If en <> 0 Then taskPresent = True: errs = errs & "Task query: " & ed & "; "
    anyCopy = False
    For Each c In copies
        If gFso.FileExists(c) Then anyCopy = True
    Next
    If Not taskPresent And Not gFso.FileExists(root & "\" & STATE_NAME) And Not anyCopy Then
        info("State") = "ABSENT": info("Task") = "ABSENT": info("EngineCopies") = "ABSENT"
        Set DisableAdaptive = info: Exit Function
    End If
    locked = False
    On Error Resume Next
    DisableStateInner root, locked, info
    en = Err.Number: ed = Err.Description: Err.Clear
    On Error GoTo 0
    If en <> 0 Then info("State") = "ERROR": errs = errs & "State: " & ed & "; "
    On Error Resume Next
    RemoveTaskInner info
    en = Err.Number: ed = Err.Description: Err.Clear
    On Error GoTo 0
    If en <> 0 Then info("Task") = "ERROR": errs = errs & "Task: " & ed & "; "
    If locked Then
        On Error Resume Next
        RemoveCopiesInner copies, info
        en = Err.Number: ed = Err.Description: Err.Clear
        On Error GoTo 0
        If en <> 0 Then info("EngineCopies") = "ERROR": errs = errs & "Engine copy: " & ed & "; "
    Else
        info("EngineCopies") = "KEPT_UNLOCKED"
    End If
    ReleaseLock
    If errs <> "" Then info("Error") = Left(errs, Len(errs) - 2)
    Set DisableAdaptive = info
End Function

Function AdaptiveStatus()
    ' Read-only status for previews. Without administrator rights the protected state cannot be read.
    Dim s, st, en
    Set s = NewDict(): s("State") = "UNREADABLE_WITHOUT_ADMIN": s("Enabled") = Null: s("Task") = "UNKNOWN"
    On Error Resume Next
    If IsAdmin() Then
        Set st = ReadAdaptiveState(StateDirPath())
        If Err.Number <> 0 Then
            s("State") = "UNREADABLE": Err.Clear
        ElseIf st("Valid") Then
            s("State") = "VALID": s("Enabled") = (st("Fields")("Enabled") = "1")
        Else
            s("State") = st("Reason")
        End If
    End If
    If BootTaskOrNothing(TaskService()) Is Nothing Then s("Task") = "ABSENT" Else s("Task") = "PRESENT"
    If Err.Number <> 0 Then s("Task") = "UNREADABLE"
    Err.Clear
    On Error GoTo 0
    Set AdaptiveStatus = s
End Function

Function InvokeApply(reserveMiB, context, adaptive, bootState)
    Dim snap, root, pending, fresh, size, target, runId, stamp, backup, journalPath, payload, rec, recJson, marker, txn, res
    Dim plan, freshPlan, recordable, state, info, intentErr
    If Not IsAdmin() Then Set InvokeApply = SimpleResult("NO_CHANGE_ADMIN_REQUIRED", 30, "Applied", False, Array("Elevation is required for apply; no automatic elevation")): Exit Function
    Set snap = ReadSnapshot(reserveMiB, context)
    ' An unresolved transaction takes precedence over any plan result, including idempotent ones (CHATGPT-CODEX-GPT6-0036 a).
    Dim existingPending: existingPending = StateDirPath() & "\pending.json"
    If gFso.FileExists(existingPending) Then
        Set res = SimpleResult("RECOVERY_REQUIRED", 51, "Applied", False, Array("A previous transaction is unresolved"))
        res("PendingRecord") = existingPending
        Set InvokeApply = res: Exit Function
    End If
    Set plan = ResolveAdaptivePlan(snap, adaptive, bootState)
    recordable = StateRecordable(plan("Decision"), adaptive)
    If plan("ExitCode") <> 0 And Not recordable Then
        Set res = SimpleResult(plan("Decision"), plan("ExitCode"), "Applied", False, Null)
        Set res("Snapshot") = snap
        Set InvokeApply = res: Exit Function
    End If
    root = NewStateDirectory()
    If Not AcquireLock(root) Then
        If gLockError <> "" Then
            Set InvokeApply = SimpleResult("ERROR", 1, "Applied", False, Array(gLockError))
        Else
            Set InvokeApply = SimpleResult("NO_CHANGE_BUSY", 40, "Applied", False, Array("A shared lock exists; no automatic stale-lock deletion"))
        End If
        Exit Function
    End If
    pending = root & "\pending.json"
    If gFso.FileExists(pending) Then
        Set res = SimpleResult("RECOVERY_REQUIRED", 51, "Applied", False, Array("A previous transaction is unresolved"))
        res("PendingRecord") = pending
        Set InvokeApply = res: Exit Function
    End If
    Set state = ReadAdaptiveState(root)
    If adaptive = "Boot" Then
        If BootStateChanged(state, bootState) Then Set InvokeApply = SimpleResult("NO_CHANGE_PRECONDITION_CHANGED", 40, "Applied", False, Array("Adaptive state changed or was disabled before the boot update")): Exit Function
    End If
    ' Recollect immediately before backing up: hardware/configuration and target must still agree.
    Set fresh = ReadSnapshot(reserveMiB, context)
    Set freshPlan = ResolveAdaptivePlan(fresh, adaptive, bootState)
    If fresh("ConfigHash") <> snap("ConfigHash") Or fresh("HardwareHash") <> snap("HardwareHash") Or freshPlan("ExitCode") <> plan("ExitCode") Or freshPlan("Decision") <> plan("Decision") Or freshPlan("PCalculadoMiB") <> plan("PCalculadoMiB") Then
        Set res = SimpleResult("NO_CHANGE_PRECONDITION_CHANGED", 40, "Applied", False, Null)
        Set res("Snapshot") = fresh
        Set InvokeApply = res: Exit Function
    End If
    Set snap = fresh: Set plan = freshPlan
    size = plan("PCalculadoMiB")
    Set target = MakeConfig(False, True, "MultiString", Array(snap("TargetPath") & " " & JNum(size) & " " & JNum(size)))
    If plan("ExitCode") <> 0 Then
        ' Nothing to write in Windows: only the minimal state (and, when installing, the boot mechanism) is updated.
        Set info = CompleteAdaptive(root, state, snap, plan, adaptive, Nothing, reserveMiB, target)
        Set res = SimpleResult(plan("Decision"), plan("ExitCode"), "Applied", False, Null)
        res("PCalculadoMiB") = size: Set res("Snapshot") = snap: Set res("AdaptiveBoot") = info
        Set InvokeApply = res: Exit Function
    End If
    runId = NewRunId(): stamp = UtcStamp()
    backup = root & "\" & stamp & "-" & runId & "-vbs-backup.json"
    journalPath = root & "\" & stamp & "-" & runId & "-vbs-journal.jsonl"
    Set payload = NewDict()
    payload("ToolVersion") = TOOL_VERSION: payload("Implementation") = "vbs": payload("CreatedUtc") = UtcIso(): payload("RunId") = runId
    payload("MachineHash") = snap("MachineHash"): payload("HardwareHash") = snap("HardwareHash"): payload("ApplyBootId") = snap("BootId")
    Set payload("Original") = snap("Config"): Set payload("Target") = target: Set payload("Snapshot") = snap
    payload("ReserveMiB") = CDbl(reserveMiB): payload("Context") = context
    payload("SourceHash") = Sha256Hex(ReadTextFile(WScript.ScriptFullName))
    If adaptive = "Boot" Then payload("Trigger") = "BootCheck" Else payload("Trigger") = "Apply"
    Set rec = NewDict()
    rec("Schema") = "winslim.smartpagefile.backup.v1": Set rec("Payload") = payload: rec("Checksum") = Sha256Hex(ToJson(payload))
    recJson = ToJson(rec)
    WriteTextFile backup, recJson, False
    If ReadTextFile(backup) <> recJson Then Err.Raise vbObjectError + 90, "apply", "Backup re-read mismatch"
    Call ReadBackup(backup) ' Verify complete durable backup before any Windows configuration write.
    intentErr = TryWriteIntent(root, state, snap, target, reserveMiB)
    If intentErr <> "" And adaptive = "Boot" Then
        Set res = SimpleResult("ERROR", 1, "Applied", False, Array("Adaptive intent could not be recorded; no configuration was changed: " & intentErr))
        res("BackupPath") = backup
        Set InvokeApply = res: Exit Function
    End If
    Set marker = NewDict(): marker("RunId") = runId: marker("Backup") = backup: marker("Journal") = journalPath: marker("CreatedUtc") = UtcIso()
    WriteTextFile pending, ToJson(marker), False
    Set txn = ConfigTransaction(snap("Config"), target, journalPath)
    Select Case txn("ExitCode")
        Case 0, 10, 40, 50
            Dim mk: Set mk = JsonParse(ReadTextFile(pending))
            If GetVal(mk, "RunId") = runId Then gFso.DeleteFile pending, True
    End Select
    Set info = CompleteAdaptive(root, state, snap, plan, adaptive, txn, reserveMiB, target)
    If intentErr <> "" Then
        If IsNull(info("Error")) Then info("Error") = "Intent: " & intentErr Else info("Error") = "Intent: " & intentErr & "; " & info("Error")
    End If
    Set res = NewDict()
    res("Decision") = txn("Decision"): res("ExitCode") = txn("ExitCode"): res("Applied") = (txn("ExitCode") = 10)
    res("ActiveVerified") = False: res("RequiresRestart") = (txn("ExitCode") = 10): res("PCalculadoMiB") = size: res("PlanDecision") = plan("Decision")
    res("BackupPath") = backup: res("JournalPath") = journalPath: Set res("Transaction") = txn
    If gFso.FileExists(pending) Then res("PendingRecord") = pending Else res("PendingRecord") = Null
    Set res("AdaptiveBoot") = info
    Set InvokeApply = res
End Function

Function InvokeRestore(backupPath)
    Dim rec, p, snap, originalCanon, currentCanon, targetCanon, root, pending, owned, marker, possible, cfg, journalPath, txn, res
    If Not IsAdmin() Then Set InvokeRestore = SimpleResult("NO_CHANGE_ADMIN_REQUIRED", 30, "Restored", False, Null): Exit Function
    ' Explicit scope check (CHATGPT-CODEX-GPT6-0075): this optional path does not rely on the hardware hash alone.
    Dim rsd: rsd = UCase(CStr(CimFirst("Win32_OperatingSystem").SystemDrive))
    If rsd <> MANAGED_DRIVE Then Set InvokeRestore = SimpleResult("NO_CHANGE_UNSUPPORTED_VOLUME", 30, "Restored", False, Array("WinSlim manages only C:\pagefile.sys; the Windows drive is " & rsd)): Exit Function
    Set rec = ReadBackup(backupPath): Set p = rec("Payload")
    root = NewStateDirectory()
    If Not AcquireLock(root) Then
        If gLockError <> "" Then
            Set InvokeRestore = SimpleResult("ERROR", 1, "Restored", False, Array(gLockError))
        Else
            Set InvokeRestore = SimpleResult("NO_CHANGE_BUSY", 40, "Restored", False, Null)
        End If
        Exit Function
    End If
    Set snap = ReadSnapshot(CDbl(p("ReserveMiB")), CStr(p("Context")))
    If snap("HardwareHash") <> p("HardwareHash") Then Err.Raise vbObjectError + 91, "restore", "Hardware/dump context changed: restoring this backup requires review"
    originalCanon = ConfigCanon(p("Original")): currentCanon = ConfigCanon(snap("Config")): targetCanon = ConfigCanon(p("Target"))
    If currentCanon = originalCanon Then
        ' Already original: clear only the pending marker of this exact run, under the lock (CHATGPT-CODEX-GPT6-0036 b).
        If gFso.FileExists(root & "\pending.json") Then
            Set marker = JsonParse(ReadTextFile(root & "\pending.json"))
            If Not StrNe(GetVal(marker, "RunId"), CStr(p("RunId"))) Then gFso.DeleteFile root & "\pending.json", True
        End If
        Set res = SimpleResult("NO_CHANGE_ALREADY_RESTORED", 0, "Restored", True, Array("Configuration already equals backup; active state not certified"))
        res("ActiveVerified") = False
        Set InvokeRestore = res: Exit Function
    End If
    pending = root & "\pending.json"
    owned = (currentCanon = targetCanon)
    If Not owned And gFso.FileExists(pending) Then
        Set marker = JsonParse(ReadTextFile(pending))
        If GetVal(marker, "RunId") = p("RunId") Then
            Set possible = NewList()
            ListAddObj possible, MakeConfig(False, p("Original")("Paging")("Present"), p("Original")("Paging")("Kind"), p("Original")("Paging")("Value"))
            ListAddObj possible, MakeConfig(False, True, "MultiString", Array())
            ListAddObj possible, MakeConfig(False, False, Null, Null)
            ListAddObj possible, MakeConfig(False, True, "MultiString", Array(p("Snapshot")("TargetPath") & " 0 0"))
            For Each cfg In possible.Items
                If ConfigCanon(cfg) = currentCanon Then owned = True
            Next
        End If
    End If
    If Not owned Then Set InvokeRestore = SimpleResult("NO_CHANGE_EXTERNAL_CONFIGURATION", 40, "Restored", False, Array("Current configuration is neither our target nor a recognized interrupted state; refusing overwrite")): Exit Function
    journalPath = root & "\" & UtcStamp() & "-" & NewRunId() & "-vbs-restore.jsonl"
    Set txn = ConfigTransaction(snap("Config"), p("Original"), journalPath)
    If (txn("ExitCode") = 0 Or txn("ExitCode") = 10) And gFso.FileExists(pending) Then
        Set marker = JsonParse(ReadTextFile(pending))
        If GetVal(marker, "RunId") = p("RunId") Then gFso.DeleteFile pending, True
    End If
    Set res = NewDict()
    res("Decision") = txn("Decision"): res("ExitCode") = txn("ExitCode"): res("Restored") = (txn("ExitCode") = 0 Or txn("ExitCode") = 10)
    res("ActiveVerified") = False: res("RequiresRestart") = (txn("ExitCode") = 10): res("BackupPath") = backupPath: res("JournalPath") = journalPath
    Set res("Transaction") = txn
    Set InvokeRestore = res
End Function

Function PolicyRestoreTarget()
    Set PolicyRestoreTarget = MakeConfig(False, True, "MultiString", Array(MANAGED_DRIVE & "\pagefile.sys 0 0"))
End Function

Function PolicyRestoreDecision()
    ' Read-only decision shared by the preview and by the re-check under the lock (COORD-0013 restore policy).
    ' Accepted sources: Windows on C:, no temporary pagefile, at most one active pagefile and it is C:\pagefile.sys,
    ' and exactly one PagingFiles entry (REG_MULTI_SZ) that is C:\pagefile.sys (fixed, expandable or "0 0") or
    ' "?:\pagefile.sys" (global management, or the intermediate state of an interrupted change). Anything else -> 30.
    Dim d, managed, reasons, os, systemDrive, config, issues, spec, specErr, s, files, f, tempReg, already, writes
    managed = LCase(MANAGED_DRIVE & "\pagefile.sys")
    Set reasons = NewList()
    Set d = NewDict(): d("Decision") = "NO_CHANGE_UNSUPPORTED_TOPOLOGY"
    Set os = CimFirst("Win32_OperatingSystem")
    systemDrive = UCase(CStr(os.SystemDrive))
    If systemDrive <> MANAGED_DRIVE Then
        d("Decision") = "NO_CHANGE_UNSUPPORTED_VOLUME"
        ListAdd reasons, "WinSlim manages only C:\pagefile.sys; the Windows drive is " & systemDrive
    End If
    Set config = GetConfig()
    Set issues = NewList()
    Set spec = PagingSpecFromConfig(config("Paging"), issues, specErr)
    If specErr <> "" Then ListAdd issues, specErr
    For Each s In issues.Items
        ListAdd reasons, s
    Next
    already = False
    If issues.Count = 0 Then
        If spec.Count <> 1 Then
            ListAdd reasons, "PagingFiles must contain exactly one entry, for C:\pagefile.sys"
        Else
            Set s = spec.Item(0)
            If s("Mode") <> "GLOBAL_AUTO" Then
                If LCase(s("Path")) <> managed Then
                    ListAdd reasons, "The configured pagefile is not C:\pagefile.sys; other volumes are never modified"
                ElseIf s("Mode") = "VOLUME_AUTO" And Not config("Auto") Then
                    already = True ' semantic match (paths are case-insensitive): no write needed
                End If
            End If
        End If
    End If
    Set files = CimAll("Win32_PageFileUsage", "")
    ' More than one active entry is refused even if a faulty query repeats the same name (CHATGPT-CODEX-GPT6-0071).
    If files.Count > 1 Then ListAdd reasons, "More than one active pagefile is reported; other volumes are never modified"
    For Each f In files.Items
        If VarType(f.TempPageFile) <> vbBoolean Then
            ListAdd reasons, "Unknown temporary-pagefile state"
        ElseIf f.TempPageFile Then
            ListAdd reasons, "A temporary pagefile is active; restart Windows before restoring"
        End If
        If LCase(CStr(f.Name & "")) <> managed Then ListAdd reasons, "An active pagefile is outside C:\pagefile.sys; other volumes are never modified"
    Next
    Set tempReg = RegRead(MM_KEY, "TempPageFile")
    If tempReg("Present") Then
        If tempReg("Kind") <> "DWord" Then
            ListAdd reasons, "Invalid temporary-pagefile registry state"
        ElseIf CDbl(tempReg("Value")) <> 0 Then
            ListAdd reasons, "Temporary-pagefile registry state is set; restart Windows before restoring"
        End If
    End If
    writes = 0
    If reasons.Count > 0 Then
        d("ExitCode") = 30: already = False
    Else
        d("ExitCode") = 0
        If already Then
            d("Decision") = "NO_CHANGE_ALREADY_RESTORED"
        Else
            d("Decision") = "PLAN_RESTORE_POLICY"
            If config("Auto") Then writes = 2 Else writes = 1
        End If
    End If
    d("Reasons") = reasons.Items: d("Already") = already: d("WritesPlanned") = writes
    Set d("Configuration") = config: Set d("Target") = PolicyRestoreTarget()
    Set PolicyRestoreDecision = d
End Function

Function InvokePolicyRestore(preview)
    ' 0.3.0: Adaptive Boot is switched off before the pagefile is touched, whatever the restore decision is, so no later
    ' boot check can impose G1+ again. Disabling never enables anything.
    Dim res, adaptive
    If preview Then
        Set res = InvokePolicyRestoreCore(True)
        Set res("AdaptiveBoot") = AdaptiveStatus()
        Set InvokePolicyRestore = res: Exit Function
    End If
    If Not IsAdmin() Then Set InvokePolicyRestore = SimpleResult("NO_CHANGE_ADMIN_REQUIRED", 30, "Restored", False, Array("Elevation is required for restore")): Exit Function
    Set adaptive = DisableAdaptive()
    Set res = InvokePolicyRestoreCore(False)
    Set res("AdaptiveBoot") = adaptive
    If StrNe(adaptive("Task"), "REMOVED") And StrNe(adaptive("Task"), "ABSENT") Then
        If res("ExitCode") = 0 Or res("ExitCode") = 10 Then
            res("Decision") = "RECOVERY_REQUIRED": res("ExitCode") = 51
            If res.Exists("Reasons") Then
                res("Reasons") = AppendArr(res("Reasons"), "Adaptive Boot task could not be removed; review it (the policy state is disabled when State reports DISABLED)")
            Else
                res("Reasons") = Array("Adaptive Boot task could not be removed; review it (the policy state is disabled when State reports DISABLED)")
            End If
        End If
    End If
    Set InvokePolicyRestore = res
End Function

Function InvokePolicyRestoreCore(preview)
    ' WinSlim restore policy (COORD-0013): AutomaticManagedPagefile = False and PagingFiles = "C:\pagefile.sys 0 0", so
    ' Windows manages the size of C:\pagefile.sys only. It never enables global management and never touches another
    ' volume. preview = True reports the decision without writing anything.
    Dim flag, d, d2, res, root, pending, hadPending, previousPending, runId, stamp, backup, journalPath, payload, rec, recJson, marker, txn
    flag = "Restored"
    If Not preview And Not IsAdmin() Then Set InvokePolicyRestoreCore = SimpleResult("NO_CHANGE_ADMIN_REQUIRED", 30, flag, False, Array("Elevation is required for restore")): Exit Function
    Set d = PolicyRestoreDecision()
    If d("ExitCode") <> 0 Then
        Set res = SimpleResult(d("Decision"), 30, flag, False, d("Reasons"))
        Set res("Configuration") = d("Configuration"): Set res("Target") = d("Target")
        Set InvokePolicyRestoreCore = res: Exit Function
    End If
    If preview Then
        If d("Already") Then
            Set res = SimpleResult(d("Decision"), 0, flag, False, Array("Preview only: the WinSlim policy is already configured"))
        Else
            Set res = SimpleResult(d("Decision"), 0, flag, False, Array("Preview only: no change made"))
        End If
        res("Mode") = "PolicyRestorePreview": res("WritesPlanned") = d("WritesPlanned")
        Set res("Configuration") = d("Configuration"): Set res("Target") = d("Target")
        Set InvokePolicyRestoreCore = res: Exit Function
    End If
    If d("Already") And Not gFso.FileExists(StateDirPath() & "\pending.json") Then
        Set res = SimpleResult("NO_CHANGE_ALREADY_RESTORED", 0, flag, True, Array("The WinSlim policy is already configured; active state not certified"))
        res("ActiveVerified") = False: res("RequiresRestart") = False
        Set InvokePolicyRestoreCore = res: Exit Function
    End If
    root = NewStateDirectory()
    If Not AcquireLock(root) Then
        If gLockError <> "" Then
            Set InvokePolicyRestoreCore = SimpleResult("ERROR", 1, flag, False, Array(gLockError))
        Else
            Set InvokePolicyRestoreCore = SimpleResult("NO_CHANGE_BUSY", 40, flag, False, Array("A shared lock exists; no automatic stale-lock deletion"))
        End If
        Exit Function
    End If
    ' The whole decision is repeated under the lock: it must still describe the configuration that is about to change.
    Set d2 = PolicyRestoreDecision()
    If d2("ExitCode") <> 0 Or ConfigCanon(d2("Configuration")) <> ConfigCanon(d("Configuration")) Or d2("Already") <> d("Already") Then
        Set InvokePolicyRestoreCore = SimpleResult("NO_CHANGE_PRECONDITION_CHANGED", 40, flag, False, Array("Configuration changed during the restore decision"))
        Exit Function
    End If
    pending = root & "\pending.json": hadPending = gFso.FileExists(pending): previousPending = Null
    If hadPending Then previousPending = ReadTextFile(pending)
    ' Durable record of the configuration found (and of an interrupted apply's pending marker, if any), verified before
    ' any Windows configuration write, as in apply.
    runId = NewRunId(): stamp = UtcStamp()
    backup = root & "\" & stamp & "-" & runId & "-vbs-policy-backup.json"
    journalPath = root & "\" & stamp & "-" & runId & "-vbs-policy-restore.jsonl"
    Set payload = NewDict()
    payload("ToolVersion") = TOOL_VERSION: payload("Implementation") = "vbs": payload("Operation") = "RestorePolicy"
    payload("CreatedUtc") = UtcIso(): payload("RunId") = runId: payload("MachineHash") = MachineHash()
    Set payload("Original") = d2("Configuration"): Set payload("Target") = d2("Target")
    payload("PreviousPending") = previousPending
    payload("SourceHash") = Sha256Hex(ReadTextFile(WScript.ScriptFullName))
    Set rec = NewDict()
    rec("Schema") = "winslim.smartpagefile.policy-backup.v1": Set rec("Payload") = payload: rec("Checksum") = Sha256Hex(ToJson(payload))
    recJson = ToJson(rec)
    WriteTextFile backup, recJson, False
    If ReadTextFile(backup) <> recJson Then Err.Raise vbObjectError + 90, "restore", "Policy backup re-read mismatch"
    ' A pending marker left by an interrupted apply stays in place (it keeps blocking apply) until the policy is verified;
    ' otherwise this run writes its own marker, exactly as apply does.
    If Not hadPending Then
        Set marker = NewDict(): marker("RunId") = runId: marker("Backup") = backup: marker("Journal") = journalPath
        marker("Operation") = "RestorePolicy": marker("CreatedUtc") = UtcIso()
        WriteTextFile pending, ToJson(marker), False
    End If
    If d2("Already") Then
        Set txn = TxnResult("ALREADY_PERSISTED", 0, 0, False, Null)
    Else
        Set txn = ConfigTransaction(d2("Configuration"), d2("Target"), journalPath)
    End If
    Set res = NewDict()
    If txn("ExitCode") = 0 Then res("Decision") = "NO_CHANGE_ALREADY_RESTORED" Else res("Decision") = txn("Decision")
    res("ExitCode") = txn("ExitCode"): res("Restored") = (txn("ExitCode") = 0 Or txn("ExitCode") = 10)
    res("ActiveVerified") = False: res("RequiresRestart") = (txn("ExitCode") = 10)
    res("BackupPath") = backup: res("JournalPath") = journalPath: Set res("Transaction") = txn
    If hadPending Then
        If txn("ExitCode") = 0 Or txn("ExitCode") = 10 Then ClearPendingMarker pending, previousPending, res
    Else
        Select Case txn("ExitCode")
            Case 0, 10, 40, 50
                Dim mk: Set mk = JsonParse(ReadTextFile(pending))
                If GetVal(mk, "RunId") = runId Then gFso.DeleteFile pending, True
        End Select
    End If
    If gFso.FileExists(pending) Then res("PendingRecord") = pending Else res("PendingRecord") = Null
    Set InvokePolicyRestoreCore = res
End Function

Sub ClearPendingMarker(pending, expectedText, res)
    ' Removes the marker of an interrupted apply after the policy is persisted and verified, under the lock, only if it is
    ' still the record saved in the policy backup. A changed record is preserved; any failure is RECOVERY_REQUIRED (51),
    ' never hidden behind a success code.
    Dim failure
    failure = ""
    On Error Resume Next
    If ReadTextFile(pending) <> expectedText Then
        failure = "Pending record changed during restore; preserved for review"
    Else
        gFso.DeleteFile pending, True
        If Err.Number <> 0 Or gFso.FileExists(pending) Then failure = "The pending marker of an interrupted apply could not be removed"
    End If
    If Err.Number <> 0 And failure = "" Then failure = "Pending record could not be read"
    Err.Clear
    On Error GoTo 0
    If failure <> "" Then
        res("PendingCleared") = False
        res("Decision") = "RECOVERY_REQUIRED": res("ExitCode") = 51
        res("Reasons") = Array("The WinSlim policy is persisted, but: " & failure & " (" & pending & ")")
    Else
        res("PendingCleared") = True
    End If
End Sub

Function InvokeVerify(backupPath)
    Dim p, snap, role, activeOk, inp, res
    Set p = ReadBackup(backupPath)("Payload")
    Set snap = ReadSnapshot(CDbl(p("ReserveMiB")), CStr(p("Context")))
    If snap("HardwareHash") <> p("HardwareHash") Or UBound(snap("CaptureIssues")) >= 0 Then
        Set res = SimpleResult("NO_CHANGE_VERIFY_CONTEXT", 30, "ActiveVerified", False, Null): Set res("Snapshot") = snap
        Set InvokeVerify = res: Exit Function
    End If
    If snap("ConfigHash") = Sha256Hex(ConfigCanon(p("Target"))) Then
        role = "Target"
    ElseIf snap("ConfigHash") = Sha256Hex(ConfigCanon(p("Original"))) Then
        role = "Original"
    Else
        role = "Other"
    End If
    If role = "Other" Then Set InvokeVerify = SimpleResult("NO_CHANGE_VERIFY_CONFIGURATION", 40, "ActiveVerified", False, Null): Exit Function
    If role = "Target" And snap("BootId") = p("ApplyBootId") Then
        Set res = SimpleResult("PENDING_RESTART", 10, "ActiveVerified", False, Null): res("RequiresRestart") = True
        Set InvokeVerify = res: Exit Function
    End If
    activeOk = False
    Set inp = snap("Input")
    If Not inp("TempPageFile") Then
        If role = "Target" Then
            activeOk = (inp("Topology") = "CUSTOM_FIXED" And inp("AllocatedMiB") = CDbl(p("Snapshot")("Plan")("PCalculadoMiB")))
        ElseIf inp("Topology") = "GLOBAL_AUTO" Or inp("Topology") = "VOLUME_AUTO" Then
            activeOk = (inp("AllocatedMiB") > 0)
        ElseIf Left(inp("Topology"), 7) = "CUSTOM_" Then
            activeOk = (inp("AllocatedMiB") >= inp("CurrentInitialMiB") And inp("AllocatedMiB") <= inp("CurrentMaximumMiB"))
        End If
    End If
    Set res = NewDict()
    If activeOk Then res("Decision") = "VERIFIED_" & UCase(role): res("ExitCode") = 0 Else res("Decision") = "NO_CHANGE_ACTIVE_STATE_MISMATCH": res("ExitCode") = 30
    res("ActiveVerified") = activeOk: res("VerifiedRole") = role: Set res("Snapshot") = snap
    res("Scope") = "Persisted and active pagefile state; no crash dump or performance benchmark performed"
    Set InvokeVerify = res
End Function

' ============================================================ self-test (read-only with respect to Windows configuration;
' it reads WMI for the ACL check and only creates/deletes its own exclusive folder under %TEMP%)
Function SelfTest()
    Dim res, checks, ok, rt, d
    Set res = NewDict(): Set checks = NewList(): ok = True
    ok = ok And CheckEq(checks, "sha256('')", Sha256Hex(""), "E3B0C44298FC1C149AFBF4C8996FB92427AE41E4649B934CA495991B7852B855")
    ok = ok And CheckEq(checks, "sha256('abc')", Sha256Hex("abc"), "BA7816BF8F01CFEA414140DE5DAE2223B00361A396177A9CB410FF61F20015AD")
    ok = ok And CheckEq(checks, "sha256(448-bit)", Sha256Hex("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq"), "248D6A61D20638B8E5C026930C3E6039A33CE45964FF2167F6ECEDD419DB06C1")
    rt = "{""a"":1,""b"":[true,false,null],""c"":""x\""y\\z"",""d"":{""e"":-2.5,""f"":[]},""g"":68087607296}"
    ok = ok And CheckEq(checks, "json round-trip", ToJson(JsonParse(rt)), rt)
    ok = ok And CheckEq(checks, "ceil", JNum(CeilD(119209.29) + CeilD(33025)), "152235")
    Set d = NewDict()
    d("InstallationContext") = "CleanInstall": d("Is64Bit") = True: d("RamMiB") = 16384: d("VolumeTotalMiB") = 1048576
    d("DiskFreeMiB") = 900000: d("DiskReserveMiB") = 51200: d("Topology") = "GLOBAL_AUTO": d("TempPageFile") = False
    d("CurrentInitialMiB") = Null: d("CurrentMaximumMiB") = Null: d("AllocatedMiB") = 4096: d("CommitLimitMiB") = 20480
    d("DumpSetting") = 7: d("FilterPages") = False: d("DedicatedDumpVerified") = False: d("PagefileOnSystemVolume") = True
    ok = ok And CheckEq(checks, "plan 16 GiB / 1 TiB", JNum(GetPlan(d)("PCalculadoMiB")) & "/" & GetPlan(d)("Decision"), "32768/PLAN_FIXED")
    ' Lock and foreign-backup semantics in an exclusive %TEMP% folder (no Windows configuration involved).
    Dim tempRoot, tdir
    tempRoot = gFso.GetAbsolutePathName(gSh.ExpandEnvironmentStrings("%TEMP%"))
    tdir = tempRoot & "\spf-vbs-selftest-" & NewRunId()
    gFso.CreateFolder tdir ' fails if it already exists: the folder is exclusively ours
    ok = ok And CheckEq(checks, "lock acquire", CStr(AcquireLock(tdir)), "True")
    ok = ok And CheckEq(checks, "lock exclusive (second owner refused)", CStr(AcquireLock(tdir)) & "/" & CStr(gLockError = ""), "False/True")
    ReleaseLock
    ok = ok And CheckEq(checks, "lock released by owner", CStr(gFso.FileExists(tdir & "\apply.lock")), "False")
    ok = ok And CheckEq(checks, "lock leaves no temporary file", CStr(gFso.GetFolder(tdir).Files.Count), "0")
    WriteTextFile tdir & "\apply.lock", "cmd-other-owner", False
    gLockPath = tdir & "\apply.lock": gLockToken = "vbs-not-the-owner"
    ReleaseLock
    ok = ok And CheckEq(checks, "foreign lock never deleted", CStr(gFso.FileExists(tdir & "\apply.lock")), "True")
    gFso.DeleteFile tdir & "\apply.lock", True
    WriteTextFile tdir & "\foreign.json", "{""Schema"":""winslim.smartpagefile.backup.v1"",""Payload"":{""ToolVersion"":""0.1.0""},""Checksum"":""X""}", False
    ok = ok And CheckEq(checks, "foreign backup rejected before use", TryReadBackupError(tdir & "\foreign.json"), "foreign")
    ok = ok And CheckEq(checks, "ACL check rejects inherited/foreign ACEs", CStr(AclProblem(tdir, False) <> ""), "True")
    ok = ok And CheckEq(checks, "self-test folder cleaned safely", SafeRemoveSelfTestDir(tdir, tempRoot), "removed")
    ok = ok And CheckEq(checks, "global auto entry case-insensitive", ParseSpec(Array("?:\PAGEFILE.SYS")).Item(0)("Mode"), "GLOBAL_AUTO")
    ' 0.3.0 Adaptive Boot: state format, fingerprint tolerance, configuration keys and task XML (no Windows writes).
    Dim sf, stx, fpA, fpB, cfg, xd, act, nsDecl, k
    Set cfg = MakeConfig(False, True, "MultiString", Array("C:\pagefile.sys 32768 32768"))
    Set fpA = NewDict(): fpA("VisibleMiB") = "16384": fpA("InstalledMiB") = "16384": fpA("VolumeBytes") = "549755813888": fpA("Dump") = "0": fpA("Dedicated") = "0"
    Set sf = NewStateFields("1", String(64, "A"), 16384, cfg, "1", "", 32768, fpA)
    sf("UpdatedUtc") = "2026-11-14T00:00:00Z": sf("Writer") = "selftest"
    stx = StateText(sf)
    ok = ok And CheckEq(checks, "state text known answer (shared with .cmd)", Sha256Hex(stx), "2CBA69586693D3FEFD6F89140500EE0780549E5CF201476145C35A181A49A400")
    ok = ok And CheckEq(checks, "state round-trip", CStr(ParseStateText(stx)("Valid")) & "/" & CStr(StateText(ParseStateText(stx)("Fields")) = stx), "True/True")
    ok = ok And CheckEq(checks, "state tampering detected", ParseStateText(Replace(stx, "TargetMiB=32768", "TargetMiB=32769"))("Reason"), "STATE_CHECKSUM_MISMATCH")
    ok = ok And CheckEq(checks, "state truncation detected", ParseStateText(Left(stx, Len(stx) - 3))("Reason"), "STATE_CORRUPT")
    ok = ok And CheckEq(checks, "configuration key", ConfigKey(cfg), "0|MultiString|C:\pagefile.sys 32768 32768")
    Set fpB = NewDict(): For Each k In fpA.Keys: fpB(k) = fpA(k): Next
    fpB("VisibleMiB") = "16284"
    ok = ok And CheckEq(checks, "fingerprint ignores -100 MiB drift", CStr(FingerprintChanged(sf, fpB)), "False")
    fpB("VisibleMiB") = "16084"
    ok = ok And CheckEq(checks, "fingerprint detects -300 MiB", CStr(FingerprintChanged(sf, fpB)), "True")
    fpB("VisibleMiB") = "16384": fpB("InstalledMiB") = "32768"
    ok = ok And CheckEq(checks, "fingerprint detects installed capacity change", CStr(FingerprintChanged(sf, fpB)), "True")
    fpB("InstalledMiB") = "0"
    ok = ok And CheckEq(checks, "fingerprint ignores unknown installed capacity", CStr(FingerprintChanged(sf, fpB)), "False")
    sf("Dump") = "7": fpB("Dump") = "7": fpB("VisibleMiB") = "16484"
    ok = ok And CheckEq(checks, "fingerprint detects +100 MiB with R-dependent dump", CStr(FingerprintChanged(sf, fpB)), "True")
    Set act = TaskAction("C:\ProgramData\WinSlim\SmartPageFile\WinSlim_SmartPageFile.vbs")
    Set xd = CreateObject("Msxml2.DOMDocument.6.0"): xd.async = False
    nsDecl = "xmlns:t='http://schemas.microsoft.com/windows/2004/02/mit/task'"
    If xd.loadXML(TaskXml(act)) Then
        xd.setProperty "SelectionNamespaces", nsDecl
        ok = ok And CheckEq(checks, "task XML boot trigger delay", xd.selectSingleNode("//t:BootTrigger/t:Delay").text, "PT45S")
        ok = ok And CheckEq(checks, "task XML principal", xd.selectSingleNode("//t:Principal/t:UserId").text & "/" & xd.selectSingleNode("//t:Principal/t:LogonType").text, "S-1-5-18/ServiceAccount")
        ok = ok And CheckEq(checks, "task XML action", xd.selectSingleNode("//t:Exec/t:Arguments").text, "//B //NoLogo ""C:\ProgramData\WinSlim\SmartPageFile\WinSlim_SmartPageFile.vbs"" --boot-check")
        ok = ok And CheckEq(checks, "task XML conditions", xd.selectSingleNode("//t:Settings/t:MultipleInstancesPolicy").text & "/" & xd.selectSingleNode("//t:Settings/t:DisallowStartIfOnBatteries").text & "/" & xd.selectSingleNode("//t:Settings/t:WakeToRun").text & "/" & xd.selectSingleNode("//t:Settings/t:ExecutionTimeLimit").text, "IgnoreNew/false/false/PT10M")
    Else
        ok = ok And CheckEq(checks, "task XML well-formed", xd.parseError.reason, "")
    End If
    res("Decision") = "SELFTEST": res("Checks") = checks.Items
    If ok Then res("ExitCode") = 0 Else res("ExitCode") = 1
    Set SelfTest = res
End Function

Function SafeRemoveSelfTestDir(tdir, tempRoot)
    ' Deletes only our own self-test folder (CHATGPT-CODEX-GPT6-0040): the resolved absolute path must be a direct child
    ' of the expected %TEMP% named spf-vbs-selftest-*, not a reparse point, with no subfolders and only the one data file
    ' this test created. Nothing is deleted recursively.
    Dim absDir, f, fileItem
    absDir = gFso.GetAbsolutePathName(tdir)
    SafeRemoveSelfTestDir = "refused"
    If LCase(gFso.GetParentFolderName(absDir)) <> LCase(tempRoot) Then Exit Function
    If LCase(Left(gFso.GetFileName(absDir), 17)) <> "spf-vbs-selftest-" Then Exit Function
    If Not gFso.FolderExists(absDir) Then Exit Function
    If IsReparsePoint(absDir) Then Exit Function
    Set f = gFso.GetFolder(absDir)
    If f.SubFolders.Count <> 0 Then Exit Function
    For Each fileItem In f.Files
        If LCase(fileItem.Name) <> "foreign.json" Then Exit Function
    Next
    If gFso.FileExists(absDir & "\foreign.json") Then gFso.DeleteFile absDir & "\foreign.json", True
    gFso.DeleteFolder absDir, False
    If Not gFso.FolderExists(absDir) Then SafeRemoveSelfTestDir = "removed"
End Function

Function TryReadBackupError(path)
    On Error Resume Next
    Dim r
    Set r = ReadBackup(path)
    If Err.Number = 0 Then
        TryReadBackupError = "accepted"
    ElseIf InStr(Err.Description, "Foreign backup format") > 0 Then
        TryReadBackupError = "foreign"
    Else
        TryReadBackupError = Err.Description
    End If
    Err.Clear
    On Error GoTo 0
End Function

Function CheckEq(checks, label, actual, expected)
    CheckEq = (actual = expected)
    If CheckEq Then ListAdd checks, "PASS " & label Else ListAdd checks, "FAIL " & label & ": " & actual
End Function

' ============================================================ collections
Function NewDict()
    Dim d: Set d = CreateObject("Scripting.Dictionary"): d.CompareMode = 0
    Set NewDict = d
End Function
Function NewList()
    Set NewList = NewDict()
End Function
Sub ListAdd(lst, v)
    lst.Add lst.Count, v
End Sub
Sub ListAddObj(lst, o)
    lst.Add lst.Count, o
End Sub
Function AppendArr(a, v)
    Dim r(), k, n
    If IsArray(a) Then n = UBound(a) + 1 Else n = 0
    ReDim r(n)
    For k = 0 To n - 1: r(k) = a(k): Next
    r(n) = v
    AppendArr = r
End Function

' ============================================================ files and time
Sub WriteTextFile(path, text, overwrite)
    Dim t
    If Not overwrite And gFso.FileExists(path) Then Err.Raise vbObjectError + 100, "file", "File already exists: " & path
    Set t = gFso.CreateTextFile(path, overwrite, False)
    t.Write text
    t.Close
End Sub
Function ReadTextFile(path)
    Dim t
    Set t = gFso.OpenTextFile(path, 1, False, 0)
    If t.AtEndOfStream Then ReadTextFile = "" Else ReadTextFile = t.ReadAll
    t.Close
    If Len(ReadTextFile) >= 3 Then
        If Left(ReadTextFile, 3) = Chr(239) & Chr(187) & Chr(191) Then ReadTextFile = Mid(ReadTextFile, 4)
    End If
End Function
Sub AppendLine(path, text)
    Dim t
    Set t = gFso.OpenTextFile(path, 8, True, 0)
    t.WriteLine text
    t.Close
End Sub
Function UtcParts()
    Dim u: Set u = CimFirst("Win32_UTCTime")
    UtcParts = Array(u.Year, u.Month, u.Day, u.Hour, u.Minute, u.Second)
End Function
Function UtcIso()
    Dim p: p = UtcParts()
    UtcIso = p(0) & "-" & Pad2(p(1)) & "-" & Pad2(p(2)) & "T" & Pad2(p(3)) & ":" & Pad2(p(4)) & ":" & Pad2(p(5)) & "Z"
End Function
Function UtcStamp()
    Dim p: p = UtcParts()
    UtcStamp = p(0) & Pad2(p(1)) & Pad2(p(2)) & "T" & Pad2(p(3)) & Pad2(p(4)) & Pad2(p(5)) & "Z"
End Function
Function Pad2(n)
    Pad2 = Right("0" & CStr(n), 2)
End Function

' ============================================================ JSON writer (ASCII output, deterministic)
Function ToJson(v)
    Dim s, k, first, a
    If IsObject(v) Then
        If v Is Nothing Then ToJson = "null": Exit Function
        If TypeName(v) = "Dictionary" Then
            s = "{": first = True
            For Each k In v.Keys
                If Not first Then s = s & ","
                first = False
                s = s & JStr(CStr(k)) & ":" & ToJson(v(k))
            Next
            ToJson = s & "}": Exit Function
        End If
        ToJson = JStr(TypeName(v)): Exit Function
    End If
    If IsArray(v) Then
        s = "[": first = True
        For Each a In v
            If Not first Then s = s & ","
            first = False
            s = s & ToJson(a)
        Next
        ToJson = s & "]": Exit Function
    End If
    Select Case VarType(v)
        Case vbNull, vbEmpty: ToJson = "null"
        Case vbBoolean: If v Then ToJson = "true" Else ToJson = "false"
        Case vbString: ToJson = JStr(v)
        Case vbInteger, vbLong, vbSingle, vbDouble, vbCurrency, vbDecimal, vbByte: ToJson = JNum(v)
        Case Else: ToJson = JStr(CStr(v))
    End Select
End Function

Function JNum(v)
    Dim x, s, neg, q
    x = CDbl(v)
    If x = Int(x) And Abs(x) < 9.007199254740992E+15 Then
        neg = (x < 0): x = Abs(x): s = ""
        If x = 0 Then s = "0"
        Do While x > 0
            q = Int(x / 10)
            s = CStr(CInt(x - q * 10)) & s
            x = q
        Loop
        If neg Then s = "-" & s
        JNum = s
    Else
        JNum = CStr(x)
    End If
End Function

Function JStr(s)
    Dim r, k, ch, c
    r = """"
    For k = 1 To Len(s)
        ch = Mid(s, k, 1): c = AscW(ch)
        If c < 0 Then c = c + 65536
        Select Case c
            Case 34: r = r & "\"""
            Case 92: r = r & "\\"
            Case 8: r = r & "\b"
            Case 12: r = r & "\f"
            Case 10: r = r & "\n"
            Case 13: r = r & "\r"
            Case 9: r = r & "\t"
            Case Else
                If c < 32 Or c > 126 Then r = r & "\u" & Right("000" & LCase(Hex(c)), 4) Else r = r & ch
        End Select
    Next
    JStr = r & """"
End Function

' ============================================================ JSON parser (objects -> Dictionary, arrays -> VBScript arrays)
Function JsonParse(text)
    Dim v
    gJ = text: gJP = 1
    JSkip
    JValue v
    JSkip
    If gJP <= Len(gJ) Then Err.Raise vbObjectError + 110, "json", "Trailing data in JSON"
    If IsObject(v) Then Set JsonParse = v Else Err.Raise vbObjectError + 111, "json", "JSON root must be an object"
End Function

Sub JSkip()
    Do While gJP <= Len(gJ)
        Select Case Mid(gJ, gJP, 1)
            Case " ", vbTab, vbCr, vbLf: gJP = gJP + 1
            Case Else: Exit Do
        End Select
    Loop
End Sub

Sub JValue(ByRef outV)
    Dim ch
    JSkip
    If gJP > Len(gJ) Then Err.Raise vbObjectError + 112, "json", "Unexpected end of JSON"
    ch = Mid(gJ, gJP, 1)
    Select Case ch
        Case "{": Set outV = JObject()
        Case "[": outV = JArray()
        Case """": outV = JString()
        Case "t": JLit "true": outV = True
        Case "f": JLit "false": outV = False
        Case "n": JLit "null": outV = Null
        Case Else: outV = JNumber()
    End Select
End Sub

Sub JLit(word)
    If Mid(gJ, gJP, Len(word)) <> word Then Err.Raise vbObjectError + 113, "json", "Invalid JSON literal"
    gJP = gJP + Len(word)
End Sub

Function JObject()
    Dim d, key, v
    Set d = NewDict()
    gJP = gJP + 1: JSkip
    If Mid(gJ, gJP, 1) = "}" Then gJP = gJP + 1: Set JObject = d: Exit Function
    Do
        JSkip
        If Mid(gJ, gJP, 1) <> """" Then Err.Raise vbObjectError + 114, "json", "Expected object key"
        key = JString(): JSkip
        If Mid(gJ, gJP, 1) <> ":" Then Err.Raise vbObjectError + 115, "json", "Expected colon"
        gJP = gJP + 1
        JValue v
        If d.Exists(key) Then Err.Raise vbObjectError + 116, "json", "Duplicate key"
        If IsObject(v) Then d.Add key, v: Set v = Nothing Else d.Add key, v
        JSkip
        Select Case Mid(gJ, gJP, 1)
            Case ",": gJP = gJP + 1
            Case "}": gJP = gJP + 1: Exit Do
            Case Else: Err.Raise vbObjectError + 117, "json", "Expected comma or end of object"
        End Select
    Loop
    Set JObject = d
End Function

Function JArray()
    Dim items(), n, v
    n = 0: ReDim items(-1)
    gJP = gJP + 1: JSkip
    If Mid(gJ, gJP, 1) = "]" Then gJP = gJP + 1: JArray = Array(): Exit Function
    Do
        JValue v
        ReDim Preserve items(n)
        If IsObject(v) Then Set items(n) = v: Set v = Nothing Else items(n) = v
        n = n + 1
        JSkip
        Select Case Mid(gJ, gJP, 1)
            Case ",": gJP = gJP + 1
            Case "]": gJP = gJP + 1: Exit Do
            Case Else: Err.Raise vbObjectError + 118, "json", "Expected comma or end of array"
        End Select
    Loop
    JArray = items
End Function

Function JString()
    Dim r, ch, esc
    r = "": gJP = gJP + 1
    Do
        If gJP > Len(gJ) Then Err.Raise vbObjectError + 119, "json", "Unterminated string"
        ch = Mid(gJ, gJP, 1)
        If ch = """" Then gJP = gJP + 1: Exit Do
        If ch = "\" Then
            esc = Mid(gJ, gJP + 1, 1)
            Select Case esc
                Case """": r = r & """"
                Case "\": r = r & "\"
                Case "/": r = r & "/"
                Case "b": r = r & Chr(8)
                Case "f": r = r & Chr(12)
                Case "n": r = r & vbLf
                Case "r": r = r & vbCr
                Case "t": r = r & vbTab
                Case "u": r = r & ChrW(CLng("&H" & Mid(gJ, gJP + 2, 4))): gJP = gJP + 4
                Case Else: Err.Raise vbObjectError + 120, "json", "Invalid escape"
            End Select
            gJP = gJP + 2
        Else
            r = r & ch: gJP = gJP + 1
        End If
    Loop
    JString = r
End Function

Function JNumber()
    Dim st, ch
    st = gJP
    Do While gJP <= Len(gJ)
        ch = Mid(gJ, gJP, 1)
        If InStr("0123456789+-.eE", ch) > 0 Then gJP = gJP + 1 Else Exit Do
    Loop
    If gJP = st Then Err.Raise vbObjectError + 121, "json", "Invalid JSON value"
    JNumber = CDbl(Mid(gJ, st, gJP - st))
End Function

Function ReadJsonFile(path)
    If Not gFso.FileExists(path) Then Err.Raise vbObjectError + 122, "json", "Input JSON not found"
    If gFso.GetFile(path).Size > 4194304 Then Err.Raise vbObjectError + 123, "json", "Input JSON exceeds 4 MiB"
    Set ReadJsonFile = JsonParse(ReadTextFile(path))
End Function

' ============================================================ SHA-256 (pure VBScript; 32-bit words held in Doubles)
Sub ShaInit()
    Dim ks, k
    If gP2(1) = 2 Then Exit Sub
    For k = 0 To 32: gP2(k) = 2 ^ k: Next
    ks = Array("428a2f98", "71374491", "b5c0fbcf", "e9b5dba5", "3956c25b", "59f111f1", "923f82a4", "ab1c5ed5", _
        "d807aa98", "12835b01", "243185be", "550c7dc3", "72be5d74", "80deb1fe", "9bdc06a7", "c19bf174", _
        "e49b69c1", "efbe4786", "0fc19dc6", "240ca1cc", "2de92c6f", "4a7484aa", "5cb0a9dc", "76f988da", _
        "983e5152", "a831c66d", "b00327c8", "bf597fc7", "c6e00bf3", "d5a79147", "06ca6351", "14292967", _
        "27b70a85", "2e1b2138", "4d2c6dfc", "53380d13", "650a7354", "766a0abb", "81c2c92e", "92722c85", _
        "a2bfe8a1", "a81a664b", "c24b8b70", "c76c51a3", "d192e819", "d6990624", "f40e3585", "106aa070", _
        "19a4c116", "1e376c08", "2748774c", "34b0bcb5", "391c0cb3", "4ed8aa4a", "5b9cca4f", "682e6ff3", _
        "748f82ee", "78a5636f", "84c87814", "8cc70208", "90befffa", "a4506ceb", "bef9a3f7", "c67178f2")
    For k = 0 To 63: gK(k) = HexU(ks(k)): Next
End Sub

Function HexU(h)
    Dim k, v: v = 0
    For k = 1 To Len(h): v = v * 16 + InStr("0123456789abcdef", LCase(Mid(h, k, 1))) - 1: Next
    HexU = v
End Function
Function AddU(a, b)
    Dim s: s = a + b
    If s >= 4294967296 Then s = s - 4294967296
    AddU = s
End Function
Function AndU(a, b)
    Dim ah, bh: ah = Int(a / 65536): bh = Int(b / 65536)
    AndU = CDbl(CLng(ah) And CLng(bh)) * 65536 + CDbl(CLng(a - ah * 65536) And CLng(b - bh * 65536))
End Function
Function XorU(a, b)
    Dim ah, bh: ah = Int(a / 65536): bh = Int(b / 65536)
    XorU = CDbl(CLng(ah) Xor CLng(bh)) * 65536 + CDbl(CLng(a - ah * 65536) Xor CLng(b - bh * 65536))
End Function
Function NotU(a)
    NotU = 4294967295 - a
End Function
Function ShrU(a, n)
    ShrU = Int(a / gP2(n))
End Function
Function RotrU(a, n)
    Dim hi: hi = Int(a / gP2(n))
    RotrU = hi + (a - hi * gP2(n)) * gP2(32 - n)
End Function

Function Utf8Bytes(s)
    Dim r(), n, k, c
    n = 0: ReDim r(Len(s) * 3 + 72)
    For k = 1 To Len(s)
        c = AscW(Mid(s, k, 1)): If c < 0 Then c = c + 65536
        If c < 128 Then
            r(n) = c: n = n + 1
        ElseIf c < 2048 Then
            r(n) = 192 + Int(c / 64): r(n + 1) = 128 + (c Mod 64): n = n + 2
        Else
            r(n) = 224 + Int(c / 4096): r(n + 1) = 128 + (Int(c / 64) Mod 64): r(n + 2) = 128 + (c Mod 64): n = n + 3
        End If
    Next
    ReDim Preserve r(n - 1 + 1)
    Utf8Bytes = Array(r, n)
End Function

Function Sha256Hex(s)
    Dim pack, b, n, total, msg(), k, bits, H(7), W(63), a, bb, c, d, e, f, g, hh, t, chunk, s0, s1, t1, t2, ch, maj, out, hi
    ShaInit
    pack = Utf8Bytes(s): b = pack(0): n = pack(1)
    total = n + 9: If total Mod 64 <> 0 Then total = total + (64 - (total Mod 64))
    ReDim msg(total - 1)
    For k = 0 To total - 1: msg(k) = 0: Next
    For k = 0 To n - 1: msg(k) = b(k): Next
    msg(n) = 128
    bits = n * 8
    For k = 0 To 7
        msg(total - 1 - k) = bits - Int(bits / 256) * 256
        bits = Int(bits / 256)
    Next
    H(0) = HexU("6a09e667"): H(1) = HexU("bb67ae85"): H(2) = HexU("3c6ef372"): H(3) = HexU("a54ff53a")
    H(4) = HexU("510e527f"): H(5) = HexU("9b05688c"): H(6) = HexU("1f83d9ab"): H(7) = HexU("5be0cd19")
    For chunk = 0 To total - 1 Step 64
        For t = 0 To 15
            W(t) = ((CDbl(msg(chunk + t * 4)) * 256 + msg(chunk + t * 4 + 1)) * 256 + msg(chunk + t * 4 + 2)) * 256 + msg(chunk + t * 4 + 3)
        Next
        For t = 16 To 63
            s0 = XorU(XorU(RotrU(W(t - 15), 7), RotrU(W(t - 15), 18)), ShrU(W(t - 15), 3))
            s1 = XorU(XorU(RotrU(W(t - 2), 17), RotrU(W(t - 2), 19)), ShrU(W(t - 2), 10))
            W(t) = AddU(AddU(AddU(W(t - 16), s0), W(t - 7)), s1)
        Next
        a = H(0): bb = H(1): c = H(2): d = H(3): e = H(4): f = H(5): g = H(6): hh = H(7)
        For t = 0 To 63
            s1 = XorU(XorU(RotrU(e, 6), RotrU(e, 11)), RotrU(e, 25))
            ch = XorU(AndU(e, f), AndU(NotU(e), g))
            t1 = AddU(AddU(AddU(AddU(hh, s1), ch), gK(t)), W(t))
            s0 = XorU(XorU(RotrU(a, 2), RotrU(a, 13)), RotrU(a, 22))
            maj = XorU(XorU(AndU(a, bb), AndU(a, c)), AndU(bb, c))
            t2 = AddU(s0, maj)
            hh = g: g = f: f = e: e = AddU(d, t1): d = c: c = bb: bb = a: a = AddU(t1, t2)
        Next
        H(0) = AddU(H(0), a): H(1) = AddU(H(1), bb): H(2) = AddU(H(2), c): H(3) = AddU(H(3), d)
        H(4) = AddU(H(4), e): H(5) = AddU(H(5), f): H(6) = AddU(H(6), g): H(7) = AddU(H(7), hh)
    Next
    out = ""
    For k = 0 To 7
        hi = Int(H(k) / 65536)
        out = out & Right("0000" & Hex(hi), 4) & Right("0000" & Hex(H(k) - hi * 65536), 4)
    Next
    Sha256Hex = UCase(out)
End Function
