folder("EnvironmentScripts")
folder("WaterEffects")
for _,g in {"Player","WorldStatic","WalkableProps","Boats","Decorative","WaterEffects"} do
 if not workspace:IsCollisionGroupRegistered(g) then
  workspace:RegisterCollisionGroup(g)
  note("Groups created",g)
 end
 workspace:CollisionGroupSetCollidable("Player",g,g~="Decorative" and g~="WaterEffects")
end
workspace:CollisionGroupSetCollidable("Boats","WaterEffects",false)
workspace.Terrain.CollisionGroup="WorldStatic"
note("Before","568 solid convex rocks, 152 cosmetic shingles. 35 solid hut walls. All 14 village crates, 20 casks, 5 drying nets, village and dock coils lacked collision. 30 dock piles. 3085 shoreline beams. No particle emitters.")
note("Deleted","No source objects deleted.")
for _,p in root.Props["Strandline driftwood"]:GetChildren() do
 if p.Size.Y>.45 then solid(p,"WalkableProps") end
end
