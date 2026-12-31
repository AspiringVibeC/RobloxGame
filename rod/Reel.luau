do
	local reel=model(tool,"Reel")
	local body=model(reel,"ReelBody")
	local spool=model(reel,"ReelSpool")
	local crank=model(reel,"ReelHandle")
	local edge=graphite:Lerp(brass,.17)
	local bronze=brass:Lerp(dark,.32)
	local function bar(parent,name,a,b,width,depth,color)
		part(parent,name,CFrame.lookAt((a+b)*.5,b),V(depth,width,(b-a).Magnitude),color,M.Metal)
	end

	-- Swept foot and gear case beneath the reel seat.
	part(body,"Reel foot",cf(.44,-.116,0),V(.34,.065,.125),graphite,M.Metal)
	bar(body,"Neck",V(.48,-.115,0),V(.335,-.402,0),.088,.127,graphite)
	bar(body,"Heel",V(.332,-.352,0),V(.318,-.542,0),.119,.144,graphite)
	cyl(body,"Gear case",V(.43,-.50,-.111),V(.43,-.50,.111),.335,graphite,M.Metal)
	cyl(body,"Back cover",V(.43,-.50,-.128),V(.43,-.50,-.11),.246,dark,M.Metal)
	cyl(body,"Gear cap",V(.43,-.50,-.148),V(.43,-.50,-.127),.09,bronze,M.Metal)
	local function drum(parent,name,x0,x1,diameter,color,material)
		return cyl(parent,name,V(x0,-.50,0),V(x1,-.50,0),diameter,color,material or M.Metal)
	end
	drum(body,"Housing",.456,.567,.303,graphite)
	drum(body,"Rotor shoulder",.556,.59,.342,edge)
	drum(body,"Rotor",.589,.683,.313,dark)

	-- Flanged drum with alternating close-wound bands.
	drum(spool,"Rear rim",.675,.704,.314,graphite)
	drum(spool,"Winding",.703,.863,.259,lineColor,M.Fabric)
	for i=0,4 do
		local x=.708+.032*i
		drum(spool,"Linen wrap",x,x+.022,.269,lineColor:Lerp(bronze,.16),M.Fabric)
	end
	drum(spool,"Front rim",.861,.887,.294,bronze)
	drum(spool,"Drag cap",.885,.92,.186,graphite)
	local eye=drum(spool,"Line outlet",.918,.948,.08,brass)
	at(eye,"LineOrigin",V(.948,-.50,0))

	-- Bail bends forward from both sides of the rotor.
	local path={
		V(.61,-.372,0),V(.61,-.31,0),V(.784,-.286,0),V(.884,-.303,0),
		V(.933,-.37,0),V(.945,-.5,0),V(.933,-.63,0),V(.884,-.697,0),
		V(.784,-.714,0),V(.61,-.69,0),V(.61,-.628,0),
	}
	for i=1,#path-1 do
		local a,b=path[i],path[i+1]
		local e=(b-a).Unit*.005
		cyl(body,"Bail",a-e,b+e,.024,bronze,M.Metal)
	end

	local axle=cyl(crank,"Axle",V(.43,-.5,.104),V(.43,-.5,.188),.144,dark,M.Metal)
	bar(crank,"Crank arm",V(.43,-.5,.18),V(.222,-.697,.217),.057,.048,edge)
	cyl(crank,"Pivot cap",V(.43,-.50,.191),V(.43,-.50,.218),.099,brass,M.Metal)
	cyl(crank,"Knob pin",V(.222,-.697,.201),V(.222,-.697,.327),.058,bronze,M.Metal)
	cyl(crank,"Knob",V(.025,-.697,.327),V(.291,-.697,.327),.144,graphite,M.Wood)
	cyl(crank,"End cap",V(.29,-.697,.327),V(.307,-.697,.327),.123,dark,M.Metal)
	crank.PrimaryPart=axle
end
