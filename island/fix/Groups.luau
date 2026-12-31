local function bind(p)
 if p:IsA("BasePart") then p.CollisionGroup="Player" end
end
local function character(c)
 c.DescendantAdded:Connect(bind)
 for _,p in c:GetDescendants() do bind(p) end
end
local function player(p)
 p.CharacterAdded:Connect(character)
 if p.Character then character(p.Character) end
end
game.Players.PlayerAdded:Connect(player)
for _,p in game.Players:GetPlayers() do player(p) end
