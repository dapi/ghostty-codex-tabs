on run argv
	if (count of argv) < 3 then
		error "Usage: ghostty-codex-tabs.applescript <cwd> <tab-title> <command> [<tab-title> <command> ...]"
	end if

	if (((count of argv) - 1) mod 2) is not 0 then
		error "Arguments after <cwd> must be <tab-title> <command> pairs."
	end if

	set projectDir to item 1 of argv

	tell application "Ghostty"
		activate
		delay 0.2

		set targetWindow to missing value
		set reuseInitialTab to false

		if (count of windows) is 0 then
			set cfg to new surface configuration
			set initial working directory of cfg to projectDir
			set command of cfg to "/bin/bash"
			set targetWindow to new window with configuration cfg
			set reuseInitialTab to true
			delay 0.4
		else
			set targetWindow to front window
		end if

		set argIndex to 2
		repeat while argIndex <= (count of argv)
			set tabTitle to item argIndex of argv
			set commandText to item (argIndex + 1) of argv

			set cfg to new surface configuration
			set initial working directory of cfg to projectDir
			set command of cfg to "/bin/bash"

			if reuseInitialTab then
				set targetTab to selected tab of targetWindow
				set reuseInitialTab to false
			else
				set targetTab to new tab in targetWindow with configuration cfg
			end if

			delay 0.2
			select tab targetTab

			set targetTerminal to focused terminal of targetTab
			try
				perform action ("set_tab_title:" & tabTitle) on targetTerminal
			end try

			input text commandText to targetTerminal
			send key "enter" to targetTerminal

			set argIndex to argIndex + 2
		end repeat
	end tell
end run
