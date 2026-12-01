public with sharing class AgentforceExternalController {

    private static final String CMT_RECORD   = 'Capstone';
    private static final String TOKEN_PATH   = '/services/oauth2/token';
    private static final String AGENT_API    = '/einstein/ai-agent/v1';
    private static final Integer MSG_TIMEOUT = 30000;

    // ── Inner types ───────────────────────────────────────────────────────────

    private class TokenResult {
        String accessToken;
        String apiInstanceUrl;
    }

    // ── Public AuraEnabled methods ────────────────────────────────────────────

    @AuraEnabled
    public static String createSession(String agentId) {
        try {
            Agentforce_Config__mdt cfg = getConfig();
            TokenResult token = getToken(cfg);

            String sessionKey = EncodingUtil.convertToHex(
                Crypto.generateAesKey(128)
            ).left(32);

            Map<String, Object> body = new Map<String, Object>{
                'externalSessionKey'    => sessionKey,
                'instanceConfig'        => new Map<String, Object>{ 'endpoint' => cfg.Instance_URL__c },
                'bypassUser'            => false,
                'streamingCapabilities' => new Map<String, Object>{
                    'chunkTypes' => new List<String>{ 'Text' }
                }
            };

            HttpRequest req = new HttpRequest();
            req.setEndpoint(token.apiInstanceUrl + AGENT_API + '/agents/' + agentId + '/sessions');
            req.setMethod('POST');
            req.setHeader('Authorization', 'Bearer ' + token.accessToken);
            req.setHeader('Content-Type', 'application/json');
            req.setBody(JSON.serialize(body));

            HttpResponse res = new Http().send(req);
            if (res.getStatusCode() != 200 && res.getStatusCode() != 201) {
                throw handledError('Could not start agent session (HTTP ' + res.getStatusCode() + ').');
            }

            Map<String, Object> payload = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            return (String) payload.get('sessionId');

        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw handledError('Error creating agent session: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static String sendMessage(String sessionId, String userMessage, Integer sequenceId) {
        try {
            Agentforce_Config__mdt cfg = getConfig();
            TokenResult token = getToken(cfg);

            Map<String, Object> body = new Map<String, Object>{
                'message' => new Map<String, Object>{
                    'sequenceId' => sequenceId,
                    'type'       => 'Text',
                    'text'       => userMessage
                }
            };

            HttpRequest req = new HttpRequest();
            req.setEndpoint(token.apiInstanceUrl + AGENT_API + '/sessions/' + sessionId + '/messages');
            req.setMethod('POST');
            req.setHeader('Authorization', 'Bearer ' + token.accessToken);
            req.setHeader('Content-Type', 'application/json');
            req.setBody(JSON.serialize(body));
            req.setTimeout(MSG_TIMEOUT);

            HttpResponse res = new Http().send(req);
            if (res.getStatusCode() != 200) {
                throw handledError('Agent did not respond (HTTP ' + res.getStatusCode() + ').');
            }

            return extractResponseText(res.getBody());

        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw handledError('Error sending message: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static void endSession(String sessionId) {
        try {
            Agentforce_Config__mdt cfg = getConfig();
            TokenResult token = getToken(cfg);

            HttpRequest req = new HttpRequest();
            req.setEndpoint(token.apiInstanceUrl + AGENT_API + '/sessions/' + sessionId);
            req.setMethod('DELETE');
            req.setHeader('Authorization', 'Bearer ' + token.accessToken);
            req.setHeader('x-session-end-reason', 'UserRequest');

            HttpResponse res = new Http().send(req);
            if (res.getStatusCode() == 404) {
                return; // session already gone — swallow silently
            }
            if (res.getStatusCode() < 200 || res.getStatusCode() >= 300) {
                throw handledError('Could not end session.');
            }

        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw handledError('Error ending session: ' + e.getMessage());
        }
    }

    // ── Private helpers ───────────────────────────────────────────────────────

    @TestVisible
    private static Agentforce_Config__mdt getConfig() {
        Agentforce_Config__mdt cfg = Agentforce_Config__mdt.getInstance(CMT_RECORD);
        if (cfg == null) {
            throw handledError('Agentforce_Config__mdt record "' + CMT_RECORD + '" not found.');
        }
        return cfg;
    }

    @TestVisible
    private static TokenResult getToken(Agentforce_Config__mdt cfg) {
        String instanceUrl    = cfg.Instance_URL__c    ?? '';
        String clientId       = cfg.Client_Id__c       ?? '';
        String clientSecret   = cfg.Client_Secret__c   ?? '';

        HttpRequest req = new HttpRequest();
        req.setEndpoint(instanceUrl + TOKEN_PATH);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        req.setBody(
            'grant_type=client_credentials' +
            '&client_id='     + EncodingUtil.urlEncode(clientId,     'UTF-8') +
            '&client_secret=' + EncodingUtil.urlEncode(clientSecret, 'UTF-8')
        );

        HttpResponse res = new Http().send(req);
        if (res.getStatusCode() != 200) {
            throw handledError('Unable to authenticate with external org.');
        }

        Map<String, Object> payload = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
        TokenResult result = new TokenResult();
        result.accessToken    = (String) payload.get('access_token');
        result.apiInstanceUrl = (String) payload.get('api_instance_url');
        if (String.isBlank(result.accessToken) || String.isBlank(result.apiInstanceUrl)) {
            throw handledError('External org did not return a valid access token or API URL. Verify ECA scopes include api and sfap_api.');
        }
        return result;
    }

    private static String extractResponseText(String responseBody) {
        Map<String, Object> payload = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        List<Object> messages = (List<Object>) payload.get('messages');
        if (messages == null || messages.isEmpty()) {
            return '';
        }
        List<String> parts = new List<String>();
        for (Object item : messages) {
            Map<String, Object> msg = (Map<String, Object>) item;
            String text = (String) msg.get('message');
            if (!String.isBlank(text)) {
                parts.add(text);
            }
        }
        return String.join(parts, ' ');
    }

    private static AuraHandledException handledError(String message) {
        AuraHandledException e = new AuraHandledException(message);
        e.setMessage(message);
        return e;
    }
}
