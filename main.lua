-- 진입점: LÖVE가 부르는 콜백을 현재 화면(scene)에 넘겨주기만 한다.
-- 실제 게임 내용은 src/ 아래에 있다.

local scene = require("src.scenes.battle")

function love.load()
  love.graphics.setBackgroundColor(0.10, 0.13, 0.12)
  -- 글자 입력 모드를 끄면 한글 입력기가 키를 가로채지 않는다
  love.keyboard.setTextInput(false)
  scene.load()
end

function love.update(dt)
  scene.update(dt)
end

function love.draw()
  scene.draw()
end

function love.keypressed(key, scancode)
  if scancode == "escape" then love.event.quit() end
  scene.keypressed(key, scancode)
end
