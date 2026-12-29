--[[
	Rayfield Gen2 [Better]
	The official Rayfield Gen2 (by Sirius, https://docs.sirius.menu/rayfield-gen2),
	loaded unchanged, with upgrades applied automatically to every window:

	  1. Better dropdowns - the official Gen2 opens a dropdown to a tiny sliver
	     and clips its border corners. Here every dropdown opens to a proper
	     tall list and its rounded border renders cleanly.

	Everything else is byte-for-byte the official Gen2. All credit for
	Rayfield / Rayfield Gen2 goes to Sirius. MIT licensed.
]]

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

local DROPDOWN_OPEN_HEIGHT = 270

local function insetStrokeHost(parent, name, size, position, anchor, radius)
    local host = Instance.new("Frame")
    host.Name = name
    host.BackgroundTransparency = 1
    host.BorderSizePixel = 0
    host.Size = size
    host.Position = position
    host.AnchorPoint = anchor
    host.ZIndex = 2

    local corner = Instance.new("UICorner")
    corner.CornerRadius = radius
    corner.Parent = host

    host.Parent = parent
    return host
end


local function patchDropdown(dropdown)


    if dropdown and dropdown._optionFrames then
        function dropdown._openHeight()
            return DROPDOWN_OPEN_HEIGHT
        end
    end

    if not dropdown then return dropdown end
    if not dropdown.main or not dropdown.top or not dropdown.panel then return dropdown end
    if dropdown.main:FindFirstChild("TopStrokeHost") then return dropdown end

    local topCorner = dropdown.top:FindFirstChildOfClass("UICorner")
    local radius = topCorner and topCorner.CornerRadius or UDim.new(0, 12)
    local inner = UDim.new(radius.Scale, math.max(0, radius.Offset - 1))

    local topStroke = dropdown.top:FindFirstChildOfClass("UIStroke")
    if topStroke then
        topStroke.Parent = insetStrokeHost(
            dropdown.main,
            "TopStrokeHost",
            UDim2.new(1, -2, 0, dropdown.top.Size.Y.Offset - 2),
            UDim2.fromOffset(1, 1),
            Vector2.new(0, 0),
            inner
        )
    end

    -- The option list gives its canvas 2px of bottom padding but none at the
    -- top, so the first option sits flush with the ScrollingFrame's clip edge
    -- and its rounded top corner and outward stroke get sliced off. Match the
    -- bottom padding so the first row clears the boundary.
    if dropdown.list then
        local listPadding = dropdown.list:FindFirstChildOfClass("UIPadding")
        if listPadding and listPadding.PaddingTop.Offset < 2 then
            listPadding.PaddingTop = UDim.new(0, 2)
        end
    end

    if dropdown.panelStroke then
        dropdown.panelStroke.Parent = insetStrokeHost(
            dropdown.main,
            "PanelStrokeHost",
            UDim2.new(1, -2, 1, dropdown.panel.Size.Y.Offset - 2),
            UDim2.new(1, -1, 1, -1),
            Vector2.new(1, 1),
            inner
        )
    end


	return dropdown
end


-- UPGRADE: global toggle keybind. Official Gen2 only hides from the topbar;
-- Better binds a key (default Right Control) to show/hide the whole window from
-- anywhere with a quick scale+fade. Rebind with Window:SetToggleKey(Enum.KeyCode.X).
local function applyKeybind(Window)
	local UserInputService = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local main = Window.main
	if not main then return end

	Window.__toggleKey = Enum.KeyCode.RightControl
	local shown = true
	local busy = false
	local baseSize = main.Size

	local function show()
		if shown then return end
		shown = true
		main.Visible = true
		main.Size = UDim2.fromOffset(math.floor(baseSize.X.Offset * 0.92), math.floor(baseSize.Y.Offset * 0.92))
		TweenService:Create(main, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = baseSize }):Play()
	end

	local function hide()
		if not shown then return end
		shown = false
		busy = true
		baseSize = main.Size -- capture current (resized) size
		local t = TweenService:Create(main, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
			Size = UDim2.fromOffset(math.floor(baseSize.X.Offset * 0.9), math.floor(baseSize.Y.Offset * 0.9)),
		})
		t.Completed:Connect(function()
			if not shown then main.Visible = false; main.Size = baseSize end
			busy = false
		end)
		t:Play()
	end

	UserInputService.InputBegan:Connect(function(input, gpe)
		if gpe or busy then return end
		if input.KeyCode == Window.__toggleKey and not (Window.hidden or Window.minimised) then
			if shown then hide() else show() end
		end
	end)

	function Window.SetToggleKey(_, key)
		if typeof(key) == "EnumItem" then Window.__toggleKey = key end
	end
end


-- UPGRADE: smooth intro. Official Gen2 snaps the window in at full size.
-- Better scales + fades it up from 90% so it feels like it settles into place.
local function applyIntro(Window)
	local TweenService = game:GetService("TweenService")
	local main = Window.main
	if not main then return end
	local target = main.Size
	main.Size = UDim2.fromOffset(math.floor(target.X.Offset * 0.9), math.floor(target.Y.Offset * 0.9))
	TweenService:Create(main, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = target,
	}):Play()
end



-- UPGRADE: soft drop shadow. Official Gen2 sits flat on the screen. Better
-- adds a subtle shadow behind the window so it lifts off the background,
-- and follows the window as it moves and resizes.
local function applyShadow(Window)
	local main = Window.main
	if not main then return end
	if main:FindFirstChild("BetterShadow") then return end
	local shadow = Instance.new("ImageLabel")
	shadow.Name = "BetterShadow"
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	shadow.Position = UDim2.fromScale(0.5, 0.5)
	shadow.Size = UDim2.new(1, 60, 1, 60)
	shadow.BackgroundTransparency = 1
	shadow.Image = "rbxassetid://6014261993" -- standard soft shadow slice
	shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
	shadow.ImageTransparency = 0.45
	shadow.ScaleType = Enum.ScaleType.Slice
	shadow.SliceCenter = Rect.new(49, 49, 450, 450)
	shadow.ZIndex = 0
	shadow.Parent = main
end



-- UPGRADE: hover feedback. Official Gen2 buttons only react on click. Better
-- fades a subtle highlight in when the cursor enters, so rows feel alive.
local function patchButton(btn)
	if not btn or not btn.main then return btn end
	local TweenService = game:GetService("TweenService")
	local target = btn.interact or btn.main
	if not target or target:GetAttribute("__hoverBound") then return btn end
	target:SetAttribute("__hoverBound", true)
	local base = target.BackgroundTransparency
	if base >= 1 then base = 0.92 end
	target.MouseEnter:Connect(function()
		TweenService:Create(target, TweenInfo.new(0.15), { BackgroundTransparency = math.max(0, base - 0.06) }):Play()
	end)
	target.MouseLeave:Connect(function()
		TweenService:Create(target, TweenInfo.new(0.2), { BackgroundTransparency = base }):Play()
	end)
	return btn
end


local _CreateWindow = Rayfield.CreateWindow
function Rayfield.CreateWindow(self, settings)
	local Window = _CreateWindow(self, settings)
	pcall(applyShadow, Window)
	pcall(applyIntro, Window)
	pcall(applyKeybind, Window)

	local _CreateTab = Window.CreateTab
	if _CreateTab then
		function Window.CreateTab(w, tabSettings)
			local tab = _CreateTab(w, tabSettings)
			local _CreateButton = tab and tab.CreateButton
			if _CreateButton then
				function tab.CreateButton(t, props)
					local b = _CreateButton(t, props)
					pcall(patchButton, b)
					return b
				end
			end
			local _CreateDropdown = tab and tab.CreateDropdown
			if _CreateDropdown then
				function tab.CreateDropdown(t, props)
					local dropdown = _CreateDropdown(t, props)
					pcall(patchDropdown, dropdown)
					return dropdown
				end
			end
			return tab
		end
	end

	return Window
end

return Rayfield
