local p=game.Players:GetPlayers()[1]
local desc=Instance.new("HumanoidDescription")
desc.TorsoColor=Color3.fromRGB(67,94,97)
desc.LeftLegColor=Color3.fromRGB(62,50,44) desc.RightLegColor=desc.LeftLegColor
desc.HeadColor=Color3.fromRGB(206,154,105) desc.LeftArmColor=desc.HeadColor desc.RightArmColor=desc.HeadColor
local c=game.Players:CreateHumanoidModelFromDescriptionAsync(desc,Enum.HumanoidRigType.R6)
c.Name="Rod fitting"
c.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
local hr=c.HumanoidRootPart
hr.Anchored=true
hr.CFrame=CFrame.new(86,8.14,63)*CFrame.Angles(0,.45,0)
c.Parent=workspace
local t=p.Backpack.StarterSpaceRod
c.Humanoid:EquipTool(t)
task.wait(.6)
return {t.Parent.Name,c.Torso["Left Shoulder"].Enabled,tostring(c.Torso.CFrame:ToObjectSpace(t.Handle.CFrame)),tostring(c.Torso.CFrame),tostring(t.Handle.CFrame),tostring(c["Right Arm"]:FindFirstChild("RightGrip"))}
