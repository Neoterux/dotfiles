local M = {}

-- Workspace "archai": el escritorio virtual del PC de IA (10.51.14.173)
-- embebido como un workspace mas de esta maquina.
--
-- Del otro lado, KRDP sirve un monitor VIRTUAL dedicado (no el fisico),
-- del mismo tamaño que el primer monitor de aca. Aca, archai-desktop.sh
-- mantiene abierta una ventana sdl-freerdp3 con titulo "ArchAI" que se
-- reconecta sola y sigue la IP actual del PC (la saca de
-- ~/archiso-autotune/logs/link-state.json, que escribe el listener con
-- cada heartbeat). Esta regla la manda al workspace sin robar el foco.
--
-- Se lanza con hl.exec_cmd y NO como servicio de systemd: el servicio no
-- hereda WAYLAND_DISPLAY si arranca antes del import-environment de
-- autostart, y el loop del script ya se encarga de reiniciar.
--
-- Las claves de las reglas se validaron en vivo con `hyprctl eval` y una
-- ventana de prueba antes de escribir esto.
local WORKSPACE = "name:archai"
local LAUNCHER = os.getenv("HOME") .. "/archiso-autotune/host/archai-desktop.sh"

function M.setup()
    -- Sin el lanzador (otra maquina) no hay escritorio que mostrar.
    local launcher = io.open(LAUNCHER, "r")
    if not launcher then
        return
    end
    launcher:close()

    hl.workspace_rule({
        workspace = WORKSPACE,
        persistent = true,
        gaps_in = 0,
        gaps_out = 0,
        no_border = true,
        no_rounding = true,
        no_shadow = true,
    })

    hl.window_rule({
        name = "archai-rdp",
        match = { title = "^(ArchAI)$" },
        workspace = WORKSPACE .. " silent",
        no_initial_focus = true,
    })

    -- SUPER + A: ir al escritorio del PC de IA. Como el cliente RDP corre con
    -- -grab-keyboard, los atajos SUPER de Hyprland siguen funcionando adentro.
    hl.bind("SUPER + A", hl.dsp.focus({ workspace = WORKSPACE }))

    hl.on("hyprland.start", function()
        hl.exec_cmd(LAUNCHER)
    end)
end

return M
