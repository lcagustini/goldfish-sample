local scene = engine.newScene()

scene.input = {
    actions = {
        move = {
            type = "axis2d",
            deadzone = 0.2,
            bindings = {
                { device = "key", control = "w", target = "y" },
                { device = "key", control = "s", target = "y", scale = -1 },
                { device = "key", control = "d", target = "x" },
                { device = "key", control = "a", target = "x", scale = -1 },
                { device = "pad", control = "leftX", target = "x" },
                { device = "pad", control = "leftY", target = "y" },
            },
        },
        look = {
            type = "axis2d",
            deadzone = 0.2,
            bindings = {
                { device = "pad", control = "rightX", target = "x" },
                { device = "pad", control = "rightY", target = "y", scale = -1 },
                { device = "key", control = "right", target = "x" },
                { device = "key", control = "left", target = "x", scale = -1 },
                { device = "key", control = "up", target = "y", scale = -1 },
                { device = "key", control = "down", target = "y" },
            },
        },
        lookMouse = {
            type = "axis2d",
            deadzone = 0,
            bindings = {
                { device = "mouse", control = "deltaX", target = "x", scale = 0.003 },
                { device = "mouse", control = "deltaY", target = "y", scale = 0.003 },
            },
        },
        ascend = {
            type = "button",
            bindings = {
                { device = "key", control = "e" },
                { device = "pad", control = "rb" },
            },
        },
        descend = {
            type = "button",
            bindings = {
                { device = "key", control = "q" },
                { device = "pad", control = "lb" },
            },
        },
        toggleMouse = {
            type = "button",
            bindings = {
                { device = "key", control = "f1" },
            },
        },
    },
}

scene.filters.firstPersonFilter = { "transformComponent", "firstPersonComponent" }
scene.systems[#scene.systems + 1] = { phase = "update", fn = "updateFirstPerson", filters = { "firstPersonFilter" } }

scene.filters.spinFilter = { "transformComponent", "spinComponent" }
scene.systems[#scene.systems + 1] = { phase = "update", fn = "updateSpin", filters = { "spinFilter" } }

scene.filters.physicsCheckFilter = { "physicsComponent" }
scene.systems[#scene.systems + 1] = { phase = "update", fn = "verifyPhysics", filters = { "physicsCheckFilter" } }

-- Defaults for every light. A light field overrides its default here.
scene.shadows = {
    shadowResolution = 1024,
    shadowBias = 0.0005,
    shadowNormalBias = 0.03,
    shadowSlopeBias = 0.002,
    shadowSoftness = 1.0,
}

scene.entities = {
    { name = "Camera", components = {
        transformComponent = { position = { 0, 0, 10 } },
        cameraComponent = { fov = 60.0, near = 0.1, far = 100.0 },
        firstPersonComponent = { rotation = { 0, 0 }, rotationSpeed = 1.3, moveSpeed = 2.0 },
        rendererDataComponent = true,
    } },
    { name = "chest1", model = "assets/chest.obj",
      diffuse = "assets/chest.qoi", normal = "assets/chest_normal.qoi",
      specular = "assets/chest_specular.qoi", reflectance = "assets/chest_reflectance.qoi",
      components = {
          transformComponent = { position = { 0, -1, 0 } },
          rigidBodyComponent = { type = engine.physics.bodyType.dynamic },
          colliderComponent = {
              shape = engine.physics.shape.box,
              halfExtents = { 0.829, 0.5765, 0.554 },
              offset = { 0, 0.5765, 0 },
              friction = 0.6,
          },
      } },
    { name = "chest2", model = "assets/chest.obj",
      diffuse = "assets/chest.qoi", normal = "assets/chest_normal.qoi",
      specular = "assets/chest_specular.qoi", reflectance = "assets/chest_reflectance.qoi",
      components = {
          transformComponent = { position = { 0, -2, 0 }, scale = { 0.5, 0.5, 0.5 } },
          rigidBodyComponent = { type = engine.physics.bodyType.dynamic },
          colliderComponent = {
              shape = engine.physics.shape.box,
              halfExtents = { 0.4145, 0.28825, 0.277 },
              offset = { 0, 0.28825, 0 },
              friction = 0.6,
          },
      } },
    { name = "chest3", model = "assets/chest.obj",
      diffuse = "assets/chest.qoi", normal = "assets/chest_normal.qoi",
      specular = "assets/chest_specular.qoi", reflectance = "assets/chest_reflectance.qoi",
      components = {
          transformComponent = { position = { 0, -3, 0 }, scale = { 0.25, 0.25, 0.25 } },
          rigidBodyComponent = { type = engine.physics.bodyType.dynamic },
          colliderComponent = {
              shape = engine.physics.shape.box,
              halfExtents = { 0.20725, 0.144125, 0.1385 },
              offset = { 0, 0.144125, 0 },
              friction = 0.6,
          },
      } },
    { name = "plane", model = "assets/plane.fbx", castShadows = false,
      components = {
          transformComponent = { position = { 0, -3.2, 0 }, rotationEuler = { math.pi, 0, 0 }, scale = { 0.1, 0.1, 0.1 } },
          rigidBodyComponent = { type = engine.physics.bodyType.static },
          colliderComponent = {
              shape = engine.physics.shape.box,
              halfExtents = { 10, 0.05, 10 },
              friction = 0.6,
          },
      } },
    { name = "grass", model = "assets/grass.fbx", diffuse = "assets/grass.qoi", transparent = true, castShadows = false,
      components = { transformComponent = { position = { 0, 0, 2 } } } },
    { name = "Light", components = {
        transformComponent = { rotationEuler = { math.pi * 0.75, 0, 0 } },
        dirLightComponent = {
            ambientColor = { 1, 1, 1 }, diffuseColor = { 1, 1, 1 }, specularColor = { 1, 1, 1 },
            castShadows = true,
            shadowResolution = 4096,
            shadowDistance = 40.0,
            shadowCascades = 4,
            shadowSplitLambda = 0.6,
            shadowCascadeBlend = 0.1,
            shadowBias = 0.0005,
            shadowNormalBias = 0.03,
            shadowSlopeBias = 0.002,
            shadowSoftness = 1.0,
            shadowCasterPadding = 10.0,
        },
    } },
}

scene.skybox = {
    "assets/skybox/clouds1_east.qoi", "assets/skybox/clouds1_west.qoi",
    "assets/skybox/clouds1_up.qoi", "assets/skybox/clouds1_down.qoi",
    "assets/skybox/clouds1_north.qoi", "assets/skybox/clouds1_south.qoi",
}

return scene
