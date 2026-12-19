local started = false
local finished = false
local elapsed = 0
local planeId = nil
local chests = {}

local REST_Y = -3.15
local REST_EPSILON = 0.1

local function finish(result, detail)
    if detail ~= nil then
        print("[physics-check] " .. result .. ": " .. detail)
    else
        print("[physics-check] " .. result)
    end
    print("[physics-check] RESULT " .. result)
    finished = true
    engine.quit()
end

local function raycastDown(x, z)
    return engine.physics.raycast({ x, 5, z }, { 0, -1, 0 }, 20)
end

local function checkRestState()
    for _, chest in ipairs(chests) do
        local transform = engine.getComponent(chest.id, "transformComponent")
        if transform == nil then
            finish("FAIL", "chest lost transformComponent")
            return
        end
        if math.abs(transform.position.y - REST_Y) > REST_EPSILON then
            finish("FAIL", string.format("chest did not rest on plane: y=%f", transform.position.y))
            return
        end

        local hit = raycastDown(chest.x, chest.z)
        if hit == nil then
            finish("FAIL", "raycast missed resting chest")
            return
        end
        if hit.entity ~= chest.id then
            finish("FAIL", "raycast hit wrong entity: " .. tostring(hit.entity))
            return
        end
        if math.abs(hit.normal.y - 1.0) > 0.05 then
            finish("FAIL", string.format("unexpected chest normal y=%f", hit.normal.y))
            return
        end
    end

    local removed = chests[1]
    engine.deleteEntity(removed.id)

    local after = raycastDown(removed.x, removed.z)
    if after == nil then
        finish("FAIL", "raycast after removal hit nothing")
        return
    end
    if after.entity ~= planeId then
        finish("FAIL", "raycast after removal hit wrong entity: " .. tostring(after.entity))
        return
    end
    if math.abs(after.distance - 8.15) > 0.2 then
        finish("FAIL", string.format("unexpected plane distance=%f", after.distance))
        return
    end

    finish("PASS")
end

function verifyPhysics(run)
    if finished then return end
    if not started then
        if os.getenv("GOLDFISH_PHYSICS_CHECK") ~= "1" then
            finished = true
            return
        end
        print("[physics-check] starting")

        local floorHit = raycastDown(8, 0)
        if floorHit == nil or floorHit.entity == nil then
            finish("FAIL", "initial raycast missed plane")
            return
        end
        local floorBody = engine.getComponent(floorHit.entity, "rigidBodyComponent")
        if floorBody == nil or floorBody.type ~= engine.physics.bodyType.static then
            finish("FAIL", "plane is not a static physics body")
            return
        end
        if math.abs(floorHit.distance - 8.15) > 0.2 then
            finish("FAIL", string.format("unexpected initial plane distance=%f", floorHit.distance))
            return
        end
        planeId = floorHit.entity

        local targets = {
            { x = 0, z = -1 },
            { x = 0, z = -2 },
            { x = 0, z = -3 },
        }
        for _, target in ipairs(targets) do
            local hit = raycastDown(target.x, target.z)
            if hit == nil or hit.entity == nil then
                finish("FAIL", "initial raycast missed chest")
                return
            end
            local body = engine.getComponent(hit.entity, "rigidBodyComponent")
            local transform = engine.getComponent(hit.entity, "transformComponent")
            if body == nil or transform == nil
               or body.type ~= engine.physics.bodyType.dynamic
               or math.abs(transform.position.x - target.x) > 0.1
               or math.abs(transform.position.z - target.z) > 0.1 then
                finish("FAIL", "initial raycast hit wrong entity: " .. tostring(hit.entity))
                return
            end
            if not engine.physics.setVelocity(hit.entity, { 0, 0, 0 }) then
                finish("FAIL", "setVelocity rejected dynamic chest")
                return
            end
            if not engine.physics.applyImpulse(hit.entity, { 0, 0, 0 }) then
                finish("FAIL", "applyImpulse rejected dynamic chest")
                return
            end
            chests[#chests + 1] = { id = hit.entity, x = target.x, z = target.z }
        end
        started = true
    end

    elapsed = elapsed + run.dt
    if elapsed < 2.0 then return end
    if elapsed > 6.0 then
        finish("FAIL", "timed out waiting for chests to settle")
        return
    end

    for _, chest in ipairs(chests) do
        local transform = engine.getComponent(chest.id, "transformComponent")
        if transform == nil then
            finish("FAIL", "chest lost transformComponent")
            return
        end
        if math.abs(transform.position.y - REST_Y) > REST_EPSILON then
            finish("FAIL", string.format("chest did not rest on plane: y=%f", transform.position.y))
            return
        end
    end

    checkRestState()
end
