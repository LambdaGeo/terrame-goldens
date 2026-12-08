-- Golden trajectories of the TerraME "logo" package for the models that draw
-- no random numbers: the strategy of the agent in every cell, before the
-- first step and after every step.
--
-- SpatialPD is in logo 0.5.6 but missing from its load.lua, so import("logo")
-- does not define it: the file is loaded here from the package, unchanged.
--
-- Output: $GOLDEN_OUT/logo/grids/<case>.csv and $GOLDEN_OUT/logo/grids/cases.csv

dofile(os.getenv("GOLDEN_LUA").."/common.lua")
import("logo")

if not SpatialPD then
	dofile(tostring(packageInfo("logo").path).."/lua/SpatialPD.lua")
end

local function writeAgents(f, cs, step)
	for y = 0, cs.ydim - 1 do
		local row = {step, y}
		for x = 0, cs.xdim - 1 do
			row[#row + 1] = cs:get(x, y):getAgent().strategy
		end
		f:write(table.concat(row, ","), "\n")
	end
end

local meta = assert(io.open(goldenOutput("logo/grids/cases.csv"), "w"))
meta:write("case,model,arguments,seed,final_time,xdim,ydim,attribute\n")

Random{seed = 1}  -- nothing depends on it; set so nothing depends on the clock
local m = SpatialPD{}
local cs = m.cs
meta:write("spatial_pd,SpatialPD,,,", m.finalTime, ",", cs.xdim, ",", cs.ydim, ",strategy\n")
local f = openGrid(goldenOutput("logo/grids/spatial_pd.csv"), cs)
writeAgents(f, cs, 0)
m.timer:add(Event{priority = 100, action = function(ev) writeAgents(f, cs, ev:getTime()) end})
m:run()
f:close()
meta:close()
print("spatial_pd done")
