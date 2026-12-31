-- Indices are save IDs. Append entries instead of reordering them.
local C = {}
local rgb = Color3.fromRGB

C.events = {"Clear", "Rainstorm", "Eclipse"}
C.zones = {
	Pond = {name="Pearl Pond", level=1},
	Shore = {name="Sunlit Shore", level=1},
	Ocean = {name="Open Ocean", level=3},
	Basin = {name="Crownwater Basin", level=5},
	Grotto = {name="Whisper Grotto", level=7},
	Deep = {name="Basin Depths", level=9},
}
C.priceIsland, C.levelIsland = 320, 5
local unlocks = {
	"Home waters", "Hook slot & Reedwing", "Ocean & Rowboat", "Sinker slot & weather bonuses",
	"Crownwater pass & Glimmer", "Prism & Skiff", "Whisper Grotto", "Chorus & Ferry",
	"Basin Depths & Sounder", "Eclipse legends", "Abyssal Cutter", "Ancient fish",
}
function C.need(level)
	-- Keep the first upgrades quick, then pace unlocks against Basin earnings.
	return 30 + (level-1)*(16 + 4*level) + 15*math.max(0,level-4)^2
end
function C.nextUnlock(level)
	return unlocks[level+1] or "All waters open"
end

local function rod(name, price, level, desc, luck, lure, control, resilience, maxWeight, distance, mutation, double, bonus)
	return {
		name=name, price=price, level=level, luck=luck, lure=lure, control=control, resilience=resilience,
		maxWeight=maxWeight, distance=distance, mutation=mutation, double=double, bonus=bonus,
		desc=string.format("%s • Lv %d • +%d%% value\nLuck %d%%  Lure %d%%  Control %d%%  Resilience %d%%\n%d kg  •  %d studs  •  Mutation %d%%  •  Double %d%%",
			desc, level, bonus, luck, lure, control, resilience, maxWeight, distance, mutation, double),
	}
end
C.rod = {
	rod("Sprig", 0, 1, "Starter", 0, 0, 0, 0, 9, 38, 2, 0, 0),
	rod("Reedwing", 95, 2, "Fast bites", 8, 28, 6, 5, 32, 52, 3, 0, 2),
	rod("Glimmer", 480, 5, "Mutation specialist", 35, 12, 11, 9, 85, 64, 10, 2, 4),
	rod("Sounder", 1750, 9, "Heavy hauls", 24, 16, 20, 18, 350, 86, 6, 5, 6),
}
C.hook = {
	{name="Basket", price=35, level=2, bonus=1, desc="Lv 2 • All waters • +25% Common & Uncommon roll weight, +1% value."},
	{name="Scout", price=140, level=3, bonus=2, desc="Lv 3 • All waters • +35% Rare+ roll weight, −8 pts lure, +2% value."},
	{name="Keel", price=295, level=5, bonus=3, island=true, desc="Lv 5 + Basin pass • All waters • +40% kg limit, +3% value."},
}
C.sinker = {
	{name="Twin", price=165, level=4, bonus=1, desc="Lv 4 • All waters • +9 pts double chance with two free slots, +1% value."},
	{name="Prism", price=410, level=6, discoveries=5, bonus=2, desc="Lv 6 + 5 species • All waters • +6 pts mutation chance, +2% value."},
	{name="Chorus", price=700, level=8, island=true, bonus=3, desc="Lv 8 + Basin pass • All waters • +3% value. Group Pearl chance rises from 8% to 20% for nearby anglers. No stacking."},
}
C.cooler, C.boat = {}, {}
for i, name in ipairs({"Canvas","Wooden","Insulated","Deepwater","Relic"}) do
	local capacity = ({10,20,35,55,80})[i]
	local level = ({1,2,4,7,10})[i]
	C.cooler[i] = {name=name, price=({0,140,475,1250,3400})[i], level=level, capacity=capacity,
		desc=string.format("Lv %d • Room for %d fish of any weight.", level, capacity)}
end
for i, name in ipairs({"Rowboat","Skiff","Ferry","Abyssal Cutter"}) do
	local seats, speed, level = ({2,2,4,4})[i], ({31,50,42,65})[i], ({3,6,8,11})[i]
	C.boat[i] = {name=name, price=({130,680,1450,4000})[i], level=level, speed=speed, seats=seats,
		desc=string.format("Lv %d • %d seats including helm • %d studs/s", level, seats, speed)}
end
function C.stats(d)
	local s = table.clone(C.rod[d.rod])
	if d.hook == 2 then s.lure -= 8 end
	if d.hook == 3 then s.maxWeight = math.round(s.maxWeight*140)/100 end
	if d.sinker == 1 then s.double += 9 end
	if d.sinker == 2 then s.mutation += 6 end
	if d.hook > 0 then s.bonus += C.hook[d.hook].bonus end
	if d.sinker > 0 then s.bonus += C.sinker[d.sinker].bonus end
	return s
end

C.rarities = {"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ancient"}
C.traits = {"Rosegill","Saltfleck","Fernstripe","Halofin"}
C.mutations = {"Sunfoil","Ghostglass","Starcoal","Auroraveil"}
C.tint = {
	Rosegill=rgb(255,98,145), Saltfleck=rgb(227,252,255), Fernstripe=rgb(122,250,124), Halofin=rgb(255,209,118),
	Sunfoil=rgb(255,175,26), Ghostglass=rgb(137,248,255), Starcoal=rgb(94,68,176), Auroraveil=rgb(32,255,175),
}
local hints = {
	Pond="Among the lily pads", Shore="Along the warm sand", Ocean="Beyond the piers",
	Basin="Within a mountain ring", Grotto="Beneath a hidden arch", Deep="At the lake's dark heart",
}
local function fish(name, zone, level, rarity, base, xp, minKg, maxKg, minCm, maxCm, color, event)
	return {
		name=name, zone=zone, level=level, rarity=rarity, base=base, xp=xp, color=Color3.fromHex(color),
		minWeight=minKg, maxWeight=maxKg, minLength=minCm, maxLength=maxCm, hint=hints[zone],
		traits=C.traits, mutations=C.mutations, event=event,
		advice=(if maxKg>350 then "Sounder + Keel" elseif maxKg>85 then "Sounder" elseif maxKg>32 then "Glimmer" elseif maxKg>9 then "Reedwing" else "Sprig"),
	}
end
C.fish = {
	fish("Petal Pip","Pond",1,1,17,14,0.08,0.8,6,22,"FF8676"),
	fish("Teacup Barb","Pond",1,1,19,15,0.13,1.5,8,31,"ADE26F"),
	fish("Ribbonmint","Pond",1,2,21,18,0.3,2.4,15,51,"24D0AF"),
	fish("Lotus Lens","Pond",2,3,31,31,1.3,6,26,62,"D49BFA"),
	fish("Drizzle Crown","Pond",4,4,44,47,2,16,31,82,"5A9CFC","Rainstorm"),
	fish("Buttercap","Shore",1,1,18,15,0.3,2.6,13,38,"FFCA4C"),
	fish("Sand Stitch","Shore",1,1,20,16,0.2,1.9,18,64,"EB966A"),
	fish("Tangerine Dart","Shore",1,2,23,20,0.5,4,19,52,"FF672A"),
	fish("Surf Harp","Shore",1,3,34,33,1,9,24,65,"2FBDFD"),
	fish("Cinder Sail","Shore",3,4,47,46,4,29,42,114,"ED4A59"),
	fish("Cloudwake","Ocean",3,1,28,23,2,12,35,82,"A9ECDE"),
	fish("Chartfin","Ocean",3,2,33,26,3,18,45,95,"4BA6E5"),
	fish("Cobalt Quill","Ocean",3,3,39,35,5,30,58,130,"3246C9"),
	fish("Parasol Ray","Ocean",4,4,58,51,8,67,70,170,"FF835E"),
	fish("Squall Organ","Ocean",6,5,100,92,21,115,130,283,"A480DB","Rainstorm"),
	fish("Mistbell","Basin",5,1,35,29,1,16,34,83,"96CEEB"),
	fish("Copper Chime","Basin",5,2,39,34,4,28,45,115,"D77644"),
	fish("Cliff Swallowtail","Basin",5,3,48,42,7,70,54,160,"D8ABFF"),
	fish("Glacier Wheel","Basin",6,4,63,61,26,96,85,185,"70E4FA"),
	fish("Veil of Orra","Basin",8,6,275,280,52,230,140,415,"FFF4AB"),
	fish("Ink Lantern","Grotto",7,2,46,38,1,19,22,85,"6263A0"),
	fish("Cave Lyre","Grotto",7,3,54,51,4,49,61,141,"51D8CA"),
	fish("Marble Dancer","Grotto",7,4,66,70,20,77,91,179,"DAA6B4"),
	fish("Night Orchard","Grotto",8,5,110,108,54,165,152,285,"BB55E3"),
	fish("Vesperwake","Grotto",10,6,310,305,72,267,164,430,"FF4FBE","Eclipse"),
	fish("Dusk Spindle","Deep",9,2,60,50,7,69,65,170,"798ACF"),
	fish("Silver Plume","Deep",9,3,71,62,30,154,101,289,"C4DBFA"),
	fish("Vaultback","Deep",9,4,82,75,49,245,137,346,"2DC2B3"),
	fish("Abyss Compass","Deep",9,5,129,133,100,331,204,455,"FC8950"),
	fish("Oath of the Caldera","Deep",12,7,490,480,185,480,307,681,"F1CD63"),
}
return C
