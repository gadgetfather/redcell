-- Closes the one document that was opened for timing and quits Numbers, without saving: quit_numbers.applescript NAME
on run argv
	tell application "Numbers"
		if (count of documents) is not 1 then error "Numbers has other documents open. Nothing was closed."
		if name of front document does not start with (item 1 of argv) then error "Numbers has another document open. Nothing was closed."
		close front document saving no
		quit saving no
	end tell
end run
