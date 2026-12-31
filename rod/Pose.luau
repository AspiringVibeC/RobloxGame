-- R6 idle hold. The rod's local +X goes from the cork toward the tip.
local tool = script.Parent
local V = Vector3.new
local palm = V(.53, -.60, -1.125)
local rod = CFrame.new(palm) * CFrame.Angles(0, math.rad(139), 0)
    * CFrame.Angles(0, 0, math.rad(14)) * CFrame.new(.26, 0, 0)

-- R6 has no elbow. Rotate each block along its shoulder-to-palm axis.
local function armFrame(shoulder, hand, distance)
    local up = (shoulder - hand).Unit
    local back = Vector3.xAxis:Cross(up).Unit
    return CFrame.fromMatrix(hand + up * distance, up:Cross(back), up, back)
end
local right = armFrame(V(1.38,.58,-.10), palm, .95)
local left = armFrame(V(-1.34,.48,-.32), rod * V(1.12,0,0), .98)

local held = {}
local function release()
    for joint, state in held do
        state.weld:Destroy()
        if joint.Parent then joint.Enabled = state.enabled end
    end
    table.clear(held)
end

local function equip()
    local character = tool.Parent
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.RigType ~= Enum.HumanoidRigType.R6 then return end
    local torso = character:FindFirstChild("Torso")
    local r = character:FindFirstChild("Right Arm")
    local l = character:FindFirstChild("Left Arm")
    local rs = character:FindFirstChild("Right Shoulder", true)
    local ls = character:FindFirstChild("Left Shoulder", true)
    if not (torso and r and l and rs and ls) then return end
    local grip = r:WaitForChild("RightGrip", 2)
    if tool.Parent ~= character or not grip or not grip:IsA("JointInstance") or grip.Part1 ~= tool.Handle then return end
    release()
    grip.C1 = rod:ToObjectSpace(right * grip.C0)

    -- Temporarily replace just the shoulders so walk and idle tracks can continue.
    local function support(joint, arm, offset)
        local weld = Instance.new("Weld")
        weld.Name = arm.Name .. " Support"
        weld.Part0, weld.Part1, weld.C0 = torso, arm, offset
        held[joint] = {weld = weld, enabled = joint.Enabled}
        joint.Enabled = false
        weld.Parent = tool
    end
    support(rs, r, right)
    support(ls, l, left)
end

tool.Equipped:Connect(equip)
tool.Unequipped:Connect(release)
tool.Destroying:Connect(release)
if tool.Parent:FindFirstChildOfClass("Humanoid") then equip() end
