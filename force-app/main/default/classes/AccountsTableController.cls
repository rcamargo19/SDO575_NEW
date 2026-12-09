public with sharing class AccountsTableController {
    private static final Integer ROW_LIMIT = 10;

    public class AccountRow {
        @AuraEnabled
        public Id id;
        @AuraEnabled
        public String name;
        @AuraEnabled
        public Boolean isActive;
        @AuraEnabled
        public String billingAddress;
        @AuraEnabled
        public String newField1;
    }

    @AuraEnabled(cacheable=true)
    public static List<AccountRow> getAccounts() {
        List<Account> accounts = [
            SELECT Id, Name, IsActive, BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry, New_Field_1__c
            FROM Account
            WITH USER_MODE
            ORDER BY Name
            LIMIT :ROW_LIMIT
        ];

        List<AccountRow> rows = new List<AccountRow>();
        for (Account acc : accounts) {
            AccountRow row = new AccountRow();
            row.id = acc.Id;
            row.name = acc.Name;
            row.isActive = acc.IsActive;
            row.billingAddress = formatAddress(acc);
            row.newField1 = acc.New_Field_1__c == null ? null : String.valueOf(acc.New_Field_1__c);
            rows.add(row);
        }
        return rows;
    }

    @TestVisible
    private static String formatAddress(Account acc) {
        List<String> parts = new List<String>();
        for (String part : new List<String>{
            acc.BillingStreet,
            acc.BillingCity,
            acc.BillingState,
            acc.BillingPostalCode,
            acc.BillingCountry
        }) {
            if (String.isNotBlank(part)) {
                parts.add(part.replaceAll('\\s+', ' ').trim());
            }
        }
        return String.join(parts, ', ');
    }
}
