local oldInit = init or function() end
local oldApplyDamageRequest = applyDamageRequest or function() end

local dodgedParticle

function init()
  oldInit()

  local cfg = root.assetJson("/stats/v-dodge.config")

  dodgedParticle = cfg.dodgedParticle
end

function applyDamageRequest(damageRequest)
  if math.random() < status.stat("v-dodgeChance") then
    world.spawnProjectile("v-proxyprojectile", mcontroller.position(), nil, {0, 0}, false, {
      actionOnReap = {{
        action = "particle",
        specification = dodgedParticle
      }}
    })
    self.hitInvulnerabilityTime = status.statusProperty("hitInvulnerabilityTime")
    return {{
      sourceEntityId = damageRequest.sourceEntityId,
      targetEntityId = entity.id(),
      position = mcontroller.position(),
      damageDealt = 0,
      healthLost = 0,
      hitType = damageRequest.hitType,
      damageSourceKind = damageRequest.damageSourceKind,
      targetMaterialKind = status.statusProperty("targetMaterialKind")
    }}
  end

  return oldApplyDamageRequest(damageRequest)
end