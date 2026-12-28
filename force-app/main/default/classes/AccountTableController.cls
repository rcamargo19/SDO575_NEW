/**
 * Apex controller for the accountTable LWC.
 *
 * Reads the page size and org domain from the Account_Table_Setting__c hierarchy
 * custom setting and serves Accounts one page at a time using keyset paging on
 * (Name, Id), which has no OFFSET cap.
 */
public with sharing class AccountTableController {
  @TestVisible
  private static final Integer DEFAULT_ROWS = 10;
  @TestVisible
  private static final Integer MAX_ROWS = 200;

  /** Component configuration read from the custom setting. */
  public class TableConfig {
    @AuraEnabled
    public String orgDomain;
    @AuraEnabled
    public Integer numberOfRows;
  }

  /** One page of Accounts plus a flag telling whether more rows exist. */
  public class AccountPage {
    @AuraEnabled
    public List<Account> rows = new List<Account>();
    @AuraEnabled
    public Boolean hasMore = false;
  }

  /**
   * Returns the effective configuration for the running user (user, profile,
   * then org default). Not cacheable so Refresh always sees current values.
   *
   * @return The org domain and a valid page size (defaults to 10).
   */
  @AuraEnabled
  public static TableConfig getConfig() {
    Account_Table_Setting__c setting = Account_Table_Setting__c.getInstance();
    TableConfig config = new TableConfig();
    config.orgDomain = setting.orgDomain__c;
    config.numberOfRows = clampPageSize(setting.numberOfRows__c);
    return config;
  }

  /**
   * Returns the next page of Accounts ordered by Name, Id.
   *
   * @param pageSize Number of rows wanted; clamped to 1..200.
   * @param lastName Name of the last row already loaded, or null for the first page.
   * @param lastId Id of the last row already loaded, or null for the first page.
   * @return The page of rows and whether more rows exist after it.
   * @throws AuraHandledException when the query fails.
   */
  @AuraEnabled
  public static AccountPage getAccounts(
    Integer pageSize,
    String lastName,
    String lastId
  ) {
    Integer limitPlusOne = clampPageSize(pageSize) + 1;
    Boolean firstPage = String.isBlank(lastId);
    String cursorName = lastName ?? '';
    Id cursorId;
    List<Account> accounts;
    try {
      cursorId = firstPage ? null : (Id) lastId;
      if (firstPage) {
        accounts = [
          SELECT Id, Name, Type, Industry, Phone, BillingCity
          FROM Account
          WITH USER_MODE
          ORDER BY Name, Id
          LIMIT :limitPlusOne
        ];
      } else {
        accounts = [
          SELECT Id, Name, Type, Industry, Phone, BillingCity
          FROM Account
          WHERE Name > :cursorName OR (Name = :cursorName AND Id > :cursorId)
          WITH USER_MODE
          ORDER BY Name, Id
          LIMIT :limitPlusOne
        ];
      }
    } catch (Exception e) {
      throw new AuraHandledException(
        'Unable to load accounts. Please try again.'
      );
    }

    AccountPage result = new AccountPage();
    result.hasMore = accounts.size() == limitPlusOne;
    if (result.hasMore) {
      accounts.remove(accounts.size() - 1);
    }
    result.rows = accounts;
    return result;
  }

  private static Integer clampPageSize(Decimal requested) {
    if (requested == null || requested < 1) {
      return DEFAULT_ROWS;
    }
    return Math.min(requested.intValue(), MAX_ROWS);
  }
}
