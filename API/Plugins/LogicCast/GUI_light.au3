#include-once

; Console-only window for scripts that should not use the farm GUI (stats, chests, sells).
; Reuses $GUI plus the char/start IDs so Out, On Top, and core attach stay in GUI.au3.

Global $GUI_idCheckPrintLog = 0
Global $GUI_idCheckDebug = 0
Global $GUI_idButtonCopy = 0
Global $GUI_idButtonPause = 0
Global $GUI_bLight = False

Func GUI_Light_Create()
	Local $sTitle = "Bot"
	If IsDeclared("BOTNAME") And $BOTNAME <> "" Then $sTitle = $BOTNAME
	If IsDeclared("VERSION") And $VERSION <> "" Then $sTitle &= " - v" & $VERSION

	$GUI_bLight = True
	$GUI = GUICreate($sTitle, 500, 380, 0, 0, -1, $WS_EX_WINDOWEDGE)
	GUISetBkColor(0xEAEAEA, $GUI)
	GUISetOnEvent($GUI_EVENT_CLOSE, "GUI_Light_onExit")
	GUISetOnEvent($GUI_EVENT_MINIMIZE, "GUI_OnMinimize")
	GUISetOnEvent($GUI_EVENT_RESTORE, "GUI_OnRestore")

	Local $bChars = IsDeclared("doLoadLoggedChars") And $doLoadLoggedChars
	If $bChars Then
		$GUI_idCharCombo = GUICtrlCreateCombo("", 16, 12, 150, 25, BitOR($CBS_DROPDOWN, $CBS_AUTOHSCROLL))
	Else
		$GUI_idCharCombo = GUICtrlCreateInput("", 16, 12, 150, 25)
	EndIf

	$GUI_idCheckOnTop = GUICtrlCreateCheckbox("On Top", 176, 14, 70, 20)
	$GUI_idCheckPrintLog = GUICtrlCreateCheckbox("Print to log", 250, 14, 90, 20)
	$GUI_idCheckDebug = GUICtrlCreateCheckbox("Debug mode", 350, 14, 90, 20)
	GUICtrlSetState($GUI_idCheckOnTop, $GUI_CHECKED)
	GUICtrlSetState($GUI_idCheckPrintLog, $GUI_CHECKED)
	GUICtrlSetState($GUI_idCheckDebug, $GUI_CHECKED)
	GUICtrlSetOnEvent($GUI_idCheckOnTop, "GUI_OnTopCallback")
	GUICtrlSetOnEvent($GUI_idCheckPrintLog, "GUI_Light_OnPrintLog")
	GUICtrlSetOnEvent($GUI_idCheckDebug, "GUI_Light_OnDebug")

	$GUI_idButtonStart = GUICtrlCreateButton("Start", 16, 46, 75, 25)
	$GUI_idCharRefresh = GUICtrlCreateButton("Refresh", 100, 46, 75, 25)
	$GUI_idButtonPause = GUICtrlCreateButton("Pause", 184, 46, 75, 25)
	$GUI_idButtonCopy = GUICtrlCreateButton("Copy Log", 268, 46, 75, 25)
	GUICtrlSetState($GUI_idButtonPause, $GUI_DISABLE)
	GUICtrlSetOnEvent($GUI_idButtonStart, "GUI_Light_Button")
	GUICtrlSetOnEvent($GUI_idCharRefresh, "GUI_Light_Button")
	GUICtrlSetOnEvent($GUI_idButtonPause, "GUI_Light_Button")
	GUICtrlSetOnEvent($GUI_idButtonCopy, "GUI_Light_Button")

	$GUI_idConsole = GUICtrlCreateEdit("", 16, 80, 468, 284, BitOR($ES_AUTOVSCROLL, $ES_MULTILINE, $WS_VSCROLL, $ES_READONLY))
	GUICtrlSetFont($GUI_idConsole, 9, 400, 0, "Consolas")
	GUICtrlSetBkColor($GUI_idConsole, 0xFFFFFF)

	GUI_ClearWindowOwner($GUI)
	GUISetState(@SW_SHOW, $GUI)
	GUI_ApplyOnTop()

	If $bChars Then GUI_FillCharCombo()
	Log_SetDebugMode(True)
EndFunc   ;==>GUI_Light_Create

Func GUI_Light_IsPrintLog()
	If $GUI_idCheckPrintLog = 0 Then Return True
	Return GUI_IsChecked($GUI_idCheckPrintLog)
EndFunc   ;==>GUI_Light_IsPrintLog

; Unchecking drops RuptTiming.log so the file does not keep growing with no way to reset it.
Func GUI_Light_OnPrintLog()
	If GUI_Light_IsPrintLog() Then Return
	Local $sPath = @ScriptDir & "\RuptTiming.log"
	If FileExists($sPath) Then FileDelete($sPath)
EndFunc   ;==>GUI_Light_OnPrintLog

Func GUI_Light_OnDebug()
	Log_SetDebugMode(GUI_IsChecked($GUI_idCheckDebug))
EndFunc   ;==>GUI_Light_OnDebug

Func GUI_Light_CopyLog()
	Local $sLog = GUICtrlRead($GUI_idConsole)
	ClipPut($sLog)
	Out("Log copied to clipboard (" & StringLen($sLog) & " chars)")
EndFunc   ;==>GUI_Light_CopyLog

Func GUI_Light_onExit()
	Exit
EndFunc   ;==>GUI_Light_onExit

Func GUI_Light_Button()
	Switch @GUI_CtrlId
		Case $GUI_idButtonStart
			If Not GUI_EnsureCoreInitialized() Then Return
			GUI_SetCharTitle()
			GUICtrlSetState($GUI_idButtonStart, $GUI_DISABLE)
			If $GUI_idCharCombo <> 0 Then GUICtrlSetState($GUI_idCharCombo, $GUI_DISABLE)
			If $GUI_idCharRefresh <> 0 Then GUICtrlSetState($GUI_idCharRefresh, $GUI_DISABLE)
			GUICtrlSetState($GUI_idButtonPause, $GUI_ENABLE)
			GUICtrlSetData($GUI_idButtonPause, "Pause")
			If $GUI_idButtonStart_Function <> "" Then Call($GUI_idButtonStart_Function)
			GUI_ApplyOnTop()
			GUI_DetachFromGw()

		Case $GUI_idCharRefresh
			GUI_FillCharCombo()

		Case $GUI_idButtonPause
			If Not IsDeclared("Bot_Core_Initialized") Or Not $Bot_Core_Initialized Then Return
			If IsDeclared("BotRunning") And $BotRunning Then
				If $GUI_idButtonStop_Function <> "" Then Call($GUI_idButtonStop_Function)
				GUICtrlSetData($GUI_idButtonPause, "Resume")
			Else
				If $GUI_idButtonResume_Function <> "" Then Call($GUI_idButtonResume_Function)
				GUICtrlSetData($GUI_idButtonPause, "Pause")
			EndIf

		Case $GUI_idButtonCopy
			GUI_Light_CopyLog()
	EndSwitch
EndFunc   ;==>GUI_Light_Button
