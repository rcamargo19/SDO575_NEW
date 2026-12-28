/** Test data helper for AccountTableControllerTest. */
@IsTest
public class AccountTableTestDataFactory {
  /**
   * Inserts accounts named "Acme 000", "Acme 001", ... so name order is deterministic.
   *
   * @param count Number of accounts to create.
   * @return The inserted accounts.
   */
  public static List<Account> createAccounts(Integer count) {
    List<Account> accounts = new List<Account>();
    for (Integer i = 0; i < count; i++) {
      accounts.add(
        new Account(
          Name = 'Acme ' + String.valueOf(i).leftPad(3, '0'),
          Type = 'Customer',
          Industry = 'Technology',
          Phone = '555-0100',
          BillingCity = 'Austin'
        )
      );
    }
    insert accounts;
    return accounts;
  }

  /**
   * Upserts the org-default setting row.
   *
   * @param domain Org domain.
   * @param rows Page size.
   */
  public static void setOrgDefault(String domain, Integer rows) {
    Account_Table_Setting__c setting = Account_Table_Setting__c.getOrgDefaults();
    setting.orgDomain__c = domain;
    setting.numberOfRows__c = rows;
    upsert setting;
  }
}
