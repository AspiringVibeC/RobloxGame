-- Studio Edit command bar. Simulate UpdateAsync with serialized data and two server leases.
local server=game:GetService("ServerScriptService")
local http=game:GetService("HttpService")
local source=server.Profiles.Source
local store={}
local rows={}
function store:UpdateAsync(key,callback)
	local result=callback(rows[key] and http:JSONDecode(rows[key]))
	if not result then return nil end
	rows[key]=http:JSONEncode(result)
	return http:JSONDecode(rows[key])
end
local function simulateServer()
	local body=source:gsub("local store\n.-\nend\nlocal Profiles","local Profiles",1)
	assert(not string.find(body,"GetDataStore"))
	return assert(loadstring("return function(script,store)\n"..body.."\nend"))()(server.Profiles,store)
end
local a,b=simulateServer(),simulateServer()
local p={UserId=77}
local s=a.load(p)
assert(s and not s.temporary and not b.load(p))
local E=require(server.Economy)
local f=E.roll(s.d,"Shore","Clear")[1]
E.action(s.d,"favorite",f.id)
assert(a.save(p,s,false))
assert(not b.load(p))
assert(a.save(p,s,true))
local nextSession=b.load(p)
assert(nextSession.d.bag[1].favorite and nextSession.d.book[tostring(f.species)].rarest.value==f.value)
assert(nextSession.d.coins==s.d.coins and nextSession.d.xp==s.d.xp)
assert(not a.save(p,s,true))
assert(b.save(p,nextSession,true))
return "Profile round trip passed • active lease and stale writer protected"
