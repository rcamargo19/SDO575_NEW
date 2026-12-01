public class demo_ConnectedAppService {
    // Custom object to store tokens and sessions
    public class AuthToken {
        public String access_token;
        public String refresh_token;
        public String instance_url;
        public Datetime created_date;
    }
    
    // Constants
    private static final String AUTH_ENDPOINT = 'https://rcamargo-250314-575-demo.my.salesforce.com/services/oauth2/token';
    private static final String CLIENT_ID = System.Label.Connected_App_Client_Id; // Store in Custom Label
    private static final String CLIENT_SECRET = System.Label.Connected_App_Client_Secret; // Store in Custom Label
    private static final String REDIRECT_URI = 'https://your-callback-url';
    
    @AuraEnabled
    public static AuthToken authorize() {
        try {
            // Prepare the token request
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(AUTH_ENDPOINT);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/x-www-form-urlencoded');
            
            // Construct request body for username-password flow
            String requestBody = 'grant_type=client_credentials' +
                '&client_id=' + EncodingUtil.urlEncode(CLIENT_ID, 'UTF-8') +
                '&client_secret=' + EncodingUtil.urlEncode(CLIENT_SECRET, 'UTF-8') ;
               // '&username=' + EncodingUtil.urlEncode(UserInfo.getUserName(), 'UTF-8') +
               // '&password=' + EncodingUtil.urlEncode('Hev@000t', 'UTF-8');
            
            request.setBody(requestBody);

            //system.debug('requestBody: ' + requestBody);
            
            // Send request
            HttpResponse response = http.send(request);
            
            if (response.getStatusCode() == 200) {
                // Parse response
                Map<String, Object> responseMap = (Map<String, Object>)JSON.deserializeUntyped(response.getBody());
                
                // Create auth token record
                Auth_Token__c tokenRecord = new Auth_Token__c(
                    Access_Token__c = (String)responseMap.get('access_token'),
                    Refresh_Token__c = (String)responseMap.get('refresh_token'),
                    Instance_URL__c = (String)responseMap.get('instance_url'),
                    Created_Date__c = DateTime.now()
                );
                
                insert tokenRecord;
                
                // Return auth token info
                AuthToken authToken = new AuthToken();
                authToken.access_token = tokenRecord.Access_Token__c;
                authToken.refresh_token = tokenRecord.Refresh_Token__c;
                authToken.instance_url = tokenRecord.Instance_URL__c;
                authToken.created_date = tokenRecord.Created_Date__c;
                
                return authToken;
            } else {
                throw new ConnectedAppException('Authorization failed: ' + response.getBody());
            }
        } catch(Exception e) {
            throw new ConnectedAppException('Error during authorization: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void startSession(String accessToken) {
        try {
            // Get latest valid token
            Auth_Token__c latestToken = [SELECT Access_Token__c, Instance_URL__c 
                                        FROM Auth_Token__c 
                                        ORDER BY Created_Date__c DESC LIMIT 1];
            
            // Prepare session request
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint('https://api.salesforce.com/einstein/ai-agent/v1/agents/0XxKc000000PycfKAC/sessions');
            request.setMethod('POST');
            request.setHeader('Authorization', 'Bearer ' + latestToken.Access_Token__c);
            request.setHeader('Content-Type', 'application/json');

             // Create request body
            Map<String, Object> requestBody = new Map<String, Object>{
                'externalSessionKey' => String.valueOf(System.Crypto.getRandomLong()), // Generate random UUID
                'instanceConfig' => new Map<String, String>{
                    'endpoint' => latestToken.Instance_URL__c // Gets your org's My Domain URL
                },
                'featureSupport' => 'Streaming',
                'streamingCapabilities' => new Map<String, Object>{
                    'chunkTypes' => new List<String>{'Text'}
                }
            };
            
            // Set the request body
            system.debug('requestBody: ' + JSON.serialize(requestBody));
            request.setBody(JSON.serialize(requestBody));
                        
            // Send request
            //system.debug('request: ' + request);
            HttpResponse response = http.send(request);
            
            
            if (response.getStatusCode() == 200 || response.getStatusCode() == 201) {

                // Parse response
                Map<String, Object> responseMap = (Map<String, Object>)JSON.deserializeUntyped(response.getBody());
                            
                // Get messages array
                List<Object> messages = (List<Object>)responseMap.get('messages');
                String initialMessage = '';
                String messageId = '';

                if (messages != null && !messages.isEmpty()) {
                    Map<String, Object> firstMessage = (Map<String, Object>)messages[0];
                    initialMessage = (String)firstMessage.get('message');
                    messageId = (String)firstMessage.get('id');
                }

                            // Store session information
                API_Session__c session = new API_Session__c(
                    Session_Key__c = (String)responseMap.get('sessionId'),
                    //External_Session_Key__c = (String)requestBody.get('externalSessionKey'),
                    Created_Date__c = DateTime.now(),
                    Auth_Token__c = latestToken.Id,
                    Initial_Message__c = initialMessage,
                    Message_Id__c = messageId,
                    Status__c = 'Started',
                    Auth_TokenId__c = latestToken.Id
                );
                
                insert session;

                System.debug('Session created successfully');
                System.debug('Session ID: ' + session.Session_Key__c);
                System.debug('Initial Message: ' + session.Initial_Message__c);

            } else {
                throw new ConnectedAppException('Session creation failed: ' + response.getBody());
            }
        } catch(Exception e) {
            throw new ConnectedAppException('Error starting session: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void endSession() {
        try {
            // Get the latest session and its associated token
            API_Session__c latestSession = [
                SELECT Session_Key__c, Auth_Token__c, Auth_TokenId__r.Access_Token__c 
                FROM API_Session__c 
                ORDER BY Created_Date__c DESC 
                LIMIT 1
            ];
            
            if (latestSession == null) {
                throw new ConnectedAppException('No active session found');
            }
            
            // Prepare the end session request
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint('https://api.salesforce.com/einstein/ai-agent/v1/sessions/' + latestSession.Session_Key__c);
            request.setMethod('DELETE');
            request.setHeader('Authorization', 'Bearer ' + latestSession.Auth_TokenId__r.Access_Token__c);
            //request.setHeader('Content-Type', 'application/json');
            request.setHeader('x-session-end-reason', 'UserRequest');  // Add end reason header
            
            // Send request
            system.debug('requestBody: ' + request);
            HttpResponse response = http.send(request);
            
            if (response.getStatusCode() == 200 || response.getStatusCode() == 204) {
                // Update session record to mark it as ended
                latestSession.End_Date__c = DateTime.now();
                latestSession.Status__c = 'Ended';
                update latestSession;
                
                System.debug('Session ended successfully');
                System.debug('Session ID: ' + latestSession.Session_Key__c);
                System.debug('End Date: ' + latestSession.End_Date__c);
            } else {
                throw new ConnectedAppException('Failed to end session. Status Code: ' + 
                                              response.getStatusCode() + ' Body: ' + response.getBody());
            }
        } catch(Exception e) {
            throw new ConnectedAppException('Error ending session: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static String sendMessage(String messageText) {
        try {
            String ret = null;

            // Get the latest active session and its associated token
            API_Session__c latestSession = [
                SELECT Session_Key__c, Auth_TokenId__r.Access_Token__c
                FROM API_Session__c 
                ORDER BY Created_Date__c DESC 
                LIMIT 1
            ];
            
            if (latestSession == null) {
                throw new ConnectedAppException('No active session found');
            }
            
            // Generate timestamp for sequenceId
            Long sequenceId = DateTime.now().getTime();

            // Prepare the message request
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint('https://api.salesforce.com/einstein/ai-agent/v1/sessions/' + 
                               latestSession.Session_Key__c + '/messages');
            request.setMethod('POST');
            request.setHeader('Authorization', 'Bearer ' + latestSession.Auth_TokenId__r.Access_Token__c);
            request.setHeader('Accept', 'application/json');
            request.setHeader('Content-Type', 'application/json');

            // Set timeout to 60 seconds
            request.setTimeout(60000);
            
            // Create message body
            Map<String, Object> messageBody = new Map<String, Object>{
                'message' => new Map<String, Object>{
                    'sequenceId' => sequenceId,
                    'type' => 'Text',
                    'text' => messageText
                }
            };
            
            // Set the request body
            request.setBody(JSON.serialize(messageBody));
            
            // Send request
            HttpResponse response = http.send(request);
            
            if (response.getStatusCode() == 200 || response.getStatusCode() == 201) {
                // Parse response
                Map<String, Object> responseMap = (Map<String, Object>)JSON.deserializeUntyped(response.getBody());
                
                // Get messages array
                List<Object> messages = (List<Object>)responseMap.get('messages');
                if (messages != null && !messages.isEmpty()) {
                    Map<String, Object> firstMessage = (Map<String, Object>)messages[0];
                    
                    // Extract result array
                    List<Object> results = (List<Object>)firstMessage.get('result');
                    String resultJson = '';
                    if (results != null && !results.isEmpty()) {
                        resultJson = JSON.serialize(results);
                    }
                    
                    // Create API Message record
                    API_Message__c apiMessage = new API_Message__c(
                        Session__c = latestSession.Id,
                        Message_Text__c = (String)firstMessage.get('message'),
                        Result_JSON__c = resultJson,
                        Message_Id__c = (String)firstMessage.get('id'),
                        Type__c = (String)firstMessage.get('type'),
                        Created_Date__c = DateTime.now()
                    );
                    
                    insert apiMessage;
                    
                    System.debug('Message exchange completed successfully');
                    System.debug('Message ID: ' + apiMessage.Message_Id__c);
                    System.debug('Response message: ' + apiMessage.Message_Text__c);
                    System.debug('Result JSON: ' + apiMessage.Result_JSON__c);

                    
                    ret = (String)firstMessage.get('message');
                }
                return ret;
            } else {
                throw new ConnectedAppException('Failed to send message. Status Code: ' + 
                                              response.getStatusCode() + ' Body: ' + response.getBody());
            }
        } catch(Exception e) {
            throw new ConnectedAppException('Error sending message: ' + e.getMessage());
        }
    }
    

    public class ConnectedAppException extends Exception {}
}