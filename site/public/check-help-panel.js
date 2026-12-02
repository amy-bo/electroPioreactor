// The "I need help" panel, loaded by check-help.js on the first click. It
// shows the step's likely issues (from the step's `help:` frontmatter, served
// as /check-help.json by integrations/check-help.mjs), then "None of the
// above", which opens a box whose Post button writes an email to the guide's
// contact (the address the guide's "contact us" links use) with the step,
// question, setup and page filled in.
const HELP_URL = '/check-help.json';
/** "None of the above" and its Post box stay off until the contact form exists (Martin, 2026-12-01). */
const ASK = false;
let helpData;
const loadHelp = () => (helpData ??= fetch(HELP_URL).then((r) => (r.ok ? r.json() : {})).catch(() => ({})));

const style = document.createElement('style');
style.textContent = `
.docsi-help-panel{margin:.4rem 0 .6rem;padding:.6rem .8rem;border:1px solid var(--sl-color-gray-5);border-radius:.5rem}
.docsi-help-panel>p{margin:0 0 .3rem}
.docsi-help-issues{margin:0 0 .6rem;padding-inline-start:1.2rem}
.docsi-help-issues li{margin:.25rem 0}
.docsi-help-none{width:auto;min-height:2.5rem}
.docsi-help-ask{margin-top:.6rem}
.docsi-help-ask label{display:block;font-weight:600;margin-bottom:.25rem}
.docsi-help-ask textarea{display:block;width:100%;min-height:6rem;padding:.5rem;border:1px solid var(--sl-color-gray-4);border-radius:.5rem;background:var(--sl-color-bg);color:var(--sl-color-text);font:inherit}
.docsi-help-post{margin-top:.5rem;padding:.45rem 1.4rem;border:0;border-radius:.5rem;background:var(--sl-color-text-accent);color:var(--sl-color-black);font:inherit;font-weight:600;cursor:pointer}
.docsi-help-note{margin:.4rem 0 0;font-size:var(--sl-text-sm);color:var(--sl-color-gray-2)}
`;
document.head.append(style);

const el = (tag, cls, text) => {
	const e = document.createElement(tag);
	if (cls) e.className = cls;
	if (text !== undefined) e.textContent = text;
	return e;
};

function mailto(contact, fields, message) {
	const subject = `${contact.subject ?? 'Help with a step'}: ${fields.step}`;
	const body = [
		`Hello ${contact.name},`,
		'',
		`Step: ${fields.step}`,
		`Check: ${fields.question}`,
		'My answer: I need help',
		...(fields.setup ? [`My setup: ${fields.setup}`] : []),
		`Page: ${location.href.split('#')[0]}`,
		'',
		'What I see:',
		message,
		'',
	].join('\n');
	return `mailto:${contact.email}?subject=${encodeURIComponent(subject)}&body=${encodeURIComponent(body)}`;
}

let uid = 0;

/** Build the panel for one check `li` under its "I need help" button `open`; returns its toggle. */
export function attach(li, open) {
	const checks = li.closest('docsi-checks');
	let contact = null;
	try {
		contact = JSON.parse(checks?.dataset.contact ?? 'null');
	} catch {}
	const stepId = checks?.dataset.step ?? '';
	const stepTitle = checks?.dataset.stepTitle ?? '';
	const id = `docsi-help-${++uid}`;
	open.setAttribute('aria-controls', id);

	const panel = el('div', 'docsi-help-panel');
	panel.id = id;
	panel.hidden = true;
	const intro = el('p');
	intro.append(el('strong', '', 'Likely issues with this step'));
	const list = el('ul', 'docsi-help-issues');
	const none = el('button', 'docsi-help-btn docsi-help-none');
	none.type = 'button';
	none.setAttribute('aria-expanded', 'false');
	none.append(el('span', '', 'None of the above'));

	const ask = el('div', 'docsi-help-ask');
	ask.hidden = true;
	const label = el('label', '', 'What do you see, and what have you tried?');
	label.htmlFor = `${id}-text`;
	const text = el('textarea');
	text.id = `${id}-text`;
	text.rows = 4;
	const post = el('button', 'docsi-help-post', 'Post');
	post.type = 'button';
	post.disabled = !contact?.email;
	const note = el(
		'p',
		'docsi-help-note',
		contact?.email
			? `Post opens your email app with a message to ${contact.name} (${contact.email}), with this step, question and your setup filled in. Send it from there.`
			: 'This guide has no contact address set.',
	);
	ask.append(label, text, post, note);
	panel.append(intro, list);
	if (ASK) panel.append(none, ask);
	(li.querySelector('.docsi-check-feedback') ?? li.querySelector('.docsi-check-options')).after(panel);

	let loaded = false;
	const toggle = async () => {
		const show = panel.hidden;
		panel.hidden = !show;
		open.setAttribute('aria-expanded', String(show));
		if (!show || loaded) return;
		loaded = true;
		const issues = (await loadHelp())[stepId] ?? [];
		for (const issue of issues) {
			const row = el('li');
			const problem = el('strong');
			problem.innerHTML = issue.problem;
			const fix = el('span');
			fix.innerHTML = issue.fix;
			row.append(problem, document.createTextNode(': '), fix);
			list.append(row);
		}
		if (issues.length === 0 && ASK) {
			intro.hidden = list.hidden = none.hidden = true;
			ask.hidden = false;
		}
	};
	none.addEventListener('click', () => {
		ask.hidden = !ask.hidden;
		none.setAttribute('aria-expanded', String(!ask.hidden));
		if (!ask.hidden) text.focus();
	});
	post.addEventListener('click', () => {
		const message = text.value.trim();
		if (!message) {
			text.focus();
			text.setAttribute('placeholder', 'Type your question first.');
			return;
		}
		const setup = document.querySelector('.docsi-profile-summary-text')?.textContent?.trim();
		const link = el('a');
		link.href = mailto(contact, { step: stepTitle, question: li.dataset.question ?? '', setup }, message);
		link.hidden = true;
		ask.append(link);
		link.click();
		link.remove();
	});
	return toggle;
}
