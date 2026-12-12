freeslot("sfx_sonk01", "sfx_sonk02", "sfx_sonk03", "sfx_sonk04", "sfx_sonk05", "sfx_sonk06",
"sfx_sonk07")
sfxinfo[sfx_sonk01].caption = "Sonikino Talking (Normal)"
sfxinfo[sfx_sonk02].caption = "Sonikino Talking (Excited)"
sfxinfo[sfx_sonk03].caption = "Sonikino Talking (Angry)"
sfxinfo[sfx_sonk04].caption = "Sonikino Talking (Serious)"
sfxinfo[sfx_sonk05].caption = "Sonikino Talking (Unsure)"
sfxinfo[sfx_sonk06].caption = "Sonikino Talking (Confused)"
sfxinfo[sfx_sonk07].caption = "Sonikino Talking (Scared)"

local TB = CFTextBoxes

local sfz1001 = {
    [1] = {
        name = "???",
        portrait = {"sonikino", SPR2_TBXA, A, 1},
        color = SKINCOLOR_SONIKINO,
        text = "Hi! :D",
        sound = sfx_sonk02,
        next = 2
    },

    [2] = {
        name = "Sonikino",
        portrait = {"sonikino", SPR2_TBXA, A, 2},
        color = SKINCOLOR_SONIKINO,
        text = "I'm |wav|esc\x8ASonikino!|rst|esc\x80",
        sound = sfx_sonk01,
        next = 3
    },

    [3] = {
        name = "Sonikino",
        portrait = {"sonikino", SPR2_TBXA, A, 1},
        color = SKINCOLOR_SONIKINO,
        text = "I hope we can have a |wav|esc\x8Egreat time|rst|esc\x80 together!",
        sound = sfx_sonk01,
        next = 4
    },

    [4] = {
        name = "Sonikino",
        portrait = {"sonikino", SPR2_TBXA, A, 1},
        color = SKINCOLOR_SONIKINO,
        text = "Even though I (partially) can't move.",
        sound = sfx_sonk01,
        next = 5
    },
    [5] = {
        name = "Sonikino",
        portrait = {"sonikino", SPR2_TBXA, A, 1},
        color = SKINCOLOR_SONIKINO,
        text = "That's okay, you will see me later in the next levels.",
        sound = sfx_sonk01,
        next = 6
    },
    [6] = {
        name = "Sonikino",
        portrait = {"sonikino", SPR2_TBXA, A, 1},
        color = SKINCOLOR_SONIKINO,
        text = "Anyways, glad to see someone else that can talk over here!",
        sound = sfx_sonk02,
        next = 7
    },
    [7] = {
        name = "Sonikino",
        portrait = {"sonikino", SPR2_TBXA, A, 1},
        color = SKINCOLOR_SONIKINO,
        text = "Most things around here are just robots, so most of the time I simply admire this place...",
        sound = sfx_sonk03,
        next = 8
    },
    [8] = {
        name = "Sonikino",
        portrait = {"sonikino", SPR2_TBXA, A, 1},
        color = SKINCOLOR_SONIKINO,
        text = "I mean, it looks good, but it gets boring over time.",
        sound = sfx_sonk04,
        next = 9
    },
    [9] = {
        name = "Sonikino",
        portrait = {"sonikino", SPR2_TBXA, A, 1},
        color = SKINCOLOR_SONIKINO,
        text = "By the way, before you go: I'll give you these |wav|rbnvery special emblems|rst if you find me!",
        sound = sfx_sonk05,
        script = function(player)
            P_LinedefExecute(73, player.mo)
        end,
        next = 10
    },
    [10] = {
        name = "Sonikino",
        portrait = {"sonikino", SPR2_TBXA, A, 1},
        color = SKINCOLOR_SONIKINO,
        text = "Think of it as a tiny game of |wav|esc\x84hide|esc\x80 & |esc\x85seek|rst|esc\x80 with a reward at the end!",
        sound = sfx_sonk06,
        next = 11
    },
    [11] = {
        name = "Sonikino",
        portrait = {"sonikino", SPR2_TBXA, A, 1},
        color = SKINCOLOR_SONIKINO,
        text = "Well, that's all I have to say. Go |wav|rbnsave the world!|rst",
        sound = sfx_sonk07,
        script = function(player)
            P_LinedefExecute(74, player.mo)
        end,
        next = 0
    }
}

local sfz2001 = {
    [1] = {
        name = "Sonikino",
        portrait = {"sonikino", SPR2_TBXA, A, 2},
        color = SKINCOLOR_SONIKINO,
        text = "placeholder!",
        sound = sfx_sonk01,
        next = 2
    },
    [2] = {
        name = "Sonikino",
        portrait = {"sonikino", SPR2_TBXA, A, 2},
        color = SKINCOLOR_SONIKINO,
        text = "place... holder..?",
        sound = sfx_sonk01,
        next = 0
    }
}

local lhz1001 = {
    [1] = {
        name = "Sonikino",
        portrait = {"sonikino", SPR2_TBXA, A, 2},
        color = SKINCOLOR_SONIKINO,
        text = "placeholder!",
        sound = sfx_sonk01,
        next = 2
    },
    [2] = {
        name = "Sonikino",
        portrait = {"sonikino", SPR2_TBXA, A, 2},
        color = SKINCOLOR_SONIKINO,
        text = "place... holder..?",
        sound = sfx_sonk01,
        next = 0
    }
}

local lhz2001 = {
    [1] = {
        name = "Sonikino",
        portrait = {"sonikino", SPR2_TBXA, A, 2},
        color = SKINCOLOR_SONIKINO,
        text = "placeholder!",
        sound = sfx_sonk01,
        next = 2
    },
    [2] = {
        name = "Sonikino",
        portrait = {"sonikino", SPR2_TBXA, A, 2},
        color = SKINCOLOR_SONIKINO,
        text = "place... holder..?",
        sound = sfx_sonk01,
        next = 0
    }
}

local function giveDialogue(line, mobj, sector)
    if not (mobj and mobj.valid and mobj.player and mobj.player.valid) then
        return
    end

    local p = mobj.player

    if p.dead or p.spectator then
        return
    end

    local arg0 = line.args[0]

    if arg0 == 0 then
        TB:DisplayBox(p, sfz1001, false)
    elseif arg0 == 1 then
        TB:DisplayBox(p, sfz2001, false)
    end
end
addHook("LinedefExecute", giveDialogue, "SONKY")