require "/scripts/util.lua"
require "/scripts/v-animator.lua"

local oldInit = init or function() end
local oldUpdateStage = updateStage or function() end

local riftZoneRadius
local titanDetectionRange
local stages

function init()
  oldInit()

  riftZoneRadius = root.assetJson("/v-riftzones.config:defaultZoneRadius")
  titanDetectionRange = config.getParameter("titanDetectionRange")

  stages = config.getParameter("stages")

  -- Apply palette swaps depending on the current world type.

  local paletteSwap = getElementalPaletteSwap(world.type())

  if paletteSwap then
    local directives = vAnimator.paletteSwapToString(paletteSwap)
    animator.setGlobalTag("directives", directives)
  else
    animator.setGlobalTag("directives", "")
  end
end

---Returns a palette swap for the current world type, or `nil` if not found.
---@param worldType string
---@return table<Color, Color>?
function getElementalPaletteSwap(worldType)
  local elementalPaletteSwaps = config.getParameter("elementalPaletteSwaps")

  -- Find the first set of palette swaps that contains the given world type.
  for _, paletteSwap in ipairs(elementalPaletteSwaps) do
    if contains(paletteSwap.worldTypes, worldType) then
      return paletteSwap.swaps
    end
  end

  return nil
end

function updateStage()
  oldUpdateStage()

  local titan = world.loadUniqueEntity("v-titanofdarkness")
  local queried = world.entityQuery(object.position(), riftZoneRadius, {includedTypes = {"monster"}, callScript = "v_isRiftZone"})

  if storage.stage and stages[storage.stage] then
    local stage = stages[storage.stage]
    local isInVoidZone = ((titan ~= 0 and world.magnitude(object.position(), world.entityPosition(titan)) < titanDetectionRange) or #queried > 0)
    if isInVoidZone then
      if stage.voidStage then
        setStage(stage.voidStage)
      end

      local directives = vAnimator.paletteSwapToString(config.getParameter("voidPaletteSwap"))
      animator.setGlobalTag("directives", directives)
    else
      if stage.normalStage then
        setStage(stage.normalStage)
      end

      local paletteSwap = getElementalPaletteSwap(world.type())
      if paletteSwap then
        local directives = vAnimator.paletteSwapToString(paletteSwap)
        animator.setGlobalTag("directives", directives)
      else
        animator.setGlobalTag("directives", "")
      end
    end
  end
end