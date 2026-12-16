-- Environment variables live in ~/.config/uwsm/env (+ env.d/gpu, env.d/locale).
-- Their `export K=V` lines are read here so the session without uwsm gets the same values.
local function parse(line)
	local k, v = line:match("^%s*export%s+([%a_][%w_]*)=(.*)$")
	if not k then return nil end
	local q = v:sub(1, 1)
	if q == '"' or q == "'" then
		v = v:match("^" .. q .. "(.-)" .. q) or v:sub(2)
	else
		v = v:gsub("%s+#.*$", ""):gsub("%s+$", "")
	end
	-- Expand $VAR / ${VAR} like the shell, except inside '...'
	if q ~= "'" then
		v = v:gsub("%$({?)([%a_][%w_]*)}?", function(_, name) return os.getenv(name) or "" end)
	end
	-- Drop PATH entries repeated by reloads
	if k == "PATH" then
		local dirs, seen = {}, {}
		for dir in v:gmatch("[^:]+") do
			if not seen[dir] then
				seen[dir] = true
				table.insert(dirs, dir)
			end
		end
		v = table.concat(dirs, ":")
	end
	return k, v
end

for _, name in ipairs({ "env", "env.d/gpu", "env.d/locale" }) do
	local f = io.open(os.getenv("HOME") .. "/.config/uwsm/" .. name)
	if f then
		for line in f:lines() do
			local ok, k, v = pcall(parse, line)
			if ok and k then hl.env(k, v) end
		end
		f:close()
	end
end
