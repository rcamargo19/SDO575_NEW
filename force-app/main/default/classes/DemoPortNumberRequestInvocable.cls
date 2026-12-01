public with sharing class DemoPortNumberRequestInvocable {


    @InvocableMethod(label='Submit the number port request for eligible numbers'
    description ='Submit the number port request for eligible numbers')
    public static List<ResponseWrapper> checkEligibility(List<InputWrapper> inputWrapperList) { 
    
        System.debug('InputWrapper List-----' + inputWrapperList);

        System.debug('InputWrapper List-----' + inputWrapperList[0].ctnListJSON);
        List<ResponseWrapper> responseWrapperList = new List<ResponseWrapper>();
        ResponseWrapper respWrapperObj;
        try{
            if(inputWrapperList[0].ctnListJSON != null){
                List<CTNNumberPortWrapper> ctnNumberPortWrapperList = (List<CTNNumberPortWrapper>) JSON.deserialize(inputWrapperList[0].ctnListJSON, List<CTNNumberPortWrapper>.class);
                System.debug('CTNNumberPortWrapper List-----' + ctnNumberPortWrapperList);

                List<String> ctnList = new List<String>();
                List<demo_portingRequest__c> portRequestList = new List<demo_portingRequest__c>();
                if(ctnNumberPortWrapperList != null && !ctnNumberPortWrapperList.isEmpty()){
                    for(CTNNumberPortWrapper ctnNumberPortWrapperObj : ctnNumberPortWrapperList){
                        demo_portingRequest__c portRequest = new demo_portingRequest__c();
                        portRequest.carrier__c = ctnNumberPortWrapperObj.carrier;
                        portRequest.CTN__c = ctnNumberPortWrapperObj.ctn;
                        portRequest.reason__c = ctnNumberPortWrapperObj.reason;
                        portRequest.request_date__c = System.now();
                        portRequest.Status__c = 'Submitted';
                        portRequestList.add(portRequest);
                        ctnList.add(ctnNumberPortWrapperObj.ctn);
                    }
                
                    insert portRequestList;
                    respWrapperObj = new ResponseWrapper('Number port request has been submitted successfully for '+ ctnList.toString());
                }
            }else{
                respWrapperObj = new ResponseWrapper('No CTN Numbers passed to process');
            }
        }catch(Exception e){
            respWrapperObj = new ResponseWrapper('There was an error while processing the request. ');
        }

        responseWrapperList.add(respWrapperObj);
        return responseWrapperList;
    }


    public class InputWrapper {
        @InvocableVariable(label='Port Request JSON String' description='Get the JSON from the conversation context and set the value' required='true')
        public String ctnListJSON;

    }

    public class ResponseWrapper {

        @InvocableVariable(label='Message' description='Show the Message')
        public String message;

        public ResponseWrapper(String message) {
            this.message = message;
        }
    }

    public class CTNNumberPortWrapper{
        public Boolean isEligible;
        public String ctn;
        public String carrier;
        public String reason;

        public CTNNumberPortWrapper(Boolean eligible, String ctn, String carrier, String reason){
            this.isEligible = eligible;
            this.ctn = ctn;
            this.carrier = carrier;
            this.reason = reason;
        }

    }
}