local composer = require( "composer" )
local scene2 = composer.newScene()

---------------------------------------------------------------------------------
-- All code outside of the listener functions will only be executed ONCE
-- unless "composer.removeScene()" is called.
---------------------------------------------------------------------------------

-- local forward references should go here

---------------------------------------------------------------------------------
W = display.contentWidth
H = display.contentHeight

-- "scene:create()"
function scene2:create( event )

  local sceneGroupC = self.view

  fundoCredito = display.newImageRect("menuScroll2.png",W,H)
  fundoCredito.x = W/2; fundoCredito.y = H/2


  sceneGroupC:insert(fundoCredito)




   -- Initialize the scene here.
   -- Example: add display objects to "sceneGroup", add touch listeners, etc.
end

-- "scene:show()"
function scene2:show( event )

   local sceneGroupC = self.view

   local phase = event.phase

   if ( phase == "will" ) then

    function voltar(e)
      if e.phase == "began" then
      elseif e.phase == "ended" then
		composer.removeHidden()
		composer.removeScene("creditos")
        composer.gotoScene( "menu")
      end
    end
    fundoCredito:addEventListener("touch", voltar)

      -- Called when the scene is still off screen (but is about to come on screen).
   elseif ( phase == "did" ) then
      -- Called when the scene is now on screen.
      -- Insert code here to make the scene come alive.
      -- Example: start timers, begin animation, play audio, etc.
   end
end

-- "scene:hide()"
function scene2:hide( event )

   local sceneGroupC = self.view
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
function scene2:destroy( event )

   local sceneGroupC = self.view
   fundoCredito:removeSelf()
   scene2:removeEventListener( "create", scene2 )
   scene2:removeEventListener( "show", scene2 )
   scene2:removeEventListener( "hide", scene2 )
   scene2:removeEventListener( "destroy", scene2 )
   -- Called prior to the removal of scene's view ("sceneGroup").
   -- Insert code here to clean up the scene.
   -- Example: remove display objects, save state, etc.
end

---------------------------------------------------------------------------------

-- Listener setup
scene2:addEventListener( "create", scene2 )
scene2:addEventListener( "show", scene2 )
scene2:addEventListener( "hide", scene2 )
scene2:addEventListener( "destroy", scene2 )

---------------------------------------------------------------------------------

return scene2