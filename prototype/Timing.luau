local Timing = {
 AnticipationDuration=.20, ChargeDuration=.62, ReleaseDuration=.40,
 FollowThroughDuration=.34, LineLaunch=.34, BobberArcHeight=3.5,
 MinimumCastDistance=12, MaximumCastDistance=24, PerfectCastBonus=.4,
 LungeDistance=.32, retrieve=.68, result=2.2, bite=2,
}
Timing.flight=Timing.LineLaunch+.73
function Timing.charge(elapsed)
 return math.clamp(elapsed/(Timing.AnticipationDuration+Timing.ChargeDuration),0,1)
end
function Timing.perfect(power)
 return power>=.93
end
function Timing.distance(power)
 local span=Timing.MaximumCastDistance-Timing.MinimumCastDistance-Timing.PerfectCastBonus
 return Timing.MinimumCastDistance+span*power+(Timing.perfect(power) and Timing.PerfectCastBonus or 0)
end
function Timing.hook(elapsed,retry)
 local period=retry and 1.96 or 2.72
 return -math.cos(math.max(0,elapsed)*2*math.pi/period),retry and .19 or .28
end
return table.freeze(Timing)
