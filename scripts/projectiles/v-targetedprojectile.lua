local autoTargetRange

local target

function init()
  autoTargetRange = config.getParameter("autoTargetRange")

  if autoTargetRange then
    local queried = world.entityQuery(entity.position(), autoTargetRange, {includedTypes = {"creature"}})
    for _, entityId in ipairs(queried) do
      if not world.lineTileCollision(entity.position(), world.entityPosition(entityId)) and world.entityCanDamage(projectile.sourceEntity(), entityId) then
        target = entityId
        break
      end
    end
    if not target then projectile.die() end
  end

  message.setHandler("setTarget", function(_, _, entityId)
    target = entityId
  end)
end

function update()
  if not target or not world.entityExists(target) then return end

  local targetPosition = world.entityPosition(target)
  if targetPosition then
    local toTarget = world.distance(targetPosition, mcontroller.position())
    local angle = math.atan(toTarget[2], toTarget[1])
    mcontroller.setRotation(angle)
  end

  if projectile.sourceEntity() and not world.entityExists(projectile.sourceEntity()) then
    projectile.die()
  end
end

function destroy()
  if projectile.sourceEntity() and world.entityExists(projectile.sourceEntity()) then
    local rotation = mcontroller.rotation()

    local projectileType = config.getParameter("projectileType")
    local projectileParameters = config.getParameter("projectileParameters", {})
    local inheritDamageFactor = config.getParameter("inheritDamageFactor")
    if inheritDamageFactor then
      projectileParameters.power = projectile.power() * inheritDamageFactor
    end

    world.spawnProjectile(projectileType, mcontroller.position(), projectile.sourceEntity(), {math.cos(rotation), math.sin(rotation)}, false, projectileParameters)
    local explosionAction = projectile.getParameter("explosionAction")
    if explosionAction then
      projectile.processAction(explosionAction)
    end
  end
end
