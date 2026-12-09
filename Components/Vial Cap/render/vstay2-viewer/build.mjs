// node build.mjs <partsDir> <out.html>
import fs from 'node:fs'; import path from 'node:path'; import zlib from 'node:zlib';
import * as esbuild from 'esbuild';
const [dir, out] = process.argv.slice(2);
const here = path.dirname(new URL(import.meta.url).pathname);
const r = await esbuild.build({ entryPoints: [path.join(here, 'main.js')], bundle: true, minify: true, format: 'iife', write: false, target: 'es2020', legalComments: 'none' });
let js = r.outputFiles[0].text;
if (/<\/script/i.test(js)) js = js.replace(/<\/script/gi, '<\\/script');
const parts = {};
for (const f of fs.readdirSync(dir).filter((f) => f.endsWith('.stl')).sort()) parts[f.slice(0, -4)] = zlib.gzipSync(fs.readFileSync(path.join(dir, f)), { level: 9 }).toString('base64');
const meta = { built: new Date().toISOString(), parts: Object.keys(parts) };
let html = fs.readFileSync(path.join(here, 'template.html'), 'utf8');
html = html.replace('/*__PARTS__*/{}', () => JSON.stringify(parts)).replace('/*__META__*/{}', () => JSON.stringify(meta)).replace('/*__BUNDLE__*/', () => js);
fs.writeFileSync(out, html);
console.log(`wrote ${out}: ${(fs.statSync(out).size / 1048576).toFixed(2)} MB, ${Object.keys(parts).length} parts, three.js bundle ${(js.length/1024).toFixed(0)} KB`);
