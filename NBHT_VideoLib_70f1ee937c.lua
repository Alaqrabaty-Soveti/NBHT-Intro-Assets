--[[
	STREAMING VIDEO LIBRARY (v5)
	==================================================================
	This file is small: the screen appears at once and the video data
	is downloaded piece by piece in the background (game:HttpGet).
	The video is drawn with normal GUI objects, so it works in every
	game without any setting and without uploading anything to Roblox.

	Quality: 400x225, smooth in both directions (each row is blended
	into the next one with a built-in transparent ramp texture).

	LOAD (returns the Video table):
	  local Video = loadstring(game:HttpGet("<link of this file>"))()

	START SCREEN (full screen, loops, waits until START is pressed):
	  Video.PlayStartScreen()

	INSIDE YOUR OWN GUI:
	  local player = Video.new(someFrame, { Fit = "Cover", Loop = true })
	  player:Play()
	  ...
	  player:Destroy()

	Video.new(parent, options)   (every option is optional)
	  Fit        "Contain" (default) | "Cover" | "Stretch"
	  Loop       false
	  Smooth     true  (false = half the GUI objects, row edges visible)
	  RenderMode "Auto" | "Gradient" | "EditableImage"
	  HD         false (true = the real video, 720p 30 fps, in VideoFrames;
	             needs writefile + getcustomasset; the video is cut into
	             pieces that are downloaded once and saved: the first piece
	             is tiny, so HD starts after a moment and the rest downloads
	             while it plays; the normal quality is used only when HD is
	             not possible on this phone)
	  Audio      false (true = play the video's own sound; needs the
	             executor functions writefile + getcustomasset; the sound
	             is downloaded once and saved as a file on the phone)
	  SoundId    0 (uploaded audio asset id, instead of Audio)
	  Volume     1
	  ZIndex     1 (ZIndex of the video inside the parent)
	player:Play() :Pause() :Resume() :Stop() :Destroy()
	player.Sound     the Sound object once the sound exists (else nil)
	player.Ready     event: first picture is on screen
	player.Finished  event: video ended, Stop/Destroy, or an error
	player.IsReady, player.IsPlaying, player.IsBuffering,
	player.TimePosition, player.Duration, player.Mode

	Video.PlayStartScreen(options)
	  ButtonText "START", Fit "Cover", Smooth, RenderMode,
	  HD true, Audio true (the video's sound; false = silent), SoundId,
	  Volume, DisplayOrder 999,
	  Wait true (false = return at once; the returned table has .Pressed)

	Video.PlayFullscreen(options) - plays once, SKIP button + progress bar
	  same options as Video.new plus SkipButton, ProgressBar,
	  DisplayOrder, Wait

	Video.Info  -> Width, Height, FPS, FrameCount, Duration, AspectRatio
	Video.Failed = true if the library could not start (then every
	function still works but finishes immediately).
]]

local VIDEO_INFO = {
	Width = 400,
	Height = 225,
	FPS = 15,
	FrameCount = 268,
	AspectRatio = 1.777778,
	MaskBytes = 591,
	Pieces = { { 0, 20 }, { 19, 20 }, { 38, 20 }, { 57, 20 }, { 76, 20 }, { 95, 20 }, { 114, 20 }, { 133, 20 }, { 152, 20 }, { 171, 20 }, { 190, 20 }, { 209, 20 }, { 228, 20 }, { 247, 20 }, { 266, 20 }, { 285, 20 }, { 304, 20 }, { 323, 20 }, { 342, 20 }, { 361, 20 }, { 380, 20 } },
	Palette = {
		0x000000, 0x010101, 0x020202, 0x030303, 0x040404, 0x050505, 0x060606, 0x070707,
		0x080808, 0x090909, 0x0A0A0A, 0x0B0B0B, 0x0C0C0C, 0x0D0D0D, 0x0E0E0E, 0x0F0F0F,
		0x101010, 0x111111, 0x121212, 0x131313, 0x141414, 0x151515, 0x161616, 0x171717,
		0x181818, 0x191919, 0x1A1A1A, 0x1B1B1B, 0x1C1C1C, 0x1D1D1D, 0x1E1E1E, 0x1F1F1F,
		0x202020, 0x212121, 0x222222, 0x232323, 0x242424, 0x252525, 0x262626, 0x272727,
		0x282828, 0x292929, 0x2A2A2A, 0x2B2B2B, 0x2C2C2C, 0x2D2D2D, 0x2E2E2E, 0x2F2F2F,
		0x303030, 0x313131, 0x323232, 0x333333, 0x343434, 0x353535, 0x363636, 0x373737,
		0x383838, 0x393939, 0x3A3A3A, 0x3B3B3B, 0x3C3C3C, 0x3D3D3D, 0x3E3E3E, 0x3F3F3F,
		0x404040, 0x414141, 0x424242, 0x434343, 0x444444, 0x454545, 0x464646, 0x474747,
		0x484848, 0x494949, 0x4A4A4A, 0x4B4B4B, 0x4C4C4C, 0x4D4D4D, 0x4E4E4E, 0x4F4F4F,
		0x505050, 0x515151, 0x525252, 0x535353, 0x545454, 0x555555, 0x565656, 0x575757,
		0x585858, 0x595959, 0x5A5A5A, 0x5B5B5B, 0x5C5C5C, 0x5D5D5D, 0x5E5E5E, 0x5F5F5F,
		0x606060, 0x616161, 0x626262, 0x636363, 0x646464, 0x656565, 0x666666, 0x676767,
		0x686868, 0x696969, 0x6A6A6A, 0x6B6B6B, 0x6C6C6C, 0x6D6D6D, 0x6E6E6E, 0x6F6F6F,
		0x707070, 0x717171, 0x727272, 0x737373, 0x747474, 0x757575, 0x767676, 0x777777,
		0x787878, 0x797979, 0x7A7A7A, 0x7B7B7B, 0x7C7C7C, 0x7D7D7D, 0x7E7E7E, 0x7F7F7F,
		0x808080, 0x818181, 0x828282, 0x838383, 0x848484, 0x858585, 0x868686, 0x878787,
		0x888888, 0x898989, 0x8A8A8A, 0x8B8B8B, 0x8C8C8C, 0x8D8D8D, 0x8E8E8E, 0x8F8F8F,
		0x909090, 0x919191, 0x929292, 0x939393, 0x949494, 0x959595, 0x969696, 0x979797,
		0x989898, 0x999999, 0x9A9A9A, 0x9B9B9B, 0x9C9C9C, 0x9D9D9D, 0x9E9E9E, 0x9F9F9F,
		0xA0A0A0, 0xA1A1A1, 0xA2A2A2, 0xA3A3A3, 0xA4A4A4, 0xA5A5A5, 0xA6A6A6, 0xA7A7A7,
		0xA8A8A8, 0xA9A9A9, 0xAAAAAA, 0xABABAB, 0xACACAC, 0xADADAD, 0xAEAEAE, 0xAFAFAF,
		0xB0B0B0, 0xB1B1B1, 0xB2B2B2, 0xB3B3B3, 0xB4B4B4, 0xB5B5B5, 0xB6B6B6, 0xB7B7B7,
		0xB8B8B8, 0xB9B9B9, 0xBABABA, 0xBBBBBB, 0xBCBCBC, 0xBDBDBD, 0xBEBEBE, 0xBFBFBF,
		0xC0C0C0, 0xC1C1C1, 0xC2C2C2, 0xC3C3C3, 0xC4C4C4, 0xC5C5C5, 0xC6C6C6, 0xC7C7C7,
		0xC8C8C8, 0xC9C9C9, 0xCACACA, 0xCBCBCB, 0xCCCCCC, 0xCDCDCD, 0xCECECE, 0xCFCFCF,
		0xD0D0D0, 0xD1D1D1, 0xD2D2D2, 0xD3D3D3, 0xD4D4D4, 0xD5D5D5, 0xD6D6D6, 0xD7D7D7,
		0xD8D8D8, 0xD9D9D9, 0xDADADA, 0xDBDBDB, 0xDCDCDC, 0xDDDDDD, 0xDEDEDE, 0xDFDFDF,
		0xE0E0E0, 0xE1E1E1, 0xE2E2E2, 0xE3E3E3, 0xE4E4E4, 0xE5E5E5, 0xE6E6E6, 0xE7E7E7,
		0xE8E8E8, 0xE9E9E9, 0xEAEAEA, 0xEBEBEB, 0xECECEC, 0xEDEDED, 0xEEEEEE, 0xEFEFEF,
		0xF0F0F0, 0xF1F1F1, 0xF2F2F2, 0xF3F3F3, 0xF4F4F4, 0xF5F5F5, 0xF6F6F6, 0xF7F7F7,
		0xF8F8F8, 0xF9F9F9, 0xFAFAFA, 0xFBFBFB, 0xFCFCFC, 0xFDFDFD, 0xFEFEFE, 0xFFFFFF,
	},
	Segments = {
		{ Frames = 15, Size = 120891, Raw = 1426365, B64 = 161188, Urls = { "https://raw.githubusercontent.com/Alaqrabaty-Soveti/NBHT-Intro-Assets/main/NBHT_grad_01_90659b4837.txt" } },
		{ Frames = 30, Size = 324787, Raw = 2852730, B64 = 433052, Urls = { "https://raw.githubusercontent.com/Alaqrabaty-Soveti/NBHT-Intro-Assets/main/NBHT_grad_02_8d88dc020a.txt" } },
		{ Frames = 60, Size = 517131, Raw = 5705460, B64 = 689508, Urls = { "https://raw.githubusercontent.com/Alaqrabaty-Soveti/NBHT-Intro-Assets/main/NBHT_grad_03_cc1b87a270.txt" } },
		{ Frames = 60, Size = 442529, Raw = 5705460, B64 = 590040, Urls = { "https://raw.githubusercontent.com/Alaqrabaty-Soveti/NBHT-Intro-Assets/main/NBHT_grad_04_0d22f082a1.txt" } },
		{ Frames = 60, Size = 407306, Raw = 5705460, B64 = 543076, Urls = { "https://raw.githubusercontent.com/Alaqrabaty-Soveti/NBHT-Intro-Assets/main/NBHT_grad_05_1f12c14833.txt" } },
		{ Frames = 43, Size = 321312, Raw = 4088913, B64 = 428416, Urls = { "https://raw.githubusercontent.com/Alaqrabaty-Soveti/NBHT-Intro-Assets/main/NBHT_grad_06_ae8f121a8c.txt" } },
	},
	Audio = { Name = "NBHT_IntroAudio_ceab2d7633.mp3", Size = 286181, B64 = 381576, Urls = { "https://raw.githubusercontent.com/Alaqrabaty-Soveti/NBHT-Intro-Assets/main/NBHT_audio_ceab2d7633.txt" } }, -- synchronized original intro audio
	HD = { Name = "NBHT_IntroHD_70f1ee937c", Size = 995482, Width = 1280, Height = 720, Duration = 17.833333, Pieces = {
		{ Name = "NBHT_IntroHD_70f1ee937c_1.webm", Start = 0.0, Length = 2.0, Frames = 60, Size = 135861, Parts = { { Size = 135861, B64 = 181148, Urls = { "https://raw.githubusercontent.com/Alaqrabaty-Soveti/NBHT-Intro-Assets/main/NBHT_hd_70f1ee937c_p1.txt" } } } },
		{ Name = "NBHT_IntroHD_70f1ee937c_2.webm", Start = 2.0, Length = 4.0, Frames = 120, Size = 248379, Parts = { { Size = 248379, B64 = 331172, Urls = { "https://raw.githubusercontent.com/Alaqrabaty-Soveti/NBHT-Intro-Assets/main/NBHT_hd_70f1ee937c_p2.txt" } } } },
		{ Name = "NBHT_IntroHD_70f1ee937c_3.webm", Start = 6.0, Length = 8.0, Frames = 240, Size = 420496, Parts = { { Size = 420496, B64 = 560664, Urls = { "https://raw.githubusercontent.com/Alaqrabaty-Soveti/NBHT-Intro-Assets/main/NBHT_hd_70f1ee937c_p3.txt" } } } },
		{ Name = "NBHT_IntroHD_70f1ee937c_4.webm", Start = 14.0, Length = 3.833333, Frames = 115, Size = 190746, Parts = { { Size = 190746, B64 = 254328, Urls = { "https://raw.githubusercontent.com/Alaqrabaty-Soveti/NBHT-Intro-Assets/main/NBHT_hd_70f1ee937c_p4.txt" } } } },
	} },
}

local function build(info: any)
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local AssetService = game:GetService("AssetService")
	local EncodingService = game:GetService("EncodingService")
	local TweenService = game:GetService("TweenService")
	local ContentProvider = game:GetService("ContentProvider")

	local readu8 = buffer.readu8
	local writeu8 = buffer.writeu8
	local writeu32 = buffer.writeu32
	local bufferCopy = buffer.copy
	local band = bit32.band
	local rshift = bit32.rshift
	local lshift = bit32.lshift

	local W: number = info.Width
	local H: number = info.Height
	local fps: number = info.FPS
	local frameCount: number = info.FrameCount
	local duration = frameCount / fps
	local aspectRatio: number = info.AspectRatio
	local maskBytes: number = info.MaskBytes
	local pieces: { { number } } = info.Pieces
	local nPieces = #pieces
	local segments: { any } = info.Segments
	local segCount = #segments
	local nBits = H * nPieces
	local RAMP = "rbxasset://textures/ui/LuaApp/graphic/gradient_0_100.png" -- white, alpha 0 (top) -> 1 (bottom)
	local SYNC_TOLERANCE = 0.12
	local ROWS_PER_SLICE = 24 -- GUI rows built per frame (keeps the game responsive)

	assert(maskBytes == (nBits + 7) // 8, "bad video info")
	do
		local total = 0
		for _, s in segments do
			total += s.Frames
		end
		assert(total == frameCount, "bad segment table")
	end

	-- colours
	local palette = table.create(256, 0xFF000000) -- RGBA (little-endian) for EditableImage
	local colors: { Color3 } = table.create(256)
	for i, rgb in info.Palette do
		local r, g, b = rshift(rgb, 16), band(rshift(rgb, 8), 0xFF), band(rgb, 0xFF)
		palette[i] = r + g * 0x100 + b * 0x10000 + 0xFF000000
		colors[i] = Color3.fromRGB(r, g, b)
	end
	for i = #colors + 1, 256 do
		colors[i] = colors[1]
	end

	-- set bits of every mask byte (0-based), and where every row-piece lives in the frame
	local bitsOf: { { number } } = table.create(256)
	for v = 0, 255 do
		local list = {}
		for bit = 0, 7 do
			if band(v, lshift(1, bit)) ~= 0 then
				table.insert(list, bit)
			end
		end
		bitsOf[v + 1] = list
	end
	local destOffset: { number } = table.create(nBits, 0)
	local destCount: { number } = table.create(nBits, 0)
	for y = 0, H - 1 do
		for p, piece in pieces do
			destOffset[y * nPieces + p] = y * W + piece[1]
			destCount[y * nPieces + p] = piece[2]
		end
	end

	-- ready-made keypoints for every (piece length, position, palette colour), built once
	local keypoints: { [number]: { { ColorSequenceKeypoint } } }? = nil
	local function getKeypoints()
		if keypoints == nil then
			local made = {}
			for _, piece in pieces do
				local count = piece[2]
				if made[count] == nil then
					local byPosition = table.create(count)
					for k = 0, count - 1 do
						local t = k / (count - 1)
						local row = table.create(256)
						for c = 1, 256 do
							row[c] = ColorSequenceKeypoint.new(t, colors[c])
						end
						byPosition[k + 1] = row
					end
					made[count] = byPosition
				end
			end
			keypoints = made
		end
		return keypoints :: { [number]: { { ColorSequenceKeypoint } } }
	end

	------------------------------------------------------------------
	-- downloads (shared by every player): segment k -> compressed buffer
	------------------------------------------------------------------
	local compressed: { [number]: buffer } = {}
	local failedAt: number? = nil -- first segment that could not be downloaded
	local downloading = false
	local livePlayers = 0
	local lastError = ""

	local function httpGet(url: string): string
		return (game :: any):HttpGet(url)
	end

	local function fetchSegment(k: number): buffer?
		local s = segments[k]
		for attempt = 1, 4 do
			for _, url in s.Urls do
				local ok, body = pcall(httpGet, url)
				if ok and type(body) == "string" and #body == s.B64 then
					local okDecode, data = pcall(function()
						return EncodingService:Base64Decode(buffer.fromstring(body))
					end)
					if okDecode and typeof(data) == "buffer" and buffer.len(data) == s.Size then
						return data
					end
					lastError = "part " .. k .. " is damaged"
				elseif ok then
					lastError = "part " .. k .. " has the wrong size (" .. (if type(body) == "string" then tostring(#body) else type(body)) .. ")"
				else
					lastError = "part " .. k .. ": " .. tostring(body)
				end
				if livePlayers <= 0 then
					return nil
				end
			end
			task.wait(attempt * 0.75)
		end
		return nil
	end

	local function startDownloads()
		if downloading or failedAt ~= nil then
			return
		end
		downloading = true
		task.spawn(function()
			for k = 1, segCount do
				if compressed[k] == nil then
					if livePlayers <= 0 then
						break
					end
					local data = fetchSegment(k)
					if data == nil then
						if livePlayers > 0 then
							failedAt = k
							warn("[Video] download stopped: " .. lastError)
						end
						break
					end
					compressed[k] = data
				end
			end
			downloading = false
		end)
	end

	------------------------------------------------------------------
	-- executor file functions (writefile + getcustomasset): the video's own sound
	-- and the HD video are downloaded once, saved on the phone, reused next time.
	------------------------------------------------------------------
	local fileApi: any = nil
	local function getFileApi(): any?
		if fileApi == nil then
			-- read through a tiny separate chunk (no getfenv: keeps this script fast)
			local ok, fns = pcall(function()
				local chunk = (loadstring :: any)("return { getcustomasset or getsynasset, writefile, isfile, readfile }")
				return if chunk then chunk() else nil
			end)
			local f: any = if ok and type(fns) == "table" then fns else {}
			fileApi = { getAsset = f[1], writeFile = f[2], isFile = f[3], readFile = f[4] }
		end
		local api = fileApi
		if type(api.getAsset) == "function" and type(api.writeFile) == "function" then
			return api
		end
		return nil
	end

	local function isSaved(api: any, name: string, size: number): boolean
		local ok, result = pcall(function()
			return type(api.isFile) == "function" and type(api.readFile) == "function" and api.isFile(name) and #api.readFile(name) == size
		end)
		return ok and result == true
	end

	-- downloads Base64 parts and saves them as one file
	local function downloadToFile(api: any, name: string, size: number, parts: { any }): boolean
		local chunks = table.create(#parts)
		for k, part in parts do
			local got: string? = nil
			for attempt = 1, 3 do
				for _, url in part.Urls do
					local ok, body = pcall(httpGet, url)
					if ok and type(body) == "string" and #body == part.B64 then
						local okDecode, decoded = pcall(function()
							return EncodingService:Base64Decode(buffer.fromstring(body))
						end)
						if okDecode and typeof(decoded) == "buffer" and buffer.len(decoded) == part.Size then
							got = buffer.tostring(decoded)
							break
						end
					end
				end
				if got ~= nil then
					break
				end
				task.wait(attempt)
			end
			if got == nil then
				return false
			end
			chunks[k] = got
		end
		local data = table.concat(chunks)
		if #data ~= size then
			return false
		end
		local okWrite = pcall(api.writeFile, name, data)
		return okWrite
	end

	local audioInfo: any = info.Audio
	local audioContent: string? = nil
	local audioState = "idle" -- idle | loading | ready | failed

	local function loadAudio()
		if audioState ~= "idle" or audioInfo == nil then
			return
		end
		local api = getFileApi()
		if api == nil then
			audioState = "failed"
			warn("[Video] this executor cannot play custom sounds (no getcustomasset/writefile), the video plays without sound")
			return
		end
		audioState = "loading"
		task.spawn(function()
			local name: string = audioInfo.Name
			if not isSaved(api, name, audioInfo.Size) then
				local parts = { { Size = audioInfo.Size, B64 = audioInfo.B64, Urls = audioInfo.Urls } }
				if not downloadToFile(api, name, audioInfo.Size, parts) then
					audioState = "failed"
					warn("[Video] the sound could not be downloaded, the video plays without sound")
					return
				end
			end
			local okAsset, id = pcall(api.getAsset, name)
			if okAsset and type(id) == "string" and id ~= "" then
				audioContent = id
				audioState = "ready"
			else
				audioState = "failed"
				warn("[Video] getcustomasset failed: " .. tostring(id))
			end
		end)
	end

	-- HD: the real video (VideoFrame, 720p = the most Roblox plays), cut into pieces
	-- that are saved as .webm files. The first piece is tiny, so the HD picture starts
	-- after a moment, and every next piece downloads while the one before it plays.
	-- Saved pieces are reused next time (nothing to download).
	local hdInfo: any = info.HD
	local hdPieces: { any } = if hdInfo then hdInfo.Pieces else {}
	local pieceCount = #hdPieces
	local hdBroken = false -- VideoFrame could not play a piece on this phone
	local pieceState: { string } = table.create(pieceCount, "idle") -- idle | loading | ready | failed
	local pieceContent: { [number]: string } = {}
	local pieceSaved: { [number]: boolean } = {}

	local function hdMarker(): string
		return hdInfo.Name .. ".failed"
	end

	local function hdUsable(): boolean -- executor can save files and HD did not fail before on this phone
		local api = getFileApi()
		if api == nil or hdInfo == nil or pieceCount == 0 then
			return false
		end
		local okMarker, failedBefore = pcall(function()
			return type(api.isFile) == "function" and api.isFile(hdMarker())
		end)
		return not (okMarker and failedBefore == true)
	end

	local function isPieceSaved(k: number): boolean
		if pieceSaved[k] == nil then
			local api = getFileApi()
			pieceSaved[k] = api ~= nil and isSaved(api, hdPieces[k].Name, hdPieces[k].Size)
		end
		return pieceSaved[k] == true
	end

	local function isHDSaved(): boolean
		if pieceCount == 0 then
			return false
		end
		for k = 1, pieceCount do
			if not isPieceSaved(k) then
				return false
			end
		end
		return true
	end

	-- makes piece k playable (downloads and saves it the first time); waits until done
	local function loadPiece(k: number): boolean
		while pieceState[k] == "loading" do
			task.wait()
		end
		if pieceState[k] == "ready" then
			return true
		end
		local api = getFileApi()
		if api == nil then
			pieceState[k] = "failed"
			return false
		end
		pieceState[k] = "loading"
		local piece = hdPieces[k]
		if not isPieceSaved(k) then
			if not downloadToFile(api, piece.Name, piece.Size, piece.Parts) then
				pieceState[k] = "failed"
				warn("[Video] HD piece " .. k .. " could not be downloaded (will try again)")
				return false
			end
			pieceSaved[k] = true
		end
		local okAsset, id = pcall(api.getAsset, piece.Name)
		if okAsset and type(id) == "string" and id ~= "" then
			pieceContent[k] = id
			pieceState[k] = "ready"
			return true
		end
		pieceState[k] = "failed"
		warn("[Video] getcustomasset failed for the HD video: " .. tostring(id))
		return false
	end

	-- downloads the pieces in playing order (the sound and piece 1 first, together)
	local hdChainRunning = false
	local function startHDChain()
		if hdChainRunning or pieceCount == 0 or hdBroken then
			return
		end
		hdChainRunning = true
		task.spawn(function()
			for round = 1, 2 do
				for k = 1, pieceCount do
					if hdBroken then
						break
					end
					if k == 2 and round == 1 and audioState == "loading" then
						local t0 = os.clock()
						while audioState == "loading" and os.clock() - t0 < 4 do
							task.wait(0.05)
						end
					end
					if pieceState[k] ~= "ready" then
						loadPiece(k)
					end
				end
			end
			hdChainRunning = false
		end)
	end

	local function rememberHDFailed()
		hdBroken = true
		local api = getFileApi()
		if api then
			pcall(api.writeFile, hdMarker(), "VideoFrame did not load this file on this phone")
		end
	end

	local Video = {}
	Video.Failed = false
	Video.Info = {
		Width = W,
		Height = H,
		FPS = fps,
		FrameCount = frameCount,
		Duration = duration,
		AspectRatio = aspectRatio,
	}
	function Video.DownloadProgress(): number -- 0..1
		local n = 0
		for k = 1, segCount do
			if compressed[k] ~= nil then
				n += 1
			end
		end
		return n / segCount
	end

	local function newGradient(parent: Instance?, options: any?): any
		assert(parent ~= nil, "Video.new: parent is nil")
		local opts = options or {}
		local fit = opts.Fit or "Contain"
		local loop = opts.Loop == true
		local smooth = opts.Smooth ~= false
		local renderMode = opts.RenderMode or "Auto"
		local baseZ = opts.ZIndex or 1

		local finishedEvent = Instance.new("BindableEvent")
		local readyEvent = Instance.new("BindableEvent")
		local player = {
			Finished = finishedEvent.Event,
			Ready = readyEvent.Event,
			IsReady = false,
			IsPlaying = false,
			IsBuffering = false,
			TimePosition = 0,
			Duration = duration,
			Mode = "",
			Sound = nil :: Sound?,
		}
		livePlayers += 1
		startDownloads()

		------------------------------------------------------------
		-- decoder: every frame = change mask + new colours of the changed pieces
		------------------------------------------------------------
		local indices = buffer.create(W * H)
		local pixels: buffer? = nil
		local dirty = buffer.create(nBits)
		local dirtyList: { number } = table.create(nBits, 0)
		local dirtyCount = 0
		local frame, seg, segFrame, dataPos = 0, 1, 0, 0
		local raw: buffer? = nil
		local destroyed = false

		local function openSegment(): boolean
			local c = compressed[seg]
			if c == nil then
				return false
			end
			local d = EncodingService:DecompressBuffer(c, Enum.CompressionAlgorithm.Zstd)
			assert(buffer.len(d) == segments[seg].Raw, "video data is corrupted")
			raw = d
			segFrame = 0
			dataPos = segments[seg].Frames * maskBytes
			return true
		end

		-- decodes the next frame; false = its data is not downloaded (yet)
		local function step(): boolean
			if seg > segCount then
				return false
			end
			if raw == nil and not openSegment() then
				return false
			end
			local d = raw :: buffer
			local maskBase = segFrame * maskBytes
			local pos = dataPos
			local px = pixels
			for byte = 0, maskBytes - 1 do
				local m = readu8(d, maskBase + byte)
				if m ~= 0 then
					local first = byte * 8 + 1
					for _, bit in bitsOf[m + 1] do
						local i = first + bit
						local dest, count = destOffset[i], destCount[i]
						bufferCopy(indices, dest, d, pos, count)
						if px then
							for j = 0, count - 1 do
								writeu32(px, (dest + j) * 4, palette[readu8(d, pos + j) + 1])
							end
						end
						pos += count
						if readu8(dirty, i - 1) == 0 then
							writeu8(dirty, i - 1, 1)
							dirtyCount += 1
							dirtyList[dirtyCount] = i
						end
					end
				end
			end
			dataPos = pos
			frame += 1
			segFrame += 1
			if segFrame >= segments[seg].Frames then
				assert(pos == buffer.len(d), "video data is corrupted")
				raw = nil
				seg += 1
			end
			return true
		end

		local function rewind()
			frame, seg, segFrame, dataPos = 0, 1, 0, 0
			raw = nil
		end

		------------------------------------------------------------
		-- container + fit
		------------------------------------------------------------
		local container = Instance.new("Frame")
		container.Name = "Video"
		container.BackgroundTransparency = 1
		container.BorderSizePixel = 0
		container.Size = UDim2.fromScale(1, 1)
		container.ClipsDescendants = true
		container.ZIndex = baseZ

		local canvas = Instance.new("Frame")
		canvas.Name = "Canvas"
		canvas.BackgroundTransparency = 1
		canvas.BorderSizePixel = 0
		canvas.AnchorPoint = Vector2.new(0.5, 0.5)
		canvas.Position = UDim2.fromScale(0.5, 0.5)
		canvas.Size = UDim2.fromScale(1, 1)
		canvas.ZIndex = baseZ
		canvas.Parent = container

		local fitConnection: RBXScriptConnection? = nil
		if fit == "Cover" then
			local function updateCover()
				local size = container.AbsoluteSize
				if size.X <= 0 or size.Y <= 0 then
					return
				end
				local w, h = size.X, size.X / aspectRatio
				if h < size.Y then
					h = size.Y
					w = size.Y * aspectRatio
				end
				canvas.Size = UDim2.fromOffset(math.ceil(w), math.ceil(h))
			end
			fitConnection = container:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateCover)
			updateCover()
		elseif fit ~= "Stretch" then
			local constraint = Instance.new("UIAspectRatioConstraint")
			constraint.AspectRatio = aspectRatio
			constraint.Parent = canvas
		end

		------------------------------------------------------------
		-- renderer 1: EditableImage (sharpest, most games block it)
		------------------------------------------------------------
		local present: () -> () = function() end
		local renderReady = false
		local screenObject: GuiObject? = nil -- hidden until the first picture is drawn

		local function clearDirty()
			for n = 1, dirtyCount do
				writeu8(dirty, dirtyList[n] - 1, 0)
			end
			dirtyCount = 0
		end

		local function createImageRenderer(): (boolean, string?)
			local ok, result = pcall(function()
				return AssetService:CreateEditableImage({ Size = Vector2.new(W, H) })
			end)
			if not ok then
				return false, tostring(result)
			end
			local image = result :: EditableImage?
			if image == nil then
				return false, "not enough memory for an EditableImage"
			end
			local px = buffer.create(W * H * 4)
			for o = 0, W * H * 4 - 4, 4 do
				writeu32(px, o, 0xFF000000)
			end
			local size = Vector2.new(W, H)
			local okWrite, writeError = pcall(function()
				image:WritePixelsBuffer(Vector2.zero, size, px)
				return true
			end)
			if not okWrite then
				pcall(function()
					image:Destroy()
				end)
				return false, tostring(writeError)
			end
			pixels = px
			local label = Instance.new("ImageLabel")
			label.Name = "Screen"
			label.Size = UDim2.fromScale(1, 1)
			label.BackgroundTransparency = 1
			label.ImageContent = Content.fromObject(image)
			label.ZIndex = baseZ
			label.Visible = false
			label.Parent = canvas
			screenObject = label
			present = function()
				clearDirty()
				image:WritePixelsBuffer(Vector2.zero, size, px)
			end
			renderReady = true
			return true, nil
		end

		------------------------------------------------------------
		-- renderer 2: gradient strips (works in every game)
		--   row y = white Frames whose UIGradient keypoints are the pixel
		--   colours (Roblox blends them left to right). Smooth: on top of
		--   every row an ImageLabel with a transparent->white ramp texture
		--   shows the next row, so rows also blend top to bottom.
		--   Only pieces that changed are rebuilt.
		------------------------------------------------------------
		local function createGradientRenderer()
			local kp = getKeypoints()
			local scratch: { [number]: { ColorSequenceKeypoint } } = {}
			for count in kp do
				scratch[count] = table.create(count)
			end
			local bases: { UIGradient } = table.create(nBits)
			local overs: { UIGradient } = table.create(nBits)

			present = function()
				for n = 1, dirtyCount do
					local i = dirtyList[n]
					writeu8(dirty, i - 1, 0)
					local start = destOffset[i]
					local count = destCount[i]
					local byPosition = kp[count]
					local list = scratch[count]
					for k = 1, count do
						list[k] = byPosition[k][readu8(indices, start + k - 1) + 1]
					end
					local sequence = ColorSequence.new(list)
					bases[i].Color = sequence
					if smooth and i > nPieces then
						overs[i - nPieces].Color = sequence
					end
				end
				dirtyCount = 0
			end

			-- build the GUI a few rows per frame so the screen stays responsive
			task.spawn(function()
				local strips = Instance.new("Frame")
				strips.Name = "Strips"
				strips.BackgroundTransparency = 1
				strips.BorderSizePixel = 0
				strips.Size = UDim2.fromScale(1, 1)
				strips.ZIndex = baseZ
				strips.Visible = false
				local white = Color3.new(1, 1, 1)
				for y = 0, H - 1 do
					local top = if y == 0 then 0 else (y + 0.5) / H
					local bottom = if y == H - 1 then 1 else (y + 1.5) / H
					for p, piece in pieces do
						local x0 = piece[1] / (W - 1)
						local width = (piece[2] - 1) / (W - 1)
						local f = Instance.new("Frame")
						f.BorderSizePixel = 0
						f.BackgroundColor3 = white
						f.Position = UDim2.fromScale(x0, top)
						f.Size = UDim2.new(width, 1, bottom - top, 1) -- 1 pixel overlap hides thin gaps
						f.ZIndex = baseZ
						local g = Instance.new("UIGradient")
						g.Parent = f
						f.Parent = strips
						bases[y * nPieces + p] = g
						if smooth and y < H - 1 then
							local o = Instance.new("ImageLabel")
							o.BackgroundTransparency = 1
							o.BorderSizePixel = 0
							o.Image = RAMP
							o.Position = UDim2.fromScale(x0, (y + 0.5) / H)
							o.Size = UDim2.new(width, 1, 1 / H, 1)
							o.ZIndex = baseZ + 1
							local og = Instance.new("UIGradient")
							og.Parent = o
							o.Parent = strips
							overs[y * nPieces + p] = og
						end
					end
					if y % ROWS_PER_SLICE == ROWS_PER_SLICE - 1 then
						task.wait()
						if destroyed then
							strips:Destroy()
							return
						end
					end
				end
				if destroyed then
					strips:Destroy()
					return
				end
				strips.Parent = canvas
				screenObject = strips
				renderReady = true
			end)
		end

		if renderMode ~= "Gradient" then
			local okImage, imageError = createImageRenderer()
			if okImage then
				player.Mode = "EditableImage"
			elseif renderMode == "EditableImage" then
				warn("[Video] EditableImage is not allowed in this game (" .. tostring(imageError) .. "), using Gradient mode.")
			end
		end
		if player.Mode == "" then
			player.Mode = "Gradient"
			createGradientRenderer()
		end

		------------------------------------------------------------
		-- sound (optional): the video's own sound (Audio = true) or an uploaded SoundId.
		-- The picture never waits for the sound: the sound joins at the current time.
		------------------------------------------------------------
		local sound: Sound? = nil
		local soundStarted = false
		local wantsAudio = opts.Audio == true and audioInfo ~= nil
		local function makeSound(id: string)
			local s = Instance.new("Sound")
			s.Name = "VideoSound"
			s.SoundId = id
			s.Volume = opts.Volume or 1
			s.Parent = container
			sound = s
			soundStarted = false
			player.Sound = s
			task.spawn(function()
				pcall(function()
					ContentProvider:PreloadAsync({ s })
				end)
			end)
		end
		if opts.SoundId ~= nil and opts.SoundId ~= 0 and opts.SoundId ~= "" then
			local id = tostring(opts.SoundId)
			makeSound(if string.find(id, "://", 1, true) then id else "rbxassetid://" .. id)
		elseif wantsAudio then
			loadAudio()
		end

		container.Parent = parent

		------------------------------------------------------------
		-- playback
		------------------------------------------------------------
		local connection: RBXScriptConnection? = nil
		local startClock = 0
		local pausedAt: number? = nil
		local started = false -- first frame of this Play() is on screen
		local buffering = false

		local function stopLoop()
			local c = connection
			if c then
				c:Disconnect()
				connection = nil
			end
		end

		local function finish()
			player.IsPlaying = false
			finishedEvent:Fire()
		end

		local function setBuffering(on: boolean)
			if buffering == on then
				return
			end
			buffering = on
			player.IsBuffering = on
			local snd = sound
			if snd and soundStarted then
				if on then
					snd:Pause()
				else
					snd:Resume()
				end
			end
		end

		-- starts the sound at video time t (the sound may arrive later than the picture)
		local function startSound(t: number)
			local snd = sound
			if snd and snd.IsLoaded and t < duration - 0.25 then
				snd.TimePosition = t
				snd:Play()
				soundStarted = true
			end
		end

		local function onFrame()
			local now = os.clock()
			if not started then
				-- wait for the GUI and the first part of the video (never for the sound)
				if failedAt == 1 then
					if not loop then
						stopLoop()
						finish()
					end
					return
				end
				if not renderReady or compressed[1] == nil then
					return
				end
				rewind()
				if not step() then
					return
				end
				present()
				started = true
				startClock = now
				startSound(0)
				if not player.IsReady then
					player.IsReady = true
					local so = screenObject
					if so then
						so.Visible = true
					end
					readyEvent:Fire()
				end
				return
			end

			local t = now - startClock
			if sound == nil and wantsAudio and audioContent ~= nil then
				makeSound(audioContent :: string)
			end
			local snd = sound
			if snd and not soundStarted and not buffering then
				startSound(t)
			end
			if snd and soundStarted and snd.IsPlaying and not buffering then
				local audioTime = snd.TimePosition
				if math.abs(audioTime - t) > SYNC_TOLERANCE then
					startClock = now - audioTime
					t = audioTime
				end
			end
			local target = math.min(math.floor(t * fps) + 1, frameCount)
			local stepped, ended = false, false
			while frame < target do
				if not step() then
					local f = failedAt
					if seg > segCount or (f ~= nil and seg >= f) then
						ended = true -- the rest is missing: treat this as the end
					else
						-- data not here yet: hold the picture (and the clock) on this frame
						startClock = now - (frame - 0.5) / fps
						t = (frame - 0.5) / fps
						setBuffering(true)
					end
					break
				end
				stepped = true
				setBuffering(false)
			end
			if stepped then
				present()
			end
			player.TimePosition = math.min(t, duration)
			if ended or t >= duration then
				if loop then
					rewind()
					startClock = now
					setBuffering(false)
					if snd then
						snd:Stop()
						soundStarted = false
						startSound(0)
					end
				else
					stopLoop()
					if snd then
						snd:Stop()
						soundStarted = false
					end
					finish()
				end
			end
		end

		local function startLoop()
			stopLoop()
			player.IsPlaying = true
			connection = RunService.PreRender:Connect(function()
				local ok, err = pcall(onFrame :: any)
				if not ok then
					warn("[Video] stopped because of an error: " .. tostring(err))
					stopLoop()
					local snd = sound
					if snd then
						snd:Stop()
						soundStarted = false
					end
					finish()
				end
			end)
		end

		function player.Play(_self)
			if destroyed then
				return
			end
			stopLoop()
			pausedAt = nil
			started = false
			buffering = false
			player.IsBuffering = false
			player.TimePosition = 0
			local snd = sound
			if snd then
				snd:Stop()
				soundStarted = false
			end
			startLoop()
		end

		function player.Pause(_self)
			if connection == nil or destroyed then
				return
			end
			stopLoop()
			pausedAt = os.clock() - startClock
			player.IsPlaying = false
			local snd = sound
			if snd and soundStarted then
				snd:Pause()
			end
		end

		function player.Resume(_self)
			local at = pausedAt
			if at == nil or destroyed then
				return
			end
			pausedAt = nil
			startClock = os.clock() - at
			local snd = sound
			if snd and soundStarted and started and not buffering then
				snd:Resume()
			end
			startLoop()
		end

		function player.Stop(_self)
			if destroyed then
				return
			end
			local wasActive = connection ~= nil or pausedAt ~= nil
			stopLoop()
			pausedAt = nil
			started = false
			local snd = sound
			if snd then
				snd:Stop()
				soundStarted = false
			end
			player.TimePosition = 0
			if wasActive then
				finish()
			end
		end

		function player.Destroy(_self)
			if destroyed then
				return
			end
			local wasActive = connection ~= nil or pausedAt ~= nil
			destroyed = true
			livePlayers -= 1
			stopLoop()
			pausedAt = nil
			local fc = fitConnection
			if fc then
				fc:Disconnect()
			end
			local snd = sound
			if snd then
				snd:Stop()
			end
			container:Destroy()
			raw = nil
			if wasActive then
				finish()
			end
		end

		return player
	end

	------------------------------------------------------------------
	-- HD player: the pieces play one after another in VideoFrames (720p, 30 fps).
	-- The next piece waits loaded behind the current one, starts just before the
	-- cut and takes over as soon as it moves.
	-- Sound: the saved mp3 (exact volume). It is the clock: the picture meets it at
	-- every cut, so they never drift apart.
	-- First run: starts as soon as piece 1 (and the sound) are downloaded.
	-- VideoFrame does not work on this phone -> normal quality (remembered).
	------------------------------------------------------------------
	local function newHD(parent: Instance?, opts: any): any
		assert(parent ~= nil, "Video.new: parent is nil")
		local baseZ = opts.ZIndex or 1
		local loop = opts.Loop == true
		local wantsAudio = opts.Audio == true and audioInfo ~= nil
		local single = pieceCount == 1
		local hdDuration: number = hdInfo.Duration or duration
		local readyEvent = Instance.new("BindableEvent")
		local finishedEvent = Instance.new("BindableEvent")
		local p: any = {
			Finished = finishedEvent.Event,
			Ready = readyEvent.Event,
			IsReady = false,
			IsPlaying = false,
			IsBuffering = false,
			TimePosition = 0,
			Duration = hdDuration,
			Mode = "HD (loading)",
			Sound = nil :: Sound?,
		}

		local holder = Instance.new("Frame")
		holder.Name = "Video"
		holder.BackgroundTransparency = 1
		holder.BorderSizePixel = 0
		holder.Size = UDim2.fromScale(1, 1)
		holder.ClipsDescendants = true
		holder.ZIndex = baseZ
		holder.Parent = parent

		-- every piece is drawn inside this box, which gets the Fit size
		local box = Instance.new("Frame")
		box.Name = "HD"
		box.BackgroundTransparency = 1
		box.BorderSizePixel = 0
		box.AnchorPoint = Vector2.new(0.5, 0.5)
		box.Position = UDim2.fromScale(0.5, 0.5)
		box.Size = UDim2.fromScale(1, 1)
		box.ZIndex = baseZ + 5 -- above the normal-quality strips (only used when HD fails)
		box.Parent = holder

		local ratio = hdInfo.Width / hdInfo.Height
		local fit = opts.Fit or "Contain"
		local fitConnection: RBXScriptConnection? = nil
		if fit == "Cover" then
			local function update()
				local size = holder.AbsoluteSize
				if size.X <= 0 or size.Y <= 0 then
					return
				end
				local w, h = size.X, size.X / ratio
				if h < size.Y then
					h = size.Y
					w = size.Y * ratio
				end
				box.Size = UDim2.fromOffset(math.ceil(w), math.ceil(h))
			end
			fitConnection = holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
			update()
		elseif fit ~= "Stretch" then
			local constraint = Instance.new("UIAspectRatioConstraint")
			constraint.AspectRatio = ratio
			constraint.Parent = box
		end

		local grad: any = nil
		local destroyed, playing = false, false
		local cur: VideoFrame? = nil -- the piece on screen
		local curK = 0
		local nxt: VideoFrame? = nil -- the next piece, loaded and hidden
		local nxtK = 0
		local nxtPlayAt: number? = nil -- os.clock() of nxt:Play()
		local verified = false -- piece 1 loaded in a VideoFrame: HD works on this phone
		local restart = false -- Play() again: back to piece 1
		local parked = false -- the piece on screen stopped on its last picture, waiting for the cut
		local parkedAt = 0
		local holding = false -- parked and the next piece is not ready yet (the sound waits too)
		local lead = 0.1 -- a VideoFrame needs this long to start moving (learned)
		local lastT, lastMove = -1, 0
		local sound: Sound? = nil
		local soundStarted = false
		local driftSince: number? = nil
		local connection: RBXScriptConnection? = nil

		local function markReady()
			if not p.IsReady and not destroyed then
				p.IsReady = true
				readyEvent:Fire()
			end
		end

		local function startGradient()
			if grad ~= nil or destroyed then
				return
			end
			local g = newGradient(holder, {
				Fit = opts.Fit,
				Loop = loop,
				Smooth = opts.Smooth,
				RenderMode = opts.RenderMode,
				Audio = opts.Audio,
				SoundId = opts.SoundId,
				Volume = opts.Volume,
				ZIndex = baseZ,
			})
			grad = g
			p.Mode = "Gradient"
			g.Ready:Connect(markReady)
			g.Finished:Connect(function()
				if grad == g and not destroyed and not loop and p.IsPlaying then
					p.IsPlaying = false
					finishedEvent:Fire()
				end
			end)
			if playing then
				g:Play()
			end
		end

		local function nextPiece(k: number): number?
			if k < pieceCount then
				return k + 1
			end
			if loop and not single then
				return 1
			end
			return nil
		end

		local function pieceLen(k: number, v: VideoFrame): number
			local len: number = hdPieces[k].Length
			local real = v.TimeLength
			if real > 0 and real < len then
				len = real
			end
			return len
		end

		local function newFrame(k: number): VideoFrame
			local v = Instance.new("VideoFrame")
			v.Name = "Piece" .. k
			v.BackgroundTransparency = 1
			v.BorderSizePixel = 0
			v.Size = UDim2.fromScale(1, 1)
			v.ZIndex = baseZ + 4 -- behind the piece on screen until its cut (kept visible so it is drawn at once)
			v.Looped = single and loop
			v.Volume = 0 -- the sound comes from the saved mp3
			pcall(function()
				local best: EnumItem? = nil
				for _, item in Enum.VideoSampleSize:GetEnumItems() do
					if best == nil or item.Value > (best :: EnumItem).Value then
						best = item
					end
				end
				if best then
					(v :: any).MaximumResolution = best
				end
			end)
			v.Video = pieceContent[k]
			v.Parent = box
			return v
		end

		local function syncSound(T: number)
			if sound == nil and wantsAudio and audioContent ~= nil then
				local s = Instance.new("Sound")
				s.Name = "VideoSound"
				s.SoundId = audioContent :: string
				s.Volume = opts.Volume or 1
				s.Looped = loop
				s.Parent = holder
				sound = s
				soundStarted = false
				p.Sound = s
			end
			local s = sound
			if s == nil then
				return
			end
			if not playing or holding or restart then
				if soundStarted and s.IsPlaying then
					s:Pause()
				end
				return
			end
			if not soundStarted then
				if s.IsLoaded and (loop or T < hdDuration - 0.25) then
					s.TimePosition = T
					s:Play()
					soundStarted = true
					driftSince = nil
				end
				return
			end
			if not s.IsPlaying then
				-- after a wait / pause: go on exactly where the picture is
				s.TimePosition = T
				s:Resume()
				driftSince = nil
				return
			end
			local d = s.TimePosition - T
			if loop then
				d = (d + hdDuration / 2) % hdDuration - hdDuration / 2
			end
			local ad = math.abs(d)
			if ad > 1 then
				s.TimePosition = T
				driftSince = nil
			elseif ad > 0.25 then
				local now = os.clock()
				if driftSince == nil then
					driftSince = now
				elseif now - (driftSince :: number) > 0.5 then
					s.TimePosition = T
					driftSince = nil
				end
			else
				driftSince = nil
			end
		end

		local function onStep()
			if destroyed then
				return
			end
			local g = grad
			if g then
				p.TimePosition = g.TimePosition
				p.IsBuffering = g.IsBuffering
				p.Sound = g.Sound
				return
			end
			if hdBroken or not verified then
				return
			end
			local now = os.clock()
			local v = cur
			-- 1) the next piece waits loaded behind the current one
			if nxt == nil then
				local k: number? = if v == nil or restart then 1 else nextPiece(curK)
				if k ~= nil then
					if pieceState[k] == "ready" then
						nxt = newFrame(k)
						nxtK = k
						nxtPlayAt = nil
					elseif pieceState[k] == "failed" then
						startHDChain() -- network trouble: try again
					end
				end
			end
			-- the sound is the clock while it plays: the picture follows it at every cut
			local soundLocal: number? = nil
			local snd = sound
			if v and snd and soundStarted and snd.IsPlaying then
				local vt = v.TimePosition
				local d = snd.TimePosition - (hdPieces[curK].Start + vt)
				if loop then
					d = (d + hdDuration / 2) % hdDuration - hdDuration / 2
				end
				if math.abs(d) < 1 then
					soundLocal = vt + d
				end
			end
			-- 2) start the next piece just before the cut (at once when nothing is on screen yet)
			local n = nxt
			if n and playing and nxtPlayAt == nil and n.IsLoaded then
				local due = v == nil or restart or holding
				if not due and v then
					local at = soundLocal or v.TimePosition
					due = at >= pieceLen(curK, v) - lead or (parked and (soundLocal == nil or now - parkedAt > 0.5))
				end
				if due then
					n:Play()
					nxtPlayAt = now
				end
			end
			-- 3) it moves: show it, remove the old one
			local playAt = nxtPlayAt
			if n and playAt ~= nil and (n.TimePosition > 0 or now - playAt > 0.5) then
				local took = now - playAt
				if took < 0.5 then
					lead = math.clamp(took, 1 / 60, 0.4)
				end
				n.ZIndex = baseZ + 5
				if v then
					v:Destroy()
				end
				cur = n
				curK = nxtK
				nxt = nil
				nxtPlayAt = nil
				restart = false
				parked = false
				holding = false
				lastT, lastMove = -1, now
				v = n
				p.Mode = "HD"
				markReady()
			end
			if v == nil then
				return
			end
			-- 4) the end of a piece: stop on its last picture until the cut (or the end of the video)
			local t = v.TimePosition
			local len = pieceLen(curK, v)
			if playing and not parked and not (single and loop) and t >= len - 1 / 30 then
				if nextPiece(curK) == nil then
					playing = false -- end of the video (Loop = false)
					p.IsPlaying = false
					p.TimePosition = hdDuration
					local s = sound
					if s then
						s:Stop()
					end
					finishedEvent:Fire()
					return
				end
				v:Pause()
				parked = true
				parkedAt = now
			end
			-- parked and the next piece is not downloaded / loaded yet: wait (the sound waits too)
			if parked and not holding and nxtPlayAt == nil then
				local w = nxt
				if w == nil or not w.IsLoaded then
					holding = true
				end
			end
			-- a piece that stopped moving by itself gets a push
			if playing and not parked and nxtPlayAt == nil then
				if t ~= lastT then
					lastT, lastMove = t, now
				elseif now - lastMove > 2 and t < len - 0.1 then
					v:Play()
					lastMove = now
				end
			else
				lastMove = now
			end
			p.IsBuffering = holding
			local T = hdPieces[curK].Start + math.clamp(t, 0, len)
			if restart and not playing then
				T = 0 -- stopped
			end
			p.TimePosition = T
			-- 5) the sound follows the picture
			syncSound(T)
		end

		local function ensureLoop()
			if connection == nil then
				connection = RunService.PreRender:Connect(function()
					local ok, err = pcall(onStep :: any)
					if not ok then
						warn("[Video] HD player error: " .. tostring(err))
					end
				end)
			end
		end

		-- piece 1: download (or open the saved file), check that VideoFrame plays it here
		local function startFirst()
			if not loadPiece(1) or hdBroken then
				if not destroyed then
					startGradient() -- no HD now: the normal quality instead
				end
				return
			end
			if destroyed then
				return
			end
			local v = newFrame(1)
			local t0 = os.clock()
			while not v.IsLoaded and os.clock() - t0 < 10 and not destroyed do
				task.wait()
			end
			if destroyed then
				v:Destroy()
				return
			end
			if not v.IsLoaded then
				warn("[Video] the HD video did not load on this phone, using the normal quality")
				v:Destroy()
				rememberHDFailed()
				startGradient()
				return
			end
			-- the sound should start together with the picture: give it a moment
			if wantsAudio then
				local t1 = os.clock()
				while audioState == "loading" and os.clock() - t1 < 2 and not destroyed do
					task.wait()
				end
			end
			if destroyed then
				v:Destroy()
				return
			end
			nxt = v
			nxtK = 1
			nxtPlayAt = nil
			verified = true
		end

		if wantsAudio then
			loadAudio()
		end
		startHDChain()
		task.spawn(startFirst)
		ensureLoop()

		function p.Play(_self)
			if destroyed then
				return
			end
			ensureLoop()
			if cur ~= nil then
				-- again from the start
				restart = true
				holding = false
				local n = nxt
				if n and nxtK ~= 1 then
					n:Destroy()
					nxt = nil
					nxtPlayAt = nil
				end
				local s = sound
				if s then
					s:Stop()
					soundStarted = false
				end
			end
			playing = true
			p.IsPlaying = true
			if grad then
				grad:Play()
			end
		end

		function p.Pause(_self)
			if destroyed or not playing then
				return
			end
			playing = false
			p.IsPlaying = false
			local v = cur
			if v and not parked then
				v:Pause()
			end
			local n = nxt
			if n and nxtPlayAt ~= nil then
				n:Pause()
				n.TimePosition = 0
				nxtPlayAt = nil
			end
			local s = sound
			if s and soundStarted then
				s:Pause()
			end
			if grad then
				grad:Pause()
			end
		end

		function p.Resume(_self)
			if destroyed or playing then
				return
			end
			playing = true
			p.IsPlaying = true
			ensureLoop()
			local v = cur
			if v and not parked then
				v:Play()
			end
			if grad then
				grad:Resume()
			end
		end

		function p.Stop(_self)
			if destroyed then
				return
			end
			local was = playing
			playing = false
			p.IsPlaying = false
			holding = false
			local v = cur
			if v then
				v:Pause()
				restart = true
			end
			local n = nxt
			if n and (nxtK ~= 1 or nxtPlayAt ~= nil) then
				n:Destroy()
				nxt = nil
				nxtPlayAt = nil
			end
			local s = sound
			if s then
				s:Stop()
				soundStarted = false
			end
			if grad then
				grad:Stop()
			end
			p.TimePosition = 0
			if was then
				finishedEvent:Fire()
			end
		end

		function p.Destroy(_self)
			if destroyed then
				return
			end
			local was = playing
			destroyed = true
			playing = false
			p.IsPlaying = false
			local c = connection
			if c then
				c:Disconnect()
				connection = nil
			end
			local fc = fitConnection
			if fc then
				fc:Disconnect()
			end
			local g = grad
			grad = nil
			if g then
				g:Destroy()
			end
			local s = sound
			if s then
				s:Stop()
			end
			holder:Destroy()
			if was then
				finishedEvent:Fire()
			end
		end

		return p
	end

	-- HD = true: the real 720p video when the executor can save files (falls back by itself)
	function Video.new(parent: Instance?, options: any?): any
		local opts = options or {}
		if opts.HD == true and hdUsable() then
			return newHD(parent, opts)
		end
		return newGradient(parent, opts)
	end

	function Video.IsHDSaved(): boolean
		return isHDSaved()
	end

	local function waitForPlayerGui(): Instance
		local localPlayer = Players.LocalPlayer :: Player?
		while localPlayer == nil do
			task.wait()
			localPlayer = Players.LocalPlayer
		end
		return (localPlayer :: Player):WaitForChild("PlayerGui")
	end

	local function newScreen(name: string, displayOrder: number?): ScreenGui
		local screen = Instance.new("ScreenGui")
		screen.Name = name
		screen.ResetOnSpawn = false
		screen.IgnoreGuiInset = true
		pcall(function()
			(screen :: any).ScreenInsets = Enum.ScreenInsets.None
		end)
		screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		screen.DisplayOrder = displayOrder or 999
		return screen
	end

	local function blackFrame(name: string, z: number, transparency: number): Frame
		local f = Instance.new("Frame")
		f.Name = name
		f.Size = UDim2.fromScale(1, 1)
		f.BackgroundColor3 = Color3.new(0, 0, 0)
		f.BackgroundTransparency = transparency
		f.BorderSizePixel = 0
		f.ZIndex = z
		return f
	end

	function Video.PlayFullscreen(options: any?)
		local opts = options or {}
		local vp: any = nil
		local gui: ScreenGui? = nil
		local done = false
		local ok, err = pcall(function()
			local playerGui = waitForPlayerGui()
			local screen = newScreen("VideoFullscreen", opts.DisplayOrder)
			gui = screen
			local back = blackFrame("Background", 1, 0)
			back.Parent = screen
			local veil = blackFrame("Veil", 6, 0)
			veil.Parent = back
			local fader = blackFrame("Fader", 20, 1)
			fader.Parent = back

			local fill: Frame? = nil
			if opts.ProgressBar ~= false then
				local bar = Instance.new("Frame")
				bar.Name = "Progress"
				bar.AnchorPoint = Vector2.new(0, 1)
				bar.Position = UDim2.fromScale(0, 1)
				bar.Size = UDim2.new(1, 0, 0, 3)
				bar.BackgroundColor3 = Color3.new(1, 1, 1)
				bar.BackgroundTransparency = 0.8
				bar.BorderSizePixel = 0
				bar.ZIndex = 10
				bar.Parent = back
				local f = Instance.new("Frame")
				f.Name = "Fill"
				f.Size = UDim2.fromScale(0, 1)
				f.BackgroundColor3 = Color3.new(1, 1, 1)
				f.BackgroundTransparency = 0.15
				f.BorderSizePixel = 0
				f.ZIndex = 11
				f.Parent = bar
				fill = f
			end

			local closing = false
			local progressConnection: RBXScriptConnection? = nil
			local function close()
				if closing then
					return
				end
				closing = true
				local pc = progressConnection
				if pc then
					pc:Disconnect()
				end
				TweenService:Create(fader, TweenInfo.new(0.3), { BackgroundTransparency = 0 }):Play()
				task.delay(0.32, function()
					pcall(function()
						vp:Destroy()
					end)
					screen:Destroy()
					done = true
				end)
			end

			if opts.SkipButton ~= false then
				local b = Instance.new("TextButton")
				b.Name = "Skip"
				b.AnchorPoint = Vector2.new(1, 1)
				b.Position = UDim2.new(1, -16, 1, -18)
				b.Size = UDim2.fromOffset(90, 34)
				b.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
				b.BackgroundTransparency = 0.35
				b.Font = Enum.Font.GothamBold
				b.Text = "SKIP  >>"
				b.TextColor3 = Color3.new(1, 1, 1)
				b.TextSize = 14
				b.ZIndex = 12
				local c = Instance.new("UICorner")
				c.CornerRadius = UDim.new(1, 0)
				c.Parent = b
				b.Parent = back
				b.Activated:Connect(close)
			end

			screen.Parent = playerGui
			vp = Video.new(back, {
				Fit = opts.Fit or "Contain",
				Smooth = opts.Smooth,
				RenderMode = opts.RenderMode,
				HD = opts.HD ~= false,
				Audio = opts.Audio ~= false,
				SoundId = opts.SoundId,
				Volume = opts.Volume,
				ZIndex = 2,
			})
			vp.Ready:Connect(function()
				TweenService:Create(veil, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
			end)
			vp.Finished:Connect(close)
			if fill then
				local f = fill
				progressConnection = RunService.PreRender:Connect(function()
					f.Size = UDim2.fromScale(math.clamp(vp.TimePosition / duration, 0, 1), 1)
				end)
			end
			vp:Play()
			return true
		end)
		if not ok then
			warn("[Video] PlayFullscreen failed: " .. tostring(err))
			pcall(function()
				if vp then
					vp:Destroy()
				end
			end)
			pcall(function()
				local g = gui
				if g then
					g:Destroy()
				end
			end)
			return vp
		end
		if opts.Wait == false then
			return vp
		end
		local hardStop = os.clock() + duration + 60
		while not done and os.clock() < hardStop do
			task.wait()
		end
		if not done then
			pcall(function()
				vp:Destroy()
			end)
			pcall(function()
				local g = gui
				if g then
					g:Destroy()
				end
			end)
		end
		return vp
	end

	function Video.PlayStartScreen(options: any?)
		local opts = options or {}
		local pressedEvent = Instance.new("BindableEvent")
		local handle = { Pressed = pressedEvent.Event, Player = nil :: any }
		local gui: ScreenGui? = nil
		local done = false
		local ok, err = pcall(function()
			local playerGui = waitForPlayerGui()
			local screen = newScreen("VideoStartScreen", opts.DisplayOrder)
			gui = screen

			local back = blackFrame("Background", 1, 0)
			back.Parent = screen
			-- black veil over the video until its first picture is ready
			local veil = blackFrame("Veil", 6, 0)
			veil.Parent = back

			-- soft dark shade at the bottom so the button is easy to see
			local shade = Instance.new("Frame")
			shade.Name = "Shade"
			shade.AnchorPoint = Vector2.new(0, 1)
			shade.Position = UDim2.fromScale(0, 1)
			shade.Size = UDim2.fromScale(1, 0.4)
			shade.BackgroundColor3 = Color3.new(0, 0, 0)
			shade.BorderSizePixel = 0
			shade.ZIndex = 8
			local shadeGradient = Instance.new("UIGradient")
			shadeGradient.Rotation = 90
			shadeGradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0.35),
			})
			shadeGradient.Parent = shade
			shade.Parent = back

			-- START button (dark, thin white outline, rounded)
			local button = Instance.new("TextButton")
			button.Name = "Start"
			button.AnchorPoint = Vector2.new(0.5, 0.5)
			button.Position = UDim2.fromScale(0.5, 0.85)
			button.Size = UDim2.fromScale(0.145, 0.11)
			button.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
			button.BackgroundTransparency = 0.3
			button.AutoButtonColor = true
			button.Font = Enum.Font.GothamBold
			button.Text = opts.ButtonText or "START"
			button.TextColor3 = Color3.new(1, 1, 1)
			button.TextScaled = true
			button.TextTransparency = 1
			button.ZIndex = 12
			local sizeLimit = Instance.new("UISizeConstraint")
			sizeLimit.MinSize = Vector2.new(120, 36)
			sizeLimit.MaxSize = Vector2.new(280, 70)
			sizeLimit.Parent = button
			local textLimit = Instance.new("UITextSizeConstraint")
			textLimit.MaxTextSize = 20
			textLimit.MinTextSize = 10
			textLimit.Parent = button
			local padding = Instance.new("UIPadding")
			padding.PaddingTop = UDim.new(0.28, 0)
			padding.PaddingBottom = UDim.new(0.28, 0)
			padding.Parent = button
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 10)
			corner.Parent = button
			local stroke = Instance.new("UIStroke")
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Color = Color3.new(1, 1, 1)
			stroke.Thickness = 1.5
			stroke.Transparency = 1
			stroke.Parent = button
			local buttonScale = Instance.new("UIScale")
			buttonScale.Scale = 0.9
			buttonScale.Parent = button
			button.Parent = back

			local fader = blackFrame("Fader", 20, 1)
			fader.Parent = back

			-- the screen shows at once; the video fades in as soon as its first part arrives
			screen.Parent = playerGui
			local vp = Video.new(back, {
				Fit = opts.Fit or "Cover",
				Loop = true,
				Smooth = opts.Smooth,
				RenderMode = opts.RenderMode,
				HD = opts.HD ~= false,
				Audio = opts.Audio ~= false,
				SoundId = opts.SoundId,
				Volume = opts.Volume,
				ZIndex = 2,
			})
			handle.Player = vp
			vp.Ready:Connect(function()
				TweenService:Create(veil, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
			end)

			local pulse: Tween? = nil
			local pressed = false
			button.Activated:Connect(function()
				if pressed then
					return
				end
				pressed = true
				local pl = pulse
				if pl then
					pl:Cancel()
				end
				TweenService:Create(buttonScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.94 }):Play()
				TweenService:Create(fader, TweenInfo.new(0.45), { BackgroundTransparency = 0 }):Play()
				local snd = vp.Sound
				if snd then
					TweenService:Create(snd, TweenInfo.new(0.45), { Volume = 0 }):Play()
				end
				pressedEvent:Fire()
				task.delay(0.47, function()
					pcall(function()
						vp:Destroy()
					end)
					screen:Destroy()
					done = true
				end)
			end)

			vp:Play()
			local appear = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			TweenService:Create(button, appear, { TextTransparency = 0 }):Play()
			TweenService:Create(stroke, appear, { Transparency = 0 }):Play()
			TweenService:Create(buttonScale, appear, { Scale = 1 }):Play()
			task.delay(0.4, function()
				if pressed then
					return
				end
				local glow = TweenService:Create(
					stroke,
					TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
					{ Transparency = 0.55 }
				)
				pulse = glow
				glow:Play()
			end)
			return true
		end)
		if not ok then
			warn("[Video] PlayStartScreen failed: " .. tostring(err))
			pcall(function()
				if handle.Player then
					handle.Player:Destroy()
				end
			end)
			pcall(function()
				local g = gui
				if g then
					g:Destroy()
				end
			end)
			pressedEvent:Fire()
			return handle
		end
		if opts.Wait == false then
			return handle
		end
		while not done do
			task.wait()
		end
		return handle
	end

	return Video
end

-- used when the library cannot start: same functions, but they finish at once
local function makeStub(reason: string)
	local Video = {
		Failed = true,
		Error = reason,
		Info = { Width = 0, Height = 0, FPS = 0, FrameCount = 0, Duration = 0, AspectRatio = 16 / 9 },
	}
	function Video.DownloadProgress(): number
		return 0
	end
	function Video.IsHDSaved(): boolean
		return false
	end
	function Video.new(_parent: Instance?, _options: any?)
		local event = Instance.new("BindableEvent")
		local ready = Instance.new("BindableEvent")
		local player = {
			Finished = event.Event,
			Ready = ready.Event,
			IsReady = false,
			IsPlaying = false,
			IsBuffering = false,
			TimePosition = 0,
			Duration = 0,
			Mode = "Failed",
			Sound = nil :: Sound?,
		}
		function player.Play(_self)
			task.defer(function()
				event:Fire()
			end)
		end
		function player.Pause(_self) end
		function player.Resume(_self) end
		function player.Stop(_self) end
		function player.Destroy(_self) end
		return player
	end
	function Video.PlayFullscreen(_options: any?)
		return Video.new(nil)
	end
	function Video.PlayStartScreen(_options: any?)
		local event = Instance.new("BindableEvent")
		task.defer(function()
			event:Fire()
		end)
		return { Pressed = event.Event, Player = nil }
	end
	return Video
end

local ok, result = pcall(build, VIDEO_INFO)
local Video = result
if not ok then
	warn("[Video] could not start: " .. tostring(result))
	Video = makeStub(tostring(result))
end
--[[AUTO_RUN]]
return Video
