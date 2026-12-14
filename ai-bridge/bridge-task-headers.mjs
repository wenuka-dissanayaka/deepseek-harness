/** Attach task identity only to requests targeting the configured local bridge. */
export const name = 'ai-bridge-task-headers';

export function apply(ctx, config = {}) {
  const target = new URL(config.baseURL || 'http://127.0.0.1:8080/v1');
  if (target.protocol !== 'http:' || !['127.0.0.1', 'localhost'].includes(target.hostname)) throw new Error('Bridge task headers require a loopback HTTP endpoint');
  ctx.on('llm-pi-ai/request-headers', (request, headers, next) => {
    let url;
    try { url = new URL(request.baseURL); } catch { return next(); }
    if (url.origin === target.origin && url.pathname.replace(/\/$/, '') === target.pathname.replace(/\/$/, '')) {
      if (request.sessionId === undefined) headers.delete('x-bridge-session-id');
      else headers.set('x-bridge-session-id', String(request.sessionId));
      // Lets the bridge dashboard/usage logs tell harness turns apart from
      // raw API clients without affecting routing.
      headers.set('x-bridge-client', 'harness');
    }
    return next();
  });
}
