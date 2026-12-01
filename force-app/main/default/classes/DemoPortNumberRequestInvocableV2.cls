public with sharing class DemoPortNumberRequestInvocableV2 {

    @InvocableMethod(label='Submit the number port request for eligible numbers'
    description ='Submit the number port request for eligible numbers')
    public static List<ResponseWrapper> checkEligibility(List<InputWrapper> inputWrapperList) { 
    
        System.debug('InputWrapper List-----' + inputWrapperList);

        System.debug('InputWrapper List-----' + inputWrapperList[0].portRequestJSON);
        List<ResponseWrapper> responseWrapperList = new List<ResponseWrapper>();
        ResponseWrapper respWrapperObj;
        try{
            if(String.isNotBlank(inputWrapperList[0].portRequestJSON)){
                //List<CTNNumberPortWrapper> ctnNumberPortWrapperList = (List<CTNNumberPortWrapper>) JSON.deserialize(inputWrapperList[0].ctnListJSON, List<CTNNumberPortWrapper>.class);
                //System.debug('CTNNumberPortWrapper List-----' + ctnNumberPortWrapperList);
                PortRequestWrapper  portRequestWrapperObj = PortRequestWrapper.parseJSON(inputWrapperList[0].portRequestJSON);

                List<String> ctnList = new List<String>();
                List<demo_portingRequest__c> portRequestList = new List<demo_portingRequest__c>();

                if(portRequestWrapperObj.CTNList_tmobile != null) {
                    System.debug('Tmobile Business: ' + portRequestWrapperObj.CTNList_tmobile.business_tmobile);
                    System.debug('Tmobile CTN: ' + portRequestWrapperObj.CTNList_tmobile.ctn_tmobile);

                    demo_portingRequest__c portRequest = new demo_portingRequest__c();
                    portRequest.carrier__c = 'TMobile';
                    portRequest.CTN__c = portRequestWrapperObj.CTNList_tmobile.ctn_tmobile;
                    portRequest.Is_Business__c = (portRequestWrapperObj.CTNList_tmobile.business_tmobile != null) ? portRequestWrapperObj.CTNList_tmobile.business_tmobile : false;
                    portRequest.Account_Number__c = portRequestWrapperObj.CTNList_tmobile.accountNumber_tmobile;
                    portRequest.pin__c = portRequestWrapperObj.CTNList_tmobile.passcode_tmobile;
                    portRequest.old_address__c = portRequestWrapperObj.CTNList_tmobile.address_tmobile;
                    portRequest.email__c = portRequestWrapperObj.CTNList_tmobile.email_tmobile;
                    portRequest.Is_Notify_Porting_Status__c = (portRequestWrapperObj.CTNList_tmobile.notify_tmobile != null) ?portRequestWrapperObj.CTNList_tmobile.notify_tmobile:false;
                    portRequest.desired_date__c = (portRequestWrapperObj.CTNList_tmobile.desired_date_tmobile != null) ? portRequestWrapperObj.CTNList_tmobile.desired_date_tmobile : null;
                    //portRequest.reason__c = ctnNumberPortWrapperObj.reason;
                    portRequest.request_date__c = System.now();
                    portRequest.Status__c = 'Submitted';
                    portRequestList.add(portRequest);
                    ctnList.add(portRequestWrapperObj.CTNList_tmobile.ctn_tmobile);
                }
                if(portRequestWrapperObj.CTNList_verizon != null) {
                    System.debug('Verizon Business: ' + portRequestWrapperObj.CTNList_verizon.business_verizon);
                    System.debug('Verizon CTN: ' + portRequestWrapperObj.CTNList_verizon.ctn_verizon);

                    demo_portingRequest__c portRequest = new demo_portingRequest__c();
                    portRequest.carrier__c = 'Verizon';
                    portRequest.CTN__c = portRequestWrapperObj.CTNList_verizon.ctn_verizon;
                    portRequest.Is_Business__c = (portRequestWrapperObj.CTNList_verizon.business_verizon != null) ? portRequestWrapperObj.CTNList_verizon.business_verizon : false;
                    portRequest.Account_Number__c = portRequestWrapperObj.CTNList_verizon.accountNumber_verizon;
                    portRequest.pin__c = portRequestWrapperObj.CTNList_verizon.passcode_verizon;
                    portRequest.old_address__c = portRequestWrapperObj.CTNList_verizon.address_verizon;
                    portRequest.email__c = portRequestWrapperObj.CTNList_verizon.email_verizon;
                    portRequest.Is_Notify_Porting_Status__c = (portRequestWrapperObj.CTNList_verizon.notify_verizon != null) ? portRequestWrapperObj.CTNList_verizon.notify_verizon :false;
                    portRequest.desired_date__c = (portRequestWrapperObj.CTNList_verizon.desired_date_verizon != null) ? portRequestWrapperObj.CTNList_verizon.desired_date_verizon: null;
                    //portRequest.reason__c = ctnNumberPortWrapperObj.reason;
                    portRequest.request_date__c =  System.now();
                    portRequest.Status__c = 'Submitted';
                    portRequestList.add(portRequest);
                    ctnList.add(portRequestWrapperObj.CTNList_verizon.ctn_verizon);
                }
                
                // Access Tracfone information
                if(portRequestWrapperObj.CTNList_tracfone != null) {
                    System.debug('Tracfone Business: ' + portRequestWrapperObj.CTNList_tracfone.business_tracfone);
                    System.debug('Tracfone CTN: ' + portRequestWrapperObj.CTNList_tracfone.ctn_tracfone);

                    demo_portingRequest__c portRequest = new demo_portingRequest__c();
                    portRequest.carrier__c = 'Tracfone';
                    portRequest.CTN__c = portRequestWrapperObj.CTNList_tracfone.ctn_tracfone;
                    portRequest.Is_Business__c = (portRequestWrapperObj.CTNList_tracfone.business_tracfone != null) ?portRequestWrapperObj.CTNList_tracfone.business_tracfone : false;
                    portRequest.Account_Number__c = portRequestWrapperObj.CTNList_tracfone.accountNumber_tracfone;
                    portRequest.pin__c = portRequestWrapperObj.CTNList_tracfone.passcode_tracfone;
                    portRequest.old_address__c = portRequestWrapperObj.CTNList_tracfone.address_tracfone;
                    portRequest.email__c = portRequestWrapperObj.CTNList_tracfone.email_tracfone;
                    portRequest.Is_Notify_Porting_Status__c = (portRequestWrapperObj.CTNList_tracfone.notify_tracfone != null) ? portRequestWrapperObj.CTNList_tracfone.notify_tracfone :false;
                    portRequest.desired_date__c = (portRequestWrapperObj.CTNList_tracfone.desired_date_tracfone != null) ?portRequestWrapperObj.CTNList_tracfone.desired_date_tracfone : null;
                    //portRequest.reason__c = ctnNumberPortWrapperObj.reason;
                    portRequest.request_date__c = System.now();
                    portRequest.Status__c = 'Pending';
                    portRequestList.add(portRequest);
                    ctnList.add(portRequestWrapperObj.CTNList_tracfone.ctn_tracfone);
                }
                if(!portRequestList.isEmpty()){
                    System.debug('Port Request List: ' + portRequestList);
                    insert portRequestList;
                    respWrapperObj = new ResponseWrapper('Number port request has been submitted successfully for '+ ctnList.toString());
                }else{
                    respWrapperObj = new ResponseWrapper('CTN Numbers not found');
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
        public String portRequestJSON;

    }

    public class ResponseWrapper {

        @InvocableVariable(label='Message' description='Show the Message')
        public String message;

        public ResponseWrapper(String message) {
            this.message = message;
        }
    }
}