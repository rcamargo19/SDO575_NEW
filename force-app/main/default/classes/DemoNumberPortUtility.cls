global with sharing class DemoNumberPortUtility implements omnistudio.VlocityOpenInterface2 {
    
    // This method is required by the "omnistudio.VlocityOpenInterface2" interface.
    // It handles method invocation based on the input methodName.
    public Boolean invokeMethod(String methodName, Map<String,Object> input, Map<String,Object> outMap, Map<String,Object> options) {
        
        // Check if the invoked methodName is "getAccounts".
        if (methodName.equals('getRandomSessionKey')) {
            // If it is, call the "getAccounts" method to retrieve account records.
            getRandomSessionKey(input, outMap, options);
        }
        
        // Return true to indicate successful execution.
        return true;
    }

    public void getRandomSessionKey(Map<String,Object> input, Map<String,Object> outMap, Map<String,Object> options){
        outMap.put('externalSessionKey', String.valueOf(System.Crypto.getRandomLong()));

    }
}