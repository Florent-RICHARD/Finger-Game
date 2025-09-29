-- Cette ligne permet d'afficher des traces dans la console pendant l'éxécution
io.stdout:setvbuf('no')

-- Empèche Love de filtrer les contours des images quand elles sont redimentionnées
-- Indispensable pour du pixel art
love.graphics.setDefaultFilter("nearest")

-- Cette ligne permet de déboguer pas à pas dans ZeroBraneStudio
if arg[#arg] == "-debug" then require("mobdebug").start() end

math.randomseed(love.timer.getTime())

local Tiles = {}
local nLines = 5+1
local nColumns = 4
local lTile
local hTile
local speed
local activeline
local offsetH
local offsetV
local gameOver
local gameState = ""
local fontMenu

function selectBlack(pLine)
  local c
  for c = 1,nColumns do
    pLine[c].color = "white"
  end
  local r = math.random(1,nColumns)
  pLine[r].color = "black"
end

function InitTiles()
  speed = 0
  gameOver = false
  Tiles = {}
  lTile = 100
  hTile = love.graphics.getHeight() / (nLines - 1)
  local l,c
  for l = 1, nLines do
    Tiles[l] = {}
    for c = 1, nColumns do
      local myTile = {}
      myTile.color = "white"
      myTile.x = (c-1) * lTile
      myTile.y = (l-1) * hTile
      Tiles[l][c] = myTile
    end
  end
  -- Initialisation des tuiles noires sur les premières lignes sauf la dernière
  for l = 1, nLines - 1 do
    selectBlack(Tiles[l])
  end
  -- Ligne active (celle sur laquelle il faut cliquer)
  activeline = nLines - 1
end

function StartMenu()
  love.graphics.setFont(fontMenu)
  gameState = "menu"
end

function StartPlay()
  love.graphics.setFont(fontMenu)
  gameState = "play"
  love.graphics.setBackgroundColor(0.40,0.40,0.40)
  -- Init des tiles
  InitTiles()
  offsetH = (largeur - lTile*nColumns) / 2
  offsetV = 0 - hTile
end

function StartGameOver()
  love.graphics.setFont(fontMenu)
  gameState = "gameover"
end

function love.load()

  love.window.setTitle("No tap tile white")
  
  fontMenu = love.graphics.newFont("blocked.ttf", 50)


  largeur = love.graphics.getWidth()
  hauteur = love.graphics.getHeight()

  StartMenu()

end

function UpdateMenu(dt)
  
end

function UpdatePlay(dt)
  local l,c
  for l = 1, nLines do
    for c = 1, nColumns do
      Tiles[l][c].y = Tiles[l][c].y + speed
    end
    -- Une seule fois pour la ligne, on teste la dernière colonne
    -- Si on est en dehors de l'écran, on transfère tout en haut
    if Tiles[l][1].y > hauteur + hTile - 1 then
      local cc
      for cc = 1, nColumns do
        if Tiles[l][cc].color == "black" then
          gameOver = true
        end
        Tiles[l][cc].y = Tiles[l][cc].y - (nLines * hTile)
      end
      selectBlack(Tiles[l])
    end
  end
  -- On accélère que si le jeux est lancé
  if speed > 0 then
  speed = speed + 0.00001
  end
  -- Stop si on a perdu
  if gameOver == true then
    speed = 0
  end
end

function UpdateGameOver(dt)

end

function love.update(dt)
  
  if gameState == "menu" then
    UpdateMenu(dt)
  elseif gameState == "play" then
    UpdatePlay(dt)
  elseif gameState == "gameover" then
    UpdateGameOver(dt)
  end
  
end

function DrawMenu()
  local sMessageEnter = "Press enter to play"
  local w = fontMenu:getWidth(sMessageEnter)
  local h = fontMenu:getHeight(sMessageEnter)
  love.graphics.print(sMessageEnter, (largeur - w) /2, (hauteur - h) / 2)
end

function DrawPlay()
  local l,c
  for l = 1, nLines do
    for c = 1, nColumns do
      if Tiles[l][c].color == "black" then
        love.graphics.setColor(0,0,0)
      elseif Tiles[l][c].color == "white" then
        love.graphics.setColor(1,1,1)
      end
      love.graphics.rectangle("fill", Tiles[l][c].x + offsetH, Tiles[l][c].y + offsetV, lTile - 1, hTile - 1)
    end
  end
end

function DrawGameOver()
  local sMessageEnter = "GAME OVER"
  local w = fontMenu:getWidth(sMessageEnter)
  local h = fontMenu:getHeight(sMessageEnter)
  love.graphics.print(sMessageEnter, (largeur - w) /2, (hauteur - h) / 2)
end

function love.draw()
  
  if gameState == "menu" then
    DrawMenu()
  elseif gameState == "play" then
    DrawPlay()
  elseif gameState == "gameover" then
    DrawGameOver()
  end
  
end

function getTileAt(pX,pY)
  local l,c
  pX = pX - offsetH
  pY = pY - offsetV
  for l = 1, nLines do
    for c= 1, nColumns do
      local tX = Tiles[l][c].x
      local tY = Tiles[l][c].y
      if pX > tX and pX <= tX + lTile then
        if pY > tY and pY <= tY + hTile then
          return l,c
        end
      end
    end
  end
  return 0,0
end

function MousePressedMenu(x, y, button, istouch)
  
end

function MousePressedPlay(x, y, button, istouch)
  if button == 1 or button =="l" then -- Versions prior to 0.10.0 use the MouseConstant 'l'
    local l,c = getTileAt(x,y)
    if Tiles[l][c].color == "black" then
      if l > 0 and c > 0 and Tiles[l][c].color == "black" then
        if l == activeline then
          Tiles[l][c].color = "white"
          activeline = activeline - 1
          if activeline < 1 then
            activeline = nLines
          end
          if speed == 0 then
            speed = 0.5
          end
        end
      end
    end
  end
end

function MousePressedGameOver(x, y, button, istouch)
  
end

function love.mousepressed(x, y, button, istouch)
  if gameState == "menu" then
    MousePressedMenu(x, y, button, istouch)
  elseif gameState == "play" then
    MousePressedPlay(x, y, button, istouch)
  elseif gameState == "gameover" then
    MousePressedGameOver(x, y, button, istouch)
  end
end

function InputMenu(key)
  if key == "return" then
    StartPlay()
  end
end

function InputPlay(key)

end

function InputGameOver(key)

end

function love.keypressed(key)
  
  if gameState == "menu" then
    InputMenu(key)
  elseif gameState == "play" then
    InputPlay(key)
  elseif gameState == "gameover" then
    InputGameOver(key)
  end
  
  if key == "z" then
    gameState = "gameover"
  end

end