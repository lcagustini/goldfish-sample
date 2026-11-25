local mathLib = engine.math

function updateSpin(run)
    local transforms = engine.view(run, 0, "transformComponent")
    local spins = engine.view(run, 0, "spinComponent")

    for row = 0, transforms.rows - 1 do
        local delta = mathLib.quatFromAxisAngle(engine.vec3(0, 1, 0), spins[row].speed * run.dt)
        transforms[row].rotation = mathLib.quatMult(delta, transforms[row].rotation)
    end
end
