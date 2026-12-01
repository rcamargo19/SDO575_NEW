public class CreatePortingRequestsAction {
    
    public class InputJson {
        @InvocableVariable(required=true label='Input Json with List of CTNs' description='Input Json with List of CTNs' )
        public List<String> jsonPayloads;
    }

    public class Results {
        @InvocableVariable(label='Results from porting request operation' description='Results from porting request operation' )
        public String result;       
    }
    
    public class PortingRequest {
        public String carrier { get; set; }
        public String ctn { get; set; }
        public String demo_portingRequest_Name { get; set; }
        public String portingId { get; set; }
        public String request_date { get; set; }
        public String status { get; set; }
        public String email { get; set; }
        public String pin { get; set; }
        public String former_address { get; set; }
        public String desired_date { get; set; }
        public String former_account_name { get; set; }
    }
    
    @InvocableMethod(label='Create Porting Requests' 
                     description='Creates demo_portingRequest__c records from Input JSON')
    public static List<Results> createPortingRequests(List<InputJson> requests) {
        List<Results> results = new List<Results>();
        Results result = new Results();
        
        try {
            // List to hold all porting requests
            List<demo_portingRequest__c> allPortingRequests = new List<demo_portingRequest__c>();

            system.debug('Requests: ' + requests);
            
            // Process each InputJson request
            for(InputJson input : requests) {
                if(input.jsonPayloads == null || input.jsonPayloads.isEmpty()) {
                    continue;
                }
                
                // Process each JSON payload string
                for(String jsonPayload : input.jsonPayloads) {
                    System.debug('Processing JSON payload: ' + jsonPayload);
                    
                    // Deserialize JSON directly to PortingRequest
                    PortingRequest req;
                    try {
                        req = (PortingRequest)JSON.deserialize(
                            jsonPayload, 
                            PortingRequest.class
                        );
                    } catch(Exception e) {
                        throw new CreatePortingRequestException('Error deserializing JSON payload: ' + e.getMessage());
                    }
                    
                    // Parse the datetime string using JSON.deserializeUntyped
                    DateTime requestDate;
                    Date desiredDate;
                    try {
                        //requestDate = (DateTime)JSON.deserializeUntyped('"' + req.request_date + '"');
                        requestDate = (DateTime) JSON.deserialize('"' + req.request_date + '"', DateTime.class);
                        desiredDate = (Date) JSON.deserialize('"' + req.desired_date + '"', Date.class);

                    } catch(Exception e) {
                        System.debug('Date parsing error: ' + e.getMessage());
                        throw new CreatePortingRequestException('Invalid date format. Expected ISO 8601 format. Received: ' + req.request_date);
                    }
                    
                    demo_portingRequest__c newRequest = new demo_portingRequest__c(
                        carrier__c = req.carrier,
                        CTN__c = req.ctn,
                        Name = req.demo_portingRequest_Name,
                        PortingID__c = req.portingId,
                        request_date__c = requestDate,
                        Status__c = req.status,
                        desired_date__c	 = desiredDate,
                        email__c = req.email,
                        pin__c = req.pin,
                        old_address__c = req.former_address,
                        former_account_name__c = req.former_account_name
                    );
                    
                    allPortingRequests.add(newRequest);
                }
            }
            
            // Insert all records
            if(!allPortingRequests.isEmpty()) {
                insert allPortingRequests;
                result.result = 'Successfully created ' + allPortingRequests.size() + ' porting requests.';
            } else {
                result.result = 'No porting requests to create.';
            }
            
        } catch(Exception e) {
            String errorMsg = 'Error processing porting requests: ' + e.getMessage();
            System.debug(LoggingLevel.ERROR, errorMsg);
            throw new CreatePortingRequestException(errorMsg);
        }
        
        results.add(result);
        return results;
    }
    
    public class CreatePortingRequestException extends Exception {}
}