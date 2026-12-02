// "I need help" under each "Check your work" question.
//
// Each step in docs/steps/*.md may carry a step-level `help:` list of
// {problem, fix} in its frontmatter: the step's likely issues. Docs&I ignores
// the key; this integration collects it into /check-help.json, keyed by step
// id, with problem and fix rendered to HTML. public/check-help.js adds the
// "I need help" option to every multiple-choice check of a step with a list,
// and check-help-panel.js reads that file.
//
// Until Docs&I has this natively, the help lives here, site-side.
import { readFileSync, writeFileSync, globSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { parse } from 'yaml';
import { inlineMarkdownHtml } from '@docsandeye/core';

const repoRoot = fileURLToPath(new URL('../..', import.meta.url));
const loaderSrc = new URL('../public/check-help.js', import.meta.url);
/** The loader with the ids of the steps that have a `help:` list filled in. */
const loader = (help) => readFileSync(loaderSrc, 'utf8').replace('/*HELP_STEPS*/ []', JSON.stringify(Object.keys(help)));

/** A link to another step (`step-08-x.md#frag`) points at that step's page in the same guide. */
const stepLinks = (html) => html.replace(/href="(step-[a-z0-9-]+)\.md(#[^"]*)?"/g, (_, id, frag = '') => `href="../${id}/${frag}"`);
const html = (text) => stepLinks(inlineMarkdownHtml(String(text)));

export function collectHelp() {
	const out = {};
	for (const file of globSync('docs/steps/*.md', { cwd: repoRoot }).sort()) {
		const text = readFileSync(repoRoot + file, 'utf8');
		const m = /^---\r?\n([\s\S]*?)\r?\n---/.exec(text);
		if (!m) continue;
		const fm = parse(m[1]);
		if (!fm?.id || !Array.isArray(fm.help) || fm.help.length === 0) continue;
		out[fm.id] = fm.help.map((item, i) => {
			if (!item?.problem || !item?.fix) throw new Error(`${file}: help[${i}] needs both problem and fix`);
			return { problem: html(item.problem), fix: html(item.fix) };
		});
	}
	return out;
}

export default function checkHelp() {
	return {
		name: 'check-help',
		hooks: {
			'astro:server:setup'({ server }) {
				server.middlewares.use('/check-help.json', (_req, res) => {
					res.setHeader('Content-Type', 'application/json');
					res.end(JSON.stringify(collectHelp()));
				});
				server.middlewares.use('/check-help.js', (_req, res) => {
					res.setHeader('Content-Type', 'text/javascript');
					res.end(loader(collectHelp()));
				});
			},
			'astro:build:done'({ dir }) {
				const help = collectHelp();
				writeFileSync(new URL('check-help.json', dir), JSON.stringify(help));
				writeFileSync(new URL('check-help.js', dir), loader(help));
			},
		},
	};
}
