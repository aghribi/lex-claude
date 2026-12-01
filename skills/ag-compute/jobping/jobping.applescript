-- Mail rule action: hand a Slurm mail to jobping deliver.
-- Install: copy to ~/Library/Application Scripts/com.apple.mail/
using terms from application "Mail"
	on perform mail action with messages theMessages for rule theRule
		tell application "Mail"
			repeat with m in theMessages
				set s to subject of m
				set b to content of m
				set f to (do shell script "mktemp -t jobping")
				set fh to open for access (POSIX file f) with write permission
				write b to fh as «class utf8»
				close access fh
				do shell script "$HOME/.claude/skills/ag-compute/jobping/jobping deliver " & quoted form of s & " " & quoted form of f & "; rm -f " & quoted form of f
			end repeat
		end tell
	end perform mail action with messages
end using terms from
