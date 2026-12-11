// Cloudflare Worker entry for the guide's "Ask" box. See handler.js and README.md.
import Anthropic from '@anthropic-ai/sdk';
import steps from './steps.generated.json';
import { makeHandler } from './handler.js';
import { allow } from './limits.js';


export default {
	async fetch(request, env) {
		const handle = makeHandler({
			client: new Anthropic({ apiKey: env.ANTHROPIC_API_KEY }),
			steps,
			origins: (env.ALLOWED_ORIGINS ?? 'https://docs.electropioreactor.org').split(',').map((s) => s.trim()),
			allow: (key, path) => allow(env, key, path),
			handoff: env.CONTACT_FORM_URL
				? async (fields) => {
						const res = await fetch(env.CONTACT_FORM_URL, {
							method: 'POST',
							headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
							body: new URLSearchParams({ ...fields, answer: fields.answer ? `[AI answer as sent back by the reader's browser]\n${fields.answer}` : '' }),
							signal: AbortSignal.timeout(10_000),
						});
						return res.ok;
					}
				: undefined,
		});
		return handle(request);
	},
};
