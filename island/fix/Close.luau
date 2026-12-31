note("Validation","Play mode found jump-free alternatives to hut 6 and the east landing. Six R6 support tests hit wood on the main pier, both landings and three moving boats. R6 jump and move probes started 8 studs off each keel and landed on all three soles.")
note("Validation","625 solid stones passed vertical center tests. No isolated unsupported centers detected on recheck. Sampled water in lagoon, outlet and two offshore locations. No active beam with nonzero texture speed.")
note("Validation","12 seconds of client sampling. West tender 0.757 studs peak-to-peak, 2.61 degrees pitch and 3.63 roll. East 0.745, 3.04 and 3.08. Beach dinghy 0.659, 2.03 and 2.78. Maximum XZ deviation below 0.001 stud. Largest sampled vertical step below 0.017 stud.")
note("Path blockers","Drying seine beside Net shed moved off the stairs. See Moved for position.")
note("Reclassified","33 broad shingle pieces promoted to solid. Dock cross bearers, braces and knees, cask ends, chest lids and 3 coil footings now solid. Boat stems now solid.")
note("Limitations","Tests sample routes, collider centers and short local playback. They cannot rule out every seam, foam overlap or network hitch.")
local summary="Tidebound Isles | 27 routes, 3 piles recessed, 24 rock supports, 5 solid nets, 3 moving skiffs. 1062 scrolling textures stopped. See StarterIsland.FixerReport."
note("Summary",summary)
print(summary)
local c=workspace.CurrentCamera
c.FieldOfView=38.6
c.CFrame=CFrame.lookAt(Vector3.new(0,382,416),Vector3.new(0,0,28))
c.Focus=CFrame.new(0,0,28)
return summary
