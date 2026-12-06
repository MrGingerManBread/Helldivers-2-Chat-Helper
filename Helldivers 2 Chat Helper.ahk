#Requires AutoHotkey v2+ 64-bit
#SingleInstance Force ; forces a single instance of this script
Try TraySetIcon("hd2 alert icon.ico")
Catch
	TraySetIcon("explorer.exe", -261)
DllCall("timeBeginPeriod", "UInt", 1) ; for more accurate timer resolution
downTick := Map() ; setup for time calc between key releases
OnExit(Cleanup) ; fix dll timer and release mod keys before exit

#HotIf WinExist("ahk_exe helldivers2.exe")
F21::bunker()
F22::gg()

/* HD2 CHAT FORMATTING
	<c=xxxxxxxx> </c> ; COLOR (LLRRGGBB hex)
		(LL = transparency || FF = full opacity)
		RED	  = ffff0000
		ORANGE	  = ffff5f1f
		YELLOW	  = ffffe900
		GREEN	  = ff0fff50
		BLUE	  = ff0096ff
		PURPLE	  = ff7f00ff
		BROWN	  = ff834333
		CYAN	  = ff00ffff
		D CYAN	  = ff008b8b
		HD YELLOW = ffffe710
		BLACK	  = ff000000
		WHITE	  = ffffffff
	<f=xx> </f> ; FORMATTING
		01 = BOLD
		03 / 05 / 06 = GLYPH (I can't tell a difference between the 3)
			<f=05>x ; CHOOSE GLYPH
				1 = COMMON SAMPLE
				2 = Fountain pen nib like symbol 
				3 = SUPER SAMPLE
				4 = Cardinal directions, cross, or flower like symbol
				5 = Bunker or microchip like symbol
				6 = Hourglass like symbol
				7 = RARE SAMPLE ICON
				8 = Up down arrow symbol
				--> These symbols seems to make the chat window glitch out sometimes.
		14 / 15 / 27 / 28 = REGULAR FONT
		18 / 19 / 21 / 22 = THIN FONT
		32 = ILLUMINATE LANGUAGE MODE
	<s=xx> </s> ; SIZE
		00 - 99
		20 = default
	<i=1> </i> ; INDEX
		set text to player's color
*/

vkMap := Map(
	"LButton", 1, "RButton", 2, "MButton", 4, "XButton1", 5, "XButton2", 6,
	"Back", 8, "Tab", 9, "Return", 13, "Shift", 16, "Ctrl", 17, "Alt", 18, "Pause", 19, "CapsLock", 20, "Esc", 27, "Space", 32,
	"Prior", 33|0x8000, "Next", 34|0x8000, "End", 35|0x8000, "Home", 36|0x8000,
	"Left", 37|0x8000, "Up", 38|0x8000, "Right", 39|0x8000, "Down", 40|0x8000,
	"Print", 42, "Snapshot", 44, "Insert", 45|0x8000, "Delete", 46|0x8000,
	"0", 48, "1", 49, "2", 50, "3", 51, "4", 52, "5", 53, "6", 54, "7", 55, "8", 56, "9", 57,
	"A", 65, "B", 66, "C", 67, "D", 68, "E", 69, "F", 70, "G", 71, "H", 72, "I", 73, "J", 74, "K", 75, "L", 76, "M", 77,
	"N", 78, "O", 79, "P", 80, "Q", 81, "R", 82, "S", 83, "T", 84, "U", 85, "V", 86, "W", 87, "X", 88, "Y", 89, "Z", 90,
	"LWin", 91|0x8000, "RWin", 92|0x8000, "Apps", 93, "Sleep", 95,
	"Numpad0", 96, "Numpad1", 97, "Numpad2", 98, "Numpad3", 99, "Numpad4", 100,
	"Numpad5", 101, "Numpad6", 102, "Numpad7", 103, "Numpad8", 104, "Numpad9", 105,
	"Multiply", 106, "Add", 107, "Subtract", 109, "Decimal", 110, "Divide", 111|0x8000,
	"F1", 112, "F2", 113, "F3", 114, "F4", 115, "F5", 116, "F6", 117, "F7", 118, "F8", 119, "F9", 120, "F10", 121, "F11", 122, "F12", 123,
	"F13", 124, "F14", 125, "F15", 126, "F16", 127, "F17", 128, "F18", 129, "F19", 130, "F20", 131, "F21", 132, "F22", 133, "F23", 134, "F24", 135,
	"NumLock", 144|0x8000, "Scroll", 145, "LShift", 160, "RShift", 161, "LCtrl", 162, "RCtrl", 163|0x8000, "LAlt", 164, "RAlt", 165|0x8000,
	"BrowserBack", 166, "BrowserForward", 167, "BrowserRefresh", 168, "BrowserStop", 169, "BrowserSearch", 170, "BrowserFavorites", 171, "BrowserHome", 172,
	"VolumeMute", 173, "VolumeDown", 174, "VolumeUp", 175, "MediaNext", 176, "MediaPrev", 177, "MediaStop", 178, "MediaPlayPause", 179,
	"LaunchMail", 180, "LaunchMedia", 181, "LaunchApp1", 182, "LaunchApp2", 183,
	"OEM1", 186, "OEMPlus", 187, "OEMComma", 188, "OEMMinus", 189, "OEMPeriod", 190, "OEM2", 191, "OEM3", 192,
	"OEM4", 219, "OEM5", 220, "OEM6", 221, "OEM7", 222, "OEM8", 223, "OEM102", 226, "ProcessKey", 229, "Packet", 231
) ; any 0x8000 denotes a vk requiring a KEYEVENTF_EXTENDEDKEY flag added

stringMap := Map(
	"a", 65, "b", 66, "c", 67, "d", 68, "e", 69, "f", 70, "g", 71, "h", 72, "i", 73, "j", 74, "k", 75, "l", 76, "m", 77,
	"n", 78, "o", 79, "p", 80, "q", 81, "r", 82, "s", 83, "t", 84, "u", 85, "v", 86, "w", 87, "x", 88, "y", 89, "z", 90,
	"0", 48, "1", 49, "2", 50, "3", 51, "4", 52, "5", 53, "6", 54, "7", 55, "8", 56, "9", 57,
	" ", 32, "``", 192, ";", 186, "'", 222, ",", 188, ".", 190, "/", 191, "-", 189, "[", 219, "]", 221, "\", 220, "=", 187,
	"A", 65|0x8000, "B", 66|0x8000, "C", 67|0x8000, "D", 68|0x8000, "E", 69|0x8000, "F", 70|0x8000, "G", 71|0x8000,
	"H", 72|0x8000, "I", 73|0x8000, "J", 74|0x8000, "K", 75|0x8000, "L", 76|0x8000, "M", 77|0x8000, "N", 78|0x8000,
	"O", 79|0x8000, "P", 80|0x8000, "Q", 81|0x8000, "R", 82|0x8000, "S", 83|0x8000, "T", 84|0x8000, "U", 85|0x8000,
	"V", 86|0x8000, "W", 87|0x8000, "X", 88|0x8000, "Y", 89|0x8000, "Z", 90|0x8000,
	"!", 49|0x8000, "@", 50|0x8000, "#", 51|0x8000, "$", 52|0x8000, "%", 53|0x8000, "^", 54|0x8000, "&", 55|0x8000, "*", 56|0x8000, "(", 57|0x8000, ")", 48|0x8000, "+", 187|0x8000,
	"{", 219|0x8000, "}", 221|0x8000, "|", 220|0x8000, "~", 192|0x8000, ":", 186|0x8000, '"', 222|0x8000, "<", 188|0x8000, ">", 190|0x8000, "?", 191|0x8000, "_", 189|0x8000
) ; any 0x8000 denotes a character requiring SHIFT

altCodeMap := Map(
	; CP437 (no leading zero) — box drawing, block, Greek, etc.
	"☺", 1, "♥", 3, "♦", 4, "♣", 5, "♠", 6, "•", 7, "○", 9, "§", 21, "→", 26, "←", 27, "▲", 30, "▼", 31,
	"¢", 155, "£", 156, "¥", 157, "ƒ", 159, "¡", 173, "«", 174, "»", 175, "φ", 237, "±", 241,

	; CP1252 (leading zero) — accented letters, symbols, currency
	"…", 133|0x10000, "†", 134|0x10000, "‡", 135|0x10000, "–", 150|0x10000, "—", 151|0x10000, "™", 153|0x10000, "¤", 164|0x10000, "©", 169|0x10000, "®", 174|0x10000, "°", 176|0x10000
) ; any 0x10000 denotes a leading zero in the alt-code

bunker() {
	key := RegExReplace(A_ThisHotkey, "(?:[$*~<>^+#!]+|\S+ +& +)?(\S+).*", "$1") ; remove any hotkey modifiers
	KeyWait(key) ; wait for whatever hotkey activated this function to be released
	if KeyWait(key, "D T0.2") ; double press 200ms
		hd2chat("<c=ff00ffff>»</c> BUNKER @ <i=1>PIN ▼</i> <c=ff00ffff>«")
	else ; single press
		hd2chat("<c=ff00ffff>»</c> Bunker on me! <i=1>o7 <c=ff00ffff>«")
}

gg() {
	key := RegExReplace(A_ThisHotkey, "(?:[$*~<>^+#!]+|\S+ +& +)?(\S+).*", "$1") ; remove any hotkey modifiers
	KeyWait(key) ; wait for whatever hotkey activated this function to be released
	if KeyWait(key, "D T0.2") { ; 200ms
		KeyWait(key)
		if KeyWait(key, "D T0.2") ; triple press
			hd2chat("<c=ff00ffff>Cheers all. <i=1>o7")
		else ; double press
			hd2chat("<c=ff00ffff>Good work, team! <c=ffff0000>♥")
	} else ; single press
		hd2chat("<c=ff00ffff>REPORTING FOR DUTY, SIR! <i=1>o7")
}

hd2chat(text) {
	WinActivate("ahk_exe helldivers2.exe")
	keybd("Return")
	keybd_string(text)
	keybd("Return")
}

keybd(key, mode := "press", hold4 := 50) {
	raw := IsInteger(key) ? key : vkMap[key]
	if (raw = "")
		return
	flag := (raw & 0x8000) ? 1 : 0 ; add KEYEVENTF_EXTENDEDKEY flag to required virtual key codes
	vk := raw & 0x7FFF
	sc := DllCall("MapVirtualKey", "UInt", vk, "UInt", 0)

	if (mode = "press") {
		DllCall("keybd_event", "UInt", vk, "UInt", sc, "UInt", flag, "UInt", 0)
		Sleep(hold4)
		DllCall("keybd_event", "UInt", vk, "UInt", sc, "UInt", flag | 2, "UInt", 0)
	} else if (mode = "down") {
		DllCall("keybd_event", "UInt", vk, "UInt", sc, "UInt", flag, "UInt", 0)
		downTick[vk] := A_TickCount
	} else if (mode = "up") {
		elapsed := A_TickCount - downTick[vk]
		if (elapsed < hold4)
			Sleep(hold4 - elapsed)
		DllCall("keybd_event", "UInt", vk, "UInt", sc, "UInt", flag | 2, "UInt", 0)
		downTick.Delete(vk)
	}
}

keybd_string(text, hold4 := 30) {
	shiftHeld := false
	for i, char in StrSplit(text) {
		if (stringMap.Has(char)) {
			raw := stringMap[char]
			needsShift := (raw & 0x8000) ? 1 : 0
			vk := raw & 0x7FFF
			if (needsShift && !shiftHeld) {
				keybd("LShift", "down")
				shiftHeld := true
			} else if (!needsShift && shiftHeld) {
				keybd("LShift", "up")
				shiftHeld := false
			}
			keybd(vk, "press", hold4)
		} else if (altCodeMap.Has(char)) {
			if (shiftHeld) {
				keybd("LShift", "up")
				shiftHeld := false
			}
			raw := altCodeMap[char]
			hasLeadZero := (raw & 0x10000) ? 1 : 0
			altCode := raw & 0xFFFF
			keybd("LAlt", "down")
			if (hasLeadZero)
				keybd("Numpad0", "press", hold4)
			for j, nChar in StrSplit(altCode) {
				keybd("Numpad" nChar, "press", hold4)
			}
			keybd("LAlt", "up")
		}
	}
	if (shiftHeld)
		keybd("LShift", "up")
}

Cleanup(*) {
	Send("{Blind}{Shift up}{Alt up}") ; make sure shift and alt not stuck being held when script ends
	DllCall("timeEndPeriod", "UInt", 1) ; release the thingy
}
