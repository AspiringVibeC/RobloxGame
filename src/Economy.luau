-- Server only. All commands are synchronous, including double catches.
local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalog"))
local E = {}
local rng = Random.new()
local rollWeight = {5500, 2600, 820, 240, 42, 2, 1}
local rarityValue = {1, 1.2, 1.5, 2, 3, 5, 8}
local sizes = {"Tiny", "Small", "Standard", "Large", "Giant", "Massive"}
local sizeOdds = {8, 21, 45, 19, 6, 1}
local longSizeOdds = {4, 14, 43, 26, 10, 3}
local gradeBonus = {Good=1.05, Perfect=1.15}
local sizeValue = {0.8, 0.9, 1, 1.2, 1.5, 2}
local variantOdds = {50, 30, 15, 5}
local traitValue = {1.1, 1.2, 1.35, 1.5}
local mutationValue = {1.6, 2, 2.5, 3}
local function pick(weights)
	local total = 0
	for _, n in ipairs(weights) do total += n end
	local point = rng:NextNumber() * total
	for i, n in ipairs(weights) do
		point -= n
		if point <= 0 then return i end
	end
	return #weights
end
local function chance(percent)
	return rng:NextInteger(1, 100) <= percent
end
function E.new()
	return {
		level=1, xp=0, coins=0, pearls=0, rod=1, hook=0, sinker=0, cooler=1, boat=0,
		owned={rod={["1"]=true}, hook={}, sinker={}, cooler={["1"]=true}, boat={}},
		island=false, bag={}, book={}, discovered=0, serial=0,
	}
end
local function gainXP(d, xp)
	d.xp += xp
	while d.xp >= C.need(d.level) do
		d.xp -= C.need(d.level)
		d.level += 1
	end
end
local function remember(list, name)
	if name and not table.find(list, name) then table.insert(list, name) end
end
local function log(d, f)
	local key = tostring(f.species)
	local entry = d.book[key]
	if not entry then
		d.discovered += 1
		entry = {count=0, weight=0, bestValue=0, traits={}, mutations={}}
		d.book[key] = entry
		if d.discovered == 1 or d.discovered % 5 == 0 then
			d.coins += 50
			f.pearls += 2
			f.milestone = d.discovered
		end
		if C.fish[f.species].zone == "Deep" then f.pearls += 2 end
	end
	entry.count += 1
	entry.weight = math.max(entry.weight, f.weight)
	entry.bestValue = math.max(entry.bestValue, f.value)
	remember(entry.traits, f.trait)
	remember(entry.mutations, f.mutation)
	local best = entry.rarest
	if not best or f.odds < best.odds or (f.odds == best.odds and f.value > best.value) then
		entry.rarest = table.clone(f)
	end
	d.pearls += f.pearls
end

local function makeCatch(d, id, stats, weather, group, chorus, forced, long, grade)
	local sp = C.fish[id]
	local quality = grade and gradeBonus[grade] or 1
	local ti, mi, kg
	if forced then
		ti = table.find(C.traits, forced.trait)
		mi = table.find(C.mutations, forced.mutation)
		kg = forced.weight
	else
		local traitChance = (long and 28 or 22) + (grade=="Perfect" and 12 or 0)
		if chance(traitChance) then ti = pick(variantOdds) end
		if chance(stats.mutation) then mi = pick(variantOdds) end
	end
	local span = sp.maxWeight-sp.minWeight
	local proportion
	if kg then
		proportion = math.clamp((kg-sp.minWeight)/span, 0, 1)
	else
		local top = forced and sp.maxWeight or math.min(sp.maxWeight, stats.maxWeight)
		local odds = long and longSizeOdds or sizeOdds
		local band = pick(odds)
		if grade=="Perfect" then band = math.max(band,pick(odds)) end
		proportion = (top-sp.minWeight)/span * (band-1+rng:NextNumber())/6
		kg = sp.minWeight + span*proportion
	end
	local size = math.min(6, 1 + math.floor(proportion*6))
	local length = math.round(sp.minLength + (sp.maxLength-sp.minLength)*proportion)
	kg = math.round(kg*100)/100
	local rarity = rarityValue[sp.rarity]
	local weight = math.round(80 + 60*math.min(1,kg/sp.maxWeight))/100
	local sz, trait, mutation = sizeValue[size], traitValue[ti] or 1, mutationValue[mi] or 1
	local gear, event = 1 + stats.bonus/100, weather and 1.2 or 1
	local pearls = (sp.rarity >= 6 and 5 or 0) + (mi and (mi >= 3 and 3 or 1) or 0)
	if weather and chance(15) then pearls += 1 end
	if group and chance((chorus or d.sinker == 3) and 20 or 8) then pearls += 1 end
	d.serial += 1
	return {
		id=d.serial, species=id, size=sizes[size], length=length, weight=kg, favorite=false,
		trait=sp.traits[ti], mutation=sp.mutations[mi], grade=grade,
		-- Compare variants at fixed baseline rates so switching rods cannot rewrite the record.
		odds=sizeOdds[size] * (ti and 22*variantOdds[ti] or 7800) * (mi and 2*variantOdds[mi] or 9800),
		value=math.round(sp.base*rarity*weight*sz*trait*mutation*gear*event*quality),
		formula=string.format("%d ×%g rarity ×%g weight ×%g size ×%g trait ×%g mutation ×%g gear ×%g event",
			sp.base, rarity, weight, sz, trait, mutation, gear, event)
			.. (grade and string.format(" ×%g %s",quality,grade) or ""),
		xp=sp.xp, pearls=pearls,
	}
end
-- Select the encounter once when casting. No player data changes until landing.
function E.select(d, zone, event, power)
	local space = C.cooler[d.cooler].capacity - #d.bag
	local area = C.zones[zone]
	if space <= 0 or not area or d.level < area.level or (area.level >= C.levelIsland and not d.island) then return {} end
	local stats = C.stats(d)
	local ids, weights = {}, {}
	for i, sp in ipairs(C.fish) do
		if sp.zone == zone and sp.level <= d.level and sp.minWeight <= stats.maxWeight and (not sp.event or sp.event == event) then
			local n = rollWeight[sp.rarity]
			if sp.rarity == 1 and power and power < .45 then n *= 1.5 end
			if sp.event then n *= 12 end
			if sp.rarity >= 3 then
				n *= 1 + stats.luck/100
				if d.hook == 2 then n *= 1.35 end
			elseif d.hook == 1 then
				n *= 1.25
			end
			table.insert(ids, i)
			table.insert(weights, n)
		end
	end
	if #ids == 0 then return {} end
	local first = ids[pick(weights)]
	if space < 2 or not chance(stats.double) then return {first} end
	local second = ids[pick(weights)]
	if C.fish[second].rarity > C.fish[first].rarity then return {second,first} end
	return {first,second}
end

function E.roll(d, zone, event, group, chorus, power, pending, grade)
	if grade~=nil and not gradeBonus[grade] then return {} end
	local selected = pending or E.select(d,zone,event,power)
	if #selected > C.cooler[d.cooler].capacity - #d.bag then return {} end
	local stats = C.stats(d)
	local weather = d.level >= 4 and (event == "Rainstorm" or event == "Eclipse")
	local result = {}
	for _,id in selected do
		local f = makeCatch(d, id, stats, weather, group, chorus, nil, power and power >= .75, grade)
		log(d, f)
		gainXP(d, f.xp)
		table.insert(d.bag, f)
		table.insert(result, f)
	end
	return result
end

local function valid(n, lo, hi)
	return type(n) == "number" and n >= lo and n <= hi and n % 1 == 0
end
local function equip(d, category, index, grant)
	local owned = d.owned[category]
	if not owned or not valid(index, 1, #C[category]) then return "Unknown gear" end
	local item, key = C[category][index], tostring(index)
	if item.capacity and item.capacity < #d.bag then return "Sell fish before downsizing" end
	if not grant and not owned[key] then
		if d.level < item.level then return "Reach level "..item.level.." first" end
		if item.island and not d.island then return "Get a Basin pass first" end
		if item.discoveries and d.discovered < item.discoveries then return "Discover "..item.discoveries.." species first" end
		if d.coins < item.price then return "Need "..(item.price - d.coins).." more Tide Coins" end
		d.coins -= item.price
	elseif not grant and (category == "hook" or category == "sinker") and d[category] == index then
		d[category] = 0
		return "Removed "..item.name
	end
	owned[key] = true
	d[category] = index
	return "Equipped "..item.name
end
function E.action(d, action, a, b)
	if action == "buy" then
		if a ~= "island" then return equip(d, a, b, false) end
		if d.island then return "Basin pass already owned" end
		if d.level < C.levelIsland then return "Reach level "..C.levelIsland.." first" end
		if d.coins < C.priceIsland then return "Need "..(C.priceIsland-d.coins).." more Tide Coins" end
		d.coins -= C.priceIsland
		d.island = true
		return "Crownwater Basin unlocked!"
	end
	if action ~= "sell" and action ~= "discard" and action ~= "favorite" then return "Unknown action" end
	local total, count = 0, 0
	for i = #d.bag, 1, -1 do
		local f = d.bag[i]
		if action == "favorite" then
			if f.id == a then
				f.favorite = not f.favorite
				return f.favorite and "Favorite protected" or "Favorite removed"
			end
		elseif (a == "all" or a == f.id) and not f.favorite then
			total += f.value
			count += 1
			table.remove(d.bag, i)
		end
	end
	if count == 0 then return "No eligible fish • favorites are protected" end
	if action == "discard" then return "Discarded "..count.." fish" end
	d.coins += total
	return string.format("Sold %d fish • +%d Tide Coins", count, total)
end

local function variant(list, value)
	if valid(value,1,#list) then return list[value] end
	if table.find(list, value) then return value end
end
-- The bootstrap checks Studio / developer access before routing here.
function E.dev(d, a, b)
	if d.owned[a] then return equip(d, a, b, true) end
	if a == "island" then
		d.island = true
	elseif a == "level" and valid(b,1,10000) then
		d.level, d.xp = b, 0
	elseif a == "xp" and valid(b,1,1e8) then
		gainXP(d, b)
	elseif (a == "coins" or a == "pearls") and valid(b,1,1e8) then
		d[a] += b
	elseif a == "complete" and valid(b,1,#C.fish) then
		local f = makeCatch(d, b, C.stats(d), false, false, false, {
			weight=C.fish[b].maxWeight, trait=C.traits[4], mutation=C.mutations[4],
		})
		log(d, f)
		local entry = d.book[tostring(b)]
		entry.traits, entry.mutations = table.clone(C.traits), table.clone(C.mutations)
	elseif a == "fish" and type(b) == "table" and valid(b.species,1,#C.fish) then
		if #d.bag >= C.cooler[d.cooler].capacity then return "Cooler full" end
		local kg = b.weight
		if kg ~= nil and not (type(kg) == "number" and kg >= 0.01 and kg <= 1e6) then return "Invalid weight" end
		local f = makeCatch(d, b.species, C.stats(d), false, false, false, {
			weight=kg, trait=variant(C.traits,b.trait), mutation=variant(C.mutations,b.mutation),
		})
		log(d, f)
		table.insert(d.bag, f)
	else
		return "Invalid test selection"
	end
	return "Updated test data"
end
return E
