global without sharing class CTNEligibilityFilter implements omnistudio.VlocityOpenInterface2 {
   
    public class CTNWrapper {
        public List<CTNRecord> CTNEligibilityList { get; set; }
    }
    
    public class CTNWrapperOUT {
        public List<CTNRecord> CTNEligibilityListOUT { get; set; }
    }

    public class CTNRecord {
        public SObjectInfo sObjectInfo { get; set; }
        public String id { get; set; }
        public DataWrapper data { get; set; }
    }
    
    public class SObjectInfo {
        public String apiName { get; set; }
        public String label { get; set; }
    }
    
    public class DataWrapper {
        @AuraEnabled
        public String ctn { get; set; }        // Maps to CTN__c
        @AuraEnabled
        public String createdById { get; set; }
        @AuraEnabled
        public String createdDate { get; set; }
        @AuraEnabled
        public String currencyIsoCode { get; set; }
        @AuraEnabled
        public String recordId { get; set; }   // Maps to Id
        @AuraEnabled
        public Boolean isDeleted { get; set; }
        @AuraEnabled
        public Boolean isLocked { get; set; }
        @AuraEnabled
        public String lastModifiedById { get; set; }
        @AuraEnabled
        public String lastModifiedDate { get; set; }
        @AuraEnabled
        public String lastReferencedDate { get; set; }
        @AuraEnabled
        public String lastViewedDate { get; set; }
        @AuraEnabled
        public Boolean mayEdit { get; set; }
        @AuraEnabled
        public String name { get; set; }
        @AuraEnabled
        public String ownerId { get; set; }
        @AuraEnabled
        public String systemModstamp { get; set; }
        @AuraEnabled
        public String carrier { get; set; }    // Maps to carrier__c
        @AuraEnabled
        public Boolean isEligible { get; set; }  // Maps to eligible__c
        @AuraEnabled
        public String reason { get; set; }     // Maps to reason__c
    }

    @TestVisible private static final String METHOD_FILTER_ELIGIBLE = 'filterEligibleRecords';
    @TestVisible private static final String JSON_PAYLOAD = 'JsonPayload';
    @TestVisible private static final String ELIGIBLE_FLAG = 'eligibilityFlag';
    @TestVisible private static final String OUTPUT_JSON_PAYLOAD = 'OutJsonPayload';

/*    
    public String call(String action, Map<String, Object> args) {
        

        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');

        system.debug('input---' + input);
        system.debug('output---' + output);
        system.debug('options---' + options);

        return filterEligibleRecords(input, output, options);

        //return null;
    }
*/  

    global Boolean invokeMethod(String methodName, Map<String, Object> inputMap, Map<String, Object> outMap, Map<String, Object> options) {
        system.debug('Inside invokeMethod: ' + methodName);
        
        try {
            if (METHOD_FILTER_ELIGIBLE.endsWithIgnoreCase(methodName)) {
                filterEligibleRecords(inputMap, outMap, options);
            } else {
                outMap.put('exception', 'Method not implemented');
                return false;
            }
        } catch (Exception thrownException) {
            return false;
        }

        system.debug('inputmap ---- ' + inputMap);
        system.debug('outMap ---- ' + outMap);
        system.debug('options ---- ' + options);
        return true;
    }
    
    public static Void filterEligibleRecords(Map<String, Object> inputMap, Map<String, Object> outMap, Map<String, Object> options) {
        try {
            // Deserialize the input JSON
            String jsonPayload = (String)inputMap.get(JSON_PAYLOAD);

            // First, try to parse the JSON to see its exact structure
            Map<String, Object> rawData = (Map<String, Object>)JSON.deserializeUntyped(jsonPayload);
            System.debug('Raw Deserialized Data: ' + rawData);

             // Preprocess JSON to remove __c
            jsonPayload = preprocessJson(jsonPayload);
            
            CTNWrapper wrapper = (CTNWrapper)JSON.deserialize(jsonPayload, CTNWrapper.class);
            
            system.debug('jsonPayload---' + jsonPayload);
            system.debug('wrapper.CTNEligibilityList: ' + wrapper.CTNEligibilityList);

            // eligibility flag
            Boolean eligibilityFlag = Boolean.valueOf(inputMap.get('eligibilityFlag'));

            system.debug('eligibilityFlag: ' + eligibilityFlag);

            // Create new list to store filtered records
            List<CTNRecord> filteredRecords = new List<CTNRecord>();
            
            // Filter records based on eligibility flag
            for(CTNRecord record : wrapper.CTNEligibilityList) {
                // Debug the current record's eligibility and flag for troubleshooting
                System.debug(LoggingLevel.DEBUG, 'Processing record - Eligible: ' + record.data.isEligible + ' | Flag: ' + eligibilityFlag);
                
                if(record.data.isEligible == eligibilityFlag) {
                    filteredRecords.add(record);
                    System.debug(LoggingLevel.DEBUG, 'Added matching record: ' + record);
                }
            }

            
            // Create new wrapper with filtered records
            CTNWrapperOUT resultWrapper = new CTNWrapperOUT();
            resultWrapper.CTNEligibilityListOUT = filteredRecords;
            
            // Serialize and return the filtered result
            outMap.put(OUTPUT_JSON_PAYLOAD, JSON.serialize(resultWrapper));
            system.debug('outMap---' + outMap);
            system.debug('resultWrapper.CTNEligibilityList---' + resultWrapper.CTNEligibilityListOUT);

            //return true;
            
        } catch(Exception e) {
            throw new CTNFilterException('Error processing JSON: ' + e.getMessage());
        }
    }
    
    private static String preprocessJson(String jsonInput) {
        // Remove __c from field names
        jsonInput = jsonInput.replace('CTN__c', 'ctn');
        jsonInput = jsonInput.replace('carrier__c', 'carrier');
        jsonInput = jsonInput.replace('eligible__c', 'isEligible');
        jsonInput = jsonInput.replace('reason__c', 'reason');
        
        System.debug('Preprocessed JSON: ' + jsonInput);
        return jsonInput;
    }

    // Custom exception class
    public class CTNFilterException extends Exception {}
}