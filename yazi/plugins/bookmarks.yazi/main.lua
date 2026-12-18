return {
	entry = function()
		local output = Command("sh")
			:arg("-c")
			:arg('sed "s|^~|$HOME|" "$HOME/.local/share/yazi/bookmarks" | fzf --tmux center,50%,40% --reverse')
			:stdout(Command.PIPED)
			:output()

		if output and output.status.success then
			local path = output.stdout:gsub("\n$", "")
			if path ~= "" then
				ya.emit("cd", { path })
			end
		end
	end,
}
