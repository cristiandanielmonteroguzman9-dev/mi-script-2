local Config = {
    DashPower = 150, -- Puedes cambiar esto desde tu menú
}

function UseSanguineZ(player)
    local character = player.Character
    if not character then return end

    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    -- Dirección hacia donde mira el personaje
    local direction = root.CFrame.LookVector

    -- Impulso
    root.AssemblyLinearVelocity = direction * Config.DashPower
end
