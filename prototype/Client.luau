local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local player=Players.LocalPlayer
local remote=game.ReplicatedStorage:WaitForChild("Angling"):WaitForChild("Action")
local Hud=require(script:WaitForChild("Hud"))
local World=require(script:WaitForChild("World"))
local function clock() return workspace:GetServerTimeNow() end
local state="Idle"
local charging,locked=false,false
local castTarget
local function equipped()
 local c=player.Character
 return c and c:FindFirstChild("StarterSpaceRod")
end
local function reel(s)
 return s=="ReelMinigame" or s=="RetryMinigame"
end
local function display(s,t,target,detail)
 state=s
 locked=false
 if s~="ChargingCast" then charging=false end
 castTarget=target
 Hud.set(s,t,detail)
end
remote.OnClientEvent:Connect(function(owner,s,t,target,detail)
 if not owner or not owner.Parent then return end
 if owner==player then
  if s=="ChargingCast" and state=="ChargingCast" then return end
  if s=="RodEquipped" and charging then return end
  display(s,t,target,detail)
 end
 World.set(owner,s,t,target,detail)
end)
Players.PlayerRemoving:Connect(World.remove)
player.CharacterRemoving:Connect(function()
 World.remove(player)
 display("Idle",clock())
end)
local function cancel()
 if state=="ChargingCast" or state=="Casting" or state=="WaitingForBite" then
  charging=false
  remote:FireServer("Cancel")
 end
end
Input.InputBegan:Connect(function(key,processed)
 if processed or not equipped() then return end
 if key.KeyCode==Enum.KeyCode.Q then cancel() return end
 if key.UserInputType~=Enum.UserInputType.MouseButton1 or locked then return end
 local t=clock()
 if state=="Idle" or state=="RodEquipped" then
  charging=true
  display("ChargingCast",t)
  World.set(player,state,t)
  remote:FireServer("Charge")
 elseif state=="BiteTriggered" then
  locked=true
  remote:FireServer("Hook")
 elseif reel(state) then
  locked=true
  remote:FireServer("Strike",t)
 end
end)
Input.InputEnded:Connect(function(key)
 if key.UserInputType~=Enum.UserInputType.MouseButton1 or not charging then return end
 charging=false
 if equipped() then remote:FireServer("Cast",workspace.CurrentCamera.CFrame.LookVector) end
end)
Input.WindowFocusReleased:Connect(function() if charging then cancel() end end)

-- Turn the avatar toward the cast without changing camera orbit or position.
Run:BindToRenderStep("AnglingView",Enum.RenderPriority.Camera.Value+1,function(dt)
 local cam=workspace.CurrentCamera
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if not cam or not root then return end
 local t=clock()
 if equipped() and (state=="ChargingCast" or castTarget and state~="ReelingBack") then
  local aim=if castTarget then castTarget-root.Position else cam.CFrame.LookVector
  local dir=aim*Vector3.new(1,0,1)
  if dir.Magnitude>.1 and root.AssemblyLinearVelocity.Magnitude<1 then
   root.CFrame=root.CFrame:Lerp(CFrame.lookAt(root.Position,root.Position+dir),1-math.exp(-12*dt))
  end
 end
 World.update(t,dt)
 Hud.update(t,dt)
end)
