-- Rex configuration

local HOME = os.getenv("HOME") or ""
local SHELL = "com.superlogical.terminal.shell"
local TERMINAL = "com.superlogical.terminal"

local function check(result, err)
	if result == nil then
		error(err, 0)
	end
	return result
end

local function shell(options)
	options = options or {}
	return rex.layout.block({
		flavor = SHELL,
		options = options,
	})
end

-- ============================================================
-- KEYBINDINGS
-- ============================================================

local leader = "ctrl+s>"

rex.bind(leader .. "ctrl+s", "pane.send_key", { key = "ctrl+s" })
rex.bind(leader .. "shift+'", "pane.split", { direction = "down" })
rex.bind(leader .. "shift+5", "pane.split", { direction = "right" })
rex.bind(leader .. "[", "pane.copy_mode.enter")
rex.bind(leader .. "z", "pane.zoom")
rex.bind(leader .. "x", "pane.close")

rex.action({
	name = "new_window",
	title = "New Window",
	category = "Client",

	run = function(ctx)
		local id = ctx.session_id
		if not id then
			error("New window requires an active session", 0)
		end

		return check(rex.call("session.new_window", {
			session_id = id,
			layout = shell({ cwd = HOME }),
		}))
	end,
})

rex.bind(leader .. "c", "new_window")
rex.bind(leader .. "n", "client.tab.next")
rex.bind(leader .. "p", "client.tab.previous")

for i = 1, 5 do
	rex.bind(leader .. i, "client.tab.goto", { index = i })
end

rex.bind("ctrl+h", "pane.focus.left")
rex.bind("ctrl+j", "pane.focus.down")
rex.bind("ctrl+k", "pane.focus.up")
rex.bind("ctrl+l", "pane.focus.right")

-- ============================================================
-- SESSION HELPERS
-- ============================================================

local function get_session(label)
	local result = check(rex.call("session.list"))

	for _, session in ipairs(result.sessions or {}) do
		if session.label == label then
			return session.session_id
		end
	end
end

local function create_session(label, windows)
	local result = check(rex.call("session.create", {
		label = label,
		initial_windows = windows,
	}))

	return result.session_id
end

local function select_session(ctx, session_id)
	if not ctx.client_id then
		error("Cannot select session: no client ID", 0)
	end

	local result, err = rex.call("client.perform", {
		client_id = ctx.client_id,
		action = "session.select",
		args = {
			session_id = session_id,
		},
		origin = ctx.origin,
		session_id = session_id,
		timeout_ms = 2000,
	})

	if result == nil then
		rex.log("error", "Session selection failed: " .. tostring(err))
		error(err, 0)
	end
end

local function session_view(session_id)
	check(rex.call("session.attach", {
		session_id = session_id,
	}))

	return check(rex.call("session.view", {
		session_id = session_id,
	}))
end

local function find_window(session_id, label)
	local view = session_view(session_id)

	for _, window in ipairs(view.windows or {}) do
		if window.label == label then
			return window
		end
	end
end

local function focus_window(session_id, label, options)
	local window = find_window(session_id, label)
	local created = false

	if window == nil then
		local result = check(rex.call("session.new_window", {
			session_id = session_id,
			window_label = label,
			layout = shell(options),
		}))

		window = { window_id = result.window_id }
		created = true
	end

	check(rex.call("session.focus_window", {
		session_id = session_id,
		window_id = window.window_id,
	}))

	return window.window_id, created
end

-- ============================================================
-- MAIN SESSION
-- ============================================================

rex.action({
	name = "goto_main",
	title = "Go to Main Session",
	category = "Sessions",

	run = function(ctx)
		local id = get_session("main")

		if not id then
			id = create_session("main", {
				{
					window_label = "shell",
					layout = shell(),
				},
			})
		end

		select_session(ctx, id)
	end,
})

-- ============================================================
-- HUB: AI + CHAT + MAIL
-- ============================================================

local HUB = {
	ai = {
		label = "ai",
		cwd = HOME .. "/Documents",
		command = {
			"pi",
			"--no-session",
			"--exclude-tools",
			"read,write",
		},
	},

	chat = {
		label = "chat",
		cwd = HOME .. "/Documents/Email",
		command = { "slk" },
	},

	mail = {
		label = "mail",
		cwd = HOME .. "/Documents/Email",
		command = { "aerc" },
	},
}

local function ensure_hub()
	local id = get_session("hub")

	if id then
		return id
	end

	return create_session("hub", {
		{
			window_label = HUB.ai.label,
			layout = shell({
				cwd = HUB.ai.cwd,
				command = HUB.ai.command,
			}),
		},
		{
			window_label = HUB.mail.label,
			layout = shell({
				cwd = HUB.mail.cwd,
				command = HUB.mail.command,
			}),
		},
		{
			window_label = HUB.chat.label,
			layout = shell({
				cwd = HUB.chat.cwd,
				command = HUB.chat.command,
			}),
		},
	})
end

local function ensure_hub_command(session_id, window_id, spec)
	local view = session_view(session_id)

	for _, window in ipairs(view.windows or {}) do
		if window.window_id == window_id then
			for _, layer in ipairs(window.layers or {}) do
				if layer.kind == "tiled" then
					for _, block in ipairs(layer.blocks or {}) do
						local proc = rex.block.call(TERMINAL, "process", {
							session_id = session_id,
							block_id = block.block_id,
						})

						local dead = proc == nil or proc.last_exit ~= nil or proc.child == nil
						if dead then
							check(rex.call("session.close_window", {
								session_id = session_id,
								window_id = window_id,
							}))

							local result = check(rex.call("session.new_window", {
								session_id = session_id,
								window_label = spec.label,
								layout = shell({
									cwd = spec.cwd,
									command = spec.command,
								}),
							}))

							return result.window_id
						end

						local fg = proc.foreground
						local child = proc.child
						local expected = spec.command and spec.command[1] or ""
						local fg_name = fg and (fg.name or fg.argv0 or "") or ""
						local child_name = child and (child.name or child.argv0 or "") or ""
						local running = false

						if expected ~= "" then
							running = string.find(fg_name, expected, 1, true) ~= nil
								or string.find(child_name, expected, 1, true) ~= nil
								or (fg ~= nil and child ~= nil and fg.pid ~= child.pid)
						end

						if not running and spec.command then
							local cmdline = table.concat(spec.command, " ")
							rex.block.call(TERMINAL, "write", {
								session_id = session_id,
								block_id = block.block_id,
								data = "cd " .. string.format("%q", spec.cwd) .. " && " .. cmdline .. "\n",
							})
						end

						return window_id
					end
				end
			end
		end
	end
end

local function open_hub(ctx, name)
	local spec = HUB[name]
	if not spec then
		error("Unknown hub window: " .. name, 0)
	end

	local id = ensure_hub()
	local window_id, created = focus_window(id, spec.label, {
		cwd = spec.cwd,
		command = spec.command,
	})

	if not created then
		ensure_hub_command(id, window_id, spec)
	end

	select_session(ctx, id)
end

rex.action({
	name = "ai",
	title = "Open AI chat",
	category = "Hub",
	run = function(ctx)
		open_hub(ctx, "ai")
	end,
})

rex.action({
	name = "mail",
	title = "Open Mail client",
	category = "Hub",
	run = function(ctx)
		open_hub(ctx, "mail")
	end,
})

rex.action({
	name = "chat",
	title = "Open Chat client",
	category = "Hub",
	run = function(ctx)
		open_hub(ctx, "chat")
	end,
})

-- ============================================================
-- CURRENT DIRECTORY
-- ============================================================

local function current_directory(ctx)
	if ctx.block_id and ctx.session_id then
		local proc = rex.block.call(TERMINAL, "process", {
			session_id = ctx.session_id,
			block_id = ctx.block_id,
		})

		local cwd = proc and proc.foreground and proc.foreground.cwd

		if cwd and cwd ~= "" then
			return cwd
		end

		local pwd = rex.block.call(TERMINAL, "pwd", {
			session_id = ctx.session_id,
			block_id = ctx.block_id,
		})

		if pwd and pwd.pwd and pwd.pwd ~= "" then
			return pwd.pwd
		end
	end

	return os.getenv("PWD") or HOME
end

-- ============================================================
-- COMMAND SPLITS
-- ============================================================

local SPLIT = {
	right = { direction = "horizontal", side = "after" },
	left = { direction = "horizontal", side = "before" },
	bot = { direction = "vertical", side = "after" },
	top = { direction = "vertical", side = "before" },
}

rex.action({
	name = "split_command",
	title = "Split and Run Command",
	category = "Panes",

	run = function(ctx, args)
		local id = ctx.session_id
		if not id then
			error("Split command requires an active session", 0)
		end

		args = args or {}
		local command = args.command
		if type(command) ~= "table" or #command == 0 then
			error("split_command requires args.command", 0)
		end

		local split = SPLIT[args.split or "right"] or SPLIT.right

		return check(rex.call("session.new_split", {
			session_id = id,
			direction = args.direction or split.direction,
			side = args.side or split.side,
			focus = args.focus ~= false,
			layout = {
				block = {
					flavor = SHELL,
					options = {
						cwd = args.cwd or current_directory(ctx),
						command = command,
					},
				},
			},
		}))
	end,
})

-- ============================================================
-- FLOATING SCRATCH TERMINAL
-- ============================================================

local scratch_layers = {}

local function scratch_key(session_id, window_id)
	return session_id .. "/" .. window_id
end

local function is_scratch_layer(layer)
	if layer.kind ~= "floating" then
		return false
	end

	for _, block in ipairs(layer.blocks or {}) do
		if block.label == "todo" then
			return false
		end
	end

	return true
end

local function find_scratch(session_id)
	local view = session_view(session_id)

	for _, window in ipairs(view.windows or {}) do
		if window.window_id == view.active_window_id then
			local key = scratch_key(session_id, window.window_id)
			local remembered = scratch_layers[key]

			if remembered then
				for _, layer in ipairs(window.layers or {}) do
					if layer.layer_id == remembered then
						return layer, window.window_id
					end
				end
				scratch_layers[key] = nil
			end

			for _, layer in ipairs(window.layers or {}) do
				if layer.kind == "floating" then
					for _, block in ipairs(layer.blocks or {}) do
						if block.label == "scratch" then
							scratch_layers[key] = layer.layer_id
							return layer, window.window_id
						end
					end
				end
			end

			for _, layer in ipairs(window.layers or {}) do
				if is_scratch_layer(layer) then
					scratch_layers[key] = layer.layer_id
					return layer, window.window_id
				end
			end

			return nil, window.window_id
		end
	end
end

rex.action({
	name = "scratch",
	title = "Toggle Scratch Terminal",
	category = "Utilities",

	run = function(ctx)
		local id = ctx.session_id
		if not id then
			error("Scratch requires an active session", 0)
		end

		local layer, window_id = find_scratch(id)

		if layer then
			for _, block in ipairs(layer.blocks or {}) do
				if block.label == "scratch" then
					rex.call("session.set_block_label", {
						session_id = id,
						block_id = block.block_id,
						label = "",
					})
				end
			end

			local minimized = layer.state == "minimized"

			return check(rex.call("session.set_layer_state", {
				session_id = id,
				layer_id = layer.layer_id,
				state = minimized and "normal" or "minimized",
				focus = minimized,
			}))
		end

		local created = check(rex.session.new_layer({
			session_id = id,
			bounds = { 0.1, 0.1, 0.8, 0.8 },
			focus = true,
			layout = rex.layout.block({
				flavor = SHELL,
				options = {
					cwd = current_directory(ctx),
				},
			}),
		}))

		if window_id and created.layer_id then
			scratch_layers[scratch_key(id, window_id)] = created.layer_id
		end

		return created
	end,
})

-- ============================================================
-- FLOATING TODO
-- ============================================================

rex.action({
	name = "todo",
	title = "Open Todo List",
	category = "Utilities",

	run = function(ctx)
		local id = ctx.session_id
		if not id then
			error("Todo requires an active session", 0)
		end

		return check(rex.session.new_layer({
			session_id = id,
			bounds = { 0.25, 0.375, 0.5, 0.25 },
			focus = true,
			layout = rex.layout.block({
				flavor = SHELL,
				label = "todo",
				options = {
					cwd = current_directory(ctx),
					command = {
						"vim",
						HOME .. "/Documents/todo.txt",
						"-c",
						"set laststatus=0",
						"+normal!Go",
						"+startinsert",
					},
				},
			}),
		}))
	end,
})

-- ============================================================
-- OPEN URL
-- ============================================================

rex.action({
	name = "open_visible_url",
	title = "Open URL",
	description = "Select a URL from visible terminal output",

	run = function(ctx)
		local screen, err = rex.block.call(TERMINAL, "format", {
			session_id = ctx.session_id,
			block_id = ctx.block_id,
			format = "text",
			max_bytes = 262144,
		})

		if not screen then
			error(err or "Could not read terminal screen")
		end

		local content = screen.content or ""
		if content == "" then
			return
		end

		-- Url extraction
		local urls_result = check(rex.exec({ "sh", "-c", "xurls | sort -u" }, { stdin = content }))

		local items = {}
		local seen = {}

		for line in (urls_result.stdout or ""):gmatch("[^\r\n]+") do
			if not seen[line] then
				seen[line] = true
				table.insert(items, { id = line, title = line, icon = "globe" })
			end
		end

		-- Path extraction
		local function is_path(p)
			return p:match("^/.+") or p:match("^~/") or p:match("^%./") or p:match("^%.%./")
		end

		for line in content:gmatch("[^\r\n]+") do
			for raw in (" " .. line):gmatch("[%s\"'%(%[<]+([^%s\"'<>|]+)") do
				local path = raw:gsub("[%)%],%.;:!?]+$", "")
				if is_path(path) and not seen[path] then
					seen[path] = true
					table.insert(items, { id = path, title = path, icon = "folder" })
				end
			end
		end

		if #items == 0 then
			return
		end

		local selected = rex.ui.pick({
			title = "Open URL",
			items = items,
		})

		if type(selected) == "table" then
			selected = selected.value or selected.text
		end

		if selected then
			local res = rex.exec({ "xdg-open", selected })
			if not res.ok then
				error(res.stderr)
			end
		end
	end,
})

-- ============================================================
-- ACTION SHORTCUTS
-- ============================================================

rex.bind(leader .. "s", "goto_main")
rex.bind(leader .. "e", "mail")
rex.bind(leader .. "q", "ai")
rex.bind(leader .. "w", "chat")
rex.bind(leader .. "o", "todo")

rex.bind("ctrl+shift+o", "open_visible_url")
rex.bind("ctrl+space", "scratch")
rex.bind(leader .. "l", "split_command", { command = { "cooldeck" } })
