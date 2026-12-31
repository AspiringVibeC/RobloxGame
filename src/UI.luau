-- Tidebound Isles • the logbook
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local px = UDim2.fromOffset
local rgb = Color3.fromRGB
local ink, slate, bay, sea = rgb(10,31,47), rgb(17,48,68), rgb(25,68,86), rgb(32,87,99)
local foam, mist, mint = rgb(255,252,232), rgb(183,217,221), rgb(102,241,202)
local sun, coral, opal = rgb(255,211,102), rgb(255,143,119), rgb(210,188,255)
local bold, regular = Enum.Font.GothamBold, Enum.Font.GothamMedium

local function make(kind, parent, props)
	local obj = Instance.new(kind)
	for k,v in pairs(props) do obj[k] = v end
	obj.Parent = parent
	return obj
end
local function round(obj, r)
	make("UICorner", obj, {CornerRadius=UDim.new(0,r)})
end
local function outline(obj, color, thick)
	return make("UIStroke", obj, {Color=color, Thickness=thick or 1.4,
		ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function shade(obj, a, b)
	obj.BackgroundColor3 = Color3.new(1,1,1)
	make("UIGradient", obj, {Color=ColorSequence.new(a,b), Rotation=75})
end
local function box(parent, x,y,w,h, color, radius)
	local o = make("Frame",parent, {Size=px(w,h), Position=px(x,y), BorderSizePixel=0,
		BackgroundColor3=color or ink, BackgroundTransparency=color and 0 or 1})
	if radius then round(o,radius) end
	return o
end
local function label(parent, x,y,w,h, s, size, color, centered, font)
	local o = make("TextLabel",parent,{Size=px(w,h), Position=px(x,y), Text=s, TextColor3=color or foam,
		TextScaled=true, TextWrapped=true, Font=font or bold, BackgroundTransparency=1,
		TextXAlignment=centered and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left})
	make("UITextSizeConstraint",o,{MaxTextSize=size,MinTextSize=9})
	return o
end
local function button(parent,x,y,w,h,s,color,action,fg)
	local b = make("TextButton",parent,{Size=px(w,h), Position=px(x,y), Text=s, Font=bold, TextSize=16,
		TextColor3=fg or ink, BackgroundColor3=color, BorderSizePixel=0, AutoButtonColor=action~=nil})
	round(b,11)
	if action then b.Activated:Connect(action) end
	return b
end
local function animate(obj,time,props)
	TweenService:Create(obj,TweenInfo.new(time,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play()
end
local function center(obj,offset)
	obj.AnchorPoint = Vector2.new(.5,.5)
	obj.Position = UDim2.new(.5,0,.5,offset or 0)
end
local function amount(n)
	return (tostring(n):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
end

local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalog"))
local colors = {mist, mint, rgb(116,194,255), opal, sun, coral, rgb(255,161,225)}
local zones = {"Pond","Shore","Ocean","Basin","Deep","Grotto"}
local tabs = {"rod","hook","sinker","cooler","boat","island"}
local titles = {rod="Rods",hook="Hooks",sinker="Sinkers",cooler="Coolers",boat="Boats",island="Pass",book="Bestiary",bag="Cooler",level="Angler's log",dev="Test bench"}
local function variety(f)
	return (f.trait or "No trait").."   /   "..(f.mutation or "No mutation")
end
local function profile(f)
	return ("%s   •   %.2f kg   •   %.1f cm"):format(f.size,f.weight,f.length)
end
local function start(send,preview)
	local screen = make("ScreenGui",Players.LocalPlayer:WaitForChild("PlayerGui"),{
		Name="Tidebound",ResetOnSpawn=false,DisplayOrder=4,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
		ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets})
	game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false)
	local ui = {}
	local d, dev, menu, message, pending, notice
	local mode = "idle"
	local root = box(screen,0,0,1,1)
	local scale = make("UIScale",root,{Scale=1})
	local function plaque(w,h,action)
		local b = button(root,0,0,w,h,"",slate,action)
		shade(b,slate,ink)
		outline(b,sea)
		return b
	end
	local level = plaque(254,78,function() ui.open("level") end)
	local badge = box(level,10,10,58,58,mint,30)
	shade(badge,mint,rgb(52,197,188))
	label(badge,0,5,58,15,"LVL  ›",12,ink,true)
	local lv = label(badge,0,18,58,32,"1",27,ink,true)
	local xp = label(level,78,7,164,22,"",17)
	local track = box(level,78,33,162,7,sea,5)
	local xpBar = box(track,0,0,0,7,mint,5)
	local unlock = label(level,78,43,164,30,"",14,mist)
	local wallet = plaque(188,78,function() ui.open("rod") end)
	local values = {}
	for i,title in ipairs({"Tide Coins","Pearls"}) do
		local c = i == 1 and sun or opal
		local y = 6+(i-1)*34
		local token = box(wallet,10,y+6,20,20,c,10)
		outline(token, i==1 and rgb(215,147,52) or rgb(151,131,209),2)
		box(token,4,3,6,5,foam,4)
		label(wallet,39,y,72,32,title,14,c)
		values[i] = label(wallet,110,y,68,32,"0",17,foam)
		values[i].TextXAlignment = Enum.TextXAlignment.Right
	end
	local area = plaque(224,64,function() ui.open("level") end)
	local place = label(area,8,4,208,32,"Tidebound Isles",20,foam,true)
	local sky = label(area,8,34,208,23,"Loading…",15,mint,true)
	local journal = plaque(212,64,function() ui.open("level") end)
	label(journal,6,4,200,32,"Angler's log  ›",18,foam,true)
	label(journal,6,34,200,23,"Records & levels",15,mint,true)
	local gear = plaque(370,49,function() ui.open("rod") end)
	local equipment = {}
	for i,key in ipairs({"rod","hook","sinker"}) do
		local x = 5+(i-1)*120
		label(gear,x,4,120,16,key:upper(),12,mint,true)
		equipment[i] = label(gear,x,19,120,26,"—",15,foam,true)
		if i<3 then box(gear,x+120,10,1,29,sea) end
	end
	local nav = box(root,0,0,346,49)
	local links = {}
	for i,key in ipairs({"bag","book","rod"}) do
		local b = button(nav,(i-1)*118,0,110,49,"",i==3 and sun or slate,function() ui.open(key) end)
		if i == 3 then
			b.Text="Shop"
			b.TextSize=19
		else
			outline(b,sea)
			label(b,0,2,110,23,titles[key],16,foam,true)
			links[i]=label(b,0,23,110,22,"",15,mint,true)
		end
	end

	local input=game:GetService("UserInputService")
	local F=require(game:GetService("ReplicatedStorage"):WaitForChild("Fishing"))
	local action = box(root,0,0,348,125)
	action.AnchorPoint = Vector2.new(.5,1)
	local cast=button(action,37,60,274,62,"Preparing rod…",mint)
	cast.Name="Cast"
	cast.TextSize=20
	outline(cast,ink,3)
	ui.castButton=cast
	local meter=box(action,0,-26,348,78,ink,15)
	local border=outline(meter,mint,2)
	local prompt=label(meter,8,2,332,36,"Aim at water",17,foam,true)
	local lane=box(meter,14,40,320,24,sea,7)
	local goal=box(lane,0,0,64,24,mint,6)
	local marker=box(lane,60,-3,8,30,foam,4)
	outline(marker,ink,2)
	-- The traveling pin, center line and both scoring bands share one coordinate system.
	local timing=make("CanvasGroup",action,{
		Name="Bite",AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,0,54),
		Size=px(550,124),BackgroundTransparency=1,Visible=false})
	local timingScale=make("UIScale",timing,{Scale=1})
	local plate=box(timing,4,4,542,116,ink,18)
	shade(plate,slate,ink)
	local rim=outline(plate,mint,2)
	local title=label(plate,10,4,522,32,"",19,foam,true)
	local rail=box(plate,23,45,496,42,rgb(4,20,34),12)
	outline(rail,sea,1.5)
	for i=1,19 do
		local h=i%5==0 and 20 or 8
		box(rail,496*i/20-1,21-h/2,2,h,sea,1)
	end
	local band=box(rail,0,0,1,42,mint,7)
	local glow=outline(band,mint,2)
	local perfect=box(rail,0,0,1,42,sun,4)
	local centerLine=box(rail,246,-6,4,54,foam,2)
	outline(centerLine,ink,1)
	-- Draw a little fish with native shapes so the marker never depends on asset loading.
	local pin=box(rail,0,0,0,42)
	local tail=box(pin,-23,15,12,12,foam,2)
	tail.Rotation=45
	outline(tail,ink,2)
	local body=box(pin,-14,11,30,20,foam,12)
	outline(body,ink,2)
	box(body,19,5,5,5,ink,3)
	local needle=box(pin,-1.5,-4,3,50,foam,2)
	outline(needle,ink,1.5)
	local timer=box(plate,23,101,496,4,sea,2)
	local remaining=box(timer,0,0,496,4,mint,2)
	local hitArea=button(timing,4,4,542,116,"",ink)
	hitArea.Name="TimeCatch"
	hitArea.BackgroundTransparency=1
	ui.timingButton=hitArea
	local status=box(action,0,-78,348,74,ink,12)
	local details=label(status,8,2,332,68,"",16,foam,true)
	local check=button(action,0,2,132,49,"Status",bay,function() ui.toggleStatus() end,foam)
	local cancel=button(action,140,2,208,49,"Pull back",slate,function() send("cancel") end,foam)
	outline(check,mint)
	outline(cancel,mist)
	local expanded=false
	function ui.toggleStatus()
		if mode=="wait" then
			expanded=not expanded
			status.Visible=expanded
		end
	end
	local sweep
	local info={}
	local function stopSweep()
		if sweep then sweep:Disconnect() sweep=nil end
	end
	function ui.freeze()
		if mode~="bite" then return end
		mode="submitted"
		stopSweep()
		cast.Text="Line set"
		cast.BackgroundColor3=mist
		title.Text="Reeling in…"
	end
	local function showGrade(result,frozen)
		local grade=result.grade
		local color=grade=="Perfect" and sun or grade=="Good" and mint or coral
		local success=grade~="Miss"
		if not frozen and result.marker then pin.Position=px(496*result.marker,0) end
		title.Text=grade=="Perfect" and "Perfect!    +15% value" or grade=="Good" and "Good!    +5% value" or "Miss    •    The fish slipped away"
		title.TextColor3=color
		glow.Transparency=0
		rim.Color=color
		body.BackgroundColor3=color
		tail.BackgroundColor3=color
		remaining.BackgroundColor3=color
		cast.BackgroundColor3=color
		cast.Text=success and "Catch landed!" or "Pulling back…"
		if success then
			plate.BackgroundColor3=grade=="Perfect" and sun or mint
			animate(plate,.48,{BackgroundColor3=Color3.new(1,1,1)})
			band.BackgroundColor3=foam
			animate(band,.4,{BackgroundColor3=grade=="Perfect" and sun or mint})
		else
			animate(band,.4,{BackgroundTransparency=.55})
		end
	end
	function ui.phase(phase,data)
		local wasTiming=timing.Visible
		local frozen=mode=="submitted"
		mode,info=phase,data or {}
		stopSweep()
		local gamepad=input.PreferredInput==Enum.PreferredInput.Gamepad
		local touch=input.PreferredInput==Enum.PreferredInput.Touch
		local short=gamepad and "   [R2]" or touch and "" or "   [F]"
		local charging=mode=="charge"
		local waiting=mode=="wait"
		local bite=mode=="bite"
		local idle=mode=="idle"
		local rarity=info.rarity or 1
		local tint=rarity>=3 and colors[rarity] or sun
		check.Visible=waiting
		cancel.Visible=waiting
		check.Text="Status"..(gamepad and "   [Y]" or touch and "" or "   [T]")
		cancel.Text="Pull back"..(gamepad and "   [B]" or touch and "" or "   [Q]")
		expanded=waiting and expanded
		status.Visible=expanded
		timing.Visible=bite or (wasTiming and info.grade~=nil)
		if timing.Visible and info.grade then showGrade(info,frozen) return end
		meter.Visible=not waiting and not bite and mode~="landed"
		lane.Visible=charging
		meter.Size=px(348,lane.Visible and 78 or 43)
		meter.Position=px(0,lane.Visible and -26 or 9)
		border.Color=mode=="lost" and coral or sea
		cast.BackgroundColor3=idle and mint or charging and sun or mode=="lost" and coral or mist
		if idle then
			cast.Text="Hold to cast"..short
			prompt.Text=touch and "Aim at water   •   Hold, then release" or gamepad and "Aim at water   •   Hold R2, then release" or "Aim at water   •   Hold left click and release"
		elseif charging then
			cast.Text="Release to cast"
		elseif mode=="launch" then
			cast.Text="Casting…"
			prompt.Text=("Power   %d%%"):format(math.round(info.power*100))
		elseif waiting then
			cast.Text="Casting…"
		elseif bite then
			-- Clear any "no bite yet" nudge before the one decisive input.
			notice.Visible=false
			local verb=touch and "Tap" or gamepad and "Press R2" or "Click"
			title.Text=verb.." once when the fish reaches the center"
			title.TextColor3=foam
			rim.Color=tint
			body.BackgroundColor3=foam
			tail.BackgroundColor3=foam
			remaining.BackgroundColor3=tint
			band.BackgroundColor3=mint
			band.BackgroundTransparency=0
			band.Position=px(248*(1-info.width),0)
			band.Size=px(496*info.width,42)
			perfect.Position=px(248*(1-info.perfectWidth),0)
			perfect.Size=px(496*info.perfectWidth,42)
			timing.GroupTransparency=1
			animate(timing,.17,{GroupTransparency=0})
		elseif mode=="lost" then
			cast.Text="Retrieving…"
			prompt.Text="It slipped away. Try again!"
		elseif mode=="landed" then
			cast.Text="Catch landed!"
		end
		if not (charging or waiting or bite) then return end
		local reach=C.stats(d).distance
		local function refresh()
			local elapsed=math.max(0,workspace:GetServerTimeNow()-info.start)
			if charging then
				local power=F.power(elapsed)
				local strength=power<.45 and "Short" or power<.75 and "Medium" or "Long"
				local camera=workspace.CurrentCamera.CFrame
				local rootPart=Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				local target=rootPart and F.target(rootPart.Position,camera.LookVector,reach,power,camera.Position)
				local distance=target and (target-rootPart.Position*Vector3.new(1,0,1)).Magnitude
				prompt.Text=("%s    •    %d%% power    •    %s"):format(strength,math.round(power*100),distance and math.round(distance).." studs" or "Aim at water")
				goal.Position=px(0,0)
				goal.Size=px(320*power,24)
				goal.BackgroundColor3=power>=.75 and sun or mint
				marker.Position=px(320*power-4,-3)
			elseif waiting then
				if elapsed>=info.flight then cast.Text="Waiting for a bite…" end
				if expanded then
					details.Text=("%s   •   %ds in water\n%d%% power   •   %d studs   •   %s"):format(C.zones[info.zone].name,math.max(0,elapsed-info.flight),math.round(info.power*100),math.round(info.distance),C.rod[d.rod].name)
				end
			elseif bite then
				local t=F.marker(info,elapsed)
				pin.Position=px(496*t,0)
				glow.Transparency=.35+.27*math.sin(elapsed*5)
				remaining.Size=px(496*math.clamp(1-elapsed/info.duration,0,1),4)
				local inside=math.abs(t-.5)<=info.width/2
				cast.BackgroundColor3=inside and mint or mist
				cast.Text=inside and "Catch now!"..short or "Catch"..short
			end
		end
		refresh()
		sweep=RunService.PreRender:Connect(refresh)
	end
	input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		if mode=="wait" or mode=="idle" then ui.phase(mode,info) end
	end)
	ui.phase("idle")

	local veil = make("Frame",root,{Visible=false,BackgroundColor3=ink,BackgroundTransparency=.56,
		Active=true,Size=UDim2.fromScale(1,1),BorderSizePixel=0})
	local panel = box(veil,0,0,448,500,ink,19)
	center(panel)
	outline(panel,sea,2)
	local heading = label(panel,18,5,352,52,"",25)
	button(panel,390,9,46,42,"×",bay,function() ui.dismiss() end,foam).TextSize=27
	local scroll = make("ScrollingFrame",panel,{BackgroundTransparency=1,BorderSizePixel=0,
		Position=px(10,59),CanvasSize=px(0,0),ScrollBarThickness=4,ScrollBarImageColor3=mint,
		ScrollingDirection=Enum.ScrollingDirection.Y})
	notice = box(root,0,0,354,48,slate,15)
	notice.AnchorPoint=Vector2.new(.5,0)
	outline(notice,mint)
	local caption = label(notice,10,2,334,44,"",17,foam,true)
	notice.Visible=false
	function ui.toast(s)
		if not s or s=="" then return end
		message=(message or 0)+1
		local id=message
		caption.Text=s
		notice.Visible=true
		task.delay(3.25,function()
			if id==message then notice.Visible=false end
		end)
	end
	local cursor, page, scrollTop = 0,1,0
	local function resize()
		local view = screen.AbsoluteSize
		if view.X<1 or view.Y<1 then return end
		local s = math.min(1.15,view.X/478,math.max(.72,view.Y/693))
		if view.Y/s<495 then s=math.min(s,view.X/784,view.Y/370) end
		local w,h=view.X/s,view.Y/s
		timingScale.Scale=math.min(1,(w-16)/550)
		root.Size=px(w,h)
		scale.Scale=s
		local compact = w<780
		level.Position=px(12,9)
		wallet.Position=px(w-200,9)
		area.Position=px(compact and (w-448)/2 or (w-224)/2,compact and 94 or 9)
		journal.Visible=compact
		journal.Position=px(w/2+12,94)
		gear.Position=px(compact and (w-370)/2 or 12,compact and 165 or 95)
		nav.Position=px(compact and (w-346)/2 or w-358,compact and 221 or 95)
		action.Position=UDim2.new(.5,0,1,-10)
		local height=math.min(610,h-22,cursor+70)
		if menu=="catch" and w>=1080 then
			panel.AnchorPoint=Vector2.new(1,.5)
			panel.Position=UDim2.new(1,-16,.5,0)
		else
			center(panel)
		end
		panel.Size=px(448,height)
		scroll.Size=px(430,height-69)
		notice.Position=UDim2.new(.5,menu and -32 or 0,0,menu and 8 or compact and 278 or 152)
	end
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()

	local render
	local function row(h,background)
		local f = box(scroll,4,cursor,418,h,background,12)
		cursor+=h+8
		return f
	end
	local function paragraph(text,color,h)
		label(row(h or 38),4,0,410,h or 38,text,16,color or mist,false,regular)
	end
	local function pages(count,size)
		local total = math.max(1,math.ceil(count/size))
		page=math.clamp(page,1,total)
		if total>1 then
			local controls=row(44)
			label(controls,96,0,226,44,("Page %d  /  %d"):format(page,total),17,mist,true)
			local function turn(step)
				page=(page-1+step)%total+1
				render()
			end
			button(controls,0,0,94,44,"‹  Prev",bay,function() turn(-1) end,foam)
			button(controls,324,0,94,44,"Next  ›",bay,function() turn(1) end,foam)
		end
		return (page-1)*size+1,math.min(count,page*size)
	end
	local function shop()
		local bar=row(42)
		for i,key in ipairs(tabs) do
			local selected=key==menu
			local b=button(bar,(i-1)*70,0,67,42,titles[key],selected and mint or bay,function() ui.open(key) end,selected and ink or foam)
			b.TextSize=14
		end
		paragraph(amount(d.coins).." Tide Coins    •    Level "..d.level,sun,24)
		if menu=="island" then
			local card=row(169,slate)
			label(card,14,8,390,35,"Crownwater Basin",24)
			label(card,14,45,390,56,("Lv %d   •   Opens fishing rights at the lake, the hidden grotto and the depths as you level up."):format(C.levelIsland),16,mist,false,regular)
			button(card,14,112,390,43,d.island and "Pass owned" or "Buy pass   •   "..amount(C.priceIsland).." coins", d.island and mint or sun,not d.island and function() send("buy","island",1) end or nil)
			return
		end
		local key=menu
		if key=="boat" and d.boat>0 then
			button(row(46),0,0,418,46,"Launch  •  "..C.boat[d.boat].name,mint,function() send("spawn") end)
		end
		for i,item in ipairs(C[key]) do
			local equipped=d[key]==i
			local owned=d.owned[key][tostring(i)] or equipped
			local removable=key=="hook" or key=="sinker"
			local captionText=if equipped then (removable and "Remove" or "Equipped") elseif owned then "Equip" else amount(item.price).." coins"
			local h=key=="rod" and 144 or (key=="boat" or key=="cooler") and 93 or 126
			local card=row(h,slate)
			if equipped then outline(card,mint) end
			label(card,14,8,258,42,item.name,21,foam)
			label(card,14,50,390,h-57,item.desc,16,mist,false,regular)
			local locked=d.level<item.level or (item.island and not d.island) or (item.discoveries and d.discovered<item.discoveries)
			button(card,269,8,139,42,captionText,if equipped then sea elseif owned then mint elseif locked or item.price>d.coins then mist else sun,
				(not equipped or removable) and function() send("buy",key,i) end or nil,equipped and foam or ink)
		end
	end
	local function logbook()
		if dev then button(row(43),0,0,418,43,"Open developer test bench",opal,function() ui.open("dev") end) end
		local finish=d.hasAurora and (d.aurora and "Use classic finish" or "Equip Aurora") or "Unlock Aurora for 5 Pearls"
		paragraph("Cosmetic finish   /   Line, bobber and next boat",opal,29)
		button(row(44),0,0,418,44,finish,opal,function() send("aurora") end)
		local stats=C.stats(d)
		local current=row(112,slate)
		label(current,14,5,390,34,stats.name.."   /   Equipped stats",19,mint)
		label(current,14,38,390,66,("Luck %d%%   Lure %+d%%   Control %d%%   Resilience %d%%\n%.2f kg max   •   %d studs   •   +%d%% value\nMutation %d%%   •   Double %d%%"):format(stats.luck,stats.lure,stats.control,stats.resilience,stats.maxWeight,stats.distance,stats.bonus,stats.mutation,stats.double),16,mist,false,regular)
		paragraph("Aim at water. Hold for distance, then release. Pull back for free while waiting. When the fish moves across the bar, press once as it crosses the center.",foam,84)
		paragraph("Mint earns Good (+5% value). Gold earns Perfect (+15% value, +12 percentage points to trait chance and better odds of a large fish).",sun,78)
		paragraph("Fish within 45 studs of an active angler for an 8% Pearl chance, or 20% with Chorus. From Lv 4, storms and eclipses add 20% value and a 15% Pearl chance.",opal,82)
		paragraph("Largest catches   /   This server",sun,27)
		local ranking={}
		for _,p in ipairs(Players:GetPlayers()) do
			local statsFolder=p:FindFirstChild("leaderstats")
			local value=statsFolder and statsFolder:FindFirstChild("Biggest kg")
			table.insert(ranking,{name=p.DisplayName,weight=value and value.Value or 0})
		end
		table.sort(ranking,function(a,b) return a.weight>b.weight end)
		for i,v in ipairs(ranking) do
			local item=row(40,slate)
			label(item,12,2,290,36,i..".   "..v.name,17)
			label(item,300,2,109,36,("%.2f kg"):format(v.weight),16,mint,true)
		end
		paragraph("Level rewards",sun,25)
		for i=1,12 do
			local item=row(38,slate)
			label(item,12,0,394,38,("Lv %02d    %s"):format(i,C.nextUnlock(i-1)),16,i<=d.level and mint or mist)
		end
	end
	local function book()
		paragraph("First discovery, then every 5 species   •   +50 coins and 2 Pearls. Records survive a sale.",sun,46)
		local first,last=pages(#C.fish,5)
		for i=first,last do
			local data=d.book[tostring(i)]
			local spec=C.fish[i]
			local accent=data and colors[spec.rarity] or mist
			local card=row(data and 260 or 113,slate)
			local picture=box(card,8,9,122,95,data and bay or sea,10)
			preview(picture,data and data.rarest or {species=i},not data)
			label(card,143,9,262,30,("#%02d    %s"):format(i,data and spec.name or "?"),19)
			label(card,143,39,262,26,data and C.rarities[spec.rarity] or "Unknown rarity",16,accent)
			label(card,143,65,262,34,data and C.zones[spec.zone].name or spec.hint,16,mist,false,regular)
			if data then
				label(card,12,108,394,41,("Lv %d   •   %.2f–%.2f kg   •   %s%s\n%d caught   •   Record %.2f kg   •   Best %s coins"):format(spec.level,spec.minWeight,spec.maxWeight,spec.advice,spec.event and "   •   "..spec.event or "",data.count,data.weight,amount(data.bestValue)),16,foam)
				label(card,12,152,394,51,"Rarest   /   "..profile(data.rarest).."\n"..variety(data.rarest),16,accent)
				local function list(strings) return #strings>0 and table.concat(strings,", ") or "—" end
				label(card,12,204,394,48,"Traits   "..list(data.traits).."\nMutations   "..list(data.mutations),15,mist,false,regular)
			end
		end
	end
	local function confirm(title,yes)
		scrollTop=scroll.CanvasPosition.Y
		pending={title=title,yes=yes}
		render()
	end
	local function cooler()
		local full=#d.bag>=C.cooler[d.cooler].capacity
		local total,n=0,0
		for _,f in ipairs(d.bag) do
			if not f.favorite then total+=f.value n+=1 end
		end
		if full then paragraph("Cooler full! Sell, discard or upgrade. Favorites are protected.",coral,42)
		else paragraph("Star a fish to keep it safe from sales and discards.",mist,30) end
		local bar=row(46)
		button(bar,0,0,257,46,"Sell "..n.."   •   "..amount(total).." coins",sun,function()
			if n>0 then confirm("Sell "..n.." fish for "..amount(total).." Tide Coins?",function() send("sell","all") end) end
		end)
		button(bar,265,0,153,46,"Upgrade",mint,function() ui.open("cooler") end)
		if n>0 then
			button(row(42),0,0,418,42,"Discard all except favorites",slate,function()
				confirm("Discard "..n.." fish for no coins? This is permanent.",function() send("discard","all") end)
			end,coral)
		end
		if #d.bag==0 then paragraph("Your cooler is empty. Try casting from a dock.",foam) end
		local first,last=pages(#d.bag,8)
		for i=first,last do
			local f=d.bag[#d.bag-i+1]
			local spec=C.fish[f.species]
			local card=row(149,slate)
			preview(box(card,7,8,109,81,bay,10),f,false)
			label(card,128,5,275,31,spec.name,19,colors[spec.rarity])
			label(card,128,36,275,26,profile(f),16)
			label(card,128,62,275,26,variety(f),15,mist)
			button(card,9,96,108,43,f.favorite and "★  Saved" or "☆  Save",f.favorite and sun or bay,function() send("favorite",f.id) end,f.favorite and ink or foam)
			if f.favorite then
				label(card,126,96,280,43,"Protected   •   "..amount(f.value).." coins",16,sun,true)
			else
				button(card,125,96,170,43,"Sell  •  "..amount(f.value),mint,function() send("sell",f.id) end)
				button(card,303,96,105,43,"Discard",bay,function()
					confirm("Discard this "..spec.name.." for no coins?",function() send("discard",f.id) end)
				end,coral)
			end
		end
	end

	local choices, saved = {},{}
	local function developer()
		local function numberField(parent,x,y,w,txt,key)
			local input=make("TextBox",parent,{Size=px(w,44),Position=px(x,y),Text=saved[key] or txt,
				TextColor3=foam,BackgroundColor3=bay,ClearTextOnFocus=false,Font=bold,TextSize=17,
				PlaceholderText=key,PlaceholderColor3=mist,BorderSizePixel=0})
			round(input,10)
			input:GetPropertyChangedSignal("Text"):Connect(function() saved[key]=input.Text end)
			return input
		end
		local function picker(parent,key,x,w,items,empty)
			local left=button(parent,x,0,42,44,"‹",bay,nil,foam)
			local text=label(parent,x+44,0,w-88,44,"",16,foam,true)
			local right=button(parent,x+w-42,0,42,44,"›",bay,nil,foam)
			local function step(n)
				local first=empty and 0 or 1
				local i=((choices[key] or first)+n-first)%(#items-first+1)+first
				choices[key]=i
				local item=items[i]
				text.Text=if not item then empty elseif type(item)=="table" then item.name else item
			end
			left.Activated:Connect(function() step(-1) end)
			right.Activated:Connect(function() step(1) end)
			step(0)
		end
		paragraph("Progression",mint,24)
		for i,key in ipairs({"coins","pearls","xp","level"}) do
			local control=row(44)
			local input=numberField(control,0,0,144,({"1000","50","200","12"})[i],key)
			button(control,153,0,265,44,({"Add Tide Coins","Add Pearls","Add XP","Set level"})[i],bay,function()
				local n=tonumber(input.Text)
				if n then send("dev",key,n) else ui.toast("Enter a number") end
			end,foam)
		end
		button(row(44),0,0,418,44,"Unlock Crownwater Basin",mint,function() send("dev","island") end)
		paragraph("Events & travel",mint,24)
		local events=row(44)
		for i,name in ipairs(C.events) do
			button(events,(i-1)*141,0,136,44,name,opal,function() send("dev","event",name) end)
		end
		for i=1,#zones,2 do
			local control=row(44)
			for j=i,i+1 do
				local key=zones[j]
				button(control,(j-i)*212,0,206,44,C.zones[key].name,bay,function() send("dev","teleport",key) ui.dismiss() end,foam)
			end
		end
		paragraph("Gear",mint,24)
		for _,key in ipairs(tabs) do
			if key=="island" then continue end
			local control=row(44)
			picker(control,key,0,252,C[key])
			button(control,262,0,156,44,"Give "..key,mint,function() send("dev",key,choices[key]) end)
		end
		paragraph("Fish lab   •   Set weight, trait and mutation before adding a fish.",mint,45)
		picker(row(44),"species",0,418,C.fish)
		local opts=row(44)
		picker(opts,"trait",0,206,C.traits,"No trait")
		picker(opts,"mutation",212,206,C.mutations,"No mutation")
		local entry=row(44)
		local weight=numberField(entry,0,0,142,"","kg")
		button(entry,150,0,268,44,"Give fish",mint,function()
			if weight.Text~="" and not tonumber(weight.Text) then ui.toast("Enter a weight in kg.") return end
			send("dev","fish",{species=choices.species,weight=tonumber(weight.Text),trait=C.traits[choices.trait],mutation=C.mutations[choices.mutation]})
		end)
		button(row(44),0,0,418,44,"Complete selected bestiary entry",opal,function() send("dev","complete",choices.species) end)
		button(row(44),0,0,418,44,"Reset test data",coral,function()
			confirm("Reset all your fishing progress? This cannot be undone.",function() send("dev","reset") end)
		end)
	end

	local catches
	local function caught()
		local f=catches[page]
		local spec=C.fish[f.species]
		local accent=colors[spec.rarity]
		local short=root.Size.Y.Offset<545
		local baseline=short and 108 or 240
		local card=row(baseline+110,slate)
		local art=box(card,0,0,short and 148 or 418,short and 107 or 136,bay,13)
		shade(art,ink,accent:Lerp(ink,.54))
		local mount=box(art,0,0,short and 140 or 234,short and 74 or 112)
		preview(mount,f,false)
		local pop=make("UIScale",mount,{Scale=.35})
		center(mount,short and 10 or 0)
		TweenService:Create(pop,TweenInfo.new(.45,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
		label(art,12,8,120,22,C.rarities[spec.rarity]:upper(),15,accent)
		local entry=d.book[tostring(f.species)]
		if entry and entry.count==1 and not short then label(art,298,8,111,22,"NEW FISH",14,sun,true) end
		local x,w = short and 156 or 10, short and 254 or 398
		label(card,x,baseline-99,w,40,spec.name,28,accent,true)
		label(card,x,baseline-59,w,24,profile(f),17,foam,true)
		label(card,x,baseline-33,w,24,variety(f),16,opal,true)
		local rewards=box(card,10,baseline,398,42,ink,11)
		for i,t in ipairs({amount(f.value).." Tide Coins","+"..f.xp.." XP","+"..f.pearls.." Pearls"}) do
			label(rewards,4+(i-1)*132,0,128,42,t,17,({sun,mint,opal})[i],true)
		end
		label(card,14,baseline+45,390,60,f.formula.." = "..amount(f.value),15,mist,true,regular)
		if f.grade then
			local bonus=f.grade=="Perfect" and "+15%" or "+5%"
			heading.Text=("%s   %s value"):format(f.grade,bonus)
			if #catches>1 then heading.Text..=("   •   %d/2"):format(page) end
		end
		if f.milestone then paragraph("Bestiary bonus   +50 coins",sun,26) end
		local controls=row(48)
		local more=page<#catches
		local full=#d.bag>=C.cooler[d.cooler].capacity
		button(controls,0,0,166,48,"Cooler",bay,function() ui.open("bag") end,foam)
		button(controls,174,0,244,48,more and "Next fish  ›" or full and "Cooler full!" or "Back to fishing",mint,function()
			if more then page+=1 render()
			elseif full then ui.open("bag")
			else ui.dismiss() end
		end)
	end

	render=function(keepPosition)
		local y=keepPosition and scroll.CanvasPosition.Y or 0
		scroll:ClearAllChildren()
		cursor=0
		heading.Text=titles[menu] or "Catch"
		if pending then
			heading.Text="Please confirm"
			paragraph(pending.title,foam,78)
			local controls=row(48)
			button(controls,0,0,204,48,"Cancel",bay,function() pending=nil render() scroll.CanvasPosition=Vector2.new(0,scrollTop) end,foam)
			button(controls,214,0,204,48,"Confirm",coral,function()
				local actionToSend=pending.yes
				pending=nil
				render()
				scroll.CanvasPosition=Vector2.new(0,scrollTop)
				actionToSend()
			end)
		elseif menu=="level" then logbook()
		elseif menu=="dev" and dev then developer()
		elseif menu=="bag" then
			heading.Text=("Cooler   %d / %d"):format(#d.bag,C.cooler[d.cooler].capacity)
			cooler()
		elseif menu=="book" then
			heading.Text=("Bestiary   %d / %d"):format(d.discovered,#C.fish)
			book()
		elseif menu=="catch" then
			heading.Text=#catches>1 and ("Double catch   %d / 2"):format(page) or "Catch logged"
			caught()
		else shop() end
		local height=math.min(root.Size.Y.Offset-22,cursor+70,610)
		panel.Size=px(448,height)
		scroll.Size=px(430,height-69)
		scroll.CanvasSize=px(0,cursor)
		scroll.CanvasPosition=Vector2.new(0,math.clamp(y,0,math.max(0,cursor-height+69)))
	end

	function ui.open(key)
		if not d or (mode~="idle" and mode~="landed") then return end
		if key~="catch" and not titles[key] or key=="dev" and not dev then return end
		menu,pending,page=key,nil,1
		panel.Visible=key~="catch"
		action.Visible=key=="catch" and timing.Visible
		veil.BackgroundTransparency=key=="catch" and .95 or .56
		veil.Visible=true
		resize()
		render()
	end
	function ui.dismiss()
		if menu=="catch" and not panel.Visible then return end
		if menu=="catch" and #d.bag>=C.cooler[d.cooler].capacity then
			ui.open("bag")
			return
		end
		menu,pending,catches=nil,nil,nil
		veil.Visible=false
		action.Visible=true
		scroll:ClearAllChildren()
		resize()
	end
	function ui.busy() return menu~=nil end
	function ui.canRecast()
		return menu=="catch" and panel.Visible and #d.bag<C.cooler[d.cooler].capacity
	end
	function ui.catch(items)
		catches=items
		ui.open("catch")
		local delayTime=1.45
		task.delay(delayTime,function()
			if menu~="catch" or catches~=items then return end
			action.Visible=false
			panel.Visible=true
			animate(veil,.25,{BackgroundTransparency=.75})
			local destination=panel.Position
			panel.Position+=px(0,34)
			animate(panel,.25,{Position=destination})
			if #items==1 then
				task.delay(6,function()
					if menu=="catch" and catches==items and scroll.CanvasPosition.Y==0 then ui.dismiss() end
				end)
			end
		end)
	end
	local currentZone,currentEvent="Shore","Clear"
	function ui.zone(zone,event)
		currentZone=zone or currentZone
		currentEvent=event or currentEvent
		local z=C.zones[currentZone]
		place.Text=z and z.name or currentZone
		sky.Text=currentEvent..(z and d and z.level>d.level and "    •    Lv "..z.level or "    •    Tidebound Isles")
		sky.TextColor3=currentEvent=="Clear" and mint or opal
	end
	function ui.update(data,zone,event,allowed)
		d,dev=data,allowed
		ui.zone(zone,event)
		lv.Text=tostring(d.level)
		local needed=C.need(d.level)
		xp.Text=("%s / %s XP"):format(amount(d.xp),amount(needed))
		animate(xpBar,.32,{Size=UDim2.fromScale(math.clamp(d.xp/needed,0,1),1)})
		unlock.Text="Next   "..C.nextUnlock(d.level)
		values[1].Text=amount(d.coins)
		values[2].Text=amount(d.pearls)
		for i,key in ipairs({"rod","hook","sinker"}) do
			local item=C[key][d[key]]
			equipment[i].Text=item and item.name or (d.level<C[key][1].level and "Lv "..C[key][1].level or "Empty")
		end
		links[1].Text=#d.bag.." / "..C.cooler[d.cooler].capacity
		links[1].TextColor3=#d.bag>=C.cooler[d.cooler].capacity and coral or mint
		links[2].Text=d.discovered.." / "..#C.fish
		if menu and not pending and menu~="catch" then render(true) end
	end
	return ui
end

return {start=start}

