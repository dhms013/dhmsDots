local M = {}
local connected = {}
local connection_order = {}
local session
local topology_changed = false
local refresh_pending = false

local function is_internal(name)
	return name:match("^eDP%-") or name:match("^LVDS%-") or name:match("^DSI%-")
end

local function read_topology()
	local current = {}
	for _, monitor in ipairs(hl.get_monitors({ all = true })) do
		if monitor.name ~= "FALLBACK" then
			current[monitor.name] = monitor
		end
	end

	-- Keep the order of monitors that are still connected. Compare the objects
	-- as well as the names so a reconnect on the same connector counts as new.
	for index = #connection_order, 1, -1 do
		local name = connection_order[index]
		if current[name] ~= connected[name] then
			table.remove(connection_order, index)
			topology_changed = true
		end
	end

	local added = {}
	for name, monitor in pairs(current) do
		if monitor ~= connected[name] then
			added[#added + 1] = name
		end
	end
	-- The order of monitors that were already connected at startup is unknown.
	table.sort(added)
	for _, name in ipairs(added) do
		connection_order[#connection_order + 1] = name
		topology_changed = true
	end
	connected = current
end

local function stop_mirroring()
	if not session then
		for name, monitor in pairs(connected) do
			if monitor.is_mirror then
				hl.monitor({ output = name, mirror = "" })
			end
		end
		return
	end

	local has_enabled_survivor = false
	for name, monitor in pairs(connected) do
		local restore = session.restore[name]
		if monitor.enabled and not (restore and restore.disabled) then
			has_enabled_survivor = true
			break
		end
	end
	-- If the only originally enabled output was unplugged, leave one screen on.
	local keep_enabled
	if not has_enabled_survivor then
		keep_enabled = connected[session.source] and session.source or connection_order[1]
	end

	for name, rule in pairs(session.restore) do
		if name == keep_enabled then
			rule.disabled = false
		end
		-- Clear rules for unplugged connectors too, so they reconnect extended.
		hl.monitor(rule)
	end
	session = nil
end

local function apply_mirrors()
	local source = connected[session.source]
	if not source.enabled or source.is_mirror or session.applied then
		return
	end

	session.applied = true
	for name, monitor in pairs(connected) do
		if name ~= session.source then
			local rule = { output = name, mirror = session.source, disabled = false }
			session.restore[name] = { output = name, mirror = "", disabled = not monitor.enabled }
			if monitor.enabled and not monitor.is_mirror then
				-- Keep the live geometry even for outputs using a catch-all rule.
				-- A mirror's reported position becomes the source's position.
				rule.mode = ("%dx%d@%.3f"):format(monitor.width, monitor.height, monitor.refresh_rate)
				rule.position = ("%dx%d"):format(monitor.x, monitor.y)
				rule.scale = monitor.scale
				rule.transform = monitor.transform
			end
			hl.monitor(rule)
		end
	end
end

local function refresh_topology()
	read_topology()
	if topology_changed then
		topology_changed = false
		if session then
			stop_mirroring()
		end
	elseif session then
		apply_mirrors()
	end
end

local function schedule_refresh()
	if refresh_pending then
		return
	end
	refresh_pending = true
	-- On removal, Hyprland emits the event before dropping the output from
	-- get_monitors(). Apply rules after it has finished updating the layout.
	hl.timer(function()
		refresh_pending = false
		refresh_topology()
	end, { timeout = 1, type = "oneshot" })
end

function M.set_enabled(enabled)
	refresh_topology()
	if not enabled then
		stop_mirroring()
		return
	end
	if session or #connection_order < 2 then
		return
	end

	local internal
	local external
	for _, name in ipairs(connection_order) do
		if is_internal(name) then
			internal = internal or name
		else
			external = external or name
		end
	end
	if not external then
		return
	end

	local name = internal or external
	local source = connected[name]
	session = { source = name, restore = {}, applied = false }
	if not source.enabled or source.is_mirror then
		-- Wait for Hyprland to activate the source before assigning targets.
		session.restore[name] = { output = name, mirror = "", disabled = not source.enabled }
		hl.monitor({ output = name, mirror = "", disabled = false })
	else
		apply_mirrors()
	end
end

read_topology()
topology_changed = false
hl.on("monitor.added", function()
	-- Capture additions in event order even if several share a layout refresh.
	read_topology()
	schedule_refresh()
end)
hl.on("monitor.removed", schedule_refresh)
hl.on("monitor.layout_changed", schedule_refresh)

return M
