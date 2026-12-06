require "/scripts/vec2.lua"

local offset

local oldInit = init or function() end

function init()
  oldInit()

  offset = config.getParameter("tongueOffset")
end

function tonguePosition()
  return vec2.add(mcontroller.position(), vec2.mul(offset, {self.facingDirection or mcontroller.facingDirection(), 1}))
end