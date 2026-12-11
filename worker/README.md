# Ask Worker

The guide's "I need help" → "None of the above" box. A reader's question
goes to Claude (`claude-sonnet-5-5`) together with that step's own text and
likely issues, and the answer shows inline with **That solved it** and
**I still need help**. The second passes the question, the AI's answer and
the reader's email on to the team's contact form. No email address of ours
appears in the page.

- `POST /ask` `{step, question, check?, setup?, page?}` → `{answer}`
- `POST /handoff` `{step, question, answer?, email, check?, setup?, page?}` → `{ok: true}`

Browsers on other sites can't call it (`ALLOWED_ORIGINS`), though a script can
send any Origin header. Each IP may ask 5 questions and make 1 handoff a
minute (Workers rate limiting, `ASK_LIMITER` and `HANDOFF_LIMITER`; without
those bindings it refuses everything). These limits are per location and
approximate, so they don't cap total spend on their own. Questions are capped at
1,500 characters. The system prompt politely declines anything that is not
about building or running the electroPioreactor or Pioreactor, and refusals
come back as a polite "ask the team" answer. Server-side refusal fallback
(`fallbacks: "default"`) is on.

## Before it can go live

1. **A spend cap.** Put the API key in its own Anthropic workspace with a
   monthly spend limit, so abuse from many addresses can't run up a bill.
   Cloudflare Turnstile on the Ask button is the next step if that limit is
   ever hit.
2. **The contact form.** Set `CONTACT_FORM_URL` in `wrangler.toml` to an
   endpoint that accepts a form-encoded POST with the fields `step`, `check`,
   `setup`, `page`, `email`, `question` and `answer`. The answer arrives
   labelled as sent back by the reader's browser, since the Worker keeps no
   copy. Until the URL is set, `/handoff` answers 503 and the page says
   passing questions on is not set up yet.
3. **The API key**, added by Martin, never pasted into a chat:
   `npx wrangler secret put ANTHROPIC_API_KEY` (from this folder).
4. **Deploy**: `npm ci && npm run steps && npx wrangler deploy`. Rerun
   `npm run steps` and redeploy whenever the guide's step text changes.
5. **Switch the page on**: set `ASK_URL` in `site/public/check-help-panel.js`
   to the Worker's address, rebuild and deploy the docs site.

## Test

`npm test` runs the handler against a fake Claude client and a fake form.
