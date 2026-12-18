--[[
    NailongSkinCloud.lua  —  G-17 「奶蛙」云端皮肤加载器
    ----------------------------------------------------------------------------
    作用
        从公开素材库下载主图/弹匣/左右分层贴图到本地缓存，再用 getcustomasset
        读取，只修改本机 G-17 的 MeshPart.TextureID 与贴花，纯客户端显示。
    用法
        由 XF.CC 枪皮渲染在选中「奶蛙」时自动执行；也可手动 loadstring。
        想关闭：执行 getgenv().NailongSkinLocalStop()
    ----------------------------------------------------------------------------
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer

-- 云端素材（公开仓库 xf-halo / nailong_hd7）
local CLOUD_BASE = "https://raw.githubusercontent.com/1145145xf/xf-halo/master/nailong_hd7/"
local CACHE_DIR = "XF.CC/Assets/NailongHD7"

-- ============================ 配置 ============================
local CONFIG = {
    -- 候选路径（按顺序找，第一个存在的生效）
    -- 首选 HD4：右侧魔法阵画面 + 顶部奶龙；左侧画面由下面的左侧贴花单独提供
    -- （避开模型左面严重的 UV 复用，解决左面发糊的问题）
    MainCandidates = {
        "NailongSkin/G17_Nailong_AnimeHD7_Main_2K.png",
        "/storage/emulated/0/Delta/Workspace/NailongSkin/G17_Nailong_AnimeHD7_Main_2K.png",
        "/sdcard/Download/DSH-Go/G17_NailongSkin/G17_Nailong_AnimeHD7_Main_2K.png",
        "NailongSkin/G17_Nailong_AnimeHD7_Main.png",
        "/storage/emulated/0/Delta/Workspace/NailongSkin/G17_Nailong_AnimeHD7_Main.png",
        "/sdcard/Download/DSH-Go/G17_NailongSkin/G17_Nailong_AnimeHD7_Main.png",
        "NailongSkin/G17_Nailong_AnimeHD5_Main_2K.png",
        "/storage/emulated/0/Delta/Workspace/NailongSkin/G17_Nailong_AnimeHD5_Main_2K.png",
        "/sdcard/Download/DSH-Go/G17_NailongSkin/G17_Nailong_AnimeHD5_Main_2K.png",
        "NailongSkin/G17_Nailong_AnimeHD4_Main_2K.png",
        "/storage/emulated/0/Delta/Workspace/NailongSkin/G17_Nailong_AnimeHD4_Main_2K.png",
        "/sdcard/Download/DSH-Go/G17_NailongSkin/G17_Nailong_AnimeHD4_Main_2K.png",
        "NailongSkin/G17_Nailong_AnimeHD3_Main_2K.png",
        "/storage/emulated/0/Delta/Workspace/NailongSkin/G17_Nailong_AnimeHD3_Main_2K.png",
        "/sdcard/Download/DSH-Go/G17_NailongSkin/G17_Nailong_AnimeHD3_Main_2K.png",
        "NailongSkin/G17_Nailong_AnimeHD2_Main_2K.png",
        "/storage/emulated/0/Delta/Workspace/NailongSkin/G17_Nailong_AnimeHD2_Main_2K.png",
        "/sdcard/Download/DSH-Go/G17_NailongSkin/G17_Nailong_AnimeHD2_Main_2K.png",
        "NailongSkin/G17_Nailong_AnimeHD_Main_2K.png",
        "/storage/emulated/0/Delta/Workspace/NailongSkin/G17_Nailong_AnimeHD_Main_2K.png",
        "/sdcard/Download/DSH-Go/G17_NailongSkin/G17_Nailong_AnimeHD_Main_2K.png",
    },
    GripCandidates = {
        "NailongSkin/G17_Nailong_AnimeHD7_Grip_2K.png",
        "/storage/emulated/0/Delta/Workspace/NailongSkin/G17_Nailong_AnimeHD7_Grip_2K.png",
        "/sdcard/Download/DSH-Go/G17_NailongSkin/G17_Nailong_AnimeHD7_Grip_2K.png",
        "NailongSkin/G17_Nailong_AnimeHD7_Grip.png",
        "/storage/emulated/0/Delta/Workspace/NailongSkin/G17_Nailong_AnimeHD7_Grip.png",
        "/sdcard/Download/DSH-Go/G17_NailongSkin/G17_Nailong_AnimeHD7_Grip.png",
        "NailongSkin/G17_Nailong_AnimeHD5_Grip_2K.png",
        "/storage/emulated/0/Delta/Workspace/NailongSkin/G17_Nailong_AnimeHD5_Grip_2K.png",
        "/sdcard/Download/DSH-Go/G17_NailongSkin/G17_Nailong_AnimeHD5_Grip_2K.png",
        "NailongSkin/G17_Nailong_AnimeHD4_Grip_2K.png",
        "/storage/emulated/0/Delta/Workspace/NailongSkin/G17_Nailong_AnimeHD4_Grip_2K.png",
        "/sdcard/Download/DSH-Go/G17_NailongSkin/G17_Nailong_AnimeHD4_Grip_2K.png",
        "NailongSkin/G17_Nailong_AnimeHD3_Grip_2K.png",
        "/storage/emulated/0/Delta/Workspace/NailongSkin/G17_Nailong_AnimeHD3_Grip_2K.png",
        "/sdcard/Download/DSH-Go/G17_NailongSkin/G17_Nailong_AnimeHD3_Grip_2K.png",
        "NailongSkin/G17_Nailong_AnimeHD2_Grip_2K.png",
        "/storage/emulated/0/Delta/Workspace/NailongSkin/G17_Nailong_AnimeHD2_Grip_2K.png",
        "/sdcard/Download/DSH-Go/G17_NailongSkin/G17_Nailong_AnimeHD2_Grip_2K.png",
        "NailongSkin/G17_Nailong_AnimeHD_Grip_2K.png",
        "/storage/emulated/0/Delta/Workspace/NailongSkin/G17_Nailong_AnimeHD_Grip_2K.png",
        "/sdcard/Download/DSH-Go/G17_NailongSkin/G17_Nailong_AnimeHD_Grip_2K.png",
    },
    LeftOverlay = true,              -- 两侧人物分层贴花（每层贴紧部件表面）
    RemoveSurfaceAppearance = true,  -- 如果当前皮肤带 PBR，先移除避免覆盖 TextureID
    RescanInterval = 1.0,            -- 每秒检查一次 切枪/重生/换肤
    Verbose = false,
}

-- G-17 的各部件（来自模型提取结果）
local MAIN_PARTS = { SlidePart = true, Default = true, Barrel = true, MagPart = true }
local GRIP_PARTS = { BulletPart = true }
local MAIN_MESH_IDS = {
    ["9414873706"] = true,  -- SlidePart
    ["9414872498"] = true,  -- Default
    ["9414883937"] = true,  -- Barrel
    ["9414874537"] = true,  -- MagPart
}
local GRIP_MESH_IDS = {
    ["6274428173"] = true,  -- BulletPart
}
local ALL_G17_MESH = {}
for k in pairs(MAIN_MESH_IDS) do ALL_G17_MESH[k] = true end
for k in pairs(GRIP_MESH_IDS) do ALL_G17_MESH[k] = true end

local LOG_TAG = "[NailongSkin]"

local function log(...)
    if CONFIG.Verbose then
        print(LOG_TAG, ...)
    end
end

local function normAsset(v)
    v = tostring(v or "")
    if v:match("^%d+$") then
        return "rbxassetid://" .. v
    end
    return v
end

-- ============================ 读取贴图（本地优先，缺失时云端下载并缓存） ============================
local function ensureFolder(path)
    if type(isfolder) == "function" and type(makefolder) == "function" then
        local ok, exists = pcall(isfolder, path)
        if not (ok and exists) then pcall(makefolder, path) end
    end
end

local function loadAsset(candidates, label, cloudRel)
    local fn = (type(getcustomasset) == "function" and getcustomasset)
        or (type(getsynasset) == "function" and getsynasset)
    if not fn then
        return nil, "执行器不支持 getcustomasset"
    end
    local lastErr = "没有可用的路径"
    -- 云下载优先：缓存已有就直接用，没有就下载到缓存
    if cloudRel then
        local cachePath = CACHE_DIR .. "/" .. cloudRel
        if type(isfile) == "function" then
            local ok, ex = pcall(isfile, cachePath)
            if ok and ex then
                local ok2, res = pcall(fn, cachePath)
                if ok2 and type(res) == "string" and #res > 0 then
                    log("缓存命中", label, "->", cloudRel)
                    return normAsset(res)
                end
            end
        end
        if type(writefile) == "function" and type(game.HttpGet) == "function" then
            local dir = cachePath:match("^(.*)/[^/]+$")
            if dir then ensureFolder(dir) end
            local ok3, body = pcall(function() return game:HttpGet(CLOUD_BASE .. cloudRel) end)
            if ok3 and type(body) == "string" and #body > 0 then
                if pcall(writefile, cachePath, body) then
                    local ok4, res = pcall(fn, cachePath)
                    if ok4 and type(res) == "string" and #res > 0 then
                        log("已下载", label, "->", cloudRel)
                        return normAsset(res)
                    end
                end
            end
            lastErr = "云端下载失败: " .. tostring(cloudRel)
        end
    end
    for _, path in ipairs(candidates) do
        local exists = true
        if type(isfile) == "function" then
            local ok, ex = pcall(isfile, path)
            exists = ok and ex
        end
        if exists then
            local ok, res = pcall(fn, path)
            if ok and type(res) == "string" and #res > 0 then
                log("已加载", label, "->", path)
                return normAsset(res)
            end
            lastErr = tostring(res)
            log("加载失败", label, path, res)
        end
    end
    return nil, lastErr
end

ensureFolder(CACHE_DIR)
ensureFolder(CACHE_DIR .. "/LeftLayers")
ensureFolder(CACHE_DIR .. "/RightLayers")

local mainAsset, mainErr = loadAsset(CONFIG.MainCandidates, "主贴图", "G17_Nailong_AnimeHD7_Main_2K.png")
local gripAsset, gripErr = loadAsset(CONFIG.GripCandidates, "弹匣贴图", "G17_Nailong_AnimeHD7_Grip_2K.png")

-- 给 XF.CC 枪皮预览用的资源（主图/弹匣）
if type(getgenv) == "function" then
    pcall(function()
        local env = getgenv()
        env.NailongSkinAssets = { main = mainAsset, grip = gripAsset or mainAsset }
    end)
end

if not mainAsset then
    warn(LOG_TAG, "主贴图加载失败:", mainErr)
    warn(LOG_TAG, "请确认 NailongSkin/G17_Nailong_Anime_Main.png 放在执行器工作目录下")
    return
end

-- ============================ 查找 G-17 ============================
local stats = { applied = 0, passes = 0 }
local lastReport = {}
local originalTextures = {}
local originalToolAttrs = {}

local function meshIdOf(part)
    local ok, id = pcall(function() return part.MeshId end)
    if not ok or type(id) ~= "string" then return nil end
    return id:match("(%d+)")
end

local function isG17Part(part)
    if not part:IsA("MeshPart") then return false end
    local id = meshIdOf(part)
    if id and ALL_G17_MESH[id] then return true end
    -- 兜底：名字对上且所在模型名像 G-17
    local n = part.Name
    if MAIN_PARTS[n] or GRIP_PARTS[n] then
        local anc = part.Parent
        local depth = 0
        while anc and depth < 5 do
            local an = anc.Name
            if an == "G-17" or an == "G17" or an == "G-17 " then
                return true
            end
            anc = anc.Parent
            depth = depth + 1
        end
    end
    return false
end

local function rootsToScan()
    local out = {}
    if lp.Character then
        out[#out + 1] = lp.Character
    end
    local bp = lp:FindFirstChildOfClass("Backpack") or lp:FindFirstChild("Backpack")
    if bp then
        out[#out + 1] = bp
    end
    return out
end

local function textureFor(part)
    local n = part.Name
    local id = meshIdOf(part)
    if GRIP_PARTS[n] or (id and GRIP_MESH_IDS[id]) then
        return gripAsset or mainAsset
    end
    if MAIN_PARTS[n] or (id and MAIN_MESH_IDS[id]) then
        return mainAsset
    end
    return nil
end

-- ============================ 两侧分层贴花（贴紧枪身） =========================
-- 大号奶龙跨滑套/枪身/握把，这些部位的 UV 有共用，直接写 UV 会重影、碎块。
-- 这里把奶龙按“部件 + 深度层”切成小块贴在对应部件表面（离表面约 0.5 毫米），
-- 其余图案（冰蓝魔法阵、标题、顶部奶龙）直接画在主贴图 UV 上。
-- 关闭：把 CONFIG.LeftOverlay 改成 false。
local SIDE_LAYER_DIRS = {
    Left = {
        "NailongSkin/LeftLayers",
        "/storage/emulated/0/Delta/Workspace/NailongSkin/LeftLayers",
        "/sdcard/Download/DSH-Go/G17_NailongSkin/LeftLayers",
    },
    Right = {
        "NailongSkin/RightLayers",
        "/storage/emulated/0/Delta/Workspace/NailongSkin/RightLayers",
        "/sdcard/Download/DSH-Go/G17_NailongSkin/RightLayers",
    },
}
-- 由 make_char_overlays.py 生成：两侧的奶龙分层贴花
local SIDE_LAYERS = {
    { face = "Left", mesh = "9414873706", file = "L01.png", w = 225, h = 118, pos = { X = 0.116948, Y = -0.05408, Z = -0.462609 }, ref = { X = 0.231391, Y = 0.26136, Z = 1.567542 }, size = { X = 0.0015, Y = 0.171523, Z = 0.327056 } },
    { face = "Left", mesh = "9414872498", file = "L03.png", w = 302, h = 380, pos = { X = 0.129016, Y = 0.130893, Z = -0.408437 }, ref = { X = 0.255532, Y = 0.84286, Z = 1.657045 }, size = { X = 0.0015, Y = 0.552361, Z = 0.438982 } },
    { face = "Left", mesh = "9414872498", file = "L04.png", w = 304, h = 382, pos = { X = 0.109016, Y = 0.132346, Z = -0.409891 }, ref = { X = 0.255532, Y = 0.84286, Z = 1.657045 }, size = { X = 0.0015, Y = 0.555268, Z = 0.441889 } },
    { face = "Left", mesh = "9414872498", file = "L05.png", w = 304, h = 182, pos = { X = 0.089016, Y = 0.075656, Z = -0.409891 }, ref = { X = 0.255532, Y = 0.84286, Z = 1.657045 }, size = { X = 0.0015, Y = 0.264552, Z = 0.441889 } },
    { face = "Left", mesh = "9414872498", file = "L06.png", w = 304, h = 154, pos = { X = 0.069016, Y = 0.1338, Z = -0.409891 }, ref = { X = 0.255532, Y = 0.84286, Z = 1.657045 }, size = { X = 0.0015, Y = 0.223852, Z = 0.441889 } },
    { face = "Left", mesh = "9414872498", file = "L07.png", w = 31, h = 104, pos = { X = 0.049016, Y = 0.177408, Z = -0.608305 }, ref = { X = 0.255532, Y = 0.84286, Z = 1.657045 }, size = { X = 0.0015, Y = 0.151173, Z = 0.045061 } },
    { face = "Left", mesh = "9414872498", file = "L08.png", w = 25, h = 116, pos = { X = 0.029015, Y = 0.206479, Z = -0.612666 }, ref = { X = 0.255532, Y = 0.84286, Z = 1.657045 }, size = { X = 0.0015, Y = 0.168615, Z = 0.03634 } },
    { face = "Right", mesh = "9414873706", file = "R02.png", w = 225, h = 118, pos = { X = -0.116948, Y = -0.05408, Z = -0.462609 }, ref = { X = 0.231391, Y = 0.26136, Z = 1.567542 }, size = { X = 0.0015, Y = 0.171523, Z = 0.327056 } },
    { face = "Right", mesh = "9414872498", file = "R03.png", w = 26, h = 124, pos = { X = -0.049016, Y = 0.205026, Z = -0.611939 }, ref = { X = 0.255532, Y = 0.84286, Z = 1.657045 }, size = { X = 0.0015, Y = 0.180244, Z = 0.037793 } },
    { face = "Right", mesh = "9414872498", file = "R04.png", w = 36, h = 121, pos = { X = -0.069016, Y = 0.173774, Z = -0.604671 }, ref = { X = 0.255532, Y = 0.84286, Z = 1.657045 }, size = { X = 0.0015, Y = 0.175883, Z = 0.052329 } },
    { face = "Right", mesh = "9414872498", file = "R05.png", w = 304, h = 153, pos = { X = -0.089016, Y = 0.130166, Z = -0.409891 }, ref = { X = 0.255532, Y = 0.84286, Z = 1.657045 }, size = { X = 0.0015, Y = 0.222398, Z = 0.441889 } },
    { face = "Right", mesh = "9414872498", file = "R06.png", w = 304, h = 268, pos = { X = -0.109017, Y = 0.049492, Z = -0.409891 }, ref = { X = 0.255532, Y = 0.84286, Z = 1.657045 }, size = { X = 0.0015, Y = 0.38956, Z = 0.441889 } },
    { face = "Right", mesh = "9414872498", file = "R07.png", w = 304, h = 382, pos = { X = -0.129017, Y = 0.132346, Z = -0.40989 }, ref = { X = 0.255532, Y = 0.84286, Z = 1.657045 }, size = { X = 0.0015, Y = 0.555268, Z = 0.441889 } },
}

local sideLayerLookup = nil      -- [meshId] = { layerCfg, ... }
local overlayEntries = {}
local overlayByLookup = {}       -- [ref] = { [file] = entry }
local overlayWarned = false

local function loadSideLayers()
    local lookup = {}
    local loaded = 0
    for _, cfg in ipairs(SIDE_LAYERS) do
        local dirs = SIDE_LAYER_DIRS[cfg.face] or SIDE_LAYER_DIRS.Left
        local candidates = {}
        for _, d in ipairs(dirs) do
            candidates[#candidates + 1] = d .. "/" .. cfg.file
        end
        local cloudRel = (cfg.face == "Right" and "RightLayers/" or "LeftLayers/") .. cfg.file
        local asset, err = loadAsset(candidates, "人物贴花 " .. cfg.file, cloudRel)
        if asset then
            cfg.asset = asset
            loaded = loaded + 1
            lookup[cfg.mesh] = lookup[cfg.mesh] or {}
            table.insert(lookup[cfg.mesh], cfg)
        else
            warn(LOG_TAG, "人物贴花加载失败（跳过这一层）:", cfg.file, err)
        end
    end
    if loaded == 0 then
        warn(LOG_TAG, "两侧人物贴花全部加载失败，保持主贴图效果")
    elseif loaded < #SIDE_LAYERS then
        warn(LOG_TAG, ("两侧人物贴花只加载了 %d/%d 张"):format(loaded, #SIDE_LAYERS))
    else
        log(("两侧人物贴花已加载 %d 张"):format(loaded))
    end
    return lookup
end

if CONFIG.LeftOverlay then
    sideLayerLookup = loadSideLayers()
end

local function createOverlayFor(ref, cfg)
    local name = "NL_" .. cfg.file:gsub("%.png$", "")
    local old = ref:FindFirstChild(name)
    if old then
        pcall(function() old:Destroy() end)
    end

    local part = Instance.new("Part")
    part.Name = name
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.CastShadow = false
    part.Massless = true
    part.Transparency = 1
    part.Material = Enum.Material.SmoothPlastic
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Size = Vector3.new(cfg.size.X, cfg.size.Y, cfg.size.Z)
    part.CFrame = ref.CFrame * CFrame.new(cfg.pos.X, cfg.pos.Y, cfg.pos.Z) * CFrame.Angles(0, math.pi, 0)
    part.Parent = ref

    local gui = Instance.new("SurfaceGui")
    gui.Name = "ArtGui"
    gui.Face = (cfg.face == "Right") and Enum.NormalId.Right or Enum.NormalId.Left
    gui.AlwaysOnTop = false
    gui.LightInfluence = 1
    gui.Brightness = 1
    gui.ClipsDescendants = false
    gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
    gui.CanvasSize = Vector2.new(cfg.w, cfg.h)
    gui.Parent = part

    local img = Instance.new("ImageLabel")
    img.Name = "Art"
    img.BackgroundTransparency = 1
    img.Position = UDim2.new(0, 0, 0, 0)
    img.Size = UDim2.new(1, 0, 1, 0)
    img.Image = cfg.asset
    img.ImageColor3 = Color3.new(1, 1, 1)
    img.Parent = gui

    local entry = { ref = ref, overlay = part, gui = gui, cfg = cfg }
    overlayEntries[#overlayEntries + 1] = entry
    overlayByLookup[ref] = overlayByLookup[ref] or {}
    overlayByLookup[ref][cfg.file] = entry
    return entry
end

local function ensureOverlayLayers(ref)
    if not sideLayerLookup then return end
    local id = meshIdOf(ref)
    local list = id and sideLayerLookup[id]
    if not list then return end
    overlayByLookup[ref] = overlayByLookup[ref] or {}
    for _, cfg in ipairs(list) do
        local e = overlayByLookup[ref][cfg.file]
        if not (e and e.overlay and e.overlay.Parent) then
            local ok, err = pcall(createOverlayFor, ref, cfg)
            if not ok and not overlayWarned then
                overlayWarned = true
                warn(LOG_TAG, "左侧贴花创建失败:", tostring(err))
            end
        end
    end
end

local function syncLeftOverlays()
    if not sideLayerLookup then return end
    local seen = {}
    for _, root in ipairs(rootsToScan()) do
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("MeshPart") and not seen[d] then
                seen[d] = true
                ensureOverlayLayers(d)
            end
        end
    end
end

local function updateLeftOverlays()
    for i = #overlayEntries, 1, -1 do
        local e = overlayEntries[i]
        if (not e.ref) or (not e.ref.Parent) or (not e.overlay) or (not e.overlay.Parent) then
            if e.ref and overlayByLookup[e.ref] then
                overlayByLookup[e.ref][e.cfg.file] = nil
            end
            table.remove(overlayEntries, i)
        else
            local ok = pcall(function()
                local cfg = e.cfg
                local cur = e.ref.Size
                local s = (cur.X / cfg.ref.X + cur.Y / cfg.ref.Y + cur.Z / cfg.ref.Z) / 3
                if s ~= s or s <= 0 then s = 1 end
                e.overlay.CFrame = e.ref.CFrame
                    * CFrame.new(cfg.pos.X * s, cfg.pos.Y * s, cfg.pos.Z * s)
                    * CFrame.Angles(0, math.pi, 0)
                e.overlay.Size = Vector3.new(cfg.size.X, cfg.size.Y, cfg.size.Z) * s
                if e.gui then
                    local hidden = (e.ref.Transparency or 0) + (e.ref.LocalTransparencyModifier or 0)
                    e.gui.Enabled = hidden < 0.95
                end
            end)
            if not ok and not overlayWarned then
                overlayWarned = true
                warn(LOG_TAG, "左侧贴花跟随失败:", tostring(ok))
            end
        end
    end
end

local function applyOnce()
    local done = 0
    local seen = {}
    local function handle(part)
        if seen[part] then return end
        seen[part] = true
        if not isG17Part(part) then return end
        local tex = textureFor(part)
        if not tex then return end
        if originalTextures[part] == nil then
            originalTextures[part] = part.TextureID
        end
        local ok = pcall(function() part.TextureID = tex end)
        if CONFIG.RemoveSurfaceAppearance then
            for _, ch in ipairs(part:GetChildren()) do
                if ch:IsA("SurfaceAppearance") then
                    pcall(function() ch:Destroy() end)
                end
            end
        end
        -- 让游戏的 ToolHandler 不要用默认 PBR 覆盖 TextureID
        pcall(function()
            local tool = part:FindFirstAncestorOfClass("Tool")
            if tool then
                if originalToolAttrs[tool] == nil then
                    originalToolAttrs[tool] = {
                        AppliedSkin = tool:GetAttribute("AppliedSkin"),
                        PBR = tool:GetAttribute("AppliedSkinPBR_ID"),
                    }
                end
                tool:SetAttribute("AppliedSkinPBR_ID", nil)
                tool:SetAttribute("AppliedSkin", "XF_TextureSkin_NailongHD7")
            end
        end)
        if ok then
            done = done + 1
        end
    end

    for _, root in ipairs(rootsToScan()) do
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("MeshPart") then
                local id = meshIdOf(d)
                if id and ALL_G17_MESH[id] then
                    handle(d)
                end
            end
        end
    end
    -- 如果游戏改写 MeshId 导致对不上，再按容器名兜底
    for _, root in ipairs(rootsToScan()) do
        for _, child in ipairs(root:GetChildren()) do
            if (child:IsA("Tool") or child:IsA("Model")) and (child.Name == "G-17" or child.Name == "G17") then
                for _, d in ipairs(child:GetDescendants()) do
                    if d:IsA("MeshPart") then handle(d) end
                end
            end
        end
    end
    if CONFIG.LeftOverlay then
        pcall(syncLeftOverlays)
    end
    return done
end

-- ============================ 周期应用 ============================
local stopped = false
local lastApply = 0

local conn
conn = RunService.Heartbeat:Connect(function()
    if stopped then return end
    if sideLayerLookup then
        pcall(updateLeftOverlays)
    end
    local now = os.clock()
    if now - lastApply < CONFIG.RescanInterval then return end
    lastApply = now
    local ok, n = pcall(applyOnce)
    if ok then
        stats.applied = n
        stats.passes = stats.passes + 1
        if n ~= lastReport.n then
            if n > 0 then
                log(("已应用本地皮肤：%d 个 G-17 部件"):format(n))
            else
                log("当前没有找到 G-17（等待装备/重生/切枪…）")
            end
            lastReport.n = n
        end
    end
end)

-- 角色重生时立即扫一遍
if lp.CharacterAdded then
    pcall(function()
        lp.CharacterAdded:Connect(function()
            lastApply = 0
        end)
    end)
end

local function stop()
    stopped = true
    if conn then
        pcall(function() conn:Disconnect() end)
    end
    for i = #overlayEntries, 1, -1 do
        local e = overlayEntries[i]
        if e.overlay then
            pcall(function() e.overlay:Destroy() end)
        end
        overlayEntries[i] = nil
    end
    overlayByLookup = {}
    -- 还原最初贴图/属性，切换其他枪皮或关闭时不留残影
    for part, tex in pairs(originalTextures) do
        if part and part.Parent then
            pcall(function() part.TextureID = tex end)
        end
    end
    for tool, attrs in pairs(originalToolAttrs) do
        if tool and tool.Parent then
            pcall(function()
                tool:SetAttribute("AppliedSkinPBR_ID", attrs.PBR)
                tool:SetAttribute("AppliedSkin", attrs.AppliedSkin)
            end)
        end
    end
    originalTextures = {}
    originalToolAttrs = {}
    if type(getgenv) == "function" then
        pcall(function()
            local env = getgenv()
            env.NailongSkinLocalStop = nil
            env.NailongSkinAssets = nil
            env.NailongSkinCloudRunning = false
        end)
    end
    log("已停止本地皮肤加载器")
end

if type(getgenv) == "function" then
    local ok, env = pcall(getgenv)
    if ok and type(env) == "table" then
        if type(env.NailongSkinLocalStop) == "function" then
            pcall(env.NailongSkinLocalStop)
        end
        env.NailongSkinLocalStop = stop
        env.NailongSkinCloudRunning = true
    end
end

lastApply = 0
log("脚本已启动，等待 G-17…")
