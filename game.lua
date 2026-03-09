local composer = require( "composer" )
local scene = composer.newScene()
require "sqlite3"

--Step One: Initializing the database and creating the settings table
local data_path=system.pathForFile("data.db",system.DocumentsDirectory);
db=sqlite3.open(data_path);
print( "sqlite version " .. sqlite3.version() )


function guardarDadosArgola(argola,posX,posY,rot,r,g,b)   
    sql="DELETE FROM Argolas WHERE Argola='"..argola.."'";
    db:exec( sql )
    
    sql="INSERT INTO Argolas  VALUES ('"..argola.."',"..posX..","..posY..","..rot..","..r..","..g..","..b..");";
    db:exec( sql )  
end

function lerDadosArgola(argola) --para inteiros

    local sql="SELECT * FROM Argolas WHERE Argola='"..argola.."'";  
	local posicaoX=-1;local posicaoY=-1;local rotacao=-1;local Red=-1;local Green=-1;local Blue=-1;

    for row in db:nrows(sql) do
        posicaoX=row.posicaoX;
		posicaoY=row.posicaoY;
		rotacao=row.rotacao;
		Red=row.Red;
		Green=row.Green;
		Blue=row.Blue;
    end
    return posicaoX,posicaoY,rotacao,Red,Green,Blue;
end

---------------------------------------------------------------------------------
-- All code outside of the listener functions will only be executed ONCE
-- unless "composer.removeScene()" is called.
---------------------------------------------------------------------------------

-- local forward references should go here

---------------------------------------------------------------------------------
W = display.contentWidth
H = display.contentHeight
vetorArgolasX = {}
vetorArgolasY = {}
vetorArgolasAngle = {}
vetorArgolasColorR = {}
vetorArgolasColorG = {}
vetorArgolasColorB = {}

-- "scene:create()"
function scene:create( event )

   local sceneGroup = self.view

   local physics = require( "physics" )
   physics.start()
   physics.pause()
   somBubbles = audio.loadSound("bubbleZero2.wav")
   somBubbles2 = audio.loadSound("bubbleZero3.wav")
   --physics.setDrawMode("hybrid")

   fundo = display.newImageRect("fundo.jpg",W,H)
   fundo.anchorX = 0; fundo.anchorY = 0; fundo.x = 0; fundo.y = 0

   --Resolx =display.newText(""..W,50,50)
   --Resoly =display.newText(""..H,50,100)

   chao = display.newRect(display.contentWidth/2,display.contentHeight+H/256,W,H/128)
   physics.addBody(chao, "static", {density = 10.0, friction = 0, bounce = 0, isSensor = false})
   esquerda = display.newRect(display.contentWidth+W/144,display.contentHeight/2,W/72,H)
   physics.addBody(esquerda, "static", {density = 10.0, friction = 0, bounce = 0, isSensor = false})
   direita = display.newRect(-W/144,display.contentHeight/2,W/72,H)
   physics.addBody(direita, "static", {density = 10.0, friction = 0, bounce = 0, isSensor = false})
   cima = display.newRect(display.contentWidth/2,-H/256,W,H/128)
   physics.addBody(cima, "static", {density = 10.0, friction = 0, bounce = 0, isSensor = false})

   botaoEsquerdo = display.newRect(0,H,W/2,H/2)
   botaoEsquerdo.anchorX = 0; botaoEsquerdo.anchorY = 1
   botaoEsquerdo.isVisible = false; botaoEsquerdo.isHitTestable = true
   botaoDireito = display.newRect(W,H,W/2,H/2)
   botaoDireito.anchorX = 1; botaoDireito.anchorY = 1
   botaoDireito.isVisible = false; botaoDireito.isHitTestable = true

  agua = physics.newParticleSystem(
    {
      filename = "particle.png",
      radius = W/36,
      imageRadius = W/18
    }
  )
  bolhas = physics.newParticleSystem(
    {
      filename = "particlebolha.png",
      radius = W/18,
      imageRadius = W/14.4,
    }
  )



  nAltura = math.floor(H/10)
  print(nAltura)
  nLargura = math.floor(W/10)
  print(nLargura)

  for j = 1, nAltura do 
    for i = 1, nLargura do
      agua:createParticle( -- testParticleSystem:removeSelf()
            {
               flags = "water",
               velocityX = 0,
               velocityY = 0,
               x = W/36*i,
               y = W/36*j
            }
      )
    end
  end

  CollisionFilter = { groupIndex = -1 }
  barraDeArgolaT1 = display.newImageRect("barraDeArgolas.png",W/10,2*H/8,W/2-W/4,H/2)
  barraDeArgolaT1.x = W/2-W/4; barraDeArgolaT1.y = H/2
  physics.addBody(barraDeArgolaT1,"static",{density = 1000,filter = CollisionFilter,shape = {W/100,H/12,-W/100,H/12,-W/100,-H/10,0,-H/9,W/100,-H/10}})
  BaseBarraArgolaT1 = display.newCircle(0,0,0)
  BaseBarraArgolaT1.x = barraDeArgolaT1.x; BaseBarraArgolaT1.y = barraDeArgolaT1.y + barraDeArgolaT1.height/2.5
  physics.addBody(BaseBarraArgolaT1,"static",{radius = (W/27.3043478)*6/5,density = 10000,filter = CollisionFilter})


  barraDeArgolaT2 = display.newImageRect("barraDeArgolas.png",W/10,2*H/8,W/2+W/4,H/2)
  barraDeArgolaT2.x = W/2+W/4; barraDeArgolaT2.y = H/2
  physics.addBody(barraDeArgolaT2,"static",{density = 1000,filter = CollisionFilter,shape = {W/100,H/12,-W/100,H/12,-W/100,-H/10,0,-H/9,W/100,-H/10}})
  BaseBarraArgolaT2 = display.newCircle(0,0,0)
  BaseBarraArgolaT2.x = barraDeArgolaT2.x; BaseBarraArgolaT2.y = barraDeArgolaT2.y + barraDeArgolaT2.height/2.5
  physics.addBody(BaseBarraArgolaT2,"static",{radius = (W/27.3043478)*6/5,density = 10000,filter = CollisionFilter})
  
  if ContinuarJogo == false then
  argolas = {}
  argolasEsquerda = {}
  argolasDireita = {}
  sensorArgola = {}
  for i = 1,10 do
    argolas[i] = display.newImageRect("coin3.png",W/8.2,W/36,W/2,19*H/20)
    argolas[i].x = math.random(W/10,9*W/10)
    argolas[i].y = math.random(10*H/20,18*H/20)
    physics.addBody(argolas[i],{density = W/9.6, friction = 0.1, bounce = 0, shape = {-W/100, W/720, -W/100, -W/720, W/100, -W/720, W/100, W/720}})
    argolas[i].isSensor = true
    r = math.random(0,10000)/10000
    g = math.random(0,10000)/10000
    b = math.random(0,10000)/10000
	
    argolas[i]:setFillColor(r,g,b)
	argolas[i].isBullet = true
	argolas[i].alpha = 0.8
	argolas[i].colorR = r
	argolas[i].colorG = g
	argolas[i].colorB = b

    argolasEsquerda[i] = display.newRect(argolas[i].x - argolas[i].width/3 -argolas[i].width/20,argolas[i].y,0,0)
    physics.addBody(argolasEsquerda[i],"dynamic",{density = W/9.6,friction = 1,bounce = 0,radius = W/72})
    argolasDireita[i] = display.newRect(argolas[i].x + argolas[i].width/3 +argolas[i].width/20,argolas[i].y,0,0)
    physics.addBody(argolasDireita[i],"dynamic",{density = W/9.6,friction = 1,bounce = 0,radius = W/72})

    sensorArgola[i] = display.newRect(argolas[i].x,argolas[i].y,argolas[i].width,argolas[i].height/2)
    physics.addBody(sensorArgola[i],"dynamic",{density = W/6.6,friction = 0,bounce = 0, filter = CollisionFilter})
    sensorArgola[i].isVisible = false; sensorArgola[i].isHitTestable = true; sensorArgola[i].isBullet = true

    juntarArgolaSensor = physics.newJoint( "weld", argolas[i], sensorArgola[i], argolas[i].x, argolas[i].y )
    juntarArgolaDireita = physics.newJoint( "weld", argolas[i], argolasDireita[i], argolas[i].x, argolas[i].y )
    juntarArgolaDireitaSensor = physics.newJoint( "weld", sensorArgola[i], argolasDireita[i], sensorArgola[i].x, sensorArgola[i].y )
    juntarArgolaEsquerda = physics.newJoint( "weld", argolas[i], argolasEsquerda[i], argolas[i].x, argolas[i].y )
    juntarArgolaEsquerdaSensor = physics.newJoint( "weld", sensorArgola[i], argolasEsquerda[i], sensorArgola[i].x, sensorArgola[i].y )
  end
  else
	argolas = {}
	argolasEsquerda = {}
	argolasDireita = {}
	sensorArgola = {}
				local path = system.pathForFile( "myfile.txt", system.DocumentsDirectory )
				local file, errorString = io.open( path, "r" )

				local lines = {}
				if not file then
					print( "File error: " .. errorString )
				else
					for line in file:lines() do
						table.insert( lines, line)
					end
					io.close( file )
				end
				file = nil
    local data_path=system.pathForFile("data.db",system.DocumentsDirectory);-- SQLITE
	db=sqlite3.open(data_path); --SQLITE
	for i = 1,10 do
		argolas[i] = display.newImageRect("coin3.png",W/8.2,W/36,W/2,19*H/20)
		j = i+(5*(i-1))
		local _x,_y,_rot,_r,_g,_b = lerDadosArgola("Argola ".. i) --SQLITE
		print (_x,_y,_rot,_r,_g,_b) --SQLITE
		--argolas[i].x = tonumber (lines[j])
		--argolas[i].y = tonumber (lines[j+1])
		argolas[i].x = _x --SQLITE
		argolas[i].y =_y --SQLITE
		
		physics.addBody(argolas[i],{density = W/9.6, friction = 0.1, bounce = 0, shape = {-W/100, W/720, -W/100, -W/720, W/100, -W/720, W/100, W/720}})
		argolas[i].isSensor = true
		--r = tonumber (lines[j+3])
		--g = tonumber (lines[j+4])
		--b = tonumber (lines[j+5])
		r = _r --SQLITE
		g = _g --SQLITE
		b = _b --SQLITE
		print(argolas[i].x.."\n"..argolas[i].y.."\n"..argolas[i].rotation.."\n"..r.."\n"..g.."\n"..b.."\n".."\n")
	
		argolas[i]:setFillColor(r,g,b)
		argolas[i].isBullet = true
		argolas[i].alpha = 0.8
		argolas[i].colorR = r
		argolas[i].colorG = g
		argolas[i].colorB = b

		argolasEsquerda[i] = display.newRect(argolas[i].x - argolas[i].width/3 -argolas[i].width/20,argolas[i].y,0,0)
		physics.addBody(argolasEsquerda[i],"dynamic",{density = W/9.6,friction = 1,bounce = 0,radius = W/72})
		argolasDireita[i] = display.newRect(argolas[i].x + argolas[i].width/3 +argolas[i].width/20,argolas[i].y,0,0)
		physics.addBody(argolasDireita[i],"dynamic",{density = W/9.6,friction = 1,bounce = 0,radius = W/72})

		sensorArgola[i] = display.newRect(argolas[i].x,argolas[i].y,argolas[i].width,argolas[i].height/2)
		physics.addBody(sensorArgola[i],"dynamic",{density = W/6.6,friction = 0,bounce = 0, filter = CollisionFilter})
		sensorArgola[i].isVisible = false; sensorArgola[i].isHitTestable = true; sensorArgola[i].isBullet = true

		juntarArgolaSensor = physics.newJoint( "weld", argolas[i], sensorArgola[i], argolas[i].x, argolas[i].y )
		juntarArgolaDireita = physics.newJoint( "weld", argolas[i], argolasDireita[i], argolas[i].x, argolas[i].y )
		juntarArgolaDireitaSensor = physics.newJoint( "weld", sensorArgola[i], argolasDireita[i], sensorArgola[i].x, sensorArgola[i].y )
		juntarArgolaEsquerda = physics.newJoint( "weld", argolas[i], argolasEsquerda[i], argolas[i].x, argolas[i].y )
		juntarArgolaEsquerdaSensor = physics.newJoint( "weld", sensorArgola[i], argolasEsquerda[i], sensorArgola[i].x, sensorArgola[i].y )
		--argolas[i].rotation = tonumber (lines[j+2])
		argolas[i].rotation = _rot --SQLITE
	end
  end

  triangulo = display.newRect(0,0,0,0)
  triangulo.x = W/2; triangulo.y = H
  physics.addBody(triangulo,"static",{density = 1000, shape = {-W/4,0,0,-W/15,W/4,0}})
  trianguloImagem = display.newImageRect("sanddune2.png",W/2,W/15)
  trianguloImagem.x = W/2; trianguloImagem.y = H - W/30

  home = display.newImageRect("home.png",W/7,W/7)
  home.anchorX = 1; home.anchorY = 0; home.x = W - W/100; home.y = 0 + W/100


  sceneGroup:insert(fundo)
  --sceneGroup:insert(Resolx)
  --sceneGroup:insert(Resoly)
  sceneGroup:insert(chao)
  sceneGroup:insert(trianguloImagem)
  sceneGroup:insert(esquerda)
  sceneGroup:insert(direita)
  sceneGroup:insert(cima)
  sceneGroup:insert(botaoEsquerdo)
  sceneGroup:insert(botaoDireito)
  sceneGroup:insert(barraDeArgolaT1)
  sceneGroup:insert(barraDeArgolaT2)
  sceneGroup:insert(BaseBarraArgolaT1)
  sceneGroup:insert(BaseBarraArgolaT2)
  sceneGroup:insert(triangulo)
  for i =1,10 do
    sceneGroup:insert(argolas[i])
  end
  sceneGroup:insert(agua)
  sceneGroup:insert(bolhas)
  sceneGroup:insert(home)


   -- Initialize the scene here.
   -- Example: add display objects to "sceneGroup", add touch listeners, etc.
end

-- "scene:show()"
function scene:show( event )

   local sceneGroup = self.view

   physics.start()
   homeAtivo = false
   

   local phase = event.phase

   if ( phase == "will" ) then
   
   
   
		function abrirMenu(e) -- MENU DE PAUSE --
		  if e.phase == "began" then
			  if homeAtivo == false then
				homeAtivo = true
				botaoDireito.isHitTestable = false
				botaoEsquerdo.isHitTestable = false
				physics.pause()
				escurecer = display.newRect(W/2,H/2,W,H)
				escurecer:setFillColor(0, 0, 0,.4)
				menuAberto = display.newImageRect("menuScroll1.png",19*W/20,2*H/3)
				menuAberto.x = W/2;menuAberto.y = H/2
				resume = display.newRect(W/2,2*H/6,3*W/7,H/10)
				resume.alpha = 0.2; resume:setFillColor(1,0,0); resume.tipo = "resume"
				resume.isVisible = false; resume.isHitTestable = true
				restart = display.newRect(W/2,8*H/17,3*W/7,H/10)
				restart.alpha = 0.2; restart:setFillColor(1,0,0); restart.tipo = "restart"
				restart.isVisible = false; restart.isHitTestable = true
				Exit = display.newRect(W/2,5*H/8,3*W/7,H/10)
				Exit.alpha = 0.2; Exit:setFillColor(1,0,0); Exit.tipo = "Exit"
				Exit.isVisible = false; Exit.isHitTestable = true
				sceneGroup:insert(escurecer)
				sceneGroup:insert(menuAberto)
				sceneGroup:insert(resume)
				sceneGroup:insert(restart)
				sceneGroup:insert(Exit)
				
				local function opcaoMenu(e)
					if e.target.tipo == "resume" then
						resume:removeSelf()
						restart:removeSelf()
						Exit:removeSelf()
						menuAberto:removeSelf()
						escurecer:removeSelf()
						homeAtivo = false
						botaoDireito.isHitTestable = true
						botaoEsquerdo.isHitTestable = true
						physics.start()
					elseif e.target.tipo == "restart" then
						ContinuarJogo = false
						composer.removeHidden()
						composer.removeScene("game")
						composer.gotoScene("game")
					elseif e.target.tipo == "Exit" then
						composer.removeHidden()
						composer.removeScene("game")
						composer.gotoScene("menu")
					end
				end
				resume:addEventListener("tap",opcaoMenu)
				restart:addEventListener("tap",opcaoMenu)
				Exit:addEventListener("tap",opcaoMenu)
			  end 
		  elseif e.phase == "ended" then
		  end
	   end
	   home:addEventListener("touch", abrirMenu)-- FIM DO MENU DE PAUSE --
    botaoPressionado = false
	
    multiplicadorForca = 1
    local function enterFrameListener()
        if holding then
          botaoPressionado = true
			volume = math.random(1,1000)/1000
			somTocar = math.random(1,2)
			audio.setVolume( volume)
			if somTocar == 1 then
				audio.play(somBubbles)
			elseif somTocar == 2 then
				audio.play(somBubbles2)
			end
			for i=1,2 do
			  bolhas:createParticle(
				{
				   --flags = "water",
				   velocityX = (W/0.3605)*multiplicadorForca,
				   velocityY = -(W/0.3605)*multiplicadorForca,
				   x = 10,
				   y = H-H/8,
				   lifetime = 1
				}
			  )
			  bolhas:createParticle(
				{
				   --flags = "water",
				   velocityX = (W/3.6)*multiplicadorForca,
				   velocityY = -(W/0.3605)*multiplicadorForca,
				   x = 10,
				   y = H,
				   lifetime = 1
				}
			  )
			  bolhas:createParticle(
				{
				   --flags = "water",
				   velocityX = (W/0.72)*multiplicadorForca,
				   velocityY = -(W/0.3605)*multiplicadorForca,
				   x = W/5,
				   y = H,
				   lifetime = 1
				}
			)
			end
        else
        end
    end

    local function empurrarArgolas( event )
        if event.phase == "began" then
            display.getCurrentStage():setFocus( event.target )
            event.target.isFocus = true
            Runtime:addEventListener( "enterFrame", enterFrameListener )
            holding = true
        elseif event.target.isFocus then
            if event.phase == "moved" then
            elseif event.phase == "ended" then
                holding = false
                botaoPressionado = false
                Runtime:removeEventListener( "enterFrame", enterFrameListener )
                display.getCurrentStage():setFocus( nil )
                event.target.isFocus = false
            end
        end
        return true
    end
    botaoEsquerdo:addEventListener("touch", empurrarArgolas)--!!!!!!!!

    local function enterFrameListener()
        if holding then
        botaoPressionado = true
			volume = math.random(1,1000)/1000
			somTocar = math.random(1,2)
			audio.setVolume( volume)
			if somTocar == 1 then
				audio.play(somBubbles)
			elseif somTocar == 2 then
				audio.play(somBubbles2)
			end
          for i=1,2 do
              bolhas:createParticle(
              {
                 flags = "water",
                 velocityX = -(W/0.3605)*multiplicadorForca,
                 velocityY = -(W/0.3605)*multiplicadorForca,
                 x = W-5,
                 y = H-H/8,
                 lifetime = 1
              }
          )
          bolhas:createParticle(
              {
                 flags = "water",
                 velocityX = -(W/3.6)*multiplicadorForca,
                 velocityY = -(W/0.3605)*multiplicadorForca,
                 x = W-5,
                 y = H-5,
                 lifetime = 1
              }
          )
          bolhas:createParticle(
              {
                 flags = "water",
                 velocityX = -(W/0.72)*multiplicadorForca,
                 velocityY = -(W/0.3605)*multiplicadorForca,
                 x = 4*W/5,
                 y = H-5,
                 lifetime = 1
              }
          )
          end
        else
        end
    end

    local function empurrarArgolas2( event )
        if event.phase == "began" then
            display.getCurrentStage():setFocus( event.target )
            event.target.isFocus = true
            Runtime:addEventListener( "enterFrame", enterFrameListener )
            holding = true
        elseif event.target.isFocus then
            if event.phase == "moved" then
            elseif event.phase == "ended" then
                holding = false
                botaoPressionado = false
                Runtime:removeEventListener( "enterFrame", enterFrameListener )
                display.getCurrentStage():setFocus( nil )
                event.target.isFocus = false
            end
        end
        return true
    end
    botaoDireito:addEventListener("touch", empurrarArgolas2)--!!!!!!

    local function urTiltFunc( event )
        physics.setGravity( 10 * event.xGravity, -10 * event.yGravity )
    end

    Runtime:addEventListener( "accelerometer", urTiltFunc )
	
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
     if agua then
      agua:removeSelf()
     end
     if botaoPressionado == true then
      Runtime:removeEventListener( "enterFrame", enterFrameListener )
     end
     if bolhas then
      bolhas:removeSelf()
     end
     Runtime:removeEventListener("accelerometer", urTiltFunc)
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
   physics.stop()
	local data_path=system.pathForFile("data.db",system.DocumentsDirectory);
	db=sqlite3.open(data_path);
	for i =1,10 do
		vetorArgolasX[i] = argolas[i].x
		vetorArgolasY[i] = argolas[i].y
		vetorArgolasAngle[i] = argolas[i].rotation
		vetorArgolasColorR[i] = argolas[i].colorR
		vetorArgolasColorG[i] = argolas[i].colorG
		vetorArgolasColorB[i] = argolas[i].colorB
		
		guardarDadosArgola("Argola ".. i,argolas[i].x,argolas[i].y,argolas[i].rotation,argolas[i].colorR,argolas[i].colorG,argolas[i].colorB) --SQLITE
		argolas[i]:removeSelf()
	end
------ CRIAR ARQUIVO DE CONTINUE ---------------------------------------
			saveData = {}
			for i=1,10 do
			saveData[i] = (vetorArgolasX[i].."\n"..vetorArgolasY[i].."\n"..vetorArgolasAngle[i].."\n"..vetorArgolasColorR[i].."\n"..vetorArgolasColorG[i].."\n"..vetorArgolasColorB[i].."\n")
			end
			-- Path for the file to write
			local path = system.pathForFile( "myfile.txt", system.DocumentsDirectory )
 
			-- Open the file handle
			local file, errorString = io.open( path, "w" )
 
			if not file then
				-- Error occurred; output the cause
				print( "File error: " .. errorString )
			else
				-- Write data to file
				for i=1,10 do
				file:write( saveData[i] )
				end
				-- Close the file handle
				io.close( file )
			end
-------------------------------------------------------------------------
   
   fundo:removeSelf()
   chao:removeSelf()
   trianguloImagem:removeSelf()
   triangulo:removeSelf()
   botaoEsquerdo:removeSelf()
   botaoDireito:removeSelf()
   barraDeArgolaT1:removeSelf()
   barraDeArgolaT2:removeSelf()
   BaseBarraArgolaT1:removeSelf()
   BaseBarraArgolaT2:removeSelf()
   agua:removeSelf()
   if botaoPressionado == true then
    Runtime:removeEventListener( "enterFrame", enterFrameListener )
   end
   bolhas:removeSelf()
   Runtime:removeEventListener("accelerometer", urTiltFunc)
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
