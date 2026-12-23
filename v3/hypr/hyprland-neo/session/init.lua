-- Arranque de sesion por maquina: bloquear apenas arranca Hyprland y lanzar
-- el entorno de trabajo despues del primer desbloqueo.
--
-- Todo sale del bloque `session` de machines/<hostname>.json (ver
-- machines/README.md), nada se hardcodea aca:
--
--   "session": {
--     "lock_on_start": true,
--     "after_unlock": [
--       { "command": "code ~/Documents/SPErp", "workspace": "2 silent",
--         "class": "com.microsoft.VSCode" },
--       { "command": "./launch-workspace.sh", "cwd": "~/Documents/SPErp" }
--     ]
--   }
--
-- Con `lock_on_start`, hyprland.start lanza scripts/session-unlock, que corre
-- hyprlock y al autenticar vuelve a entrar aca via
-- `hyprctl repl 'require("hyprland-neo/session").after_unlock()'` (el repl
-- corre en el MISMO estado Lua que la config, verificado en vivo). Sin
-- `lock_on_start`, after_unlock corre directo al arrancar.
--
-- Cada comando va por scripts/app-scope (un scope de systemd por app) y,
-- si trae `workspace`, se abre ahi via las reglas de hl.exec_cmd, que
-- siguen al proceso aunque pase por systemd-run (verificado en vivo).
--
-- Esas reglas siguen al PID lanzado, y NO alcanza cuando el launcher suelta
-- la ventana en otro proceso y sale: `code` corre cli.js, que arranca Electron
-- desacoplado (queda colgado del user manager, no de lo que lanzamos). El
-- 2026-09-26 VSCode abrio asi en el workspace 1 en vez del 2. Para esos casos
-- la entrada trae `class`: la primera ventana de esa class que abra dentro de
-- CLAIM_TIMEOUT se mueve a su workspace desde "window.open".

local machine = require('hyprland-neo/lib/machine')

local M = {}

local SCRIPTS = os.getenv("HOME") .. "/.config/hypr/scripts"
local APP_SCOPE = SCRIPTS .. "/app-scope"

-- Una sola vez por instancia de Hyprland: un SUPER+L posterior no pasa por
-- session-unlock, pero un `hyprctl repl` a mano no debe duplicar todo.
local launched = false

-- Ventanas que se esperan por class (ver arriba): { class, workspace, silent, deadline }.
local pending = {}
local CLAIM_TIMEOUT = 120 -- segundos; VSCode puede tardar si espera al keyring

--- "2 silent" -> 2, true. Acepta ids numericos o nombres ("name:foo").
local function parse_workspace(spec)
    local target, flag = spec:match("^%s*(%S+)%s*(%S*)")
    return tonumber(target) or target, flag == "silent"
end

local function claim(window)
    if #pending == 0 or not window then
        return
    end
    local ok, class, address = pcall(function()
        return window.initial_class or window.class, window.address
    end)
    if not ok or not class then
        return
    end

    local now = os.time()
    for i = #pending, 1, -1 do
        local entry = pending[i]
        if now > entry.deadline then
            table.remove(pending, i)
        elseif entry.class == class then
            table.remove(pending, i)
            hl.dispatch(hl.dsp.window.move({
                workspace = entry.workspace,
                follow = not entry.silent,
                window = "address:" .. tostring(address),
            }))
            return
        end
    end
end

function M.after_unlock()
    if launched then
        return
    end
    launched = true

    for _, entry in ipairs(machine.get().session.after_unlock) do
        local cmd = APP_SCOPE .. " " .. entry.command
        if entry.cwd then
            cmd = "cd " .. entry.cwd .. " && " .. cmd
        end
        if entry.workspace and entry.class then
            local workspace, silent = parse_workspace(entry.workspace)
            pending[#pending + 1] = {
                class = entry.class,
                workspace = workspace,
                silent = silent,
                deadline = os.time() + CLAIM_TIMEOUT,
            }
        end
        if entry.workspace then
            hl.exec_cmd(cmd, { workspace = entry.workspace })
        else
            hl.exec_cmd(cmd)
        end
    end
end

function M.setup()
    local session = machine.get().session

    hl.on("window.open", function(...)
        claim(select(1, ...))
    end)

    hl.on("hyprland.start", function()
        if session.lock_on_start then
            hl.exec_cmd(SCRIPTS .. "/session-unlock")
        else
            M.after_unlock()
        end
    end)
end

return M
