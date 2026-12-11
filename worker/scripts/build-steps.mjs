// Collect every guide step's title, text and likely issues into
// src/steps.generated.json, the context the Worker gives Claude with a
// reader's question. Run before deploying: `npm run steps`.
import { readFileSync, writeFileSync, globSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { parse } from 'yaml';

const repoRoot = fileURLToPath(new URL('../..', import.meta.url));
const out = {};
for (const file of globSync('docs/steps/*.md', { cwd: repoRoot }).sort()) {
	const text = readFileSync(repoRoot + file, 'utf8');
	const m = /^---\r?\n([\s\S]*?)\r?\n---\r?\n?([\s\S]*)$/.exec(text);
	if (!m) continue;
	const fm = parse(m[1]);
	if (!fm?.id) continue;
	const body = m[2]
		.replace(/<!--[\s\S]*?-->/g, '') // maintainer notes and TODOs are not for readers
		.replace(/\n{3,}/g, '\n\n')
		.trim();
	out[fm.id] = {
		title: String(fm.title ?? fm.id),
		guides: fm.guide ?? [],
		body,
		help: Array.isArray(fm.help) ? fm.help.map((h) => ({ problem: String(h.problem), fix: String(h.fix) })) : [],
	};
}
writeFileSync(new URL('../src/steps.generated.json', import.meta.url), JSON.stringify(out));
console.log(`steps: ${Object.keys(out).length}`);
