-- Suspend only the supplied hotkeys while the selected application is focused.
-- The predicate receives the application already supplied by macOS's notification.
return function(hotkeys, isTarget)
  local suspended = false
  local function update(app)
    local shouldSuspend = app ~= nil and isTarget(app) or false
    if shouldSuspend == suspended then return end
    for _, hotkey in ipairs(hotkeys) do
      if shouldSuspend then hotkey:disable() else hotkey:enable() end
    end
    suspended = shouldSuspend
  end

  local watcher = hs.application.watcher.new(function(_, event, app)
    if event == hs.application.watcher.activated then update(app) end
  end)
  watcher:start()
  -- Also handle a config reload while the target application is already focused.
  update(hs.application.frontmostApplication())
  return { watcher = watcher, update = update }
end
