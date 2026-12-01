global with sharing class DemoAgentResponseParser implements omnistudio.VlocityOpenInterface2 {
    
    // This method is required by the "omnistudio.VlocityOpenInterface2" interface.
    // It handles method invocation based on the input methodName.
    public Boolean invokeMethod(String methodName, Map<String,Object> input, Map<String,Object> outMap, Map<String,Object> options) {
        
        // Check if the invoked methodName is "getAccounts".
        if (methodName.equals('getAgentResponseInJson')) {
            // eligibility results parser
            getAgentResponseInJson(input, outMap, options);
        } else if (methodName.equals('getAgentResponsePortingStatus')) {
            // porting request status parser
            getAgentResponsePortingStatus(input, outMap, options);
        }
        
        // Return true to indicate successful execution.
        return true;
    }

    public void getAgentResponseInJson(Map<String,Object> input, Map<String,Object> outMap, Map<String,Object> options){
        outMap.put('agentResponseJSON', demo_ParseAgentResponse.parseAgentResponse(input.get('agentResponse').toString()));
    }

    public void getAgentResponsePortingStatus(Map<String,Object> input, Map<String,Object> outMap, Map<String,Object> options){
        outMap.put('agentResponseJSON', demo_ParseAgentResponsePortingStatus.parseAgentResponsePortingStatus(input.get('agentResponse').toString()));
    }
}