@IsTest
private class AccountTableSettingPostDeployTest {
    private static final String TEST_DOMAIN = 'example-demo.my.salesforce.com';
    private static final Integer TEST_ROWS = 25;

    @IsTest
    static void shouldCreateOrgDefaultRow_WhenNoneExists() {
        // Given
        Assert.isNull(Account_Table_Setting__c.getOrgDefaults().Id, 'No org default row should exist yet');

        // When
        Test.startTest();
        Account_Table_Setting__c saved = AccountTableSettingPostDeploy.populate(TEST_DOMAIN, TEST_ROWS);
        Test.stopTest();

        // Then
        Assert.isNotNull(saved.Id, 'Org default row should be created');
        Assert.areEqual(TEST_DOMAIN, saved.orgDomain__c, 'Domain should be saved');
        Assert.areEqual(TEST_ROWS, saved.numberOfRows__c, 'Row count should be saved');
    }

    @IsTest
    static void shouldUpdateExistingRow_WhenRunTwice() {
        // Given
        Account_Table_Setting__c first = AccountTableSettingPostDeploy.populate('old.my.salesforce.com', 5);

        // When
        Test.startTest();
        Account_Table_Setting__c second = AccountTableSettingPostDeploy.populate(TEST_DOMAIN, TEST_ROWS);
        Test.stopTest();

        // Then
        Assert.areEqual(first.Id, second.Id, 'The same org default row should be updated');
        Assert.areEqual(1, [SELECT COUNT() FROM Account_Table_Setting__c], 'Only one row should exist');
        Assert.areEqual(TEST_DOMAIN, second.orgDomain__c, 'Domain should be updated');
        Assert.areEqual(TEST_ROWS, second.numberOfRows__c, 'Row count should be updated');
    }

    @IsTest
    static void shouldTrimDomain_WhenValueHasWhitespace() {
        // When
        Test.startTest();
        Account_Table_Setting__c saved = AccountTableSettingPostDeploy.populate('  ' + TEST_DOMAIN + ' ', TEST_ROWS);
        Test.stopTest();

        // Then
        Assert.areEqual(TEST_DOMAIN, saved.orgDomain__c, 'Domain should be trimmed');
    }

    @IsTest
    static void shouldWriteDefaults_WhenRunCalled() {
        // When
        Test.startTest();
        Account_Table_Setting__c saved = AccountTableSettingPostDeploy.run();
        Test.stopTest();

        // Then
        Assert.areEqual(AccountTableSettingPostDeploy.DEFAULT_ORG_DOMAIN, saved.orgDomain__c, 'Default domain expected');
        Assert.areEqual(AccountTableSettingPostDeploy.DEFAULT_NUMBER_OF_ROWS, saved.numberOfRows__c, 'Default row count expected');
    }

    @IsTest
    static void shouldThrow_WhenDomainIsNull() {
        assertRejected(null, TEST_ROWS, 'orgDomain');
    }

    @IsTest
    static void shouldThrow_WhenDomainIsBlank() {
        assertRejected('   ', TEST_ROWS, 'orgDomain');
    }

    @IsTest
    static void shouldThrow_WhenRowsIsNull() {
        assertRejected(TEST_DOMAIN, null, 'numberOfRows');
    }

    @IsTest
    static void shouldThrow_WhenRowsIsZero() {
        assertRejected(TEST_DOMAIN, 0, 'numberOfRows');
    }

    @IsTest
    static void shouldNotWriteRow_WhenInputInvalid() {
        // When
        assertRejected('', TEST_ROWS, 'orgDomain');

        // Then
        Assert.isNull(Account_Table_Setting__c.getOrgDefaults().Id, 'No row should be written on invalid input');
    }

    private static void assertRejected(String domain, Integer rows, String expectedFragment) {
        Test.startTest();
        try {
            AccountTableSettingPostDeploy.populate(domain, rows);
            Assert.fail('Expected AccountTableSettingPostDeployException');
        } catch (AccountTableSettingPostDeploy.AccountTableSettingPostDeployException e) {
            Assert.isTrue(e.getMessage().contains(expectedFragment), 'Message should name ' + expectedFragment);
        }
        Test.stopTest();
    }
}
