-- Run in a clean development checkout's src/ directory with ManManVN.lua
-- and ManManVN/ installed, LuaJIT, lua-utf8 and PoB runtime/lua on LUA_PATH.
local real=dofile
local function script(path)
	local file=assert(io.open(path,"rb"))
	local code=file:read("*a"):gsub("^#@[^\n]*","")
	file:close()
	return assert(loadstring(code,"@"..path))()
end
function dofile(file)
	if file=="Launch.lua" then return script("ManManVN.lua") end
	return real(file)
end
script("HeadlessWrapper.lua")
dofile=real
if os.getenv("MM_NO_LABELS")=="yes" then
	local open=io.open
	io.open=function(file,...)
		if file:match("^ManManVN/f7%-.+%.png$") then return nil end
		return open(file,...)
	end
end
launch.main.disableDevAutoSave=true -- HeadlessWrapper uses an empty script path.
local m=dofile("ManManVN/engine.lua")
local ring=[[Rarity: RARE
Test Ring
Gold Ring
Implicits: 0
+110 to maximum Life
+32% to Fire Resistance
30% increased Fire Damage]]
local function test(skill,gear,side)
	newBuild()
	build.skillsTab:PasteSocketGroup(skill.." 15/0  1\n")
	if gear then
		build.itemsTab:CreateDisplayItemFromRaw(gear)
		build.itemsTab:AddDisplayItem()
	end
	if side then build.skillsTab:PasteSocketGroup(side.." 15/0  1\n") end
	runCallback("OnFrame")
	local before=build:SaveDB("code")
	local report=m.snapshot(build,ring)
	local after=build:SaveDB("code")
	if gear==ring then assert(report.items[1].without.Life<report.base.Life) end
	print("TEST",skill,report.name,report.o.CombinedDPS,report.minion,#report.nodes,#report.probes,#report.passes,#report.swaps,report.skipped,table.concat(report.notes," | "),before==after)
	assert(before==after,"build XML changed")
	assert(#report.notes==0)
	assert(#report.swaps==2 and report.swaps[2].out.Life>report.base.Life)
	assert(#report.nodes>0 and #report.probes>10)
	for _,n in ipairs(report.nodes) do assert(n.cost>=1 and n.cost<=3 and #n.path==n.cost) end
	return report
end
-- All-skill regression cases. Keep the live group choices and saved XML intact.
local function across()
	newBuild()
	build.characterLevel=90
	build.characterLevelAutoMode=false
	local function add(t) build.skillsTab:PasteSocketGroup(t.."\n") end
	add("Fireball 18/0  1\nFire Exposure 1/0  1")
	add("Flame Wall 15/0  1")
	add("Spark 15/0  1\nFrostbolt 15/0  1")
	add("Skeletal Sniper 15/0  1")
	add("Elemental Weakness 15/0  1")
	add("Arc 15/0  1")
	local groups=build.skillsTab.socketGroupList
	groups[1].includeInFullDPS=true
	groups[6].enabled=false
	local spec=build.spec
	local node=assert(spec.nodes[56651])
	spec:AllocNode(node)
	local socket=assert(spec.nodes[60735])
	spec:AllocNode(socket)
	local jewel=new("Item"):Item([[Rarity: RARE
Solar Shard
Sapphire
Implicits: 0
12% increased Spell Damage
10% increased Area of Effect]])
	build.itemsTab:AddItem(jewel,true)
	spec.jewels[socket.id]=jewel.id
	build.itemsTab.sockets[socket.id]:SetSelItemId(jewel.id)
	build.itemsTab:CreateDisplayItemFromRaw(ring)
	build.itemsTab:AddDisplayItem()
	build.buildFlag=true
	runCallback("OnFrame")
	local xml=build:SaveDB("code")
	local r=m.snapshot(build,"@Ring 1\n"..ring.."\n===\n@Ring 2\n"..ring,nil,nil,true)
 assert(#r.candidates==2 and #r.swaps==4 and r.setTest and r.setTest.out.Life>r.base.Life)
 assert(#r.swaps[1].skills>=6 and #r.plans>0 and #r.tests>0 and #r.contexts==3)
 print("DEEP",#r.plans,#r.tests,#r.contexts,#r.swaps,r.setTest.out.Life)
 assert(build:SaveDB("code")==xml,"multiskill XML changed")
	assert(#r.notes==0,table.concat(r.notes," / "))
	local byName={}
	for _,row in ipairs(r.active) do
		if row.enabled then byName[row.name]=row.main and r or row.detail end
	end
	assert(byName.Spark.o.ShockChanceOnHit>0 and byName.Frostbolt.o.FreezeBuildupAvg>0)
	assert(byName["Flame Wall"].o.TotalDotDPS>0)
	assert(byName["Elemental Weakness"].o.AreaOfEffectRadiusMetres>0)
	assert(byName["Skeletal Sniper Minion"].minion)
	assert(not byName.Arc and not r.groups[6].enabled)
	assert(r.groups[3].count==2 and r.scenario.TotalDotDPS>r.player.FullDotDPS)
	assert(#r.active>=6)
	local match={}
	for _,mod in ipairs(byName.Fireball.mods) do
		if mod.group=="hit" then
			if mod.category=="node" and mod.src:find("#56651") then match.node=true end
			if mod.category=="jewel" and mod.src:find("Solar Shard") and mod.src:find("#60735") and mod.line=="12% increased Spell Damage" then match.jewel=true end
			if mod.category=="item" and mod.src:find("Test Ring") and mod.src:find("Ring 1") and mod.value==30 then match.item=true end
		end
	end
	assert(match.node and match.item and match.jewel,"Missing trace")
	local function compareWithSidebar(index,sub,key)
		build.mainSocketGroup=index
		groups[index].mainActiveSkill=sub
		build.buildFlag=true
		runCallback("OnFrame")
		local main=build.calcsTab.mainOutput
		local d=byName[key]
		if d.minion then main=main.Minion end
		for _,stat in ipairs({"CombinedDPS","TotalDotDPS","IgniteDPS","ShockChanceOnHit","FreezeBuildupAvg","AreaOfEffectRadiusMetres"}) do
			local a,b=main[stat],d.o[stat]
			assert(a==b or (a and b and math.abs(a-b)<1e-6),key.." / "..stat.." : "..tostring(a).." v "..tostring(b))
		end
	end
	compareWithSidebar(3,1,"Spark")
	compareWithSidebar(3,2,"Frostbolt")
	compareWithSidebar(2,1,"Flame Wall")
	compareWithSidebar(5,1,"Elemental Weakness")
	compareWithSidebar(4,1,"Skeletal Sniper Minion")
	print("MULTI",#r.active,r.scenario.TotalDotDPS,r.player.FullDotDPS)
	newBuild()
	for i=1,24 do add("Fireball 1/0  1") end
	add("Spark 1/0  1")
	runCallback("OnFrame")
	local many=m.snapshot(build)
	assert(many.groups[25] and many.groups[25].count==1 and many.groups[25].out and many.groups[25].out.CombinedDPS>0)
	print("EXTENDED",#many.active,many.groups[25].name)
end
across()

local fire=test("Fireball",ring,"Elemental Weakness")
assert(fire.o.IgniteDPS>0 and fire.groups[2].without.CombinedDPS<fire.base.CombinedDPS)
local found=false
for _,v in ipairs(fire.mods) do if v.key=="FireDamage" and v.value==30 and v.src:find("Test Ring") then found=true end end
assert(found and #fire.passes[1].damage>0)
local cold=test("Frostbolt")
print("FREEZE",cold.o.FreezeBuildupAvg,cold.poise)
assert(cold.o.FreezeBuildupAvg>0 and cold.poise>0)
local lightning=test("Spark")
assert(lightning.o.ShockChanceOnHit>0)
local pet=test("Skeletal Sniper")
assert(pet.minion)
local atk=test("Lightning Arrow",[[Rarity: RARE
Test Bow
Heavy Bow
Implicits: 0
Adds 5 to 10 Physical Damage]])
print("BOW",atk.passes[1].name,atk.passes[1].baseCrit,#atk.passes[1].damage)
assert(atk.passes[1].name=="Tay chính")
assert(#launch.main.popups==0,"Unexpected PoB dialog")
runCallback("OnKeyDown","F7")
runCallback("OnFrame")
assert(launch.main.popups[1] and launch.main.popups[1].manman,"F7 popup failed")
launch.main.popups[1].controls.close:Click()
print("HOTKEY","F7")
-- Exercise both layouts and capture exactly what is sent to SimpleGraphic.
local realScreen,realDraw,realImage,realWidth=GetVirtualScreenSize,DrawString,DrawImage,DrawStringWidth
local expectedImages=os.getenv("MM_NO_LABELS")~="yes"
local function layout(w,h)
	GetVirtualScreenSize=function() return w,h end
	runCallback("OnFrame")
	runCallback("OnKeyDown","F7")
	local popup=assert(launch.main.popups[1])
	assert(popup.manman)
	local seen=0
	DrawStringWidth=function(size,font,text)
		return #text:gsub("%^x%x%x%x%x%x%x",""):gsub("%^%d","")*size*.54
	end
	DrawString=function(x,y,align,size,font,text)
		assert(not text:find("[^ -~]") and not text:find("[U+",1,true),text)
	end
	DrawImage=function(handle,x,y,iw,ih)
		if handle then seen=seen+1 end
	end
	popup:Draw(launch.main.viewPort)
	DrawString,DrawImage,DrawStringWidth=realDraw,realImage,realWidth
	assert(seen==(expectedImages and 5 or 0),"Missing label image(s): "..seen)
	local px,py=popup:GetPos()
	local pw,ph=popup:GetSize()
	local rects={}
	for _,key in ipairs({"F8","F9","F10","close"}) do
		local c=popup.controls[key]
		local x,y=c:GetPos()
		local cw,ch=c:GetSize()
		assert(x>=px and x+cw<=px+pw and y>=py and y+ch<=py+ph)
		assert((c.image~=nil)==expectedImages)
		if not expectedImages then assert(c.label~="") end
		for _,r in ipairs(rects) do
			assert(x>=r[1]+r[3] or y>=r[2]+r[4] or x+cw<=r[1] or y+ch<=r[2],"overlap")
		end
		table.insert(rects,{x,y,cw,ch})
	end
	popup.controls.close:Click()
	GetVirtualScreenSize=realScreen
	print("LAYOUT",w,h,seen)
end
layout(831,514)
layout(480,400)
layout(1920,1080)

local path=os.tmpname()
os.remove(path)
local dest=path.."-ManMan-PoB2.html"
launch.main.userPath=path.."-"
local opened
function Paste() return ring end
function OpenURL(x) opened=x end
local cancelXML=build:SaveDB("code")
runCallback("OnKeyDown","F6")
runCallback("OnFrame")
runCallback("OnKeyDown","ESCAPE")
runCallback("OnFrame")
assert(not opened and cancelXML==build:SaveDB("code"))
print("PASS cancel")
for _,mode in ipairs({"HOTKEY","BUTTON"}) do
for _,key in ipairs(mode=="HOTKEY" and {"F6","F8","F9","F10"} or {"F8","F9","F10"}) do
	if key=="F10" then build.itemsTab:CreateDisplayItemFromRaw(ring) end
	opened=nil
	if mode=="HOTKEY" then runCallback("OnKeyDown",key)
	else
		runCallback("OnKeyDown","F7")
		launch.main.popups[1].controls[key]:Click()
	end
	for _=1,2200 do runCallback("OnFrame") if opened then break end end
	assert(opened==dest,key.." failed")
	local file=assert(io.open(dest,"rb"))
	local page=file:read("*a")
	file:close()
	assert(page:find("MANMAN") and not page:find("@@REPORT@@"))
	local payload=require("dkjson").decode(page:match('id="data">(.-)</script>'))
	assert(payload.requested==(key=="F9" or key=="F10") and payload.deep==(key=="F6"))
	print(mode,key,#page,#payload.swaps)
	os.remove(dest)
end
end
print("ALL PASS")
