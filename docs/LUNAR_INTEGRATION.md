# Project Lunar integration contract

This repository is the browser-side timeline, media, preview, effects, and export engine for Project Lunar Video Studio.

It does not own authentication, credits, provider credentials, campaign context, brand governance, model selection, billable generation, or publishing. Those remain owned by Mission Control.

## Runtime flow

1. Mission Control authenticates the user and resolves the tenant.
2. Mission Control opens the editor only for an entitled Studio session.
3. FreeCut performs deterministic browser-local editing and export.
4. AI planning requests go through `/api/studio/plan`.
5. Image or video generation requests go through `/api/studio/generate`.
6. Mission Control applies moderation, rate limits, brand context, credits, provider routing, asset persistence, and audit logging.
7. Generated assets return to the editor as project media; provider credentials never enter this browser bundle.

The machine-readable model policy is `config/lunar-model-routing.json`. Feature code must request a task/capability, not a provider model ID.

## Deployment gate

Do not publish this fork as an unauthenticated standalone production application. A live Lunar deployment requires:

- an authenticated Mission Control launch route;
- entitlement enforcement before editor boot;
- an approved static host and cross-origin isolation headers;
- runtime configuration containing no secrets;
- end-to-end browser verification for project creation, media import, timeline edit, generation handoff, and export.

Until those gates exist, the upstream local-development workflow remains the verified execution mode.
