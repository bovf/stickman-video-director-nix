// In a disposable, offline home. Supply the caller's Pi rather than a second flake pin.
import assert from "node:assert/strict";
import { mkdir, readFile, writeFile } from "node:fs/promises";
import { join } from "node:path";
import { pathToFileURL } from "node:url";

const [pi, pack] = process.argv.slice(2);
assert.equal(process.env.PI_OFFLINE, "1");
const dir = join(process.env.HOME, ".pi/agent");
await mkdir(dir, {recursive:true});
await writeFile(join(dir, "settings.json"), JSON.stringify({packages:[pack]}));
const sdk = await import(pathToFileURL(pi + "/lib/pi/node_modules/@earendil-works/pi-coding-agent/dist/index.js"));
const cwd = process.cwd();
const loader = new sdk.DefaultResourceLoader({cwd, agentDir:dir, noContextFiles:true, extensionFactories:[],
  settingsManager:sdk.SettingsManager.create(cwd,dir,{projectTrusted:false})});
await loader.reload();
const {skills,diagnostics}=loader.getSkills();
assert.equal(skills.length,1);
assert.deepEqual([skills[0].name,skills[0].disableModelInvocation],["directing-stickman-videos",true]);
assert.match(await readFile(skills[0].filePath,"utf8"),/stickman-video --project DIR/);
const {errors,warnings,extensions}=loader.getExtensions();
assert.deepEqual([diagnostics,errors,warnings,extensions],[[],[],[],[]]);
console.log("PASS installed Pi discovers the one explicit Stickman skill; no extension or startup side effects");
