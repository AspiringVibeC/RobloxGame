-- Water was exposed between the two Lee point shelves under South cottage.
do
	local V = Vector3.new
	local lee = root.Cliffs["Lee point"]
	local function stitch(name, sample, center, size, yaw, tilt)
		if lee:FindFirstChild(name) then return end
		for _,p in lee:GetChildren() do
			if p.Name=="Fractured headland" and (p.Position-sample).Magnitude<.1 then
				local rock=p:Clone()
				rock.Name=name
				rock.Size=size
				rock.CFrame=CFrame.new(center)*CFrame.Angles(.12,yaw,tilt)
				rock.Anchored=true
				rock.CanCollide=true
				rock.CanTouch=false
				rock.CanQuery=true
				rock.CollisionGroup="WorldStatic"
				rock.Parent=lee
				return
			end
		end
		error("Missing Lee point reference for "..name)
	end
	stitch("Cottage shelf",V(120.37,-1.85,28.72),V(123.75,.55,33),V(6.6,5.8,9.5),.25,.17)
	stitch("Cottage shelf spur",V(119.13,3.2,42.41),V(124.45,1.12,36.85),V(6.4,6.8,8.8),.33,-.21)
	note("Rock supports","South cottage | filled the exposed water seam at X 122.75 to 125.25, Z 31.25 to 37.75 with two overlapping solid cuts matching the Lee point cliffs.")
end
