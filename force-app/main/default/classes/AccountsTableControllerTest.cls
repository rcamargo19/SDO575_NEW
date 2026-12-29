@IsTest
private class AccountsTableControllerTest {
    @TestSetup
    static void setup() {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < 12; i++) {
            accounts.add(
                new Account(
                    Name = 'AccTbl ' + String.valueOf(100 + i),
                    IsActive = Math.mod(i, 2) == 0,
                    BillingStreet = '1 Main St',
                    BillingCity = 'Austin',
                    BillingState = 'TX',
                    BillingPostalCode = '78701',
                    BillingCountry = 'USA'
                )
            );
        }
        insert accounts;
    }

    @IsTest
    static void getAccounts_returnsAtMostTenSortedByName() {
        Test.startTest();
        List<AccountsTableController.AccountRow> rows = AccountsTableController.getAccounts();
        Test.stopTest();

        System.assertEquals(10, rows.size(), 'Should be capped at 10 rows');
        System.assertEquals('AccTbl 100', rows[0].name, 'Sorted by name ascending');
        System.assertEquals(true, rows[0].isActive, 'IsActive should be mapped');
        System.assertEquals(false, rows[1].isActive, 'IsActive should be mapped');
        System.assertEquals('1 Main St, Austin, TX, 78701, USA', rows[0].billingAddress, 'Address should be flattened');
    }

    @IsTest
    static void formatAddress_skipsBlankParts() {
        Account acc = new Account(Name = 'x', BillingCity = 'Austin', BillingCountry = 'USA');
        System.assertEquals('Austin, USA', AccountsTableController.formatAddress(acc), 'Blank parts are skipped');
        System.assertEquals('', AccountsTableController.formatAddress(new Account(Name = 'y')), 'No address gives empty string');
    }
}
