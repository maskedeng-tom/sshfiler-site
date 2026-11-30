-- SSHFiler: opens iTerm2 tabs and brings them back to the front.
-- Put this file in ~/Library/Application Scripts/com.sshfiler.app/

-- Opens a tab (a window when there is none), types commandText, and returns "<window id>/<session id>".
on openTerminal(commandText)
	set wasRunning to application id "com.googlecode.iterm2" is running
	tell application id "com.googlecode.iterm2"
		activate
		if not wasRunning then
			-- iTerm2 opens its first window as it starts: wait for it, and use it.
			repeat 50 times
				if (count of windows) > 0 then exit repeat
				delay 0.1
			end repeat
		end if
		-- No window counts as current when, say, none has been in front yet: use the first one.
		set w to current window
		if w is missing value and (count of windows) > 0 then set w to first window
		if w is missing value then
			set w to (create window with default profile)
		else if wasRunning then
			tell w to create tab with default profile
		end if
		set windowID to id of w
		tell current session of w
			write text commandText
			return (windowID as text) & "/" & id
		end tell
	end tell
end openTerminal

-- Brings the session to the front, given "<window id>/<session id>" (or just the session id); false
-- when it is gone. Its own window is looked at first, the others only when it moved.
on showTerminal(terminalRef)
	if not (application id "com.googlecode.iterm2" is running) then return false
	set AppleScript's text item delimiters to "/"
	set parts to text items of terminalRef
	set AppleScript's text item delimiters to ""
	set sessionID to last item of parts
	tell application id "com.googlecode.iterm2"
		if (count of parts) > 1 then
			try
				set windowID to (first item of parts) as integer
				set ownWindow to window id windowID
				if my findIn(ownWindow, sessionID) then return true
			end try
		end if
		repeat with w in windows
			if my findIn(w, sessionID) then return true
		end repeat
	end tell
	return false
end showTerminal

on findIn(w, sessionID)
	tell application id "com.googlecode.iterm2"
		repeat with t in tabs of w
			repeat with s in sessions of t
				if id of s is sessionID then
					select w
					tell t to select
					tell s to select
					activate
					return true
				end if
			end repeat
		end repeat
	end tell
	return false
end findIn
