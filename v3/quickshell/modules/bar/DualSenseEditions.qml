pragma Singleton
import QtQuick

// Codigo de color del numero de serie (scripts/dualsense-edition.py) -> nombre y paleta del sprite.
// W/s/S carcasa y sombras, T/t touchpad, center = parte del centro (de arriba a abajo), R/d sticks,
// C/c cruceta, O options, G/g gatillos, P logo, 1-4 botones, V dibujo del touchpad, stripe = franja.
QtObject {
    id: root

    readonly property var white: ({
            W: "#f2ede1", s: "#d8d0c3", S: "#b3aaa0", T: "#fbf8f0", t: "#d8d0c3", center: ["#2a2636"],
            R: "#4b4659", d: "#3a3547", C: "#a59c94", c: "#7c746e", O: "#a59c94", G: "#a59c94", g: "#7c746e",
            P: "#8f879b", 1: "#8ec07c", 2: "#fb4934", 3: "#83a598", 4: "#d3869b", V: "#2a2636"
        })
    // Botones de un solo color
    function glyphs(c) {
        return { 1: c, 2: c, 3: c, 4: c };
    }

    // Un color de carcasa liso sobre el centro negro de siempre
    function plain(name, shell, dark) {
        const c = Qt.color(shell);
        const s = dark ? Qt.lighter(c, 1.35) : Qt.darker(c, 1.18);
        const S = dark ? Qt.lighter(c, 1.8) : Qt.darker(c, 1.45);
        return Object.assign({}, white, {
            name, W: shell, s: String(s), S: String(S), T: String(Qt.lighter(c, 1.1)), t: String(s),
            C: dark ? "#5d5968" : "#2a2636", c: dark ? "#4b4659" : "#17141f", O: dark ? "#5d5968" : "#2a2636", G: String(S), g: String(s), V: dark ? "#ebdbb2" : "#17141f"
        });
    }

    readonly property var gradient: ["#2f9be0", "#2f8ddb", "#2f7dd2", "#3069c4", "#3557b4", "#3f48a6", "#4b3d9b", "#573693", "#61338e", "#6a328a"]
    readonly property var vi: ["VVV.VVV.VVV", ".VV.VV..VVV", ".VV.VV..VVV", ".VVVVV..VVV", "..VVV...VVV", "..VVV...VVV"]

    readonly property var table: ({
            "00": Object.assign({ name: "Blanco" }, white),
            "01": plain("Midnight Black", "#2b2b35", true),
            "02": plain("Cosmic Red", "#a3142c", false),
            "03": plain("Nova Pink", "#e8478b", false),
            "04": plain("Galactic Purple", "#6b4bb0", false),
            "05": plain("Starlight Blue", "#6cb6e8", false),
            "06": plain("Grey Camouflage", "#8d8d92", false),
            "07": plain("Volcanic Red", "#a8323a", false),
            "08": plain("Sterling Silver", "#b9bcc4", false),
            "09": plain("Cobalt Blue", "#2f55a8", false),
            "10": plain("Chroma Teal", "#2f9c95", false),
            "11": plain("Chroma Indigo", "#5a4fc0", false),
            "12": plain("Chroma Pearl", "#e9dfe4", false),
            "30": plain("30 aniversario", "#b4b2ae", false),
            Z1: Object.assign({}, white, {
                name: "God of War Ragnar\u00f6k", W: "#33418f", s: "#2a3678", S: "#4c5cb4", T: "#e9edfa", t: "#bcc5e2",
                center: ["#dfe4f4", "#dfe4f4", "#d9dff2", "#d3d9ee", "#cdd4ea", "#c6cde6", "#bfc7e1"], R: "#2a2636", d: "#3f3a4d",
                C: "#17141f", c: "#0e0c14", O: "#1f2863", G: "#232c66", g: "#1a2150", P: "#a9b2d4", V: "#33418f",
                emblem: ["........V.....", "....V...VV.V..", ".V.VV....VVV..", ".VVV.....VVVV.", "..VV....VVVVV.", ".VVV.....VVVVV", "VVVV....VVVVVV", "VV.VV...VV.VVV"]
            }, glyphs("#17141f")),
            ZA: Object.assign({}, white, {
                name: "God of War 20 aniversario", W: "#dde1e1", s: "#c3c9ca", S: "#9da5a7", T: "#eef1f1", t: "#c3c9ca",
                center: ["#c9cfd0", "#c9cfd0", "#c4cbcc", "#bfc6c8"], R: "#4a4d52", d: "#3a3c41", C: "#f7f8f8", c: "#c4161c", O: "#a9b0b2",
                G: "#c3c9ca", g: "#9da5a7", P: "#7d8486", V: "#3a3c41", stripe: ["#c4161c", "#8f0d13"]
            }, glyphs("#f7f8f8")),
            ZH: Object.assign({}, white, {
                name: "GTA VI Negro", W: "#29332f", s: "#35413c", S: "#50605a", T: "#1c2321", t: "#3a4541", center: root.gradient,
                R: "#1b1b22", d: "#34343e", C: "#0f1211", c: "#c98ac0", O: "#0f1211", G: "#3d4a45", g: "#50605a", P: "#17141f",
                V: "#7d8790", emblem: root.vi
            }, glyphs("#d58acb")),
            ZI: Object.assign({}, white, {
                name: "GTA VI Blanco", W: "#f4f3f9", s: "#d9d8e6", S: "#b5b3c8", T: "#ffffff", t: "#d9d8e6", center: root.gradient,
                R: "#c9ccd8", d: "#eceef4", C: "#c9c8d8", c: "#a9a7bd", O: "#c9c8d8", G: "#d9d8e6", g: "#b5b3c8", P: "#ffffff",
                V: "#a7a6ba", emblem: root.vi
            }, glyphs("#e58fc4"))
        })

    // Ediciones reconocidas que todavia no tienen dibujo propio
    readonly property var names: ({
            "13": "HyperPop Techno Red", "14": "HyperPop Remix Green", "15": "HyperPop Rhythm Blue",
            Z2: "Spider-Man 2", Z3: "Astro Bot", Z4: "Fortnite", Z5: "Monster Hunter Wilds", Z6: "The Last of Us",
            Z7: "Ghost of Y\u014dtei Gold", Z8: "Ghost of Y\u014dtei Black", ZB: "Icon Blue", ZC: "Astro Bot Joyful",
            ZD: "Marathon", ZE: "Genshin Impact", ZF: "007 First Light", ZJ: "Wolverine Battle Yellow",
            ZK: "Wolverine Adamantium", ZM: "Gran Turismo"
        })

    function get(code) {
        return root.table[code] || Object.assign({ name: root.names[code] || "" }, root.white);
    }
}
