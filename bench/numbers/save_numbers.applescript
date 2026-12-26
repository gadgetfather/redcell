-- Saves the document that was opened for timing in Numbers' own format: save_numbers.applescript NAME FILE
on run argv
	tell application "Numbers"
		if (count of documents) is not 1 then error "Numbers has other documents open. Nothing was saved."
		if name of front document does not start with (item 1 of argv) then error "Numbers has another document open. Nothing was saved."
		with timeout of 300 seconds
			save front document in (POSIX file (item 2 of argv))
		end timeout
	end tell
end run
