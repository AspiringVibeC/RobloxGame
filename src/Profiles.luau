-- Only the server holding the current lease may write a profile.
local Run = game:GetService("RunService")
local Http = game:GetService("HttpService")
local Economy = require(script.Parent.Economy)
local session = Http:GenerateGUID(false)
local store
if game.PlaceId ~= 0 then
	store = game:GetService("DataStoreService"):GetDataStore(Run:IsStudio() and "TideTest1" or "Tidebound1")
end
local Profiles = {}
local function transact(p, update)
	for attempt = 1, 4 do
		local ok, result = pcall(function()
			return store:UpdateAsync("angler_"..p.UserId, update)
		end)
		if ok then return result end
		warn("Tidebound save service", result)
		if attempt < 4 then task.wait(attempt) end
	end
	return false
end

function Profiles.load(p)
	if not store then
		if Run:IsStudio() then return {d=Economy.new(),temporary=true} end
		return nil
	end
	local result = transact(p, function(old)
		if old and old.session and old.session ~= session and old.expires > os.time() then return nil end
		return {d=old and old.d or Economy.new(),session=session,expires=os.time()+180}
	end)
	if result then return {d=result.d} end
	if Run:IsStudio() and result == false then return {d=Economy.new(),temporary=true} end
end

function Profiles.save(p,s,release)
	if s.temporary then return true end
	if release then
		s.closing = true
		while s.saving do task.wait() end
	elseif s.closing or s.saving then return true end
	s.saving = true
	local result = transact(p,function(old)
		if not old or old.session ~= session then return nil end
		if release then return {d=s.d} end
		return {d=s.d,session=session,expires=os.time()+180}
	end)
	s.saving = false
	if result == nil and not release then
		s.closing = true
		p:Kick("Your fishing log opened elsewhere. Please reconnect.")
	end
	if not result then warn("Could not save angler",p.UserId) end
	return not not result
end
return Profiles
