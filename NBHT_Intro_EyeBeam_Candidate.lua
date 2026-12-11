-- إنترو: فيديو + صوت الفيديو + زر ينهي الإنترو
-- (نفس سكربتك: الصورة اتبدلت بالفيديو، وصوتك اتبدل بصوت الفيديو، والزر زي ما هو)
-- الفيديو بجودة HD 720p (أعلى جودة بيشغلها روبلوكس)، وبيظهر هو والصوت أول ما السكربت يشتغل.
-- أول مرة بيتحمل حتة حتة ويتحفظ على الموبايل، والمرات اللي بعد كده بيشتغل من غير تحميل.

local ReplicatedFirst = game:GetService("ReplicatedFirst")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

ReplicatedFirst:RemoveDefaultLoadingScreen()

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ===== الإعدادات =====
local VIDEO_LIB = "https://raw.githubusercontent.com/Alaqrabaty-Soveti/NBHT-Intro-Assets/main/NBHT_VideoLib_70f1ee937c.lua" -- مكتبة الفيديو (متغيرهاش)
local SOUND_VOLUME = 0.7
local BUTTON_TEXT = "START"
local FADE_IN_TIME = 1.8
local FADE_OUT_TIME = 0.8
-- =====================

-- حط هنا اللي تبيه يشتغل بعد الإنترو (في لعبتك)
local function onIntroFinished()
	print("[Intro] انتهى الإنترو")
end

-- ===== الواجهة =====
local gui = Instance.new("ScreenGui")
gui.Name = "IntroGui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local bg = Instance.new("Frame")
bg.Size = UDim2.fromScale(1, 1)
bg.BackgroundColor3 = Color3.new(0, 0, 0)
bg.BorderSizePixel = 0
bg.ClipsDescendants = true
bg.Parent = gui

-- الفيديو (مكان الصورة) + نفس الزوم
local videoBox = Instance.new("Frame")
videoBox.Name = "VideoBox"
videoBox.AnchorPoint = Vector2.new(0.5, 0.5)
videoBox.Position = UDim2.fromScale(0.5, 0.5)
videoBox.Size = UDim2.fromScale(1.25, 1.25)
videoBox.BackgroundTransparency = 1
videoBox.BorderSizePixel = 0
videoBox.ZIndex = 1
videoBox.Parent = bg

-- طبقة سودا فوق الفيديو: بتختفي لما الفيديو يظهر، وترجع لما تدوس الزر
local veil = Instance.new("Frame")
veil.Name = "Veil"
veil.Size = UDim2.fromScale(1, 1)
veil.BackgroundColor3 = Color3.new(0, 0, 0)
veil.BorderSizePixel = 0
veil.ZIndex = 50
veil.Parent = videoBox

-- علامة NBHT Hub المعدنية (عنصر مستقل؛ لا تغيّر زر START)
local brand = Instance.new("Frame")
brand.Name = "NBHTBrand"
brand.AnchorPoint = Vector2.new(0, 0)
brand.Position = UDim2.new(0, 16, 0, 16)
brand.Size = UDim2.new(0, 194, 0, 52)
brand.BackgroundColor3 = Color3.fromRGB(10, 11, 14)
brand.BackgroundTransparency = 0.16
brand.BorderSizePixel = 0
brand.ZIndex = 20
brand.Parent = bg
Instance.new("UICorner", brand).CornerRadius = UDim.new(0, 11)

local brandStroke = Instance.new("UIStroke")
brandStroke.Color = Color3.fromRGB(190, 199, 210)
brandStroke.Thickness = 1.2
brandStroke.Transparency = 0.24
brandStroke.Parent = brand

local brandShade = Instance.new("UIGradient")
brandShade.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(7, 8, 10)),
    ColorSequenceKeypoint.new(0.52, Color3.fromRGB(23, 26, 30)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 9, 12)),
})
brandShade.Rotation = 18
brandShade.Parent = brand

local brandAccent = Instance.new("Frame")
brandAccent.Name = "SilverAccent"
brandAccent.Position = UDim2.new(0, 9, 0, 11)
brandAccent.Size = UDim2.new(0, 2, 0, 30)
brandAccent.BackgroundColor3 = Color3.fromRGB(230, 236, 244)
brandAccent.BorderSizePixel = 0
brandAccent.ZIndex = 21
brandAccent.Parent = brand
Instance.new("UICorner", brandAccent).CornerRadius = UDim.new(1, 0)
local accentGlow = Instance.new("UIGradient")
accentGlow.Rotation = 90
accentGlow.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(105, 113, 124)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(128, 138, 150)),
})
accentGlow.Parent = brandAccent

local brandName = Instance.new("TextLabel")
brandName.Name = "BrandName"
brandName.Position = UDim2.new(0, 19, 0, 3)
brandName.Size = UDim2.new(0, 84, 0, 27)
brandName.BackgroundTransparency = 1
brandName.Text = "NBHT"
brandName.TextColor3 = Color3.fromRGB(242, 245, 250)
brandName.Font = Enum.Font.GothamBlack
brandName.TextSize = 20
brandName.TextXAlignment = Enum.TextXAlignment.Left
brandName.TextYAlignment = Enum.TextYAlignment.Center
brandName.ZIndex = 22
brandName.Parent = brand
local brandNameGradient = Instance.new("UIGradient")
brandNameGradient.Rotation = 90
brandNameGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.48, Color3.fromRGB(184, 193, 204)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(245, 248, 252)),
})
brandNameGradient.Parent = brandName

local brandSub = Instance.new("TextLabel")
brandSub.Name = "BrandSubline"
brandSub.Position = UDim2.new(0, 20, 0, 29)
brandSub.Size = UDim2.new(0, 82, 0, 13)
brandSub.BackgroundTransparency = 1
brandSub.Text = "VISUAL SYSTEM"
brandSub.TextColor3 = Color3.fromRGB(151, 160, 171)
brandSub.Font = Enum.Font.GothamMedium
brandSub.TextSize = 8
brandSub.TextXAlignment = Enum.TextXAlignment.Left
brandSub.ZIndex = 22
brandSub.Parent = brand

local brandDivider = Instance.new("Frame")
brandDivider.Name = "MetalDivider"
brandDivider.Position = UDim2.new(0, 108, 0, 12)
brandDivider.Size = UDim2.new(0, 1, 0, 28)
brandDivider.BackgroundColor3 = Color3.fromRGB(176, 185, 196)
brandDivider.BackgroundTransparency = 0.38
brandDivider.BorderSizePixel = 0
brandDivider.ZIndex = 21
brandDivider.Parent = brand

local brandHub = Instance.new("TextLabel")
brandHub.Name = "HubLabel"
brandHub.Position = UDim2.new(0, 121, 0, 15)
brandHub.Size = UDim2.new(0, 52, 0, 21)
brandHub.BackgroundTransparency = 1
brandHub.Text = "HUB"
brandHub.TextColor3 = Color3.fromRGB(226, 231, 238)
brandHub.Font = Enum.Font.GothamBold
brandHub.TextSize = 14
brandHub.TextXAlignment = Enum.TextXAlignment.Left
brandHub.ZIndex = 22
brandHub.Parent = brand
local hubGlow = Instance.new("UIStroke")
hubGlow.Color = Color3.fromRGB(242, 246, 255)
hubGlow.Thickness = 0.5
hubGlow.Transparency = 0.62
hubGlow.Parent = brandHub

local brandDiamond = Instance.new("TextLabel")
brandDiamond.Name = "SilverMark"
brandDiamond.Position = UDim2.new(1, -23, 0, 7)
brandDiamond.Size = UDim2.new(0, 14, 0, 14)
brandDiamond.BackgroundTransparency = 1
brandDiamond.Text = "◆"
brandDiamond.TextColor3 = Color3.fromRGB(210, 218, 229)
brandDiamond.TextTransparency = 0.26
brandDiamond.Font = Enum.Font.GothamBold
brandDiamond.TextSize = 9
brandDiamond.ZIndex = 22
brandDiamond.Parent = brand
-- الاسم والعلامة موجودان داخل فيديو الشعاع؛ أخفِ البطاقة القديمة لتجنب التكرار.
brand.Visible = false

local video = nil -- مشغل الفيديو
local finished = false
local introDone = false

task.spawn(function()
	local ok, Video = pcall(function()
		return loadstring(game:HttpGet(VIDEO_LIB))()
	end)
	if not ok or type(Video) ~= "table" or Video.Failed then
		warn("[Intro] الفيديو ما اشتغل: " .. tostring(Video))
		return
	end
	if finished then
		return
	end
	video = Video.new(videoBox, {
		Fit = "Cover",
		Loop = false, -- preserve the final revealed frame after playback
		HD = true, -- 720p
		Audio = true, -- صوت الفيديو
		Volume = SOUND_VOLUME,
		ZIndex = 1,
	})
	video.Ready:Connect(function()
		local info = TweenInfo.new(FADE_IN_TIME, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		TweenService:Create(veil, info, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(videoBox, info, { Size = UDim2.fromScale(1, 1) }):Play()
	end)
	video:Play()
end)

-- الزر
local outline = Instance.new("Frame")
outline.AnchorPoint = Vector2.new(0.5, 0.5)
outline.Size = UDim2.new(0, 186, 0, 61)
outline.Position = UDim2.fromScale(0.5, 0.93)
outline.BackgroundColor3 = Color3.new(1, 1, 1)
outline.BackgroundTransparency = 1
outline.BorderSizePixel = 0
outline.ZIndex = 2
outline.Parent = bg
Instance.new("UICorner", outline).CornerRadius = UDim.new(0, 12)

local outlineGrad = Instance.new("UIGradient")
outlineGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
	ColorSequenceKeypoint.new(0.5, Color3.new(0, 0, 0)),
	ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
})
outlineGrad.Parent = outline

local inner = Instance.new("Frame")
inner.Size = UDim2.new(1, -6, 1, -6)
inner.Position = UDim2.new(0, 3, 0, 3)
inner.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
inner.BackgroundTransparency = 1
inner.BorderSizePixel = 0
inner.ClipsDescendants = true
inner.ZIndex = 3
inner.Parent = outline
Instance.new("UICorner", inner).CornerRadius = UDim.new(0, 10)

local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.Text = BUTTON_TEXT
label.TextColor3 = Color3.new(1, 1, 1)
label.TextTransparency = 1
label.Font = Enum.Font.GothamBold
label.TextSize = 18
label.ZIndex = 4
label.Parent = inner

local shine = Instance.new("Frame")
shine.Size = UDim2.new(0, 80, 2, 0)
shine.Position = UDim2.new(-1.5, 0, -0.5, 0)
shine.BackgroundColor3 = Color3.new(1, 1, 1)
shine.BorderSizePixel = 0
shine.Rotation = 30
shine.ZIndex = 5
shine.Parent = inner

local shineGrad = Instance.new("UIGradient")
shineGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.5, 0.5),
	NumberSequenceKeypoint.new(1, 1),
})
shineGrad.Parent = shine

local clickArea = Instance.new("TextButton")
clickArea.Size = UDim2.fromScale(1, 1)
clickArea.BackgroundTransparency = 1
clickArea.Text = ""
clickArea.ZIndex = 10
clickArea.Parent = outline

-- ===== الحركات =====
local spin = RunService.RenderStepped:Connect(function(dt)
	outlineGrad.Rotation = (outlineGrad.Rotation + dt * 120) % 360
end)

local running = true
task.spawn(function()
	task.wait(FADE_IN_TIME * 1.5)
	while running do
		shine.Position = UDim2.new(-1.5, 0, -0.5, 0)
		TweenService:Create(shine, TweenInfo.new(1.2, Enum.EasingStyle.Quint), {
			Position = UDim2.new(2.5, 0, -0.5, 0),
		}):Play()
		task.wait(4)
	end
end)

-- ===== الظهور =====
-- (الفيديو بيظهر لوحده أول ما يجهز، بنفس الزوم)
local ready = false
task.spawn(function()
	task.wait(FADE_IN_TIME * 0.5)

	local info = TweenInfo.new(0.8, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	TweenService:Create(outline, info, {BackgroundTransparency = 0, Position = UDim2.fromScale(0.5, 0.85)}):Play()
	TweenService:Create(inner, info, {BackgroundTransparency = 0}):Play()
	local last = TweenService:Create(label, info, {TextTransparency = 0})
	last:Play()
	last.Completed:Wait()
	ready = true
end)

-- ===== الإنهاء عند الضغط =====
clickArea.Activated:Connect(function()
	if finished or not ready then return end
	finished = true
	running = false
	spin:Disconnect()

	local info = TweenInfo.new(FADE_OUT_TIME)
	local half = TweenInfo.new(FADE_OUT_TIME / 2)
	-- الفيديو يغمق للأسود في نص الوقت (والصوت يوطى)، وبعدين الأسود يختفي
	TweenService:Create(veil, half, {BackgroundTransparency = 0}):Play()
	TweenService:Create(outline, info, {BackgroundTransparency = 1}):Play()
	TweenService:Create(inner, info, {BackgroundTransparency = 1}):Play()
	TweenService:Create(label, info, {TextTransparency = 1}):Play()
	local videoSound = video and video.Sound
	if videoSound then
		TweenService:Create(videoSound, half, {Volume = 0}):Play()
	end
	task.wait(FADE_OUT_TIME / 2)
	if video then
		video:Destroy()
		video = nil
	end
	TweenService:Create(veil, half, {BackgroundTransparency = 1}):Play()
	local t = TweenService:Create(bg, half, {BackgroundTransparency = 1})
	t:Play()
	t.Completed:Wait()

	gui:Destroy()
	player:SetAttribute("IntroDone", true)
	onIntroFinished()
	introDone = true
end)

-- باقي سكربتك اللي بعد السطر ده بيشتغل بعد ما تدوس START
while not introDone do
	task.wait()
end
