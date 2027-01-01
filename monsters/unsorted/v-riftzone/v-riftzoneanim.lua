require "/scripts/poly.lua"
require "/scripts/vec2.lua"
require "/scripts/util.lua"
require "/scripts/v-ellipse.lua"

local emitterConfig
local emitterInterval
local emitterTimer

local pointOffsets
local images
local angleOffset
local rotateRate
local timer
local noiseSource
local erraticNoiseSource

local oldInit = init or function() end
local oldUpdate = update or function() end

local scaleMat
local rotateMat

function init()
  oldInit()

  local numPoints = 50
  pointOffsets = {}
  -- Generate a poly that forms an ellipse.
  for _ = 1, numPoints do
    table.insert(pointOffsets, util.randomInRange({-1.5, 1.5}))
  end
  images = {}
  for _ = 1, numPoints do
    table.insert(images, "/monsters/unsorted/v-riftzone/riftzoneborder.png:" .. math.random(0, 2))
  end

  rotateRate = math.pi / 2
  angleOffset = 0
  timer = 0
  noiseSource = sb.makePerlinSource({
    type = "perlin",
    seed = 0,
    octaves = 3,
    frequency = 1,
    amplitude = 0.5
  })
  erraticNoiseSource = sb.makePerlinSource({
    type = "perlin",
    seed = 0,
    octaves = 1,
    frequency = 20,
    amplitude = 2
  })
end

function update()
  localAnimator.clearLightSources()
  localAnimator.clearDrawables()

  oldUpdate()

  if not emitterConfig then
    fetchParticleEmitters()
  else
    updateParticles()
  end
  updateRift()
end

function fetchParticleEmitters()
  emitterConfig = animationConfig.animationParameter("riftEmitterConfig")
  if emitterConfig then
    emitterInterval = 1 / emitterConfig.emissionRate
    emitterTimer = emitterInterval
  end
end

function updateParticles()
  if animationConfig.animationParameter("riftEmitterActive") then
    emitterTimer = emitterTimer - script.updateDt()
    local riftSize = animationConfig.animationParameter("riftSize")

    if emitterTimer <= 0 then
      local nextPos = vec2.add(entity.position(), vec2.withAngle(math.random() * 2 * math.pi, math.random() * riftSize))
      for _, particle in ipairs(emitterConfig.particles) do
        localAnimator.spawnParticle(particle, nextPos)
      end

      emitterTimer = emitterInterval
    end
  end
end

function updateRift()
  local riftSize = animationConfig.animationParameter("riftSize")

  timer = timer + script.updateDt()

  angleOffset = angleOffset + rotateRate * script.updateDt()
  if angleOffset > 2 * math.pi then
    angleOffset = angleOffset - 2 * math.pi
  end

  local erraticAmountRatio = riftSize / 35
  local numPoints = 50
  local riftPoly = {}
  -- Generate a poly that forms an ellipse.
  for i = 1, numPoints do
    local offset = util.lerp(math.max(0, erraticAmountRatio - 0.8) * 5, erraticNoiseSource:get(i, timer), noiseSource:get(i, timer))
    local pos = vEllipse.point({0, 0}, riftSize + offset, i, numPoints, -angleOffset)
    table.insert(riftPoly, pos)
  end
  local riftLights = {}
  -- Generate a poly that forms an ellipse.
  for i = 1, numPoints do
    local pos = vEllipse.point({0, 0}, riftSize - 1, i, numPoints)
    table.insert(riftLights, pos)
  end

  if riftPoly then
    drawRiftPoly(riftPoly, entity.position(), riftSize)
  end

  drawRiftLights(riftLights, entity.position())
end

function drawRiftPoly(poly_, center, riftSize)
  local outlineThickness = 24
  local outlineColor = {35, 19, 46, 255}
  local bgColor = {0, 0, 0}
  local darknessColor = {18, 5, 20, 127}
  local outlinePoly = {}
  for _, point in ipairs(poly_) do
    local norm = vec2.norm(point)
    table.insert(outlinePoly, vec2.add(point, vec2.mul(norm, outlineThickness)))
  end
  localAnimator.addDrawable({
    poly = poly_,
    color = bgColor,
    position = center,
    fullbright = true
  }, "BackgroundOverlay-5")
  localAnimator.addDrawable({
    poly = poly_,
    color = darknessColor,
    position = center,
    fullbright = true
  }, "ForegroundOverlay+256")
  -- localAnimator.addDrawable({
  --   poly = outlinePoly,
  --   color = outlineColor,
  --   position = center,
  --   fullbright = true
  -- }, "ForegroundOverlay+255")

  local drawLine = function(from, to, image)
    local angle = vec2.angle(vec2.sub(to, from))
    local length = vec2.mag(vec2.sub(to, from))
    local xScale = (length + 0.5) / 6
    local yScale = math.min(1, riftSize / 35 + 0.5)
    local midpoint = vec2.mul(vec2.add(from, to), 1 / 2)
    localAnimator.addDrawable({
      image = image,
      position = vec2.add(midpoint, center),
      transformation = rotateMat(angle, scaleMat({xScale, yScale})),
      fullbright = true
    }, "ForegroundOverlay+257")
  end

  -- Draw outline on top of fill
  for i = 1, #poly_ - 1 do
    -- localAnimator.addDrawable({
    --   line = {poly_[i], poly_[i + 1]},
    --   width = outlineThickness,
    --   position = center,
    --   color = outlineColor,
    --   fullbright = true
    -- }, "ForegroundOverlay+257")
    drawLine(poly_[i], poly_[i + 1], images[i])
  end

  -- Add last point after loop to complete the outline
  -- localAnimator.addDrawable({
  --   line = {poly_[#poly_], poly_[1]},
  --   width = outlineThickness,
  --   position = center,
  --   color = outlineColor,
  --   fullbright = true
  -- }, "ForegroundOverlay+257")
  drawLine(poly_[#poly_], poly_[1], images[#poly_])
end

function drawRiftLights(lights, center)
  for _, lightPos in ipairs(lights) do
    localAnimator.addLightSource({
      position = vec2.add(lightPos, center),
      color = {85, 64, 128}
    })
  end
end

function matMultiply(m1, m2)
  return {
    {m1[1][1] * m2[1][1] + m1[1][2] * m2[2][1] + m1[1][3] * m2[3][1],
     m1[1][1] * m2[1][2] + m1[1][2] * m2[2][2] + m1[1][3] * m2[3][2],
     m1[1][1] * m2[1][3] + m1[1][2] * m2[2][3] + m1[1][3] * m2[3][3]},
    {m1[2][1] * m2[1][1] + m1[2][2] * m2[2][1] + m1[2][3] * m2[3][1],
     m1[2][1] * m2[1][2] + m1[2][2] * m2[2][2] + m1[2][3] * m2[3][2],
     m1[2][1] * m2[1][3] + m1[2][2] * m2[2][3] + m1[2][3] * m2[3][3]},
    {m1[3][1] * m2[1][1] + m1[3][2] * m2[2][1] + m1[3][3] * m2[3][1],
     m1[3][1] * m2[1][2] + m1[3][2] * m2[2][2] + m1[3][3] * m2[3][2],
     m1[3][1] * m2[1][3] + m1[3][2] * m2[2][3] + m1[3][3] * m2[3][3]}
  }
end

function scaleMat(scale, mat)
  if mat then
    return matMultiply({
      {scale[1], 0, 0},
      {0, scale[2], 0},
      {0, 0, 1}
    }, mat)
  else
    return {
      {scale[1], 0, 0},
      {0, scale[2], 0},
      {0, 0, 1}
    }
  end
end

function rotateMat(angle, mat)
  if mat then
      return matMultiply({
      {math.cos(angle), -math.sin(angle), 0},
      {math.sin(angle), math.cos(angle), 0},
      {0, 0, 1}
    }, mat)
  else
    return {
      {math.cos(angle), -math.sin(angle), 0},
      {math.sin(angle), math.cos(angle), 0},
      {0, 0, 1}
    }
  end
end