@IsTest
private class AgentforceExternalControllerTest {

    // ── Multi-callout mock — pops responses in order ──────────────────────────

    private class MultiMock implements HttpCalloutMock {
        private List<HttpResponse> queue = new List<HttpResponse>();

        MultiMock add(Integer statusCode, String body) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setBody(body);
            queue.add(res);
            return this;
        }

        public HttpResponse respond(HttpRequest req) {
            if (queue.isEmpty()) {
                HttpResponse fallback = new HttpResponse();
                fallback.setStatusCode(500);
                fallback.setBody('No more mock responses queued');
                return fallback;
            }
            return queue.remove(0);
        }
    }

    // ── Token response bodies ─────────────────────────────────────────────────

    private static final String TOKEN_OK_BODY =
        '{"access_token":"test_token_abc","api_instance_url":"https://api.salesforce.com"}';
    private static final String TOKEN_FAIL_BODY =
        '{"error":"invalid_client","error_description":"invalid client credentials"}';
    private static final String SESSION_OK_BODY =
        '{"sessionId":"sess_001","key":"spike-123"}';
    private static final String MSG_OK_BODY =
        '{"messages":[' +
            '{"type":"Inform","message":"Hello! I can help.","feedbackId":"fb1"},' +
            '{"type":"Inform","message":"Ask me anything.","feedbackId":"fb2"}' +
        '],"variables":[]}';
    private static final String MSG_EMPTY_BODY =
        '{"messages":[],"variables":[]}';

    // ── Tests ─────────────────────────────────────────────────────────────────

    @IsTest
    static void createSession_returnsSessionId() {
        Test.setMock(HttpCalloutMock.class, new MultiMock()
            .add(200, TOKEN_OK_BODY)
            .add(201, SESSION_OK_BODY)
        );
        Test.startTest();
        String sessionId = AgentforceExternalController.createSession('agentXYZ');
        Test.stopTest();
        System.assertEquals('sess_001', sessionId, 'Expected session ID from mock response');
    }

    @IsTest
    static void createSession_tokenFail_throwsAura() {
        Test.setMock(HttpCalloutMock.class, new MultiMock()
            .add(401, TOKEN_FAIL_BODY)
        );
        Test.startTest();
        try {
            AgentforceExternalController.createSession('agentXYZ');
            System.assert(false, 'Expected AuraHandledException to be thrown');
        } catch (AuraHandledException e) {
            System.assert(
                e.getMessage().contains('authenticate'),
                'Expected message to contain "authenticate", got: ' + e.getMessage()
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void sendMessage_concatenatesMultipleMessages() {
        Test.setMock(HttpCalloutMock.class, new MultiMock()
            .add(200, TOKEN_OK_BODY)
            .add(200, MSG_OK_BODY)
        );
        Test.startTest();
        String result = AgentforceExternalController.sendMessage('sess_001', 'Hello', 1);
        Test.stopTest();
        System.assert(
            result.contains('Hello! I can help.'),
            'Expected first message in result, got: ' + result
        );
        System.assert(
            result.contains('Ask me anything.'),
            'Expected second message in result, got: ' + result
        );
    }

    @IsTest
    static void sendMessage_emptyMessages_returnsEmptyString() {
        Test.setMock(HttpCalloutMock.class, new MultiMock()
            .add(200, TOKEN_OK_BODY)
            .add(200, MSG_EMPTY_BODY)
        );
        Test.startTest();
        String result = AgentforceExternalController.sendMessage('sess_001', 'Hello', 1);
        Test.stopTest();
        System.assertEquals('', result, 'Expected empty string when messages array is empty');
    }

    @IsTest
    static void endSession_404_doesNotThrow() {
        Test.setMock(HttpCalloutMock.class, new MultiMock()
            .add(200, TOKEN_OK_BODY)
            .add(404, '{"error":"NOT_FOUND"}')
        );
        Test.startTest();
        // Must not throw
        AgentforceExternalController.endSession('sess_001');
        Test.stopTest();
        System.assert(true, 'endSession with 404 should not throw');
    }

    @IsTest
    static void endSession_500_throws() {
        Test.setMock(HttpCalloutMock.class, new MultiMock()
            .add(200, TOKEN_OK_BODY)
            .add(500, '{"error":"INTERNAL_ERROR"}')
        );
        Test.startTest();
        try {
            AgentforceExternalController.endSession('sess_001');
            System.assert(false, 'Expected AuraHandledException to be thrown');
        } catch (AuraHandledException e) {
            System.assert(
                e.getMessage().contains('end session'),
                'Expected message to contain "end session", got: ' + e.getMessage()
            );
        }
        Test.stopTest();
    }
}
