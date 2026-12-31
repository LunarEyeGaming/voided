function init()
  effect.addStatModifierGroup({{stat = "v-dodgeChance", amount = config.getParameter("dodgeChance", 1)}})

  script.setUpdateDelta(0)
end