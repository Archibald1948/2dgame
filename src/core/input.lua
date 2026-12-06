-- 키 입력 도우미.
-- scancode(물리적 키 위치) 기준이라 한글 자판(ㅈㅁㄴㅇ)이어도 WASD 자리면 인식한다.

local Input = {}

local MOVE_KEYS = {
  up    = { "w", "up" },
  down  = { "s", "down" },
  left  = { "a", "left" },
  right = { "d", "right" },
}

-- 해당 방향 키 중 하나라도 눌려 있으면 true
function Input.down(dir)
  return love.keyboard.isScancodeDown(unpack(MOVE_KEYS[dir]))
end

return Input
