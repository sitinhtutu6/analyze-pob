#@ SimpleGraphic
-- Keep the original entry point, including PoB's update and save logic.
local f = assert(io.open("Launch.lua", "rb"))
local source = f:read("*a")
f:close()
source = source:gsub("^\239\187\191", ""):gsub("^#@[^\n]*", "")
assert(loadstring(source, "@Launch.lua"))()
local host = launch
if not (host and host.OnKeyDown and host.OnFrame) then
	ConPrintf("ManMan VN: unsupported launcher")
	return
end
local keyDown, frame = host.OnKeyDown, host.OnFrame
local job, status, untilTime, hinted
local function toast(msg)
	status, untilTime = msg, GetTime() + 6000
end
local function fail(reason)
	ConPrintf("ManMan VN: %s", tostring(reason))
	toast("Loi phan tich. Xem console PoB hoac thu lai bang F8.")
	job = nil
end
local function start(self, key)
	local app = self.main
	local build = app and app.mode == "BUILD" and app.modes.BUILD
	if not (build and build.calcsTab and build.calcsTab.mainEnv) then
		return toast("Mo mot build truoc khi phan tich.")
	end
	local calc = build.calcsTab.mainEnv
	local raw = key == "F9" and Paste() or nil
	local target = key == "F10" and build.itemsTab.displayItem or nil
	if key == "F9" and (type(raw) ~= "string" or #raw > 65536 or not raw:find("Rarity:")) then
		return toast("Copy item tieng Anh co dong Rarity, sau do bam F9.")
	elseif key == "F10" and not target then
		return toast("Chon item trong khung xem truoc cua Items, sau do bam F10.")
	end
	job = {build=build, env=calc, label="Dang doc build..."}
	job.thread = coroutine.create(function()
		local engine = dofile("ManManVN/engine.lua")
		local report = engine.snapshot(build, raw, target, function(msg)
			job.label = msg
			coroutine.yield()
		end,key=="F6")
		local path = (app.userPath or (GetScriptPath().."/")) .. "ManMan-PoB2.html"
		engine.write(report, path, "ManManVN/report.html")
		toast("Da tao ManMan-PoB2.html trong thu muc du lieu PoB.")
		if OpenURL then OpenURL(path) end
	end)
end
-- SimpleGraphic's VAR atlas can print [U+....] for Vietnamese code points.
-- Render the static labels with PoB's image support. Never pass non-ASCII
-- text to the native font, even when a label asset is unavailable.
local function nativeText(s)
	return (tostring(s or ""):gsub("%^x%x%x%x%x%x%x",""):gsub("%^%d",""):gsub("[^ -~]+","?"))
end
local function fit(s,height,limit)
	s=nativeText(s)
	if DrawStringWidth(height,"VAR",s)<=limit then return s end
	while #s>0 and DrawStringWidth(height,"VAR",s.."...")>limit do s=s:sub(1,-2) end
	return s.."..."
end
local labelCache={}
local function labelImage(id)
	if labelCache[id] then return labelCache[id] end
	local path="ManManVN/f7-"..id..".png"
	local file=io.open(path,"rb")
	if not file then return end
	file:close()
	local ok,img=pcall(function()
		local h=NewImageHandle()
		h:Load(path,"CLAMP")
		if h:IsValid() then return h end
	end)
	if ok and img then labelCache[id]=img return img end
end
local function menu(self)
	local app=self.main
	local b=app and app.mode=="BUILD" and app.modes.BUILD
	local env=b and b.calcsTab and b.calcsTab.mainEnv
	if not env then toast("Mo build truoc khi bam F7.") return end
	if not app.OpenPopup or not app.popups then toast("F8  Phan tich     F9  So item     F10  Xem truoc") return end
	if #app.popups>0 then return end
	local p=env.player.output
	local o=p.Minion and p.Minion.CombinedDPS and p.Minion or p
	local function value(n)
		if type(n)~="number" then return "-" end
		if n>=1e6 then return string.format("%.2fM",n/1e6) end
		if n>=1e4 then return string.format("%.1fk",n/1e3) end
		return string.format("%.2f",n)
	end
	local sw,sh=GetVirtualScreenSize()
	local narrow=sw<624
	local width=math.min(600,sw-18)
	local controls={}
	local function label(y,text,colour)
		local c=new("LabelControl"):LabelControl(nil,{0,y,0,16},colour..fit(text,16,width-26))
		table.insert(controls,c)
		return c
	end
	local skill=env.player.mainSkill.activeEffect.grantedEffect.name
	label(29,(o==p and "Skill" or "Minion").."   /   "..skill,"^x60E7C6")
	label(59,"Combined  "..value(o.CombinedDPS).."     DoT  "..value(o.TotalDotDPS).."     Crit  "..value(o.CritChance).."%","^xFFCA89")
	label(84,"EHP  "..value(p.TotalEHP).."     HP  "..value(p.Life).."     ES  "..value(p.EnergyShield).."     Mana  "..value(p.Mana),"^x93C8FF")
	local hint=label(122,"Mo bao cao trong trinh duyet","^7")
	local img=labelImage("hint")
	if img and width>=390 then
		hint.width=380
		hint.Draw=function(c)
			local x,y=c:GetPos()
			SetDrawColor(1,1,1,1)
			DrawImage(img,x,y-5,380,26)
		end
	end
	local function action(key,id,index,short)
		local close=key=="close"
		local w=close and 116 or 182
		local x=(close or narrow) and 0 or index*192
		local y=close and (narrow and 298 or 216) or 158+(narrow and (index+1)*43 or 0)
		local image=labelImage(id)
		local h=image and (close and 30 or 36) or 22
		local c=new("ButtonControl"):ButtonControl(nil,{x,y,w,h},image and "" or fit(short,h-4,w-16),function()
			app:ClosePopup()
			if close then return end
			local ok,err=pcall(start,self,key)
			if not ok then fail(err) end
		end)
		c.image=image
		controls[key]=c
	end
	action("F8","build",-1,"F8  Phan tich")
	action("F9","copy",0,"F9  So item copy")
	action("F10","view",1,"F10  Xem truoc")
	action("close","close",0,"Dong")
	local popup=app:OpenPopup(width,narrow and 344 or 264,"ManMan VN 2.0.0    /    PoB2",controls,"F8",nil,"close")
	popup.manman=true
end
function host:OnKeyDown(key, ...)
	if key=="F7" and not self.promptMsg and not job then
		local ok,err=pcall(menu,self)
		if not ok then fail(err) end
		return
	end
	if job and key == "ESCAPE" then job = nil toast("Da huy.") return end
	if not self.promptMsg and (key == "F6" or key == "F8" or key == "F9" or key == "F10") then
		if not job then
			local app=self.main
			if app and app.popups and app.popups[1] and app.popups[1].manman then app:ClosePopup() end
			local ok, err = pcall(start,self,key)
			if not ok then fail(err) end
		end
		return
	end
	return keyDown(self, key, ...)
end
local function tick(self)
	if not hinted and self.main and self.main.mode == "BUILD" then
		hinted = true
		toast("F6  Chuyen sau    /    F7  Menu    /    F8  Phan tich    /    F9  So item    /    F10  Xem truoc")
	end
	if job then
		if self.main.mode ~= "BUILD" or self.main.modes.BUILD ~= job.build or not job.build.calcsTab or job.build.calcsTab.mainEnv ~= job.env or job.build.buildFlag then
			job = nil
			toast("Build da thay doi. Bam lai phim phan tich.")
		else
			local t = GetTime()
			for _=1,4 do
				local ok, err = coroutine.resume(job.thread)
				if not ok then fail(err) break end
				if coroutine.status(job.thread) == "dead" then job = nil break end
				if GetTime()-t >= 14 then break end
			end
		end
	end
	local label = job and job.label.."   [Esc]" or (status and GetTime()<untilTime and status)
	if label and not self.promptMsg then
		local w, h = GetVirtualScreenSize()
		label=fit(label,15,w-158)
		local width = math.min(w,DrawStringWidth(15,"VAR",label)+158)
		SetDrawLayer(999)
		SetViewport()
		SetDrawColor(0.03,0.08,0.12,0.96)
		DrawImage(nil,(w-width)/2,h-66,width,36)
		SetDrawColor(0.39,0.95,0.81)
		DrawString(0,h-56,"CENTER",15,"VAR","MANMAN  /  VN      "..label)
		SetDrawColor(1,1,1)
	end
end
function host:OnFrame(...)
	frame(self,...)
	local ok, err = pcall(tick,self)
	if not ok then fail(err) status = nil end
end
