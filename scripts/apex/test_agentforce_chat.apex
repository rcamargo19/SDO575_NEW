// Interactive chat test — mirrors exactly how the LWC calls AgentforceExternalController.
// Owner and repo are now passed as session variables at createSession time.
// Change USER_MESSAGE to test different prompts, then re-run.

final String AGENT_ID = '0XxgL000002uyl7SAA';
final String OWNER    = 'rcamargo19';
final String REPO     = 'SDO575_NEW';
final String BRANCH   = 'feature/github-branch-activity';

// ── createSession — mirrors LWC githubAgentPanel._startSession() ──────────────
String sessionId = AgentforceExternalController.createSession(AGENT_ID, OWNER, REPO);
System.debug('=== SESSION: ' + sessionId);

// ── Turn 1 — mirrors LWC PENDING_PROMPT with branch injected ─────────────────
String msg1 = 'list\n- commits not merged\n- PRs\nbranch: ' + BRANCH
    + '\n\nreview the list and propose the action plan, what needs to be worked in what order';
String reply1 = AgentforceExternalController.sendMessage(sessionId, msg1, 1);
System.debug('=== PROMPT : ' + msg1);
System.debug('=== REPLY  : ' + reply1);

// ── endSession ────────────────────────────────────────────────────────────────
AgentforceExternalController.endSession(sessionId);
System.debug('=== SESSION ENDED ===');
