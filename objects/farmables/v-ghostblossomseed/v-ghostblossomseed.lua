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
end

function updateStage()
  oldUpdateStage()

  local titan = world.loadUniqueEntity("v-titanofdarkness")
  local queried = world.entityQuery(object.position(), riftZoneRadius, {includedTypes = {"monster"}, callScript = "v_isRiftZone"})

  if storage.stage and stages[storage.stage] then
    local stage = stages[storage.stage]
    local isInVoidZone = ((titan ~= 0 and world.magnitude(object.position(), world.entityPosition(titan)) < titanDetectionRange) or #queried > 0)
    world.debugText("%s, %s", stage, isInVoidZone, object.position(), "green")
    if isInVoidZone then
      animator.setGlobalTag("directives", "")
      object.setInteractive(stage.harvestPool ~= nil)
      if stage.lightColor then
        object.setLightColor(stage.lightColor)
      end
    else
      animator.setGlobalTag("directives", "?multiply=00000001?outline=1;ffffff0f")
      object.setInteractive(false)
      object.setLightColor({0, 0, 0})
    end
  end
end