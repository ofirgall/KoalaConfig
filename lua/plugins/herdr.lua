local M = {}

-- Agents (kv --ai) run in a :terminal, which swallows their OSC 7501 status.
-- Forward it to the outer terminal so herdr-app shows them. Only the forwarder:
-- pane navigation stays with Navigator.nvim. Registers nothing outside herdr-core.
table.insert(M, {
	'ofirgall/herdr-nvim-nav',
	lazy = false,
	config = function()
		require('herdr-nvim-nav.status_forward').setup()
	end,
})

return M
