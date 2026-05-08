return {
	camera = {
		bobbingAmplitudeX = 20,
		bobbingAmplitudeY = 10,
		bobbingResponsiveness = .25,
		bobbingSpeedX = 1,
		bobbingSpeedY = .5,
		offsetResponsiveness = 10,
		rollResponsiveness = 10,
		sway = 6,
		tilt = 2.5,
		dynamicOffsetResponsiveness = 2.5,
		motionBlur = .25,
		motionBlurResponsiveness = 10
	},
	character = {
		headResponsiveness = 10,
		stamina = 100,
		maxStamina = 100,
		speedResponsiveness = 10,
		tilt = .3,
		tiltResponsiveness = 5,
		turnDeceleration = 4,
		staminaRegeneration = 10,
		staminaRegenerationCooldown = 1
	},
	jumping = {
		groundRayLength = 6,
		cooldown = 0,
		coyoteTime = .2,
		stamina = 5,
		keyCodes = {Enum.KeyCode.Space, Enum.KeyCode.ButtonA}
	},
	running = {
		speed = 40,
		cooldown = 0,
		keyCodes = {Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3},
		thumbstickActivation = true,
		toggleButton = false,
		stamina = 1,
		staminaConsume = 5,
		icon = "rbxassetid://15112564163"
	},
	walking = {
		speed = 30
	},
	sliding = {
		cooldown = 1,
		deceleration = 100,
		upHillDeceleration = 200,
		hasToBeOnGround = false,
		keyCodes = {Enum.KeyCode.C, Enum.KeyCode.ButtonB},
		stamina = 10,
		velocity = 100,
		icon = "rbxassetid://15112545568"
	},
	ledgeGrabbing = {
		range = 4,
		threshold = 4,
		precision = .5,
		cooldown = .25,
		keyCodes = {Enum.KeyCode.World0}, -- if you are going to use jumpKeyCodes then just put there random unused keyCode like world
		useJumpKeyCodes = true,
		icon = "rbxassetid://15112565970",
		stamina = 1,
		staminaConsume = 1
	},
	dirtParticles = {
		enabled = true,
		useSurfaceColor = false,
		surfaceColorGradient = {
			{0, Color3.new(0, 0, 0), .25},
			{1, Color3.new(1, 1, 1), .25}
		}
	},
	characterSounds = {
		Climbing = {
			SoundId = "rbxasset://sounds/action_footsteps_plastic.mp3",
			Looped = true,
		},
		Died = {
			SoundId = "rbxasset://sounds/uuhhh.mp3",
		},
		FreeFalling = {
			SoundId = "rbxasset://sounds/action_falling.mp3",
			Looped = true,
		},
		GettingUp = {
			SoundId = "rbxasset://sounds/action_get_up.mp3",
		},
		Jumping = {
			SoundId = "rbxasset://sounds/action_jump.mp3",
		},
		Landing = {
			SoundId = "rbxasset://sounds/action_jump_land.mp3",
		},
		Running = {
			SoundId = "rbxassetid://178190837", -- Free SoundId, will be played if theres no material sound
			Looped = true
		},
		Splash = {
			SoundId = "rbxasset://sounds/impact_water.mp3",
		},
		Swimming = {
			SoundId = "rbxasset://sounds/action_swim.mp3",
			Looped = true,
			Pitch = 1.6,
		},
		Air = {
			Looped = true,
			SoundId = "rbxassetid://329997777"
		},
		Brick = {
			Looped = true,
			SoundId = "rbxassetid://178190837"
		},
		Cobblestone = {
			Looped = true,
			SoundId = "rbxassetid://178190837"
		},
		Concrete = {
			Looped = true,
			SoundId = "rbxassetid://277067660"
		},
		CorrodedMetal = {
			Looped = true,
			SoundId = "rbxassetid://177940974"
		},
		DiamondPlate = {
			Looped = true,
			SoundId = "rbxassetid://177940974"
		},
		Fabric = {
			Looped = true,
			SoundId = "rbxassetid://133705377"
		},
		Foil = {
			Looped = true,
			SoundId = "rbxassetid://178190837"
		},
		ForceField = {
			Looped = true,
			SoundId = "rbxassetid://329997777"
		},
		Glass = {
			Looped = true,
			SoundId = "rbxassetid://178190837"
		},
		Granite = {
			Looped = true,
			SoundId = "rbxassetid://178054124"
		},
		Grass = {
			Looped = true,
			SoundId = "rbxassetid://177940963"
		},
		Ice = {
			Looped = true,
			SoundId = "rbxassetid://178190837"
		},
		Marble = {
			Looped = true,
			SoundId = "rbxassetid://178190837"
		},
		Metal = {
			Looped = true,
			SoundId = "rbxassetid://177940974"
		},
		Neon = {
			Looped = true,
			SoundId = "rbxassetid://177940974"
		},
		Pebble = {
			Looped = true,
			SoundId = "rbxassetid://178190837"
		},
		Plastic = {
			Looped = true,
			SoundId = "rbxassetid://178190837"
		},
		Sand = {
			Looped = true,
			SoundId = "rbxassetid://212011266"
		},
		Slate = {
			Looped = true,
			SoundId = "rbxassetid://178054124"
		},
		SmoothPlastic = {
			Looped = true,
			SoundId = "rbxassetid://178190837"
		},
		Snow = {
			Looped = true,
			SoundId = "rbxassetid://9125965255"
		},
		Wood = {
			Looped = true,
			SoundId = "rbxassetid://177940988"
		},
		WoodPlanks = {
			Looped = true,
			SoundId = "rbxassetid://211987063"
		},
		Sliding = {
			Looped = true,
			SoundId = "rbxassetid://9113824826",
			Volume = 2
		}
	}
}