# Talk to an open Roblox Studio from Git Bash. Load with:  export RBX=/path/to/a/temp/folder; . studio.sh
# First start the connection once, in the background:
#   powershell -NoProfile -ExecutionPolicy Bypass -File daemon.ps1 -Q "$(cygpath -w "$RBX")"      (stop it: touch "$RBX/stop")
# Studio needs its MCP server switched on (Assistant settings).
mkdir -p "$RBX"
# rbx <name> : sends the MCP calls (JSON list) from stdin, prints the answer
rbx(){ local n="$1" i=0; rm -f "$RBX/$n.out"; cat > "$RBX/$n.part"; mv "$RBX/$n.part" "$RBX/$n.json"
  while [ ! -f "$RBX/$n.out" ] && [ $i -lt "${2:-600}" ]; do sleep 0.2; i=$((i+1)); done
  [ -f "$RBX/$n.out" ] && cat "$RBX/$n.out" || echo "NO REPLY"; }
jstr(){ powershell -NoProfile -Command "Add-Type -AssemblyName System.Web.Extensions; \$j=New-Object System.Web.Script.Serialization.JavaScriptSerializer; \$j.MaxJsonLength=100000000; [Console]::OutputEncoding=[Text.UTF8Encoding]::new(\$false); [Console]::Out.Write(\$j.Serialize([IO.File]::ReadAllText('$(cygpath -w "$1")')))"; }
# rbxlua <name> <Edit|Server|Client> <file.luau> : runs a file, prints what it returns
rbxlua(){ local c; c=$(jstr "$3"); printf '[{"name":"execute_luau","arguments":{"datamodel_type":"%s","code":%s}}]' "$2" "$c" | rbx "$1"; }
# play <name> true|false : starts or stops the test. Wait about 6 seconds after a start
play(){ echo "[{\"name\":\"start_stop_play\",\"arguments\":{\"is_start\":$2}}]" | rbx "$1" 200; }
# dev <id|off> : shows the game like on a device, only while not playing: iphone_16, samsung_galaxy_a16, ipad_10th_generation, hd_1080
dev(){ local c="S:SetDeviceAsync('$1')"; [ "$1" = off ] && c="S:StopSimulationAsync()"; echo "local S = game:GetService('StudioDeviceSimulatorService') local ok, e = pcall(function() $c end) return '$1 ' .. tostring(ok) .. ' ' .. tostring(e or '')" > "$RBX/dev.luau"; rbxlua dev Edit "$RBX/dev.luau"; }
# snap <name> [Client|Edit] : a picture of the game window, saved as $RBX/<name>_1_*.jpg. No picture after 15 s = the monitor sleeps (awake.ps1)
snap(){ echo "[{\"name\":\"screen_capture\",\"arguments\":{\"capture_id\":\"$1\",\"datamodel_type\":\"${2:-Client}\"}}]" | rbx "$1" 300; }
# shot <name> <Edit|Client> cx cy cz lx ly lz : a picture from a place, looking at a place
shot(){ echo "[{\"name\":\"screen_capture\",\"arguments\":{\"capture_id\":\"$1\",\"datamodel_type\":\"$2\",\"camera_position\":[$3,$4,$5],\"look_at_position\":[$6,$7,$8]}}]" | rbx "$1" 300; }
# inside <name> <Server|Client> "<lua>" : runs in the VM of the game itself, so require() gives the living modules, not fresh copies.
# need("Name") finds a module of the game by its name. Return a string. LONG=600 waits up to 60 seconds
inside(){ local cls=Script at='game.ServerScriptService'; [ "$2" = Client ] && cls=LocalScript at='game.Players.LocalPlayer.PlayerScripts'
  { cat <<LUA
workspace:SetAttribute("ZZOut", nil)
local sc = Instance.new("$cls") sc.Name = "ZZProbe"
sc.Source = [==[
local places = { game.ReplicatedStorage, "$2" == "Client" and game.Players.LocalPlayer.PlayerScripts or game.ServerScriptService }
local function need(name) for _, p in places do for _, m in p:GetDescendants() do if m:IsA("ModuleScript") and m.Name == name then return require(m) end end end error("no module " .. name) end
local ok, out = pcall(function()
$3
end)
workspace:SetAttribute("ZZOut", tostring(ok) .. " " .. tostring(out))
]==]
sc.Parent = $at
for _ = 1, ${LONG:-100} do if workspace:GetAttribute("ZZOut") then break end task.wait(0.1) end
sc:Destroy()
return workspace:GetAttribute("ZZOut") or "NO ANSWER"
LUA
  } > "$RBX/in_$1.luau"; rbxlua "$1" "$2" "$RBX/in_$1.luau"; }
# push : copies src/shared, src/server and src/client into the open place and compiles everything. Only while not playing.
# File names: Main.server.luau = Script, Main.client.luau = LocalScript, all others = ModuleScript
push(){ local out="$RBX/push.luau" f b cls nm p; { cat <<'LUA'
local RS, SSS, SP = game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService"), game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local function dir(p, n) local f = p:FindFirstChild(n) or Instance.new("Folder"); f.Name = n; f.Parent = p; return f end
local n, bad = 0, {}
local function put(parent, name, class, src)
	local s = parent:FindFirstChild(name)
	if s and s.ClassName ~= class then s:Destroy(); s = nil end
	if not s then s = Instance.new(class); s.Name = name end
	if s.Source ~= src then s.Source = src end
	s.Parent = parent; n += 1
	local f, err = loadstring(src, name)
	if not f then table.insert(bad, name .. ": " .. tostring(err)) end
end
LUA
  for f in src/shared/*.luau src/server/*.luau src/client/*.luau; do [ -f "$f" ] || continue
    b=$(basename "$f" .luau); cls=ModuleScript; nm=$b
    case "$f" in src/shared/*) p='dir(RS,"Shared")';; src/server/*) p='dir(SSS,"Server")';; *) p='dir(SP,"Client")';; esac
    case "$b" in *.server) cls=Script; nm=${b%.server};; *.client) cls=LocalScript; nm=${b%.client};; esac
    printf 'put(%s, "%s", "%s", [=====[\n' "$p" "$nm" "$cls"; cat "$f"; printf ']=====])\n'; done
  echo 'return "pushed " .. n .. (#bad > 0 and "\nSYNTAX\n" .. table.concat(bad, "\n") or " all compile")'; } > "$out"; rbxlua push Edit "$out"; }
# leftovers : anything a test left behind (its name starts with ZZ). Must be 0 before publishing
leftovers(){ echo 'local o = {} for _, d in game:GetDescendants() do local ok, n = pcall(function() return d.Name end) if ok and n:sub(1, 2) == "ZZ" then table.insert(o, d:GetFullName()) end end return "left: " .. #o .. " " .. table.concat(o, ", ")' > "$RBX/left.luau"; rbxlua left Edit "$RBX/left.luau"; }
