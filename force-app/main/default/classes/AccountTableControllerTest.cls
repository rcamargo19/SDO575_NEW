@IsTest
private class AccountTableControllerTest {
  @TestSetup
  static void setup() {
    AccountTableTestDataFactory.createAccounts(251);
  }

  @IsTest
  static void shouldReturnSettingValues_WhenSettingExists() {
    AccountTableTestDataFactory.setOrgDefault('example.my.salesforce.com', 25);

    Test.startTest();
    AccountTableController.TableConfig config = AccountTableController.getConfig();
    Test.stopTest();

    Assert.areEqual(
      'example.my.salesforce.com',
      config.orgDomain,
      'Domain should come from the setting'
    );
    Assert.areEqual(
      25,
      config.numberOfRows,
      'Rows should come from the setting'
    );
  }

  @IsTest
  static void shouldReturnDefaultRows_WhenSettingMissing() {
    Test.startTest();
    AccountTableController.TableConfig config = AccountTableController.getConfig();
    Test.stopTest();

    Assert.isNull(config.orgDomain, 'No domain without a setting row');
    Assert.areEqual(
      AccountTableController.DEFAULT_ROWS,
      config.numberOfRows,
      'Should fall back to default rows'
    );
  }

  @IsTest
  static void shouldClampRows_WhenSettingExceedsMax() {
    AccountTableTestDataFactory.setOrgDefault(
      'example.my.salesforce.com',
      5000
    );

    Test.startTest();
    AccountTableController.TableConfig config = AccountTableController.getConfig();
    Test.stopTest();

    Assert.areEqual(
      AccountTableController.MAX_ROWS,
      config.numberOfRows,
      'Rows should be capped'
    );
  }

  @IsTest
  static void shouldReturnFirstPage_WhenNoCursor() {
    Test.startTest();
    AccountTableController.AccountPage page = AccountTableController.getAccounts(
      10,
      null,
      null
    );
    Test.stopTest();

    Assert.areEqual(10, page.rows.size(), 'First page should have 10 rows');
    Assert.isTrue(page.hasMore, 'More rows exist');
    Assert.areEqual('Acme 000', page.rows[0].Name, 'First row by name');
    Assert.areEqual('Acme 009', page.rows[9].Name, 'Last row by name');
  }

  @IsTest
  static void shouldReturnNextPage_WhenCursorGiven() {
    AccountTableController.AccountPage first = AccountTableController.getAccounts(
      10,
      null,
      null
    );
    Account last = first.rows[9];

    Test.startTest();
    AccountTableController.AccountPage second = AccountTableController.getAccounts(
      10,
      last.Name,
      last.Id
    );
    Test.stopTest();

    Assert.areEqual(10, second.rows.size(), 'Second page should have 10 rows');
    Assert.areEqual(
      'Acme 010',
      second.rows[0].Name,
      'Second page starts after the cursor'
    );
  }

  @IsTest
  static void shouldReportNoMore_WhenLastPageReached() {
    Test.startTest();
    AccountTableController.AccountPage page = AccountTableController.getAccounts(
      200,
      null,
      null
    );
    Account last = page.rows[199];
    AccountTableController.AccountPage tail = AccountTableController.getAccounts(
      200,
      last.Name,
      last.Id
    );
    Test.stopTest();

    Assert.areEqual(51, tail.rows.size(), '251 total minus 200 loaded');
    Assert.isFalse(tail.hasMore, 'No rows remain');
  }

  @IsTest
  static void shouldUseDefaultPageSize_WhenPageSizeNull() {
    Test.startTest();
    AccountTableController.AccountPage page = AccountTableController.getAccounts(
      null,
      null,
      null
    );
    Test.stopTest();

    Assert.areEqual(
      AccountTableController.DEFAULT_ROWS,
      page.rows.size(),
      'Default page size applies'
    );
  }

  @IsTest
  static void shouldThrowAuraException_WhenCursorIdInvalid() {
    Test.startTest();
    try {
      AccountTableController.getAccounts(10, 'Acme 000', 'not-an-id');
      Assert.fail('Expected AuraHandledException');
    } catch (AuraHandledException e) {
      Assert.isNotNull(e.getMessage(), 'Message should be present');
    }
    Test.stopTest();
  }
}
