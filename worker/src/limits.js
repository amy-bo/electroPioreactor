/**
 * Workers rate limiting ([[ratelimits]] in wrangler.toml): /ask and /handoff have separate limits.
 * A missing binding refuses every request, unless ALLOW_UNLIMITED is "1" (local dev only).
 */
export async function allow(env, key, path) {
	const limiter = path === '/handoff' ? env.HANDOFF_LIMITER : env.ASK_LIMITER;
	if (!limiter) return env.ALLOW_UNLIMITED === '1';
	return (await limiter.limit({ key })).success;
}

