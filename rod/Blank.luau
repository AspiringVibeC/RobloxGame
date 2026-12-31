local handle=cyl(tool,"Handle",V(-.115,0,0),V(.115,0,0),.234,graphite,M.Metal)
local cork=model(tool,"Grip")
local blank=model(tool,"RodBlank")
local geo=game:GetService("GeometryService")
-- Machine a tapered, lightly faceted section at large scale for stable boolean cuts.
local function taper(parent,name,a,b,r0,r1,col,mat)
 local mid=cf(0,300,0)
 local stock=part(stage,"Stock",mid,V(24,4.1,4.1),col,mat)
 local cuts={}
 local slope=math.atan((r1/r0-1)*2/24)
 for i=1,14 do
  local f=mid*rot(i*math.pi/7,0,0)*cf(0,1+r1/r0,0)*rot(0,0,slope)*cf(0,4,0)
  table.insert(cuts,part(stage,"Cut",f,V(32,8,12),col,mat))
 end
 local p=geo:SubtractAsync(stock,cuts,{CollisionFidelity=Enum.CollisionFidelity.Box,SplitApart=false})[1]
 stock:Destroy() for _,c in cuts do c:Destroy() end
 p.Name=name p.Anchored=true p.UsePartColor=true p.Color=col p.Material=mat
 p.Size=V(b-a,2*r0,2*r0) p.CFrame=cf((a+b)/2,0,0) p.Parent=parent
 return p
end
local function collar(parent,n,x0,x1,d,col,mat)
 return cyl(parent,n,V(x0,0,0),V(x1,0,0),d,col,mat or M.Metal)
end
collar(cork,"Butt cap",-1.35,-1.193,.346,dark,M.Leather)
collar(cork,"Heel",-1.37,-1.345,.309,graphite)
collar(cork,"Cork heel",-1.195,-.965,.352,rgb(180,125,78),M.Wood)
taper(cork,"Cork palm swell",-.97,-.335,.176,.125,rgb(190,134,82),M.Wood)
taper(cork,"Fore grip",-.34,-.105,.126,.118,rgb(176,119,73),M.Wood)
collar(cork,"Grip check",-.135,-.101,.25,dark)
collar(blank,"Reel seat",.093,.652,.226,graphite)
for _,x in {.126,.625} do
 collar(blank,"Reel seat binding",x-.081,x+.081,.258,dark)
 collar(blank,"Bronze ferrule",x-.065,x+.065,.268,brass)
 collar(blank,"Raised lip",x-.061,x-.046,.281,rgb(207,159,93))
end
collar(blank,"Winding check",.70,.77,.187,graphite)
taper(blank,"Graphite lower",.754,1.842,.082,.062,graphite,M.Metal)
taper(blank,"Graphite upper",1.824,5.85,.063,.025,graphite,M.Metal)
collar(blank,"Spigot",1.236,1.314,.159,dark)
collar(blank,"Spigot binding",1.247,1.296,.165,brass)
