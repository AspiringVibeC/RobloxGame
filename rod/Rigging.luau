do
	local guides=model(tool,"Guides")
	local line=Instance.new("Folder")
	line.Name="FishingLine"
	line.Parent=tool
	local float=model(tool,"Bobber")
	local geo=game:GetService("GeometryService")
	-- Cut just two master shapes at workshop scale. The finished Tool only
	-- contains scaled copies, including real apertures through the brass eyes.
	local jig=cf(0,320,0)
	local function cut(shape,stock,cutter,offset,drill)
		local a=part(tool,"Stock",jig,stock,brass,M.Metal,shape)
		local b=part(tool,"Cutter",jig*offset,cutter,brass,M.Metal,drill)
		local piece=geo:SubtractAsync(a,{b},{SplitApart=false,CollisionFidelity=Enum.CollisionFidelity.Box})[1]
		a:Destroy()
		b:Destroy()
		piece.UsePartColor=true
		piece.Anchored=true
		return piece
	end
	local cylinder=Enum.PartType.Cylinder
	local ring=cut(cylinder,V(2,12,12),V(5,8.35,8.35),cf(),cylinder)
	local function eye(parent,frame,diameter)
		local e=ring:Clone()
		e.Name="Eye"
		e.Size=V(math.max(.018,diameter*.19),diameter,diameter)
		e.CFrame=frame
		e.Color=brass
		e.Material=M.Metal
		e.Parent=parent
		return e
	end
	local prev=assert(tool:FindFirstChild("LineOrigin",true),"Build reel before rigging")
	local function connect(target,index,curve)
		local beam=Instance.new("Beam")
		beam.Name=string.format("Span_%02d",index)
		beam.Attachment0=prev
		beam.Attachment1=target
		beam.FaceCamera=true
		beam.Width0=.011
		beam.Width1=.011
		beam.LightInfluence=.48
		beam.Color=ColorSequence.new(lineColor)
		beam.Segments=curve>0 and 10 or 1
		beam.CurveSize0=curve
		beam.CurveSize1=curve*.16
		beam.Parent=line
		prev=target
	end
	local tip
	for i,x in {1.83,3.12,4.41,5.26,5.85} do
		local final=i==5
		local guide=model(guides,final and "TipGuide" or string.format("Guide_%02d",i))
		local d=({.164,.146,.128,.108,.096})[i]
		local r=.078-(x-.68)*.053/5.17
		local center=V(x,-r-d*.52,0)
		local length=final and .075 or d*.71
		cyl(guide,"Binding",V(x-length*.6,0,0),V(x+length*.4,0,0),2*r+.033,brass,M.Metal)
		local e=eye(guide,cf(center)*rot(0,.48,0),d)
		local a=at(e,final and "TipAttachment" or "GuideAttachment",center)
		a.WorldAxis=V(1,-.29,0).Unit
		if i==1 then prev.WorldAxis=V(1,.54,0).Unit end
		connect(a,i,({.36,.58,.53,.33,.19})[i])
		tip=center
	end
	-- Counter the equipped rod elevation so the short leader hangs vertically.
	local down=rot(0,0,math.rad(-14))
	local f=cf(tip)*down*cf(0,-.68,0)
	local shell=cut(Enum.PartType.Ball,V(12,12,12),V(16,12,16),cf(0,-6,0),Enum.PartType.Block)
	for _,sign in {1,-1} do
		local half=shell:Clone()
		half.Name=sign==1 and "Vermilion cap" or "Ivory base"
		half.Size=V(.22,.11,.22)
		half.CFrame=f*rot(sign==1 and 0 or math.pi,0,0)
		half.Color=sign==1 and rgb(193,59,41) or rgb(242,223,188)
		half.Material=M.SmoothPlastic
		half.Parent=float
	end
	cyl(float,"Seam",f*V(0,-.007,0),f*V(0,.007,0),.221,dark,M.SmoothPlastic)
	local loop=eye(float,f*cf(0,.128,0)*rot(0,math.pi*.5,0),.057)
	connect(at(loop,"LineEnd",f*V(0,.148,0)),6,0)
	ring:Destroy()
	shell:Destroy()
end
