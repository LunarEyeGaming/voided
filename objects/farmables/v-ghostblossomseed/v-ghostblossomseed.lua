local oldInit = init or function() end
local oldUpdateStage = updateStage or function() end

local harvestOnDestroy

local riftZoneRadius
local titanDetectionRange
local stages
local isInVoidZone

function init()
  oldInit()

  if storage.smashOnBreak == nil then
    storage.smashOnBreak = config.getParameter("smashOnBreak")
  end
  harvestOnDestroy = config.getParameter("harvestOnDestroy", true)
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
    isInVoidZone = ((titan ~= 0 and world.magnitude(object.position(), world.entityPosition(titan)) < titanDetectionRange) or #queried > 0)
    if isInVoidZone then
      animator.setGlobalTag("directives", "")
      object.setInteractive(stage.harvestPool ~= nil)
      if stage.lightColor then
        object.setLightColor(stage.lightColor)
      end
      object.setConfigParameter("smashOnBreak", storage.smashOnBreak)
    else
      animator.setGlobalTag("directives", "?multiply=00000001?outline=1;ffffff0f")
      object.setInteractive(false)
      object.setLightColor({0, 0, 0})
      object.setConfigParameter("smashOnBreak", true)  -- Don't drop itself when invisible
    end
  end
end

function die(smash)
  local stageConfig = stages[storage.stage]
  if harvestOnDestroy and isInVoidZone and not smash then  -- Don't drop harvest items when invisible
    if stageConfig.cascadeHarvest then
      while stageConfig.cascadeHarvest do
        harvest(stageConfig.harvestPool)

        setStage(stageConfig.resetToStage + 1)
      end
    elseif stageConfig.harvestPool then
      harvest(stageConfig.harvestPool)

      setStage(stageConfig.resetToStage + 1)
    end
  end
end