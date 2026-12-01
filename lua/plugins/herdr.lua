local M = {}

-- codediff review progress → labels on this herdr-core terminal (codediff.left / codediff.total),
-- which the herdr-app sidebar shows on the agent row. Sums every open review tab.
local function codediff_review_labels()
	local terminal = vim.env.HC_TERMINAL_ID
	if not terminal or vim.fn.executable('hc') == 0 then
		return
	end
	local sent, timer = nil, nil

	local function counts()
		local ok, session = pcall(require, 'codediff.ui.lifecycle.session')
		if not ok then
			return nil
		end
		local left, total, any = 0, 0, false
		for _, diff in pairs(session.get_active_diffs()) do
			local tree = diff.explorer and diff.explorer.review_ctx and diff.explorer.tree
			for _, root in ipairs(tree and tree:get_nodes() or {}) do
				local review = root.data and root.data.review
				if review then
					any = true
					total = total + review.total
					left = left + review.total - review.viewed
				end
			end
		end
		return any and { left = left, total = total } or nil
	end

	local function push()
		local c = counts()
		local key = c and (c.left .. '/' .. c.total) or ''
		if key == sent then
			return
		end
		sent = key
		local args = c and { 'codediff.left=' .. c.left, 'codediff.total=' .. c.total } or { 'codediff.left=', 'codediff.total=' }
		vim.system(vim.list_extend({ 'hc', 'label', terminal }, args), { text = true })
	end

	-- The tree fills in asynchronously and refreshes on its own: poll while a diff is open.
	local function watch()
		if timer then
			return
		end
		timer = vim.uv.new_timer()
		timer:start(200, 1000, vim.schedule_wrap(function()
			push()
			local ok, session = pcall(require, 'codediff.ui.lifecycle.session')
			if not ok or next(session.get_active_diffs()) == nil then
				timer:stop()
				timer:close()
				timer = nil
			end
		end))
	end

	local group = vim.api.nvim_create_augroup('KoalaCodediffHerdr', { clear = true })
	vim.api.nvim_create_autocmd('User', { group = group, pattern = 'CodeDiffOpen', callback = watch })
	vim.api.nvim_create_autocmd('User', { group = group, pattern = { 'CodeDiffViewedChange', 'CodeDiffClose' }, callback = function()
		vim.schedule(push)
	end })
	vim.api.nvim_create_autocmd('VimLeavePre', { group = group, callback = function()
		if sent and sent ~= '' then
			vim.system({ 'hc', 'label', terminal, 'codediff.left=', 'codediff.total=' }):wait(500)
		end
	end })
end

-- Agents (kv --ai) run in a :terminal, which swallows their OSC 7501 status.
-- Forward it to the outer terminal so herdr-app shows them. Only the forwarder:
-- pane navigation stays with Navigator.nvim. Registers nothing outside herdr-core.
table.insert(M, {
	'ofirgall/herdr-nvim-nav',
	lazy = false,
	config = function()
		require('herdr-nvim-nav.status_forward').setup()
		codediff_review_labels()
	end,
})

return M
