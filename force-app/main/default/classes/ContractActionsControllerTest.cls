@IsTest
private class ContractActionsControllerTest {
    private static final Integer ACTION_COUNT = 251;

    @TestSetup
    static void setupTestData() {
        Account account = TestDataFactory.createAccounts(1, true)[0];
        List<Contract> contracts = TestDataFactory.createContracts(account, 2, true);
        TestDataFactory.createContractActions(contracts[0], ACTION_COUNT, true);
        TestDataFactory.createContractActions(contracts[1], 3, true);
    }

    private static Id contractIdWithActionCount(Integer expectedCount) {
        for (AggregateResult row : [SELECT Contract__c contractId, COUNT(Id) total FROM Contract_Action__c GROUP BY Contract__c]) {
            if ((Integer) row.get('total') == expectedCount) {
                return (Id) row.get('contractId');
            }
        }
        return null;
    }

    @IsTest
    static void shouldReturnOnlyThatContractsActions_WhenContractIdGiven() {
        Id contractId = contractIdWithActionCount(3);

        Test.startTest();
        List<Contract_Action__c> actions = ContractActionsController.getActions(contractId);
        Test.stopTest();

        Assert.areEqual(3, actions.size(), 'Only the 3 actions of this contract should be returned');
        for (Contract_Action__c action : actions) {
            Assert.areEqual(contractId, action.Contract__c, 'Every action should belong to the requested contract');
        }
    }

    @IsTest
    static void shouldCapAtTwoHundred_WhenContractHasMoreActions() {
        Id contractId = contractIdWithActionCount(ACTION_COUNT);

        Test.startTest();
        List<Contract_Action__c> actions = ContractActionsController.getActions(contractId);
        Test.stopTest();

        Assert.areEqual(200, actions.size(), 'Results should be capped at 200');
    }

    @IsTest
    static void shouldSortByDueDateAscending_WhenActionsReturned() {
        Id contractId = contractIdWithActionCount(3);

        Test.startTest();
        List<Contract_Action__c> actions = ContractActionsController.getActions(contractId);
        Test.stopTest();

        Assert.areEqual(Date.today(), actions[0].Due_Date__c, 'Earliest due date should be first');
        Assert.areEqual(Date.today().addDays(2), actions[2].Due_Date__c, 'Latest due date should be last');
    }

    @IsTest
    static void shouldReturnEmptyList_WhenContractIdIsNull() {
        Test.startTest();
        List<Contract_Action__c> actions = ContractActionsController.getActions(null);
        Test.stopTest();

        Assert.isTrue(actions.isEmpty(), 'A null contract Id should return an empty list');
    }

    @IsTest
    static void shouldReturnEmptyList_WhenContractHasNoActions() {
        Account account = [SELECT Id FROM Account LIMIT 1];
        Contract empty = TestDataFactory.createContracts(account, 1, true)[0];

        Test.startTest();
        List<Contract_Action__c> actions = ContractActionsController.getActions(empty.Id);
        Test.stopTest();

        Assert.isTrue(actions.isEmpty(), 'A contract without actions should return an empty list');
    }
}
