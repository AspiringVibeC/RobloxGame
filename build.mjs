// Build a fresh place from the source only. World.scenery runs on Play.
import { readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

process.chdir(fileURLToPath(new URL(".", import.meta.url)));
let ref = 0;
function item(kind, name, children = "", source = "") {
  const code = source ? '<ProtectedString name="Source"><![CDATA[' +
    readFileSync("src/" + source + ".luau", "utf8").replaceAll("]]>", "]]]]><![CDATA[>") +
    "]]></ProtectedString>" : "";
  return `<Item class="${kind}" referent="RBX${++ref}"><Properties><string name="Name">${name}</string>${code}</Properties>${children}</Item>`;
}
const service = (kind, children) => item(kind, kind, children);
const modules = (...names) => names.map(n => item("ModuleScript", n, "", n)).join("");
const content = [
  service("Workspace"),
  service("ReplicatedStorage", modules("Visual", "Catalog", "UI", "Fishing")),
  service("ServerScriptService", modules("Profiles", "Economy", "World") + item("Script", "Tide", "", "Tide.server")),
  service("StarterPlayer", service("StarterPlayerScripts", item("LocalScript", "Angler", "", "Angler.client"))),
];
writeFileSync("Tidebound-Source.rbxlx", '<roblox version="4">' + content.join("\n") + "</roblox>");
