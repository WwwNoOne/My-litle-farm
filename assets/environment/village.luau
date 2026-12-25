-- Montaje estático. Conservar colisiones, IDs, señales, luces y prompts de juego.
assert(game.PlaceId == 100504777900720 and not game:GetService("RunService"):IsRunning())
local store = game.ServerStorage
local kit = store.AldeaArte
local town = workspace.Pueblo_Central
local farm = workspace.Parcela_Capa2_Estructuras
local hist = game:GetService("ChangeHistoryService")
local V, cf = Vector3.new, CFrame.new
local function yaw(a)
	return CFrame.Angles(0, math.rad(a), 0)
end
local archive = store:FindFirstChild("AldeaOriginales") or Instance.new("Folder")
local auth = "MLF_Aldea1"
assert(not archive.Parent or archive:GetAttribute("Autor") == auth)
archive.Name = "AldeaOriginales"
archive:SetAttribute("Autor", auth)
archive.Parent = store
local count = 0
local function start(m)
	local existing = m:FindFirstChild("ArteAldea")
	if existing then
		assert(existing:GetAttribute("Autor") == auth)
		existing:Destroy()
	end
	if not archive:FindFirstChild(m.Name) then
		m:Clone().Parent = archive
	end
	local f = Instance.new("Folder")
	f.Name = "ArteAldea"
	f:SetAttribute("Autor", auth)
	f.Parent = m
	return f
end
local function hide(p)
	p.Transparency = 1
	p.CastShadow = false
end
local function cover(m)
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "TapHitbox" then
			hide(p)
		end
	end
end
local function place(f, key, frame, size)
	local p = kit[key]:Clone()
	p.Size = size or p.Size
	p.CFrame = frame * kit[key].CFrame.Rotation -- giro corregido en aldea.luau
	p.Parent = f
	count += 1
	return p
end
local function ground(f, key, base, w, h, d)
	local s = kit[key].Size
	return place(f, key, base * cf(0, (h or s.Y) * 0.5 - 0.035, 0), V(w or s.X, h or s.Y, d or s.Z))
end
local styles = {
	Mercado = { "Teja", "Red", "Mercancia" },
	Vivero = { "Cristal", "Teal", "Macetas" },
	Ferreteria = { "Bosque", "Blue", "Tablas" },
	Panaderia = { "Trigo", "Yellow" },
	Cafeteria = { "Ciruela", "Red", "Macetas" },
	Sastreria = { "Ciruela", "Blue" },
	Herreria = { "Pizarra", "Red", "Tablas" },
	TiendaAnimales = { "Trigo", "Teal" },
	Restaurante = { "Teja", "Red", "Macetas" },
	Carpinteria = { "Trigo", "Yellow", "Tablas" },
	Alcaldia = { "Bosque" },
	Iglesia = { "Pizarra" },
	Teatro = { "Ciruela", "Red" },
	CabanaMina = { "Pizarra", "Yellow", "Tablas" },
	CabanaPlaya = { "Bosque", "Blue", "Macetas" },
}
local homes = { "Teja", "Trigo", "Bosque", "Pizarra", "Ciruela" }
local function facade(m, body)
	local name, id = m.Name:match("^(%a+)_(%d+)$")
	local style = styles[name] or { homes[(tonumber(id) - 1) % 5 + 1] }
	local f = start(m)
	local w, h, d = body.Size.X, body.Size.Y, body.Size.Z
	local base = body.CFrame * cf(0, -h / 2, 0)
	if name:match("^Cabana") then
		base *= yaw(180)
	end
	cover(m)
	local height = math.min(28, h * 1.49)
	ground(f, style[1], base, w * 1.125, height, d * 1.19)
	local sign = body:FindFirstChildOfClass("BillboardGui")
	if sign then
		sign.StudsOffset = V(0, height - h / 2 + 3.4, 0)
		if name == "CasaPueblo" then
			sign.Enabled = false
		end
	end
	if style[2] then
		ground(f, "Toldo" .. style[2], base * cf(0, 7.53, -d * 0.5 - 2.37), w * 0.80, 2.54, 5.12)
	end
	if style[3] then
		-- Al lado contrario del comerciante y sin tapar la puerta.
		local active = name == "Mercado" or name == "Vivero" or name == "Ferreteria"
		local x = w * (if active then -0.3 else 0.26)
		ground(
			f,
			style[3],
			base * cf(x, 0, -d * 0.5 - 2.7),
			math.min(w * 0.42, kit[style[3]].Size.X)
		)
	end
	if name == "Alcaldia" or name == "Iglesia" then
		ground(f, "Reloj", base * cf(0, height * 0.61, -d * 0.18))
		if sign then
			sign.StudsOffset += V(0, 13, 0)
		end
	elseif name == "CasaPueblo" then
		ground(f, "MacetaExterior_1", base * cf(-w * 0.28, 0.06, -d * 0.5 - 1.84), 2.92, 3.62, 2.82)
	end
end
hist:SetWaypoint("Antes del pueblo y las estructuras")
for _, group in { town.Tiendas, town.EdificiosSociales, farm.Edificios } do
	for _, m in group:GetChildren() do
		local body = m:FindFirstChild("BuildingBody") or m:FindFirstChild("Body")
		if body then
			facade(m, body)
		end
	end
end
local fountain = town.PlazaCentral.FuentePlaza_1
local fountainArt = start(fountain)
cover(fountain)
ground(fountainArt, "Fuente", cf(fountain.Basin.Position - V(0, 1.44, 0)))
local square = town.PlazaCentral.PlazaCentral_1
local garden = start(square)
for _, p in square:GetChildren() do
	if p.Name:match("^FarolPlaza_") then
		hide(p)
		ground(garden, "FarolExterior_1", cf(p.Position - V(0, 5, 0)), 2.4, 11.8, 2.4)
	elseif p.Name:match("^FarolLuz_") then
		hide(p)
	elseif p.Name:match("^Jardinera_") then
		local side = if p.Position.Z < 410 then 1 else -1
		ground(
			garden,
			"BancoExterior_1",
			cf(p.Position + V(0, -0.39, side * 14.4)) * yaw(if side == 1 then 180 else 0)
		)
	end
end
for _, npc in town.ComerciantesNPC:GetChildren() do
	local source = workspace.NPC_Modelos:FindFirstChild(npc.Name:gsub("_1$", "_A"), true)
	if not source or not npc:FindFirstChild("Legs") then
		continue
	end
	local f = start(npc)
	local actor = source:Clone()
	for _, p in actor:GetDescendants() do
		if p:IsA("LuaSourceContainer") then
			p:Destroy()
		elseif p:IsA("BasePart") then
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
			p.Anchored = true
		elseif p:IsA("Humanoid") then
			p.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	end
	actor:ScaleTo(actor:GetScale() * 6.8 / actor:GetExtentsSize().Y)
	actor:PivotTo(npc.Legs.CFrame)
	local bb, sz = actor:GetBoundingBox()
	actor:PivotTo(
		actor:GetPivot()
			+ V(0, npc.Legs.Position.Y - npc.Legs.Size.Y / 2 - bb.Position.Y + sz.Y / 2, 0)
	)
	cover(npc)
	actor.Parent = f
end
for _, group in { town.PuentesPueblo, farm.Puentes, farm.EscalerasYRampas, farm.Muelles } do
	for _, m in group:GetChildren() do
		if not m:IsA("Model") then
			continue
		end
		local f = start(m)
		for _, p in m:GetChildren() do
			if not p:IsA("BasePart") then
				continue
			end
			local alongX = p.Size.X > p.Size.Z
			local width = math.min(p.Size.X, p.Size.Z)
			local length = math.max(p.Size.X, p.Size.Z)
			local frame = if alongX then p.CFrame * yaw(90) else p.CFrame
			if p.Name:match("^Deck") or p.Name == "Ramp" or p.Name == "Walkway" then
				hide(p)
				place(
					f,
					if p.Name == "Walkway" then "Calzada" else "Pasarela",
					frame,
					V(width, p.Size.Y, length)
				)
			elseif p.Name:match("^Rail") or p.Name:match("^Curb") then
				hide(p)
				place(f, "Barandal", frame, V(width, p.Size.Y + 0.45, length))
			elseif p.Name == "Hull" then
				hide(p)
				ground(f, "Velero", p.CFrame * cf(0, -2, 0))
			elseif p.Name == "Mast" then
				hide(p)
			elseif p.Name:match("^Piling") or p.Name:match("^Post") then
				p.Color = Color3.fromHex("855034")
				p.Material = Enum.Material.Wood
			end
		end
	end
end
local function monument(m, key, frame, size)
	local f = start(m)
	cover(m)
	place(f, key, frame, size)
end
local mine = farm.Edificios.EntradaMina_1
mine:FindFirstChildWhichIsA("SurfaceGui", true).Enabled = false -- rótulo de desarrollo
monument(mine, "Bocamina", cf(740, 51, 181) * yaw(180), V(20, 18, 9))
monument(town.Exploracion.CuevaPueblo_1, "Bocamina", cf(-569, 30.5, 340) * yaw(90), V(20, 17, 10))
local moai = town.Exploracion.RocaPascua_1
monument(moai, "Moai", moai.MoaiHead.CFrame, V(13, 22, 12))
local rail = farm.Ferrocarril
monument(rail.TunelTren_1, "Bocamina", cf(1443, 51, 222) * yaw(90), V(22, 18, 14))
monument(rail.VagonMina_1, "Vagon", cf(806, 46, 222), V(10, 6.9, 7.5))
for _, group in { rail.ViaTren_1, rail.PuenteTren_1, rail.PuenteTren_2, rail.TopeTren_1 } do
	start(group)
	for _, p in group:GetChildren() do
		if p:IsA("BasePart") then
			local wood = p.Name:match("^Tie") or p.Name:match("^Brace")
			if wood then
				p.Material = Enum.Material.Wood
				p.Color = Color3.fromHex("915439")
			elseif p.Name:match("^Rail") then
				p.Material = Enum.Material.Metal
				p.Color = Color3.fromHex("595462")
			elseif group == rail.TopeTren_1 then
				p.Color = Color3.fromHex("d65b3d")
			else
				p.Material = Enum.Material.Cobblestone
				p.Color = Color3.fromHex("948583")
			end
		end
	end
end
local fence = farm.Cercas.CercaGranja_1
local rails = start(fence)
for _, p in fence:GetChildren() do
	if p:IsA("BasePart") then
		if p.Name:match("^Rail") then
			hide(p)
			local n = math.max(1, math.floor(p.Size.Z / 9 + 0.5))
			local step = p.Size.Z / n
			for j = 1, n do
				place(
					rails,
					"CercaGranja_1",
					p.CFrame * cf(0, 0, step * (j - 0.5 - n / 2)) * yaw(90),
					V(step + 0.16, 3.9, 0.87)
				)
			end
		elseif p.Name:match("^Post") then
			hide(p)
		end
	end
end
-- road.luau cambia el nombre de los letreros al retirar el teletransporte
local townSign = town:FindFirstChild("LetreroTP_Granja_1") or town.LetreroGranja_1
local farmSign = farm.Senalizacion:FindFirstChild("LetreroTP_1")
	or farm.Senalizacion.LetreroPueblo_1
for _, m in { townSign, farmSign } do
	local f = start(m)
	local board = m:FindFirstChild("Board") or m.SignBoard
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "TapHitbox" then
			p.Color = Color3.fromHex("965b39")
			p.Material = Enum.Material.Wood
		end
	end
	place(f, "ToldoTeal", cf(board.Position + V(0, 2.42, 0)) * yaw(-90), V(10, 0.98, 3.2))
end
local mesa = farm.ZonaCarga.MesaCarga_1
local f = start(mesa)
hide(mesa.AwningRoof)
place(f, "ToldoRed", cf(38, 30.25, 385.2) * yaw(180), V(13.8, 2.08, 5.9))
for j = 1, 3 do
	local basket = mesa["CanastaMesa_" .. j]
	local source = archive.MesaCarga_1[basket.Name].PrimaryPart
	local base = source.CFrame * cf(0, 0.72, 0)
	for _, p in basket:GetChildren() do
		if p:IsA("BasePart") then
			p:Destroy()
		end
	end
	local shell = place(basket, "Canasta", base, V(source.Size.X, 2.85, source.Size.Z))
	shell.Name = "BasketBody"
	basket.PrimaryPart = shell
end
hist:SetWaypoint("Pueblo y estructuras de Aldea")
return { count, #archive:GetChildren() }
