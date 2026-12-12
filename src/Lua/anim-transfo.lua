freeslot(
	"MT_FAKE_EMER",
	"S_FAKE_EMER",
	"MT_FAKE_DARK",
	"S_FAKE_DARK",
	"S_TRANSANIM",
	"SPR_SFSP",
	"MT_SUPERFORMSPARKLE",
	"S_SUPERFORMSPARKLE"
)

mobjinfo[MT_SUPERFORMSPARKLE] = {
	doomednum = -1,
	spawnstate = S_SUPERFORMSPARKLE,
	deathstate = S_NULL,
	spawnhealth = 999,
	deathsound = sfx_none,
	seesound = sfx_none,
	attacksound = sfx_none,
	painsound = sfx_none,
	activesound = sfx_none,
	painstate = S_NULL,
	speed = 10 * FRACUNIT,
	radius = 48 * FRACUNIT,
	height = 48 * FRACUNIT,
	flags = MF_SCENERY | MF_NOGRAVITY | MF_NOCLIPHEIGHT | MF_NOCLIP
}

states[S_SUPERFORMSPARKLE] = {
	sprite = SPR_SFSP,
	frame = FF_ANIMATE | FF_FULLBRIGHT | A,
	tics = 33,
	var1 = 10,
	var2 = 1,
	action = A_None,
	nextstate = S_NULL
}

addHook("MobjThinker", function(sparkle)
	if not (sparkle and sparkle.valid) then
		return
	end

	if sparkle.realColor then
		sparkle.color = sparkle.realColor
		return
	end

	if sparkle.source
	and sparkle.source.valid then
		sparkle.color = sparkle.source.color
	end
end, MT_SUPERFORMSPARKLE)

mobjinfo[MT_FAKE_EMER] = {
	spawnstate = S_FAKE_EMER,
	radius = 16*FU,
	height = 24*FU,
	flags = MF_SCENERY | MF_NOCLIPHEIGHT
}

states[S_FAKE_EMER] = {
	sprite = SPR_CEMG,
	frame = FF_FULLBRIGHT,
	tics = 1
}

mobjinfo[MT_FAKE_DARK] = {
	spawnstate = S_FAKE_DARK,
	radius = 16*FU,
	height = 24*FU,
	flags = MF_SCENERY | MF_NOCLIPHEIGHT
}

states[S_FAKE_DARK] = {
	sprite = SPR_NDKE,
	frame = FF_FULLBRIGHT,
	tics = 1
}

local RING_COST = 50
local MANY_OF_ORBS = 7

local SU_TIC_ABC = 30
local SU_TIC_DEF = 8
local SU_TIC_G = 7

local HY_TIC_ABC = 45
local HY_TIC_DEF = 10
local HY_TIC_G = 8

local SOUND_TICS = 70
local EXPAND_TICS = 50
local INITIAL_SPEED = 2 * FRACUNIT
local ORB_ACCELERATION = FRACUNIT / 20
local ORB_DISTANCE = 96 * FRACUNIT

local EMERALD_COLORS = {
	SKINCOLOR_GREEN,
	SKINCOLOR_PURPLE,
	SKINCOLOR_BLUE,
	SKINCOLOR_CYAN,
	SKINCOLOR_TANGERINE,
	SKINCOLOR_RED,
	SKINCOLOR_WHITE
}

local DARK_EMERALD_COLOR = SKINCOLOR_BLACK

local SPARKLE_DIVIDE = 1

local SU_SHAKE_START = 2 * FRACUNIT
local SU_SHAKE_STEP1 = 8 * FRACUNIT
local SU_SHAKE_STEP2 = 10 * FRACUNIT
local SU_SHAKE_STEP3 = 14 * FRACUNIT

local HY_SHAKE_START = 3 * FRACUNIT
local HY_SHAKE_STEP1 = 12 * FRACUNIT
local HY_SHAKE_STEP2 = 16 * FRACUNIT
local HY_SHAKE_STEP3 = 22 * FRACUNIT

local SHAKE_INTERVAL = 3

local MUSIC_FADE_DURATION = 2250

local CHARGING_SOUND = sfx_s3ka4

local function IsHyperCapable(p)
	return p.hyper ~= nil
		and p.hyper.isunlocked == true
		and p.hyper.transformed == false
end

local function GetTimes(hyper)
	local abcTics
	local defTics
	local gTics

	if hyper then
		abcTics = HY_TIC_ABC
		defTics = HY_TIC_DEF
		gTics = HY_TIC_G
	else
		abcTics = SU_TIC_ABC
		defTics = SU_TIC_DEF
		gTics = SU_TIC_G
	end

	local frameAEnd = abcTics
	local frameBEnd = abcTics * 2
	local step2End = abcTics * 3
	local step25End = step2End + SOUND_TICS
	local step3Start = step25End + 1
	local frameDEnd = step3Start + defTics
	local frameEEnd = frameDEnd + defTics
	local frameFEnd = frameEEnd + defTics
	local step3End = frameFEnd + gTics

	return frameAEnd, frameBEnd, step2End, step25End, step3Start, step3End
end

local function GetOrbDistance(t, step2End, step25End)
	if t <= EXPAND_TICS then
		local progress = FixedDiv(
			t * FRACUNIT,
			EXPAND_TICS * FRACUNIT
		)

		return FixedMul(ORB_DISTANCE, progress)
	end

	if t <= step2End then
		return ORB_DISTANCE
	end

	if t >= step25End then
		return 0
	end

	local remaining = step25End - t
	local convergeTime = step25End - step2End

	local progress = FixedDiv(
		remaining * FRACUNIT,
		convergeTime * FRACUNIT
	)

	progress = FixedMul(progress, progress)

	return FixedMul(ORB_DISTANCE, progress)
end

local function GetOrbAngularSpeed(t)
	return INITIAL_SPEED + FixedMul(
		t * FRACUNIT,
		ORB_ACCELERATION
	)
end

local function GetTransformFrame(t, frameAEnd, frameBEnd, step2End, step3Start, frameDEnd, frameEEnd, frameFEnd)
	if t <= frameAEnd then
		return A
	end

	if t <= frameBEnd then
		return B
	end

	if t <= step2End then
		return C
	end

	if t <= frameDEnd then
		return D
	end

	if t <= frameEEnd then
		return E
	end

	if t <= frameFEnd then
		return F
	end

	return G
end

-- Gradual shake strength.
local function GetShakeStrength(t, frameAEnd, frameBEnd, step2End,step25End,hyper)
	local startStrength, step1MaxStrength, step2Strength, step3Strength

	if hyper then
		startStrength = HY_SHAKE_START
		step1MaxStrength = HY_SHAKE_STEP1
		step2Strength = HY_SHAKE_STEP2
		step3Strength = HY_SHAKE_STEP3
	else
		startStrength = SU_SHAKE_START
		step1MaxStrength = SU_SHAKE_STEP1
		step2Strength = SU_SHAKE_STEP2
		step3Strength = SU_SHAKE_STEP3
	end

	if t <= frameAEnd then
		local progress = FixedDiv(
			t * FRACUNIT,
			frameAEnd * FRACUNIT
		)

		progress = FixedMul(progress, progress)

		return startStrength + FixedMul(
			step1MaxStrength - startStrength,
			progress
		)
	end

	if t <= frameBEnd then
		return step1MaxStrength
	end

	if t <= step2End then
		return step2Strength
	end

	if t <= step25End then
		return 0
	end

	return step3Strength
end

local function ApplyShake(mo, strength)
	if strength <= 0 then
		return
	end

	local screenStrength = FixedDiv(strength, FRACUNIT)

	P_StartQuake(screenStrength, SHAKE_INTERVAL)

	mo.momx = P_RandomRange(-2, 2) * FRACUNIT
	mo.momy = P_RandomRange(-2, 2) * FRACUNIT
	mo.momz = P_RandomRange(-1, 1) * FRACUNIT
end

local function FadeCurrentMusic()
	if S_FadeMusic then
		S_FadeMusic(0, MUSIC_FADE_DURATION)
	end
end

local function SpawnEmeraldSparkle(sourceMobj)
	local sparkle = P_SpawnMobjFromMobj(
		sourceMobj,
		0,
		0,
		sourceMobj.height / 3,
		MT_SUPERFORMSPARKLE
	)

	if not (sparkle and sparkle.valid) then
		return
	end

	sparkle.scale = sourceMobj.scale / SPARKLE_DIVIDE
	sparkle.colorized = true
	sparkle.color = sourceMobj.color
	sparkle.source = sourceMobj
	sparkle.momx = P_RandomRange(-1, 1) * FRACUNIT
	sparkle.momy = P_RandomRange(-1, 1) * FRACUNIT
	sparkle.momz = P_RandomRange(0, 2) * FRACUNIT
	sparkle.fuse = 6
end

local ACTUAL_EMERALDS = {
	MT_EMERALD1,
	MT_EMERALD2,
	MT_EMERALD3,
	MT_EMERALD4,
	MT_EMERALD5,
	MT_EMERALD6,
	MT_EMERALD7
}

local SPARKLE_INTERVAL = 4

local function SpawnRealEmeraldSparkle(sourceMobj, color)
	if not (sourceMobj and sourceMobj.valid) then
		return
	end

	local sparkle = P_SpawnMobjFromMobj(
		sourceMobj,
		0,
		0,
		sourceMobj.height / 3,
		MT_SUPERFORMSPARKLE
	)

	if not (sparkle and sparkle.valid) then
		return
	end

	sparkle.scale = sourceMobj.scale / SPARKLE_DIVIDE
	sparkle.colorized = true
	sparkle.color = color
	sparkle.realColor = color
	sparkle.source = sourceMobj
	sparkle.momx = P_RandomRange(-1, 1) * FRACUNIT
	sparkle.momy = P_RandomRange(-1, 1) * FRACUNIT
	sparkle.momz = P_RandomRange(0, 2) * FRACUNIT
	sparkle.fuse = 6
end

for i = 1, #ACTUAL_EMERALDS do
	local emeraldType = ACTUAL_EMERALDS[i]
	local emeraldColor = EMERALD_COLORS[i]

	addHook("MobjThinker", function(mo)
		if not (mo and mo.valid) then
			return
		end

		if leveltime % SPARKLE_INTERVAL == 0 then
			SpawnRealEmeraldSparkle(mo, emeraldColor)
		end
	end, emeraldType)
end

addHook("MobjThinker", function(mo)
	if not (mo and mo.valid) then
		return
	end

	if leveltime % SPARKLE_INTERVAL == 0 then
		SpawnRealEmeraldSparkle(mo, DARK_EMERALD_COLOR)
	end
end, MT_DARKEMER)

--------------------------------------------------------------------------
-- Custom transformation action
--------------------------------------------------------------------------

function A_PreSuper(mo, var1, var2)
	if not (mo and mo.valid and mo.player) then
		return
	end

	local p = mo.player

	local hyper = p.superIshyper or false

	local frameAEnd, frameBEnd, step2End, step25End, step3Start, step3End =
		GetTimes(hyper)

	local defTics = hyper
		and HY_TIC_DEF
		or SU_TIC_DEF

	local frameDEnd = step3Start + defTics
	local frameEEnd = frameDEnd + defTics
	local frameFEnd = frameEEnd + defTics

	mo.flags = $ | MF_NOGRAVITY
	mo.momx = 0
	mo.momy = 0
	mo.momz = 0

	p.powers[pw_nocontrol] = 2
	p.powers[pw_flashing] = 2

	p.superanim = (p.superanim or 0) + 1

	if p.superanim == step2End + 1 then
		if CHARGING_SOUND then
			S_StartSound(mo, CHARGING_SOUND)
		end
	end

	if p.superanim == step3Start then
		p.charflags = $ | SF_SUPER
		P_DoSuperTransformation(p, false)
		mo.state = S_TRANSANIM
		--P_FlashPal(p, PAL_WHITE, 3)

		if hyper then
			P_NukeEnemies(mo, mo, 1214 * FRACUNIT)
			P_NukeEnemies(mo, mo, 1758 * FRACUNIT)
			P_NukeEnemies(mo, mo, 1982 * FRACUNIT)
			P_NukeEnemies(mo, mo, 2461 * FRACUNIT)
			P_StartQuake(70 * FRACUNIT, 13)
			S_StopSound(mo)
			S_StartSound(mo, sfx_hypefx)
			if Hyper_screenFlash == 1 then
				P_FlashPal(p, PAL_WHITE, 3)
			end
		end
	end

	p.mo.sprite2 = SPR2_TRNS
	p.mo.frame = GetTransformFrame(
		p.superanim,
		frameAEnd,
		frameBEnd,
		step2End,
		step3Start,
		frameDEnd,
		frameEEnd,
		frameFEnd
	)

	local shakeStrength = GetShakeStrength(
		p.superanim,
		frameAEnd,
		frameBEnd,
		step2End,
		step25End,
		hyper
	)

	if p.superanim % SHAKE_INTERVAL == 0 then
		ApplyShake(mo, shakeStrength)
	end

	if p.superanim < step3Start then
		local distance = GetOrbDistance(
			p.superanim,
			step2End,
			step25End
		)

		local angularSpeed = GetOrbAngularSpeed(p.superanim)
		local baseAngle = p.superanim * angularSpeed

		for i = 0, MANY_OF_ORBS - 1 do
			local angle = FixedAngle(
				(i * (360 * FRACUNIT / MANY_OF_ORBS))
				+ baseAngle
			)

			local xofs = FixedMul(sin(angle), distance)
			local yofs = FixedMul(cos(angle), distance)
			local zofs = mo.height >> 1
			local orb = P_SpawnMobjFromMobj(
				mo,
				xofs,
				yofs,
				zofs,
				MT_FAKE_EMER
			)

			if orb and orb.valid then
				orb.frame = i | FF_FULLBRIGHT
				orb.tics = 2
				orb.color = EMERALD_COLORS[i + 1]

				if leveltime % 4 == 0 then
					SpawnEmeraldSparkle(orb)
				end
			end
		end
	end

	if hyper and p.superanim <= step25End then
		local darkZ
		local darkX = 0
		local darkY = 0
		local darkReturnTics = 25
		local darkReturnStart = step25End - darkReturnTics

		if p.superanim <= step2End then
			local progress = FixedDiv(
				p.superanim * FRACUNIT,
				step2End * FRACUNIT
			)

			darkZ = FixedMul(mo.height, progress) + (mo.height >> 1)
		elseif p.superanim <= darkReturnStart then
			darkZ = mo.height + (mo.height >> 1)
		else

			local elapsed = p.superanim - darkReturnStart
			local convergeTime = darkReturnTics
			local progress = FixedDiv(
				elapsed * FRACUNIT,
				convergeTime * FRACUNIT
			)

			progress = FixedMul(progress, progress)

			local topZ = mo.height + (mo.height >> 1)
			local centerZ = mo.height >> 1

			darkZ = centerZ + FixedMul(
				topZ - centerZ,
				FRACUNIT - progress
			)

			local swing = FixedMul(
				16 * FRACUNIT,
				sin(FixedAngle(progress * 180))
			)

			darkX = swing
			darkY = 0
		end

		local darkOrb = P_SpawnMobjFromMobj(
			mo,
			darkX,
			darkY,
			darkZ,
			MT_FAKE_DARK
		)

		if darkOrb and darkOrb.valid then
			darkOrb.frame = FF_FULLBRIGHT
			darkOrb.tics = 2
			darkOrb.color = DARK_EMERALD_COLOR

			if leveltime % 4 == 0 then
				SpawnEmeraldSparkle(darkOrb)
			end
		end
	end

	if p.superanim >= step3End then
		mo.flags = $ & ~MF_NOGRAVITY
		mo.state = P_IsObjectOnGround(mo)
			and S_PLAY_STND
			or S_PLAY_FALL
		p.superanim = 0
		p.superIshyper = false
	end
end

states[S_TRANSANIM] = {
	sprite = SPR_PLAY,
	sprite2 = SPR2_TRNS,
	frame = A,
	tics = 1,
	action = A_PreSuper,
	nextstate = S_TRANSANIM
}

addHook("MapChange", function()
	for p in players.iterate do
		p.superanim = 0
		p.superIshyper = false
		p.superprevbuttons = 0
	end
end)

addHook("PlayerSpawn", function(p)
	p.superanim = 0
	p.superIshyper = false
	p.superprevbuttons = 0
end)

addHook("PlayerThink", function(p)
	if not (p.mo and p.mo.valid) then
		return
	end

	local attacking = (p.cmd.buttons & BT_ATTACK) ~= 0
	local attackPressed = attacking
		and ((p.superprevbuttons or 0) & BT_ATTACK) == 0

	p.superprevbuttons = p.cmd.buttons

	if p.superanim then
		if p.mo.state ~= S_TRANSANIM then
			p.mo.state = S_TRANSANIM
		end
		p.powers[pw_nocontrol] = 2
		return
	end

	if p.powers[pw_super] then
		return
	end

	if p.rings < RING_COST
	or not All7Emeralds(emeralds) then
		return
	end

	if not attackPressed then
		return
	end

	if p.mo.state == S_TRANSANIM then
		return
	end

	FadeCurrentMusic()
	p.powers[pw_flashing] = 2
	p.superIshyper = IsHyperCapable(p)
	p.mo.state = S_TRANSANIM
end)