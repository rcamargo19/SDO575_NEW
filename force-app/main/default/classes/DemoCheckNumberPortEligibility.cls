public with sharing class DemoCheckNumberPortEligibility {
    
    public DemoCheckNumberPortEligibility() {

    }

    @InvocableMethod(label='Check the port eligibility of the phone numbers'
    description ='Check the port eligibility of the phone numbers')
    public static List<ResponseWrapper> checkEligibility(List<InputWrapper> inputWrapperList) { 
    
        System.debug('InputWrapper List-----' + inputWrapperList);
        
        // Initialize response
        ResponseWrapper respWrapperObj = new ResponseWrapper(new List<CTNEligibilityWrapper>());
        try{
            if(inputWrapperList != null && !inputWrapperList.isEmpty()){
               
                if (inputWrapperList[0].ctnList != null && !inputWrapperList[0].ctnList.isEmpty()) {
                    List<demo_CTNEligibilityList__c> demoCTNEligibilityList = new List<demo_CTNEligibilityList__c>();
                    
                    demoCTNEligibilityList = [Select Id,CTN__c, carrier__c, eligible__c, reason__c From demo_CTNEligibilityList__c where CTN__c In: inputWrapperList[0].ctnList]; 
                    if(demoCTNEligibilityList != null && !demoCTNEligibilityList.isEmpty()){

                        Map<String, demo_CTNEligibilityList__c> phoneEligibilityMap = new Map<String, demo_CTNEligibilityList__c>();
                        for(demo_CTNEligibilityList__c item: demoCTNEligibilityList){
                            phoneEligibilityMap.put(item.CTN__c, item);
                        }

                        for(String ctn: inputWrapperList[0].ctnList){
                            if(phoneEligibilityMap.containsKey(ctn)){
                                demo_CTNEligibilityList__c item = phoneEligibilityMap.get(ctn);
                                CTNEligibilityWrapper ctnEligibilityWrapperObj = new CTNEligibilityWrapper( item.eligible__c,item.CTN__c, item.carrier__c, item.reason__c);
                                respWrapperObj.ctnEligibilityList.add(ctnEligibilityWrapperObj);
                            }else{
                                CTNEligibilityWrapper ctnEligibilityWrapperObj = new CTNEligibilityWrapper( false,ctn, '', 'Phone number not found in the eligibility list');
                                respWrapperObj.ctnEligibilityList.add(ctnEligibilityWrapperObj);
                            }
                        }    
                    }else{
                        for(String ctn: inputWrapperList[0].ctnList){
                            CTNEligibilityWrapper ctnEligibilityWrapperObj = new CTNEligibilityWrapper( false,ctn, '', 'Phone number not found in the eligibility list');
                            respWrapperObj.ctnEligibilityList.add(ctnEligibilityWrapperObj);
                        }
                    }
                }
            }else{
                respWrapperObj.ctnEligibilityList.add(null);
            }
            respWrapperObj.phoneEligibilityJSONArray = json.serialize(respWrapperObj.ctnEligibilityList);

        }catch(Exception e){
            //respwrapperObj = new ResponseWrapper( '','Error occured while processing the request');
            respwrapperObj = new ResponseWrapper( null);
        }

        List<ResponseWrapper> responseWrapperList = new List<ResponseWrapper>();
        responseWrapperList.add(respwrapperObj);
        return responseWrapperList;
    }


    public class InputWrapper {
        @InvocableVariable(label='Phone Number List' description='an array of phone numbers' required='true')
        public List<String> ctnList;

    }

    public class ResponseWrapper {
        @InvocableVariable(label='CTN Eligibility List' description='Always show the CTN Eligibility with eligible,ctn, carrier and reason details')
        public List<CTNEligibilityWrapper> ctnEligibilityList;

        @InvocableVariable(label='Phone Eligibility JSON Array' description='JSON Array of Phone numbers eligibility')
        public String phoneEligibilityJSONArray;

        public ResponseWrapper(List<CTNEligibilityWrapper> ctnEligibilityList) {
            this.ctnEligibilityList = ctnEligibilityList;
            this.phoneEligibilityJSONArray = '';
        }
    }

    public class CTNEligibilityWrapper{
        @InvocableVariable(label='Eligibility' description='Show the Eligibility')
        public Boolean eligible;
        @InvocableVariable(label='Phone Number' description='Phone Number')
        public String ctn;
        @InvocableVariable(label='Carrier Name' description='Carrier Name of Phone Number')
        public String carrier;
        @InvocableVariable(label='Reason' description='Reason of Eligibility')
        public String reason;

        public CTNEligibilityWrapper(Boolean eligible, String ctn, String carrier, String reason){
            this.eligible = eligible;
            this.ctn = ctn;
            this.carrier = carrier;
            this.reason = reason;
        }

    }
}