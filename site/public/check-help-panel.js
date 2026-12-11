// The "I need help" panel, loaded by check-help.js on the first click. It
// shows the step's likely issues (from the step's `help:` frontmatter, served
// as /check-help.json by integrations/check-help.mjs), then "None of the
// above", which opens an Ask box. The question goes to the Ask Worker
// (worker/ in this repository), which answers it with Claude using the
// step's own text. "That solved it" ends there; "I still need help" passes
// the question and the answer on to the team's contact form, through the
// Worker. No email address appears in the page.
const HELP_URL = '/check-help.json';
/** The Ask Worker's address. Empty: "None of the above" and the Ask box stay hidden. */
const ASK_URL = '';
let helpData;
const loadHelp = () => (helpData ??= fetch(HELP_URL).then((r) => (r.ok ? r.json() : {})).catch(() => ({})));

const style = document.createElement('style');
style.textContent = `
.docsi-help-panel{margin:.4rem 0 .6rem;padding:.6rem .8rem;border:1px solid var(--sl-color-gray-5);border-radius:.5rem}
.docsi-help-panel>p{margin:0 0 .3rem}
.docsi-help-issues{margin:0 0 .6rem;padding-inline-start:1.2rem}
.docsi-help-issues li{margin:.25rem 0}
.docsi-help-none,.docsi-help-row .docsi-help-btn{width:auto;min-height:2.5rem}
.docsi-help-row{display:flex;flex-wrap:wrap;gap:.5rem;margin-top:.5rem}
.docsi-help-ask{margin-top:.6rem}
.docsi-help-ask label{display:block;font-weight:600;margin:.5rem 0 .25rem}
.docsi-help-ask textarea,.docsi-help-ask input{display:block;width:100%;padding:.5rem;border:1px solid var(--sl-color-gray-4);border-radius:.5rem;background:var(--sl-color-bg);color:var(--sl-color-text);font:inherit}
.docsi-help-ask textarea{min-height:6rem}
.docsi-help-post{margin-top:.5rem;padding:.45rem 1.4rem;border:0;border-radius:.5rem;background:var(--sl-color-text-accent);color:var(--sl-color-black);font:inherit;font-weight:600;cursor:pointer}
.docsi-help-post:disabled{opacity:.6;cursor:default}
.docsi-help-answer{margin-top:.6rem;padding:.5rem .7rem;border-inline-start:3px solid var(--sl-color-text-accent);white-space:pre-wrap}
.docsi-help-note{margin:.4rem 0 0;font-size:var(--sl-text-sm);color:var(--sl-color-gray-2)}
`;
document.head.append(style);

const el = (tag, cls, text) => {
	const e = document.createElement(tag);
	if (cls) e.className = cls;
	if (text !== undefined) e.textContent = text;
	return e;
};
const button = (cls, text) => {
	const b = el('button', cls, text);
	b.type = 'button';
	return b;
};

async function post(path, fields) {
	try {
		const res = await fetch(ASK_URL + path, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(fields) });
		const data = await res.json().catch(() => ({}));
		return res.ok ? data : { error: data.error ?? 'failed', message: data.message ?? 'Something went wrong. Please try again later.' };
	} catch {
		return { error: 'offline', message: 'Could not reach the assistant. Check your connection and try again.' };
	}
}

let uid = 0;

/** Build the panel for one check `li` under its "I need help" button `open`; returns its toggle. */
export function attach(li, open) {
	const checks = li.closest('docsi-checks');
	const stepId = checks?.dataset.step ?? '';
	const id = `docsi-help-${++uid}`;
	open.setAttribute('aria-controls', id);

	const panel = el('div', 'docsi-help-panel');
	panel.id = id;
	panel.hidden = true;
	const intro = el('p');
	intro.append(el('strong', '', 'Likely issues with this step'));
	const list = el('ul', 'docsi-help-issues');
	panel.append(intro, list);

	const none = button('docsi-help-btn docsi-help-none', 'None of the above');
	none.setAttribute('aria-expanded', 'false');
	const ask = el('div', 'docsi-help-ask');
	ask.hidden = true;
	const label = el('label', '', 'What do you see, and what have you tried?');
	label.htmlFor = `${id}-text`;
	const text = el('textarea');
	text.id = `${id}-text`;
	text.rows = 4;
	text.maxLength = 1500;
	const send = button('docsi-help-post', 'Ask');
	const note = el('p', 'docsi-help-note', 'An AI assistant answers first, from this step of the guide. Questions about anything else are politely declined. If its answer does not solve it, you can pass your question to the team.');
	const status = el('p', 'docsi-help-note');
	status.setAttribute('role', 'status');
	const answer = el('div', 'docsi-help-answer');
	answer.hidden = true;
	const verdict = el('div', 'docsi-help-row');
	verdict.hidden = true;
	const solved = button('docsi-help-btn', 'That solved it');
	const still = button('docsi-help-btn', 'I still need help');
	verdict.append(solved, still);
	const hand = el('div');
	hand.hidden = true;
	const emailLabel = el('label', '', 'Your email, so the team can reply');
	emailLabel.htmlFor = `${id}-email`;
	const email = el('input');
	email.id = `${id}-email`;
	email.type = 'email';
	email.autocomplete = 'email';
	const pass = button('docsi-help-post', 'Send to the team');
	hand.append(emailLabel, email, pass);
	ask.append(label, text, send, note, answer, verdict, hand, status);
	if (ASK_URL) panel.append(none, ask);
	(li.querySelector('.docsi-check-feedback') ?? li.querySelector('.docsi-check-options')).after(panel);

	const context = () => ({
		step: stepId,
		check: li.dataset.question ?? '',
		setup: document.querySelector('.docsi-profile-summary-text')?.textContent?.trim() ?? '',
		page: location.href.split('#')[0],
		question: text.value.trim(),
	});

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
		if (issues.length === 0) {
			intro.hidden = list.hidden = true;
			if (ASK_URL) {
				none.hidden = true;
				ask.hidden = false;
			}
		}
	};
	none.addEventListener('click', () => {
		ask.hidden = !ask.hidden;
		none.setAttribute('aria-expanded', String(!ask.hidden));
		if (!ask.hidden) text.focus();
	});
	send.addEventListener('click', async () => {
		if (!text.value.trim()) {
			text.focus();
			text.setAttribute('placeholder', 'Type your question first.');
			return;
		}
		send.disabled = true;
		answer.hidden = verdict.hidden = hand.hidden = true;
		solved.hidden = false;
		status.textContent = 'Thinking…';
		const reply = await post('/ask', context());
		send.disabled = false;
		if (reply.answer) {
			status.textContent = '';
			answer.textContent = reply.answer;
			answer.hidden = verdict.hidden = false;
		} else {
			status.textContent = reply.message;
			verdict.hidden = false;
			solved.hidden = true;
		}
	});
	solved.addEventListener('click', () => {
		verdict.hidden = true;
		status.textContent = 'Glad that helped.';
	});
	still.addEventListener('click', () => {
		verdict.hidden = true;
		hand.hidden = false;
		email.focus();
	});
	pass.addEventListener('click', async () => {
		if (!email.checkValidity() || !email.value.trim()) {
			email.focus();
			status.textContent = 'Please give an email address the team can reply to.';
			return;
		}
		pass.disabled = true;
		status.textContent = 'Sending…';
		const reply = await post('/handoff', { ...context(), answer: answer.hidden ? '' : answer.textContent, email: email.value.trim() });
		pass.disabled = false;
		if (reply.ok) {
			hand.hidden = true;
			status.textContent = 'Sent. The team will reply by email.';
		} else status.textContent = reply.message;
	});
	return toggle;
}
