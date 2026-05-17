-- Written by SpaceAgeCapitalist, 5/17/2026

-- README:
	-- This module implements the UIWindow class, a class which enables developers to instantiate dynamic windows where UI can be embeded
	-- A window functions like a window on a desktop. The user is free to move, resize, and close the window using the mouse.
	-- UIWindows can be used to simplify the process of creating developer tools like error logs, command lines, or admin panels by providing a clean
	-- and portable platform to build UI.
	-- The UIWindow type declaration provides useful comments to explain the specific properties and methods of the class
	-- All non function properties are mutable except for GUI, Frame, and ClassName

local function new(ClassName: string): Instance
	return function(properties: {[string]: any})
		local self = Instance.New(ClassName)
		for prop, value in pairs(properties) do
			self[prop] = value
		end
		return self
	end
end

-- Types:
	export type UIWindow = {
		ClassName: "UIWindow";
		
		-- mutable
		Name: string;       -- The name of the window which appears in the center of the header
		Visible: boolean;   -- Determines if the window can be seen and interacted with
		Resizable: boolean; -- Determines if the user can resize the window
		HeaderSize: number; -- The height (in pixels) of the header
		HeaderColor: Color; -- The color of the header
		Color: Color;       -- The color of the frame
		Parent: Instance;   -- The parent of the GUI instance which holds the window
		
		-- read-only
		GUI: UIView;        -- The GUI instance which holds the window
		Frame: UIView;      -- The frame where elements can be embeded into the window
		
		-- methods
		Show:   () -> nil;  -- Sets UIWindow.Visible to true
		Hide:   () -> nil;  -- Sets UIWindow.Visible to false
		Toggle: () -> nil;  -- Toggles UIWindow.Visible from true to false or false to true
		SetSize: (X: number, Y: number) -> nil; -- Sets the size of the window.
	}

	export type MODULE_UIWindow = {
		New: (XSize: number, YSize: number, WindowName: string?, MinXSize: number?, MinYSize: number?) -> UIWindow
	}

local meta = {
		__index = function(self: UIWindow, i: any)
			if(i == "Visible") then
				return self.GUI.Visible
			end
			
			if(i == "Resizable") then
				return self.GUI.UIView.Sizer.Visible
			end
		
			if(i == "Color") then
				return self.Frame.Color
			end
			
			if(i == "HeaderColor") then
				return self.GUI.UIView.Header.Color
			end
			
			if(i == "HeaderSize") then
				return self.GUI.UIView.Header.SizeOffset.Y
			end
			
			if(i == "Parent") then
				return self.GUI.Parent
			end
			
			if(i == "Name") then
				return self.GUI.UIView.Header.Text
			end
			
			if(i == "SetSize") then
				return function(self: UIWindow, Size: Vector2)
					self.GUI.UIView.SizeOffset = Size
				end
			end
			
			if(i == "Show") then
				return function()
					self.GUI.Visible = true
				end
			end
			
			if(i == "Hide") then
				return function()
					self.GUI.Visible = false
				end
			end
			
			if(i == "Toggle") then
				return function()
					self.GUI.Visible = not self.GUI.Visible
				end
			end
		end;
		__newindex = function(self: UIWindow, i: any, v: any)
			if(i == "Visible") then
				self.GUI.Visible = v
				return
			end
			
			if(i == "Resizable") then
				if(v == true) then
					self.GUI.UIView.Sizer.Visible = true
				else
					self.GUI.UIView.Sizer.Visible = false
				end
				
				return
			end
			
			if(i == "Color") then
				self.Frame.Color = v
				return
			end
			
			if(i == "HeaderColor") then
				self.GUI.UIView.Header.Color = v
				self.GUI.UIView.Sizer.Color = v
				return
			end
			
			if(i == "Parent") then
				self.GUI.Parent = v
				return
			end
			
			if(i == "HeaderSize") then
				self.GUI.UIView.Header.SizeOffset = Vector2.New(2-v,v)
				self.GUI.UIView.Frame.SizeOffset = Vector2.New(-4,-v - 2)
				self.GUI.UIView.CloseButton.SizeOffset = Vector2.New(v,v)
				return
			end
			
			if(i == "Name") then
				self.GUI.UIView.Header.Text = v
				self.GUI.Name = v
			end
			
			rawset(self, i, v)
		end;
	}

local module = {}

	local FRAME_COLOR_DEFAULT  = Color.FromHSV(0,0,.3)
	local HEADER_COLOR_DEFAULT = Color.FromHSV(0,0,.15)

	local MouseDown = false

	function module.New(XSize: number, YSize: number, WindowName: string?, MinXSize: number?, MinYSize: number?): UIWindow
		MinXSize   = MinXSize   or 100
		MinYSize   = MinYSize   or 100
		WindowName = WindowName or "Window"
		
		-- Estabilsh a hard minimum size of 100 pixels
		XSize    = math.max(100, XSize)
		YSize    = math.max(100, YSize)
		MinXSize = math.max(100, MinXSize)
		MinYSize = math.max(100, MinYSize)

		local self: UIWindow = setmetatable({
			ClassName = "UIWindow";
		}, meta)
		
		-- Create an initialize GUI objects
		self.GUI = new "GUI" {
			Name = WindowName;
		}
		
		-- Window holds the rest of the UI
		local Window: UIView = new "UIView" {
			PivotPoint  = Vector2.New(0,0);
			BorderColor = Color.New(0,0,0);
			BorderWidth = 2;
			Parent      = self.GUI;
		}
		
		-- Acts as a container for embeded elements
		local Frame: UIField = new "UIView" {
			Name  = "Frame";
			Color = FRAME_COLOR_DEFAULT;
			BorderWidth      = 0;
			PivotPoint       = Vector2.New(0,1);
			SizeRelative     = Vector2.New(1,1);
			SizeOffset       = Vector2.New(-4,-32);
			PositionRelative = Vector2.New(0,1);
			PositionOffset   = Vector2.New(2,-2);
			ClipDescendants  = true;
		  Parent           = Window;
		}
		
		-- Displays the window name and enables dragging
		local Header: UILabel = new "UILabel" {
			Name  = "Header";
			Text  = WindowName;
			HorizontalAlignment = Enums.HorizontalAlignment.Center;
			TextColor        = Color.New(1,1,1);
			TextWrapped      = false;
			TextTrimming     = Enums.TextTrimming.CharacterEllipsis;
			Color            = HEADER_COLOR_DEFAULT;
			FontAsset        = BuiltInFontAsset.New(Enums.FontPreset.RobotoMono);
			BorderWidth      = 2;
			PivotPoint       = Vector2.New(0,0);
			SizeRelative     = Vector2.New(1,0);
			SizeOffset       = Vector2.New(-28,30);
			PositionRelative = Vector2.New(0,0);
			PositionOffset   = Vector2.New(0,0);
			Parent = Window;
		}
		
		-- A small square in the corner of the Frame which allows the user to resize the window
		-- Can be disabled by setting the Resizable property to false
		local Sizer: UIView = new "UIView" {
			Name             = "Sizer";
			Color            = HEADER_COLOR_DEFAULT;
			BorderWidth      = 0;
			PositionOffset   = Vector2.New(-2,-2);
			PositionRelative = Vector2.New(1,1);
			SizeOffset       = Vector2.New(30,30);
			SizeRelative     = Vector2.New(0,0);
			PivotPoint       = Vector2.New(1,1);
			Parent           = Window;
		}
		
		-- Closes the window when pressed
		local CloseButton: UIView = new "UIView" {
			Name             = "CloseButton";
			Color            = Color.New(1,0,0);
			BorderWidth      = 2;
			PositionOffset   = Vector2.New(0,0);
			PositionRelative = Vector2.New(1,0);
			SizeOffset       = Vector2.New(30,30);
			SizeRelative     = Vector2.New(0,0);
			PivotPoint       = Vector2.New(1,0);
			Parent           = Window;
		}
		
		self.Frame = Frame
		
		self.GUI.UIView.SizeOffset = Vector2.New(XSize, YSize)
		
		-- Implement window dragging
		Header.MouseDown:Connect(function()
			local originOffset = Window.PositionOffset
			local mouseOrigin = Input.MousePosition
			while(MouseDown) do
				Window.PositionOffset = originOffset + (Input.MousePosition - mouseOrigin)
				wait()
			end
		end)
		
		-- Implement window sizing
		Sizer.MouseDown:Connect(function()
			local originSize = Window.SizeOffset
			local mouseOrigin = Input.MousePosition
			
			wait()
			while(MouseDown) do
				local X = math.max(MinXSize, originSize.X + (Input.MousePosition.X - mouseOrigin.X))
				local Y = math.max(MinYSize, originSize.Y + (Input.MousePosition.Y - mouseOrigin.Y))
				
				Window.SizeOffset = Vector2.New(X,Y)
				
				wait()
			end
		end)
		
		-- Implement window closing
		CloseButton.MouseUp:Connect(function()
			self.GUI.Visible = false
		end)
			
		return self
	end

-- Keeps track of mouse inputs for dragging and sizing
Input.KeyDown:Connect(function(KeyCode)
		if(tostring(KeyCode) == tostring(Enums.KeyCode.MouseLeft)) then
			MouseDown = true
		end
end)

Input.KeyUp:Connect(function(KeyCode)
		if(tostring(KeyCode) == tostring(Enums.KeyCode.MouseLeft)) then
			MouseDown = false
		end
end)

return module
