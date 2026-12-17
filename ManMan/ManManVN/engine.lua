-- The adapter reads MAIN. All hypothetical changes go to the native calculator.
local M = {}
local elements = {"Physical","Lightning","Cold","Fire","Chaos"}
local function clean(x)
	return (tostring(x or ""):gsub("%^x%x%x%x%x%x%x",""):gsub("%^%d",""))
end
local function scalars(t,keys)
	local out={}
	local function add(k,v)
		if type(k)~="string" then return end
		if type(v)=="number" then
			if v==v and math.abs(v)<math.huge then out[k]=v
			elseif v==math.huge then out[k]="∞" end
		elseif type(v)=="boolean" then out[k]=v
		elseif type(v)=="string" then out[k]=clean(v) end
	end
	if keys then for k in keys:gmatch("%S+") do add(k,(t or {})[k]) end
	else for k,v in pairs(t or {}) do add(k,v) end end
	return out
end
local function list(t)
	local a={}
	for _,line in ipairs(t or {}) do if type(line)=="string" then a[#a+1]=clean(line) end end
	return a
end
-- A jewel and an equipped item both use Item:<id>:<name> in PoB.
-- The occupied slot is taken from the current skill's own weapon context.
local function itemLine(it,mod)
	local found
	for _,kind in ipairs({"enchant","implicit","explicit","buff","crucible","rune","corrupted"}) do
		for _,row in ipairs(it[kind.."ModLines"] or {}) do
			if not row.extra and (not it.CheckModLineVariant or it:CheckModLineVariant(row)) then
				for _,m in ipairs(row.modList or {}) do
					if m.name==mod.name and m.type==mod.type and m.flags==mod.flags and m.keywordFlags==mod.keywordFlags then
						if m.value==mod.value or (type(m.value)=="table" and type(mod.value)=="table" and m.value.key==mod.value.key and m.value.value==mod.value.value) then
							if found and found~=row.line then return "" end
							found=row.line
						end
					end
				end
			end
		end
	end
	return clean(found)
end
local function resolve(build,mod,slotByID)
	local raw=clean(mod.source)
	local typ,id=raw:match("^([^:]+):([^:]+)")
	local parsed=clean(mod.parsedLine)
	local number=tonumber(id)
	if typ=="Tree" and number then
		local n=build.spec.nodes[number] or (build.spec.switchableNodes or {})[number] or (build.spec.tree.nodes or {})[number]
		local item=build.itemsTab.items[(build.spec.jewels or {})[number]]
		if item and n and (n.type=="Socket" or n.containJewelSocket) then
			return "Jewel · "..clean(item.name).." · ô #"..id,"jewel",parsed
		end
		return "Node · "..clean(n and n.dn or id).." #"..id,"node",parsed~="" and parsed or table.concat(list(n and n.sd)," · ")
	elseif typ=="Item" then
		local it=build.itemsTab.items[number]
		local slot=slotByID[number] or clean(mod.sourceSlot)
		local jewel=(it and it.type=="Jewel") or slot:find("Jewel",1,true)
		if it and parsed=="" then parsed=itemLine(it,mod) end
		if slot:match("^Jewel %d+$") then slot="ô #"..slot:match("%d+") end
		return (jewel and "Jewel · " or "Item · ")..clean(it and it.name or raw)..(slot~="" and " · "..slot or ""),jewel and "jewel" or "item",parsed
	elseif typ=="Skill" then
		local sk=(build.data.skills or {})[id]
		return "Kỹ năng · "..clean(sk and sk.name or id),"skill",parsed
	end
	return ({Base="Cơ bản",Custom="Cấu hình tùy chỉnh",Config="Cấu hình",Strength="Sức mạnh",Intelligence="Trí tuệ",Dexterity="Khéo léo",[""]="PoB"})[raw] or raw,"other",parsed
end
local function itemInfo(item,slot)
	local info={slot=slot,name=clean(item.name or item.baseName),mods={},unknown=0,rarity=item.rarity}
	for _,kind in ipairs({"enchant","implicit","explicit","buff","crucible","rune","corrupted"}) do
		for _,mod in ipairs(item[kind.."ModLines"] or {}) do
			if mod.line and (not item.CheckModLineVariant or item:CheckModLineVariant(mod)) then
				local bad=mod.extra and mod.extra~="" or false
				info.mods[#info.mods+1]={line=clean(mod.line),kind=kind,bad=bad}
				if bad then info.unknown=info.unknown+1 end
			end
		end
	end
	return info
end
local function trace(R,b,actor,player,main)
	local slots={}
	for slot,it in pairs(player.itemList or {}) do
		if it.id then slots[it.id]=slot end
	end
	local function record(group,scope,key,kind,value,mod)
		local src,category,line=resolve(b,mod,slots)
		R.mods[#R.mods+1]={group=group,scope=scope,key=key,kind=kind,value=value,
			src=src,category=category,raw=clean(mod.source),line=line}
	end
	local function properties(effect)
		for _,m in ipairs(effect.gemPropertyInfo or {}) do
			local v=m.value
			if type(v)=="table" and type(v.value)=="number" then
				record("hit",clean(effect.grantedEffect.name),"Gem."..clean(v.key),"GEM",v.value,m.mod or m)
			end
		end
	end
	properties(player.mainSkill.activeEffect)
	for _,support in ipairs(player.mainSkill.supportList or {}) do properties(support) end
	local s=actor.mainSkill
	local out=actor.output
	local function query(group,store,cfg,names,scope)
		if not (store and store.Tabulate) then return end
		for name in names:gmatch("%S+") do
			local ok,rows=pcall(store.Tabulate,store,nil,cfg or {},name)
			if not ok then R.skipped=R.skipped+1 else
				for _,r in ipairs(rows or {}) do
					if type(r.value)=="number" or type(r.value)=="boolean" then
						record(group,scope,name,r.mod.type,r.value,r.mod)
					end
				end
			end
		end
	end
	local dmg="Damage"
	local conversion=""
	for _,to in ipairs(elements) do
		for _,from in ipairs({"","Skill","NonChaos","Elemental","Physical","Lightning","Cold","Fire","Chaos","SkillPhysical","SkillLightning","SkillCold","SkillFire","SkillChaos"}) do
			conversion=conversion.." "..from.."DamageConvertTo"..to
			if not from:find("Skill") then conversion=conversion.." "..from.."DamageGainAs"..to end
		end
		
	end
	
	local passes=out.MainHand and {"MainHand","OffHand"} or {"Skill"}
	for i,hand in ipairs(passes) do
		local o=hand=="Skill" and out or out[hand]
		if o and (hand=="Skill" or next(o)) then
			local cfg=s["weapon"..i.."Cfg"]
			if hand=="Skill" or not cfg then cfg=s.skillCfg end
			local label=({MainHand="Tay chính",OffHand="Tay phụ",Skill="Kỹ năng"})[hand]
			local bd=actor.breakdown or {}
			if hand~="Skill" then bd=bd[hand] or {} end
			local source=hand=="Skill" and s.skillData or actor["weaponData"..i]
			local weapon=hand~="Skill" and actor.itemList and actor.itemList["Weapon "..i]
			local origin=weapon and clean(weapon.name) or (hand=="Skill" and R.name or "Nguồn tấn công của PoB")
			local hitNames=dmg
			local hasEle,hasHit=false,false
			local pass={name=label,origin=origin,damage={},baseCrit=(s.skillData or {}).CritChance or (source or {}).CritChance,crit=scalars(o,"CritChance CritMultiplier CritEffect PreEffectiveCritChance"),lines={}}
			for _,k in ipairs(elements) do
				local part=bd[k] or {}
				local active=(o[k.."SummedMaxBase"] or o[k.."MaxBase"] or 0)>0 or (o[k.."HitAverage"] or 0)>0
				if active then
					hasHit=true
					hitNames=hitNames.." "..k.."Damage "..k.."Penetration Min"..k.."Damage Max"..k.."Damage"
					if k~="Physical" and k~="Chaos" then hasEle=true end
				end
				if active or (o[k.."MaxBase"] or 0)>0 then hitNames=hitNames.." "..k.."Min "..k.."Max" end
				local lo,hi=(source or {})[k.."Min"],(source or {})[k.."Max"]
				if (lo or 0)~=0 or (hi or 0)~=0 then
					R.mods[#R.mods+1]={group="hit",scope=label,key=k.."Base",kind="BASE",
						value=tostring(lo or 0).." – "..tostring(hi or 0),src=origin,category=weapon and "item" or "skill",
						line=weapon and "Chỉ số vũ khí đã gồm mod cục bộ" or "Sát thương gốc theo cấp kỹ năng"}
				end
				if (o[k.."MaxBase"] or 0)>0 or (o[k.."HitAverage"] or 0)>0 or (part.damageTypes and #part.damageTypes>0) then
					local d={type=k,lines=list(part),rows={},min=o[k.."MinBase"],max=o[k.."MaxBase"],avg=o[k.."HitAverage"],eff=o[k.."EffMult"]}
					for _,row in ipairs(part.damageTypes or {}) do d.rows[#d.rows+1]=scalars(row,"source base inc more total convSrc convDst") end
					pass.damage[#pass.damage+1]=d
				end
			end
			for _,k in ipairs({"CritChance","CritMultiplier","CritEffect","AverageHit","TotalDPS"}) do pass.lines[k]=list(bd[k]) end
			R.passes[#R.passes+1]=pass
			if hasHit then
				if hasEle then hitNames=hitNames.." ElementalDamage ElementalPenetration" end
				query("hit",s.skillModList,cfg,hitNames..conversion.." Speed ProjectileCount CullPercent CullingStrike DoubleDamageChance TripleDamageChance"..(hand~="Skill" and " Accuracy" or ""),label)
			end
			query("crit",s.skillModList,cfg,"CritChance CritMultiplier CritChanceBase CritChanceCap WeaponBaseCritChance NeverCrit NoCritMultiplier CritChanceLucky",label)
			query("ail",s.skillModList,cfg,"PoisonChance BleedChance EnemyIgniteChance EnemyShockChance AilmentChance EnemyFreezeBuildup EnemyImmobilisationBuildup EnemyFreezeDuration EnemyShockMagnitude ShockAsThoughDealing EnemyShockDuration AilmentMagnitude EnemyAilmentDuration ChanceToPoison ChanceToIgnite",label)
		end
	end
	local flags=(s.activeEffect.statSet or {}).skillFlags or {}
	if flags.area or out.AreaOfEffectMod or out.AreaOfEffectRadiusMetres or (SkillType and s.skillTypes and s.skillTypes[SkillType.Area]) then
		query("ail",s.skillModList,s.skillCfg,"AreaOfEffect AreaOfEffectSecondary AreaOfEffectTertiary AreaOfEffectRadius AreaOfEffectRadiusSecondary AreaOfEffectRadiusTertiary AreaOfEffectRadiusFinal","AoE")
	end
	local enemy=actor.enemy and actor.enemy.modDB
	query("crit",enemy,{},"SelfCritChance SelfCritMultiplier","Mục tiêu")
	if (out.FreezeBuildupAvg or 0)>0 then query("ail",enemy,{},"PoiseThreshold FreezeThreshold EnemyFreezeThreshold FreezeBuildup","Mục tiêu") end
	if (out.TotalDotDPS or 0)>0 or (out.ShockChanceOnHit or 0)>0 then
		query("ail",enemy,{},"EnemyAilmentThreshold DamageTaken DamageTakenOverTime ElementalDamageTaken SelfShockChance SelfIgniteChance","Mục tiêu")
	end
	for _,effect in ipairs({"ignite","poison","bleed","OHignite","OHpoison","OHbleed"}) do
		local ail=effect:gsub("^OH","")
		local cap=ail:sub(1,1):upper()..ail:sub(2)
		if s[effect.."Cfg"] and ((out[cap.."DPS"] or 0)>0 or (out["Total"..cap.."DPS"] or 0)>0 or (out[cap.."ChanceOnHit"] or 0)>0) then
			query("ail",s.skillModList,s[effect.."Cfg"],"AilmentMagnitude AilmentEffect EnemyElementalAilmentDuration Enemy"..cap.."Duration "..cap.."Faster "..cap.."Slower DamagingAilmentDuration EnemyAilmentDuration",effect)
		end
	end
	for _,kind in ipairs(elements) do
		local cfg=s["dot"..kind.."Cfg"]
		if cfg and (out[kind.."Dot"] or 0)>0 then
			local elemental=kind~="Physical" and kind~="Chaos"
			query("ail",s.skillModList,cfg,"Damage DotMultiplier "..kind.."Damage "..kind.."DotMultiplier"..(elemental and " ElementalDamage" or ""),"dot "..kind)
		end
	end
	if not main then return end
	local def="Life LifeTotal Mana ManaTotal EnergyShield EnergyShieldTotal Ward Armour ArmourTotal Evasion EvasionTotal ArmourAndEvasion ArmourAndEnergyShield EvasionAndEnergyShield Defences BlockChance SpellBlockChance SpellSuppressionChance DeflectChance DamageTakenFromManaBeforeLife LifeRegen ManaRegen EnergyShieldRegen DamageTaken DamageTakenWhenHit PhysicalDamageReduction ElementalResist ElementalResistMax MovementSpeed"
	for _,k in ipairs(elements) do def=def.." "..k.."Resist "..k.."ResistMax "..k.."DamageTaken "..k.."DamageTakenFromManaBeforeLife" end
	query("def",player.modDB,{},def,"Nhân vật")
end
local function skills(R,b,env)
	for i,g in ipairs(b.skillsTab.socketGroupList) do
		local group={index=i,name=clean(g.displayLabel or g.label),enabled=g.enabled~=false,full=g.includeInFullDPS or false,gems={},main=i==env.mainSocketGroup}
		for _,v in ipairs(g.gemList or {}) do
			group.gems[#group.gems+1]={name=clean(v.nameSpec or v.skillId),level=v.level,enabled=v.enabled~=false,error=clean(v.errMsg)}
		end
		R.groups[i]=group
	end
	for _,sk in ipairs(env.player.activeSkillList or {}) do
		local a=sk.activeEffect or {}
		local tags={}
		for _,k in ipairs({"Curse","Mark","Aura","Buff","Warcry","Trigger","Triggered","Meta","Reservation","Projectile","Area","Melee","Minion","Attack","Spell","Duration","Movement","Totem","Nova","Persistent","Herald","Channelling","Damage","Cold","Lightning","Fire","Chaos"}) do
			if SkillType and SkillType[k] and (sk.skillTypes or {})[SkillType[k]] then tags[#tags+1]=k end
		end
		local idx
		for i,g in ipairs(b.skillsTab.socketGroupList) do if g==sk.socketGroup then idx=i end end
		R.active[#R.active+1]={name=clean((a.grantedEffect or {}).name),tags=tags,main=sk==env.player.mainSkill,index=idx,flags=scalars((a.statSet or {}).skillFlags)}
	end
	for _,v in ipairs(env.player.output.SkillDPS or {}) do R.full[#R.full+1]=scalars(v,"name dps count trigger skillPart source") end
end
local breakdownKeys={"TotalEHP","TotalNumberOfHits","ConfiguredNotHitChance","PhysicalMaximumHitTaken","Life","Mana","EnergyShield","Armour","Evasion","IgniteDPS","IgniteChance","IgniteDuration","ShockChance","ShockEffectMod","FreezeBuildup","TotalDot","BleedDPS","PoisonDPS","TotalDPS","AverageHit","Speed","AreaOfEffectMod","AreaOfEffectRadius","AreaOfEffectRadiusSecondary","AreaOfEffectRadiusTertiary","FireDot","LightningDot","ColdDot","PhysicalDot","ChaosDot"}
local function capture(D,b,E,main)
	local player=E.player
	local a=(E.minion and E.minion.mainSkill and E.minion.output and E.minion.output.CombinedDPS) and E.minion or player
	local sk=a.mainSkill
	D.name=clean(sk.activeEffect.grantedEffect.name)
	D.weapon=E.weaponSet
	D.minion=a~=player
	D.average=sk.skillData and sk.skillData.showAverage or false
	D.o=scalars(a.output)
	D.mods,D.passes,D.breakdown,D.skipped={},{},{},0
	D.levelGem=player.mainSkill.activeEffect.level
	D.part=clean(player.mainSkill.skillPartName)
	D.supports={}
	for _,sup in ipairs(player.mainSkill.supportList or {}) do
		local ge=sup.grantedEffect
		if ge and ge.name then D.supports[#D.supports+1]=clean(ge.name) end
	end
	for i,k in ipairs(breakdownKeys) do
		local who=i<=9 and player or a
		if main or i>9 then D.breakdown[k]=list((who.breakdown or {})[k]) end
		if k=="FreezeBuildup" then
			for _,line in ipairs(D.breakdown[k]) do
				local threshold=line:match("Enemy poise: (%d+)")
				if threshold then D.poise=tonumber(threshold) end
			end
		end
	end
	local ok,err=pcall(trace,D,b,a,player,main)
	if not ok then D.traceError=clean(err):sub(1,180) end
end
-- Use the identity checks used by PoB Full DPS. Group index alone loses
-- extra granted effects and multiple actives socketed in the same group.
local function perSkill(b,ct,ref,idx,occurrence,override)
	local calcs=ct.calcs
	local ov={mainSocketGroup=idx,weaponSet=ref.socketGroup and ref.socketGroup.usingSkillSet}
	for k,v in pairs(override or {}) do ov[k]=v end
	local E=calcs.initEnv(b,"CALCULATOR",ov)
	local chosen
	for _,candidate in ipairs(E.player.activeSkillList or {}) do
		if candidate.socketGroup==ref.socketGroup and candidate.activeEffect.srcInstance==ref.activeEffect.srcInstance
			and candidate.activeEffect.grantedEffect.id==ref.activeEffect.grantedEffect.id then
			occurrence=occurrence-1
			if occurrence==0 then chosen=candidate break end
		end
	end
	if not chosen then error("Không khớp hiệu ứng, nhóm gem hoặc bộ vũ khí") end
	E.player.mainSkill=chosen
	E.buildBreakdown=not override
	calcs.perform(E)
	if override then local a=E.minion and E.minion.output and E.minion.output.CombinedDPS and E.minion or E.player return scalars(a.output,"CombinedDPS AverageDamage TotalDotDPS CritChance ManaCost IgniteDPS") end
	local D={}
	capture(D,b,E,false)
	return D
end
-- Use a separate descriptor for the all-groups scenario. Nothing in the UI
-- or in the saved build has its Include in Full DPS flag toggled.
local function scenario(R,b,step)
	local calcs=b.calcsTab.calcs
	if not calcs.calcFullDPS then return end
	step("Tong hop DoT va Full DPS")
	local groups={}
	local copy=setmetatable({},{__index=b})
	copy.skillsTab=setmetatable({socketGroupList=groups,build=copy},{__index=b.skillsTab})
	for i,group in ipairs(b.skillsTab.socketGroupList) do
		local clone={}
		for k,v in pairs(group) do clone[k]=v end
		clone.includeInFullDPS=group.enabled~=false
		groups[i]=clone
	end
	local all=calcs.calcFullDPS(copy,"CALCULATOR",{mainSocketGroup=R.main})
	R.scenario=scalars(all,"combinedDPS TotalDotDPS bleedDPS poisonDPS igniteDPS dotDPS causticGroundDPS burningGroundDPS decayDPS corruptingBloodDPS")
	R.scenario.skills={}
	for _,s in ipairs(all.skills or {}) do
		table.insert(R.scenario.skills,scalars(s,"name source dps count trigger skillPart"))
	end
end
local function scanAll(R,b,env,step)
	local refs=env.player.activeSkillList or {}
	local counts={}
	for i,sk in ipairs(refs) do
		local row=R.active[i]
		local g=R.groups[row.index]
		local a=sk.activeEffect
		local key=tostring(sk.socketGroup)..":"..tostring(a.srcInstance)..":"..tostring(a.grantedEffect.id)
		counts[key]=(counts[key] or 0)+1
		row.effect=clean(a.grantedEffect.id)
		row.weapon=sk.socketGroup and sk.socketGroup.usingSkillSet or env.weaponSet
		row.full=g and g.full or false
		row.reason=clean(sk.disableReason)
		row.enabled=not g or g.enabled
		if g then g.count=(g.count or 0)+1 end
		if row.main then
			R.selected=i
		elseif row.enabled then
			step("Phan tich skill "..i.."/"..#refs)
			local ok,result=pcall(perSkill,b,b.calcsTab,sk,row.index,counts[key])
			if ok then
				row.detail=result
				R.skipped=R.skipped+result.skipped
			else
				row.failure=clean(result):sub(1,200)
				R.notes[#R.notes+1]=row.name.." · "..row.failure
			end
		end
		local D=row.main and R or row.detail
		if D then
			if D.traceError then R.notes[#R.notes+1]=row.name.." · "..D.traceError end
			if g and (not g.out or sk==((sk.socketGroup.displaySkillList or {})[sk.socketGroup.mainActiveSkill or 1])) then
				g.out=scalars(D.o,"CombinedDPS AverageDamage TotalDPS TotalDotDPS")
			end
		end
	end
	if not R.selected then
		R.active[#R.active+1]={name=R.name,tags={},flags={},main=true,enabled=true,weapon=env.weaponSet,index=env.mainSocketGroup}
		R.selected=#R.active
	end
end
local compareKeys="TotalEHP FullDPS Life LifeUnreserved Mana ManaUnreserved EnergyShield Armour Evasion PhysicalMaximumHitTaken FireMaximumHitTaken ColdMaximumHitTaken LightningMaximumHitTaken ChaosMaximumHitTaken FireResist LightningResist ColdResist ChaosResist EffectiveMovementSpeedMod BlockChance ManaRegen Str Int Dex ReqStr ReqInt ReqDex SpiritUnreserved"
local function summary(t,minion)
	local a=scalars(t,compareKeys)
	local d=scalars(minion and t.Minion or (not minion and t or {}),"CombinedDPS AverageDamage AverageHit Speed TotalDPS TotalDotDPS CritChance CritMultiplier HitChance IgniteDPS PoisonDPS BleedDPS ManaCost")
	for k,v in pairs(d) do a[k]=v end
	return a
end
local function compare(R,b,env,item,calc,step)
	if not item or not item.base then error("PoB không nhận ra loại trang bị. Hãy sao chép toàn bộ item tiếng Anh.") end
	local candidate=itemInfo(item,"Đang thử")
 R.candidate=R.candidate or candidate
 table.insert(R.candidates,candidate)
 local count=#R.swaps
	local tab=b.itemsTab
	for slotName,slot in pairs(tab.slots) do
		if not slot.inactive and (not slot.weaponSet or slot.weaponSet==env.weaponSet) and tab:IsItemValidForSlot(item,slotName)
			and (slot.weaponSet or not slot.shown or slot.shown()) then
			step("So sanh "..slotName)
			local old=tab.items[slot.selItemId]
			local o=calc({repSlotName=slotName,repItem=item},true)
			local swap={slot=slotName,old=old and clean(old.name) or "Ô trống",out=summary(o,R.minion),candidate=candidate.name,skills={}}
   table.insert(R.swaps,swap)
   local counts={}
   for j,ref in ipairs(env.player.activeSkillList or {}) do
    local row=R.active[j]
    local a=ref.activeEffect
    local key=tostring(ref.socketGroup)..":"..tostring(a.srcInstance)..":"..tostring(a.grantedEffect.id)
    counts[key]=(counts[key] or 0)+1
    if row and row.enabled and (not slot.weaponSet or slot.weaponSet==row.weapon) then
     step("So do / skill "..j)
     local ok,result=pcall(perSkill,b,b.calcsTab,ref,row.index,counts[key],{repSlotName=slotName,repItem=item})
     table.insert(swap.skills,{idx=j,out=ok and result or nil})
    end
   end
		end
	end
	table.sort(R.swaps,function(a,b) return a.slot<b.slot end)
	if #R.swaps==count then R.notes[#R.notes+1]="Không có ô đang hoạt động phù hợp với item. Kiểm tra bộ vũ khí và loại đồ." end
end
local probes={
	"+80 to maximum Life","+80 to maximum Mana","+30 to maximum Energy Shield","20% increased maximum Energy Shield",
	"20% increased Armour","20% increased Evasion Rating","10% increased Movement Speed",
	"+30% to Fire Resistance","+30% to Lightning Resistance","+30% to Cold Resistance","+20% to Chaos Resistance",
	"15% increased Cast Speed","15% increased Attack Speed","30% increased Critical Hit Chance","20% increased Critical Damage Bonus",
	"25% increased Spell Damage","25% increased Elemental Damage with Attacks","25% increased Physical Damage","25% increased Fire Damage",
	"25% increased Cold Damage","25% increased Lightning Damage","25% increased Chaos Damage","25% increased Damage over Time",
	"Adds 5 to 15 Physical Damage to Attacks","Adds 5 to 15 Fire Damage to Attacks","Adds 5 to 15 Cold Damage to Attacks","Adds 1 to 19 Lightning Damage to Attacks",
	"+1 to Level of all Spell Skills","+1 to Level of all Melee Skills","+1 to Level of all Projectile Skills","25% increased Mana Regeneration Rate",
	"Minions deal 25% increased Damage","+1 to Level of all Minion Skills","20% increased Magnitude of Damaging Ailments"
}
local function probe(R,b,calc,step)
	local slot="Ring 1"
	local equipped=b.itemsTab.items[b.itemsTab.slots[slot].selItemId]
	local text=equipped and equipped.raw or "Rarity: RARE\nManMan Probe\nGold Ring\nImplicits: 0"
	local function test(line)
		local it=new("Item"):Item(text)
		if line then
			table.insert(it.explicitModLines,{line=line,custom=true})
			it:BuildAndParseRaw()
			local last=it.explicitModLines[#it.explicitModLines]
			if not last or last.extra or not last.modList or #last.modList==0 then return end
		end
		return summary(calc({repSlotName=slot,repItem=it},false),R.minion)
	end
	R.probeBase=test()
	for i,line in ipairs(probes) do
		step("Thu mod "..i.."/"..#probes)
		local ok,a=pcall(test,line)
		if ok and a then R.probes[#R.probes+1]={name=line,out=a} else R.skipped=R.skipped+1 end
	end
end
local function nodes(R,b,env,calc,step)
	local targets={}
	for id,n in pairs(b.spec.nodes) do
		if not n.alloc and n.path and #n.path>=1 and #n.path<=(R.deep and 10 or 3) and not n.ascendancyName and n.modKey~="" and not (env.grantedPassives or {})[id]
			and (n.type=="Normal" or n.type=="Notable" or n.type=="Keystone") and (not n.pathRoot or (n.pathRoot.allocMode or 0)==0) then
			local valid=true
			for _,z in ipairs(n.path) do
				if z.alloc or z.ascendancyName or z.type=="Mastery" or (z.allocMode or 0)~=0 then valid=false end
			end
			if valid then targets[#targets+1]=n end
		end
	end
	table.sort(targets,function(a,b)
		if #a.path~=#b.path then return #a.path<#b.path end
		if a.type~=b.type then return a.type>b.type end
		return a.id<b.id
	end)
	R.available=#targets
	if R.deep then
  local buckets={}
  for _,n in ipairs(targets) do local j=#n.path buckets[j]=buckets[j] or {} table.insert(buckets[j],n) end
  targets={}
  for i=1,360 do for j=1,10 do if buckets[j] and buckets[j][i] then table.insert(targets,buckets[j][i]) end end end
 end
 local cap=math.min(#targets,R.deep and 360 or 180)
	for i=1,cap do
		local n=targets[i]
		step("Tinh duong di "..i.."/"..cap)
		local path,set={},{}
		for j=#n.path,1,-1 do
			local z=n.path[j]
			path[#path+1]=clean(z.dn).." #"..z.id
			set[z]=true
		end
		local ok,o=pcall(calc,{addNodes=set},false)
		if ok and o then
			R.nodes[#R.nodes+1]={name=clean(n.dn),id=n.id,cost=#path,path=path,mods=list(n.sd or n.stats or n.desc),out=summary(o,R.minion)}
		else R.skipped=R.skipped+1 end
	end
end
local function clone(t)
 local c={}
 for k,v in pairs(t or {}) do c[k]=v end
 return c
end
local function compareSet(R,b,env,entries,step)
 if #entries<2 then return end
 local proxy=setmetatable({},{__index=b})
 local tab=b.itemsTab
 local copy=setmetatable({build=proxy,items=clone(tab.items),slots=clone(tab.slots),orderedSlots=clone(tab.orderedSlots)},{__index=tab})
 proxy.itemsTab=copy
 local chosen,labels={},{}
 for i,row in ipairs(entries) do
  local slot=tab.slots[row.slot]
  assert(slot and not chosen[row.slot] and not slot.nodeId and not slot.inactive and not slot.parentSlot and (not slot.weaponSet or slot.weaponSet==env.weaponSet) and tab:IsItemValidForSlot(row.item,row.slot),"Ô không phù hợp hoặc bị trùng")
  local id=-5000-i
  local newSlot=setmetatable({selItemId=id},{__index=slot})
  copy.slots[row.slot]=newSlot
  for j,s in pairs(copy.orderedSlots) do if s==slot then copy.orderedSlots[j]=newSlot end end
  row.item.id=id
  copy.items[id]=row.item
  chosen[row.slot]=true
  table.insert(labels,row.slot.." = "..clean(row.item.name))
 end
 step("Thu ca bo")
 local _,out=b.calcsTab.calcs.getMiscCalculator(proxy)
 R.setTest={name=table.concat(labels," · "),out=summary(out,R.minion)}
end

local function alternatives(R,b,env,calc,step)
 local main=env.player.mainSkill
 local function trial(kind,label,ov)
  step("Thu "..kind.." "..(#R.tests+1))
  local ok,out=pcall(calc,ov,false)
  if ok and out then
   local r={kind=kind,name=clean(label),out=summary(out,R.minion)}
   table.insert(R.tests,r)
   return r
  end
  R.skipped=R.skipped+1
 end
 for _,k in ipairs({"None","Boss","Pinnacle"}) do
  step("Muc tieu "..k)
  local ok,result=pcall(function()
   local proxy=setmetatable({},{__index=b})
   local src=b.configTab
   local cfg=setmetatable({build=proxy,configSets={},varControls={}},{__index=src})
   proxy.configTab=cfg
   local set=clone(src.configSets[src.activeConfigSetId])
   cfg.configSets[src.activeConfigSetId]=set
   set.input=clone(set.input)
   set.placeholder=clone(set.placeholder)
   cfg.input,cfg.placeholder=set.input,set.placeholder
   set.input.enemyIsBoss=k
   for key,control in pairs(src.varControls) do
    local name=key
    cfg.varControls[key]=setmetatable({SetPlaceholder=function(_,v) set.placeholder[name]=tonumber(v) end},{__index=control})
   end
   cfg:BuildModList()
   local _,base=b.calcsTab.calcs.getMiscCalculator(proxy)
   return summary(base,R.minion)
  end)
  if ok then table.insert(R.contexts,{name=k,out=result}) else table.insert(R.notes,"Mục tiêu "..k.." · "..clean(result):sub(1,120)) end
 end
 local keys={}
 for id,n in pairs(b.spec.allocNodes or {}) do
  if not n.ascendancyName and (n.allocMode or 0)==0 and (n.type=="Normal" or n.type=="Keystone" or n.type=="Notable") then table.insert(keys,id) end
 end
 table.sort(keys)
 for _,id in ipairs(keys) do
  local n=b.spec.allocNodes[id]
  trial("node",n.dn.." #"..id,{removeNodes={[n]=true}})
 end
 for _,it in ipairs(R.items) do
  local slot=b.itemsTab.slots[it.slot]
  if slot and (slot.nodeId or slot.weaponSet) then
   trial(slot.nodeId and "jewel" or "weapon",it.name.." · "..it.slot,{repSlotName=it.slot})
  end
 end
 local group=main.socketGroup
 if not group or not group.gemList or group.source then return end
 local list=group.gemList
 local used,replace={},nil
 local function gemTest(index,gem,label,kind)
  step("Gem "..(#R.tests+1))
  local prev=list[index]
  list[index]=gem
  local ok,out=pcall(calc,{},false)
  list[index]=prev
  if ok and out then
   table.insert(R.tests,{kind=kind,name=clean(label),out=summary(out,R.minion)})
  else R.skipped=R.skipped+1 end
 end
 for i,g in ipairs(list) do
  local data=g.gemData
  if g.enabled and data and data.grantedEffect then
   used[data.name]=true
   if data.grantedEffect.support then
    replace=replace or i
    local copy=clone(g)
    copy.enabled=false
    gemTest(i,copy,data.name,"support")
   elseif main.activeEffect.srcInstance==g then
    for _,key in ipairs({"level","quality"}) do
     local copy=clone(g)
     copy[key]=(copy[key] or 0)+(key=="level" and 1 or 5)
     if (key=="level" and copy[key]<=(data.naturalMaxLevel or 20)) or (key=="quality" and copy[key]<=20) then
      gemTest(i,copy,data.name.." · "..key.." "..copy[key],"gem")
     end
    end
   end
  end
 end
 local pool={}
 for id,data in pairs(b.data.gems or {}) do
  local ge=data.grantedEffect
  if ge and ge.support and not used[data.name] and not data.unreleased and not ge.fromItem then
   local ok,allowed=pcall(calcLib.canGrantedEffectSupportActiveSkill,ge,main)
   if ok and allowed then table.insert(pool,data) end
  end
 end
 table.sort(pool,function(x,y)return x.name<y.name end)
 R.gemCount=#pool
 R.replace=replace and clean(list[replace].gemData.name) or ""
 for i=1,#pool do
  local g=pool[i]
  local test={enabled=true,enableGlobal1=true,enableGlobal2=true,level=g.naturalMaxLevel or 1,quality=0,count=1,gemId=g.id,nameSpec=g.name,skillId=g.grantedEffectId,gemData=g}
  gemTest(replace or #list+1,test,g.name,"candidate")
 end
end
local function plan(R,b,calc,step)
 local k=R.average and "AverageDamage" or "CombinedDPS"
 local function gain(out,base,key)
  local x,y=out[key],base[key]
  if type(x)=="number" and type(y)=="number" and y>0 then return x/y-1 end
  return 0
 end
 for _,budget in ipairs({5,10,20}) do
  for _,w in ipairs({0,0.5,1}) do
   local candidates={}
   for _,x in ipairs(R.nodes) do
    local score=(gain(x.out,R.base,k)*w+gain(x.out,R.base,"TotalEHP")*(1-w))/x.cost
    if score>0 then table.insert(candidates,{x=x,score=score}) end
   end
   table.sort(candidates,function(x,y)return x.score>y.score end)
   local set,names,prev={}, {},R.base
   for i=1,math.min(50,#candidates) do
    local n=b.spec.nodes[candidates[i].x.id]
    local add,trial={},clone(set)
    for j=#n.path,1,-1 do
     local z=n.path[j]
     if not trial[z] then trial[z]=true table.insert(add,clean(z.dn).." #"..z.id) end
    end
    if #add>0 and #names+#add<=budget then
     step("Ke hoach "..budget.." diem")
     local ok,out=pcall(calc,{addNodes=trial},false)
     if ok and out then
      local a=summary(out,R.minion)
      if gain(a,prev,k)*w+gain(a,prev,"TotalEHP")*(1-w)>0 then
       prev,set=a,trial
       for _,label in ipairs(add) do table.insert(names,label) end
      end
     end
    end
    if #names>=budget then break end
   end
   if #names>0 then table.insert(R.plans,{budget=budget,w=w,path=names,out=prev}) end
  end
 end
end

function M.snapshot(b,raw,target,step,deep)
	step=step or function() end
	local ct=b.calcsTab
	local env=assert(ct.mainEnv,"Missing mainEnv")
	local p=env.player
	local actor=(env.minion and env.minion.mainSkill and env.minion.output and env.minion.output.CombinedDPS) and env.minion or p
	local s=actor.mainSkill
	local R={schema=3,deep=deep or false,tests={},plans={},contexts={},candidates={},version=clean(launch.versionNumber),build=clean(b.buildName or b.name),level=p.level,weapon=env.weaponSet,at=os.date("%d/%m/%Y %H:%M"),
		name=clean(s.activeEffect.grantedEffect.name),minion=actor~=p,average=s.skillData and s.skillData.showAverage or false,main=env.mainSocketGroup,
		player=scalars(p.output),o=scalars(actor.output),config=scalars(b.configTab.input,"enemyIsBoss enemyLevel enemyPhysicalDamage enemyDamageType enemyIsShocked enemyIsFrozen enemyIsIgnited enemyIsChilled enemyIsMoving enemyFireResist enemyColdResist enemyLightningResist enemyChaosResist"),
		mods={},passes={},items={},groups={},full={},active={},nodes={},probes={},swaps={},notes={},breakdown={},skipped=0,requested=raw~=nil or target~=nil}
	local function section(label,fn,...)
		local ok,err=pcall(fn,...)
		if not ok then
			R.notes[#R.notes+1]=label.." · "..tostring(err):sub(1,240)
		end
	end
	capture(R,b,env,true)
	section("Kỹ năng",skills,R,b,env)
	section("Quét các kỹ năng",scanAll,R,b,env,step)
	section("Kịch bản tính toàn bộ",scenario,R,b,step)
	section("Trang bị",function()
		for slot,it in pairs(p.itemList or {}) do
			local info=itemInfo(it,slot)
			R.items[#R.items+1]=info
			if it.armourData and it.GetArmourDataValue then
				for _,k in ipairs({"Armour","Evasion","EnergyShield","Ward"}) do
					local val=it:GetArmourDataValue(k,p.level)
					if val and val>0 then R.mods[#R.mods+1]={group="def",scope=slot,key=k,kind="LOCAL",value=val,src=info.name,category="item"} end
				end
			end
		end
		table.sort(R.items,function(a,b) return a.slot<b.slot end)
	end)
	local calc,base
	section("Bộ tính PoB",function()
		calc,base=ct:GetMiscCalculator()
		assert(type(calc)=="function" and base,"GetMiscCalculator không khả dụng")
		R.base=summary(base,R.minion)
	end)
	if calc and R.base then
		if R.requested then section("Thử đồ",function()
			if raw then raw=raw:gsub("\r\n","\n") end
			if target then compare(R,b,env,target,calc,step)
   else
    local n=0
    local entries={}
    for block in (raw.."\n===\n"):gmatch("(.-)\n===\n") do
     n=n+1
     if n>10 then table.insert(R.notes,"Tối đa 10 món mỗi lượt.") break end
     section("Món "..n,function()
      block=block:match("^%s*(.-)%s*$")
      local slot=block:match("^@([^\n]+)\n")
      if slot then block=block:sub(#slot+3) end
      local candidate=new("Item"):Item(block)
      compare(R,b,env,candidate,calc,step)
      if slot then table.insert(entries,{slot=slot,item=candidate}) end
     end)
    end
    if #entries==n then section("Bộ đồ",compareSet,R,b,env,entries,step) end
   end
		end) end
		section("Kỹ năng phụ",function()
			for i,g in ipairs(R.groups) do
				if g.enabled and not g.main and g.count then
					step("Thu ky nang "..i)
					-- No yielding while the calculator sees the temporary socket group.
					local groups=b.skillsTab.socketGroupList
					local original=groups[i]
					local clone={}
					for k,v in pairs(original) do clone[k]=v end
					clone.enabled=false
					groups[i]=clone
					local success,off=pcall(calc,{},false)
					groups[i]=original
					if success and off then g.without=summary(off,R.minion) end
				end
			end
		end)
		section("Ảnh hưởng trang bị",function()
			for _,it in ipairs(R.items) do
				local slot=b.itemsTab.slots[it.slot]
				if slot and not slot.weaponSet and not slot.nodeId and not slot.inactive and not slot.parentSlot and not it.slot:match("Flask") and not it.slot:match("Charm") then
					step("Do anh huong "..it.slot)
					local ok,o=pcall(calc,{repSlotName=it.slot},false)
					if ok and o then it.without=summary(o,R.minion) end
				end
			end
		end)
		section("Thử mod",probe,R,b,calc,step)
		section("Đường đi",nodes,R,b,env,calc,step)
  if R.deep then
   section("Thử nâng cao",alternatives,R,b,env,calc,step)
   section("Lộ trình",plan,R,b,calc,step)
  end
	end
	return R
end
function M.write(R,path,template)
	local f=assert(io.open(template,"rb"))
	local html=f:read("*a")
	f:close()
	local data=require("dkjson").encode(R):gsub("<","\\u003c"):gsub(">","\\u003e"):gsub("&","\\u0026")
	local page,count=html:gsub("@@REPORT@@",function() return data end)
	assert(count==1,"Invalid report template")
	local out=assert(io.open(path,"wb"))
	assert(out:write(page))
	assert(out:close())
end
return M
