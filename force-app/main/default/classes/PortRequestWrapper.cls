public with sharing class PortRequestWrapper {
    // Wrapper classes to match JSON structure
    public class CarrierInfo {
        public Boolean business_verizon;
        public Boolean business_tracfone;
        public Boolean business_tmobile;
        public String ctn_verizon;
        public String ctn_tracfone;
        public String ctn_tmobile;
        public String accountNumber_tmobile;
        public String accountNumber_verizon;
        public String accountNumber_tracfone;
        public String passcode_tmobile;
        public String passcode_verizon;
        public String passcode_tracfone;
        public String address_tmobile;
        public String address_verizon;
        public String address_tracfone;
        public String  email_tmobile;
        public String email_verizon;
        public String email_tracfone;
        public Boolean notify_tracfone;
        public Boolean notify_tmobile;
        public Boolean notify_verizon;
        public Date desired_date_tmobile;
        public Date desired_date_verizon;
        public Date desired_date_tracfone;
    }
    
    public class CTNDetail {
        public String ctn;
        public Boolean isEligible;
        public String reason;
        public String carrier;
    }
    
    // Main response properties
    public CarrierInfo CTNList_tmobile;  // Using Object since it's null
    public CarrierInfo CTNList_verizon;
    public CarrierInfo CTNList_tracfone;
    public List<CTNDetail> CTNList;
    
    public static PortRequestWrapper parseJSON(String jsonString) {
        try {
            PortRequestWrapper response = (PortRequestWrapper)JSON.deserialize(jsonString, PortRequestWrapper.class);
            return response;
        } catch(Exception e) {
            System.debug('Error parsing JSON: ' + e.getMessage());
            throw new JSONException('Failed to parse JSON: ' + e.getMessage());
        }
    }
    
    // Helper method to get all eligible CTNs
    public List<String> getEligibleCTNs() {
        List<String> eligibleCTNs = new List<String>();
        if(CTNList != null) {
            for(CTNDetail detail : CTNList) {
                if(detail.isEligible) {
                    eligibleCTNs.add(detail.ctn);
                }
            }
        }
        return eligibleCTNs;
    }
    
    // Helper method to get CTNs by carrier
    public List<String> getCTNsByCarrier(String carrierName) {
        List<String> carrierCTNs = new List<String>();
        if(CTNList != null) {
            for(CTNDetail detail : CTNList) {
                if(detail.carrier.equalsIgnoreCase(carrierName)) {
                    carrierCTNs.add(detail.ctn);
                }
            }
        }
        return carrierCTNs;
    }
}