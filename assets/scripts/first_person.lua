local M_PI_2 = math.pi / 2

local function clamp(value, low, high)
    if value < low then return low end
    if value > high then return high end
    return value
end

local mathLib = engine.math
local mouseCaptured = false

function updateFirstPerson(run)
    local dt = run.dt

    local move = engine.input.action("move")
    local look = engine.input.action("look")
    local lookMouse = engine.input.action("lookMouse")
    local ascend = engine.input.action("ascend")
    local descend = engine.input.action("descend")
    local toggleMouse = engine.input.action("toggleMouse")

    if toggleMouse.pressed then
        mouseCaptured = not mouseCaptured
        engine.input.setCursor(mouseCaptured and "disabled" or "normal")
    end

    local moveX, moveY = move.x, move.y
    local lookX, lookY = look.x, look.y

    local mouseLookX, mouseLookY = 0, 0
    if mouseCaptured then
        mouseLookX, mouseLookY = lookMouse.x, lookMouse.y
    end

    local ascendValue = ascend.down and 1 or 0
    local descendValue = descend.down and 1 or 0

    local transforms = engine.view(run, 0, "transformComponent")
    local rotations = engine.view(run, 0, "firstPersonComponent")

    for row = 0, transforms.rows - 1 do
        local transform = transforms[row]
        local rotation = rotations[row]

        -- Mouse is a frame delta, so it is not scaled by dt.
        rotation.rotation.x = rotation.rotation.x + lookX * dt * rotation.rotationSpeed + mouseLookX
        rotation.rotation.y = rotation.rotation.y + lookY * dt * rotation.rotationSpeed + mouseLookY
        rotation.rotation.y = clamp(rotation.rotation.y, -0.95 * M_PI_2, 0.95 * M_PI_2)

        local xQuat = mathLib.quatFromAxisAngle(engine.vec3(0, -1, 0), rotation.rotation.x)
        local yQuat = mathLib.quatFromAxisAngle(engine.vec3(-1, 0, 0), rotation.rotation.y)
        transform.rotation = mathLib.quatMult(xQuat, yQuat)

        local forward = mathLib.vectorRotate(engine.vec3(0, 0, -1), transform.rotation)
        local right = mathLib.vectorRotate(engine.vec3(1, 0, 0), transform.rotation)
        local up = engine.vec3(0, 1, 0)

        local movement = mathLib.vectorAdd(
            mathLib.vectorScale(moveY * dt * rotation.moveSpeed, forward),
            mathLib.vectorScale(moveX * dt * rotation.moveSpeed, right))
        movement = mathLib.vectorAdd(movement,
            mathLib.vectorScale((ascendValue - descendValue) * dt * rotation.moveSpeed, up))

        transform.position = mathLib.vectorAdd(transform.position, movement)
    end
end
