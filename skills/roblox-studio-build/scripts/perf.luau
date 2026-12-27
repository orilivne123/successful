local RunService, Stats = game:GetService("RunService"), game:GetService("Stats")
local n, t0, worst = 0, os.clock(), 0
while os.clock() - t0 < 5 do local dt = RunService.RenderStepped:Wait() n += 1 worst = math.max(worst, dt) end
local parts = 0 for _, d in workspace:GetDescendants() do if d:IsA("BasePart") then parts += 1 end end
return string.format("fps %.0f worst %.0fms parts %d mem %dMB draw %s tris %s", n / 5, worst * 1000, parts, Stats:GetTotalMemoryUsageMb(), tostring(Stats.SceneDrawcallCount), tostring(Stats.SceneTriangleCount))
