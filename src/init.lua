dofile("Newsprings/1-SpringColors.lua")
dofile("Newsprings/2-V_Springs.lua")
dofile("Newsprings/3-H_Springs.lua")
dofile("Newsprings/4-D_Springs.lua")
dofile("Newsprings/5-B_Springs.lua")
dofile("Newsprings/6-SpringShell.lua")
dofile("Newsprings/Banpyura.lua")
dofile("hangoutstuff.lua")
dofile("hyperform1.lua")
dofile("hyperform2.lua")
dofile("hyperform3.lua")
dofile("hyperform4.lua")
dofile("newpalletes.lua")
dofile("sonk-and-emb.lua")
dofile("anim-transfo.lua")
dofile("paperemblems.lua")
if CFTextBoxes then
    error("A version of Clone Fighter's Text Boxes is already loaded. Aborting...", -1)
    return
end

dofile("TextboxLibrary.lua")
dofile("DialogsTexts.lua")