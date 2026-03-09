local composer = require( "composer" )
local scene = composer.newScene()

---------------------------------------------------------------------------------
-- All code outside of the listener functions will only be executed ONCE
-- unless "composer.removeScene()" is called.
---------------------------------------------------------------------------------

-- local forward references should go here

---------------------------------------------------------------------------------
W = display.contentWidth
H = display.contentHeight

-- "scene:create()"
function scene:create( event )

  local sceneGroup = self.view
  ContinuarJogo = false
  fundoMenu = display.newImageRect("menu.jpg",W,H)
  fundoMenu.x = W/2; fundoMenu.y = H/2
  botao1 = display.newRect(9*W/20,20.6*H/30,W/3,H/22)
  botao1.alpha = 0.2; botao1:setFillColor(1,0,0)
  botao1.isVisible = false; botao1.isHitTestable = true
  botao2 = display.newRect(9*W/20,30*H/40,W/3,H/20)
  botao2.isVisible = false; botao2.isHitTestable = true
  botao3 = display.newRect(9*W/20,32.5*H/40,W/3,H/20)
  botao3.isVisible = false; botao3.isHitTestable = true

  sceneGroup:insert(fundoMenu)
  sceneGroup:insert(botao1)
  sceneGroup:insert(botao2)
  sceneGroup:insert(botao3)

  


   -- Initialize the scene here.
   -- Example: add display objects to "sceneGroup", add touch listeners, etc.
end

-- "scene:show()"
function scene:show( event )

   local sceneGroup = self.view

   local phase = event.phase

   if ( phase == "will" ) then

    function irParaJogo(e)
      if e.phase == "began" then
        display.getCurrentStage():setFocus( e.target )
        botao1.isVisible = true
      elseif e.phase == "ended" then
        botao1.isVisible = false
        display.getCurrentStage():setFocus( nil )
        composer.gotoScene( "game")
      end
    end
    botao1:addEventListener("touch", irParaJogo)
	
	function irCreditos(e)
      if e.phase == "began" then
        display.getCurrentStage():setFocus( e.target )
        botao3.isVisible = true
      elseif e.phase == "ended" then
        botao3.isVisible = false
        display.getCurrentStage():setFocus( nil )
        composer.gotoScene( "creditos")
      end
    end
    botao3:addEventListener("touch", irCreditos)
	
	function continuar(e)
		local path = system.pathForFile( "myfile.txt", system.DocumentsDirectory )
		local file = io.open( path, "r" )
		if file then
			if e.phase == "began" then
			display.getCurrentStage():setFocus( e.target )
			botao2.isVisible = true
			elseif e.phase == "ended" then
			botao2.isVisible = false
			display.getCurrentStage():setFocus( nil )
			ContinuarJogo = true
			composer.gotoScene( "game")
			end
		else
			alert = native.showAlert( "NO FILE", "There is no saved game")
		end
    end
    botao2:addEventListener("touch", continuar)

      -- Called when the scene is still off screen (but is about to come on screen).
   elseif ( phase == "did" ) then
      -- Called when the scene is now on screen.
      -- Insert code here to make the scene come alive.
      -- Example: start timers, begin animation, play audio, etc.
   end
end

-- "scene:hide()"
function scene:hide( event )

   local sceneGroup = self.view
   local phase = event.phase

   if ( phase == "will" ) then
      -- Called when the scene is on screen (but is about to go off screen).
      -- Insert code here to "pause" the scene.
      -- Example: stop timers, stop animation, stop audio, etc.
   elseif ( phase == "did" ) then
      -- Called immediately after scene goes off screen.
   end
end

-- "scene:destroy()"
function scene:destroy( event )

   local sceneGroup = self.view
    fundoMenu:removeSelf()
	botao1:removeSelf()
	botao2:removeSelf()
	botao3:removeSelf()
   -- Called prior to the removal of scene's view ("sceneGroup").
   -- Insert code here to clean up the scene.
   -- Example: remove display objects, save state, etc.
end

---------------------------------------------------------------------------------

-- Listener setup
scene:addEventListener( "create", scene )
scene:addEventListener( "show", scene )
scene:addEventListener( "hide", scene )
scene:addEventListener( "destroy", scene )

---------------------------------------------------------------------------------

return scene

