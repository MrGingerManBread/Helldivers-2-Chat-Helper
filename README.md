# Helldivers-2-Chat-Helper
Autohotkey v2 script that leverages `keybd_event` dllcalls to input text and html like formatting into Helldiver 2's chat box.

The `vkMap` variable is a complete key:value array for all possible keypresses to send as `keybd_event`.\
It is used in the `keybd()` function to call key names instead of having to remember the virtual key codes and scan codes.

The `stringMap` variable is a complete key:value array for all possible normal characters you would send to the chat window.\
The `altCodeMap` variable is a key:value array for some of the possible alt-code characters you would send to the chat window.\
These are used in the `keybd_string()` function to automatically press/hold SHIFT or ALT keys as necessary to type into the chat window.


## HD2 CHAT FORMATTING
	<c=xxxxxxxx> </c> ; COLOR (LLRRGGBB hex)
		(LL = transparency || FF = full opacity)
		RED	= ffff0000
		ORANGE	= ffff5f1f
		YELLOW	= ffffe900
		GREEN	= ff0fff50
		BLUE	= ff0096ff
		PURPLE	= ff7f00ff
		BROWN	= ff834333
		CYAN	= ff00ffff
		D CYAN	= ff008b8b
		BLACK	= ff000000
		WHITE	= ffffffff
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
    
    EXAMPLE CHAT MESSAGE: <c=ff00ffff>Good work, team! <c=ffff0000>♥
        ; this sends text as cyan color and the alt-code heart as red color
