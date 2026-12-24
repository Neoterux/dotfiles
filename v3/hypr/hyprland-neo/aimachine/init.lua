local M = {}

-- Workspace "aimachine": el escritorio de AIMachine (10.51.15.116) embebido
-- como un workspace mas de esta maquina, igual que "archai" pero con otro
-- stack: AIMachine corre Hyprland (wlroots), no Plasma, asi que KRDP no
-- sirve -- su modo sin --plasma depende del portal RemoteDesktop y
-- xdg-desktop-portal-hyprland 1.4.1 solo declara Screenshot, ScreenCast,
-- GlobalShortcuts e InputCapture, o sea que no puede inyectar teclado ni
-- mouse. Del otro lado corre wayvnc (protocolos nativos de wlroots) sobre un
-- output HEADLESS dedicado de 1920x1050 -- el tamaño exacto de una ventana
-- embaldosada aca (1080 menos la barra), para que no haya escalado.
--
-- Aca, aimachine-desktop.sh mantiene abierta una ventana wlvncc que se
-- reconecta sola, atravesando un tunel SSH con clave (wayvnc escucha solo en
-- el loopback de AIMachine: la autenticacion es la clave SSH, no hay
-- contraseña de VNC).
--
-- Se matchea por CLASS y no por titulo: wlvncc pone el titulo con el nombre
-- de escritorio que manda wayvnc, que no es estable, mientras que el app-id
-- se lo fija el lanzador con `-a aimachine-desktop`. (En archai se matchea
-- por titulo porque ahi lo fija el cliente con /t:ArchAI.)
--
-- Se lanza con hl.exec_cmd y NO como servicio de systemd, por lo mismo que
-- archai: el servicio no hereda WAYLAND_DISPLAY si arranca antes del
-- import-environment de autostart, y el loop del script ya se reinicia solo.
local WORKSPACE = "name:aimachine"
local APP_ID = "aimachine-desktop"
local SUBMAP = "aimachine"
local LAUNCHER = os.getenv("HOME") .. "/archiso-autotune/host/aimachine-desktop.sh"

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
        name = "aimachine-vnc",
        match = { class = "^(" .. APP_ID .. ")$" },
        workspace = WORKSPACE .. " silent",
        no_initial_focus = true,
    })

    -- SUPER + I: ir al escritorio de AIMachine. SUPER + A ya es archai, y
    -- Q/C/M/L/E/V/R/P/S (+SHIFT) y 1..9/0 estan tomados en binds/init.lua.
    hl.bind("SUPER + I", hl.dsp.focus({ workspace = WORKSPACE }))

    -- PASSTHROUGH DE LA TECLA SUPER
    --
    -- El objetivo: con la ventana remota enfocada, SUPER + algo tiene que
    -- llegarle al Hyprland de AIMachine (alla SUPER es el modificador de todo
    -- su config), no dispararse aca.
    --
    -- Primero se intento con el protocolo: wlvncc tiene -i/--shortcut-inhibit
    -- y este Hyprland anuncia zwp_keyboard_shortcuts_inhibit_manager_v1
    -- (verificado con wayland-info), pero NO surtio efecto -- los atajos
    -- seguian disparando aca y el log no registra ningun inhibidor. Se deja
    -- el -i puesto en el lanzador porque no molesta, pero lo que realmente
    -- resuelve esto es un submap.
    --
    -- Dentro de un submap solo existen SUS binds, asi que todas las
    -- combinaciones SUPER dejan de consumirse y caen a la ventana enfocada.
    -- El unico bind del submap es la salida, si no no habria forma de volver
    -- sin el mouse.
    hl.define_submap(SUBMAP, function()
        hl.bind("SUPER + ESCAPE", function()
            hl.dispatch(hl.dsp.submap("reset"))
            hl.dispatch(hl.dsp.focus({ workspace = "previous" }))
        end)
    end)

    -- Entrar/salir del submap siguiendo el foco: asi no hay que acordarse de
    -- activarlo, y cualquier otra ventana recupera los atajos normales.
    hl.on("window.active", function(...)
        local window = select(1, ...) or hl.get_active_window()
        local ok, class = pcall(function()
            return window and window.class
        end)
        local in_submap = hl.get_current_submap() == SUBMAP
        if ok and class == APP_ID then
            if not in_submap then
                hl.dispatch(hl.dsp.submap(SUBMAP))
            end
        elseif in_submap then
            hl.dispatch(hl.dsp.submap("reset"))
        end
    end)

    -- Red de seguridad: si se sale del workspace con el mouse o desde la barra,
    -- "window.active" puede no dispararse (verificado: cambiando de workspace la
    -- ventana activa seguia siendo la remota), y quedarse pegado en el submap
    -- deja media config sin atajos. Salir tambien por cambio de workspace.
    hl.on("workspace.active", function(...)
        local ws = select(1, ...)
        local ok, name = pcall(function()
            return ws and (ws.name or ws)
        end)
        if hl.get_current_submap() == SUBMAP and (not ok or tostring(name) ~= SUBMAP) then
            hl.dispatch(hl.dsp.submap("reset"))
        end
    end)

    hl.on("hyprland.start", function()
        hl.exec_cmd(LAUNCHER)
    end)
end

return M
