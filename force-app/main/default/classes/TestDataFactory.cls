/**
 * Creates test records for Apex tests.
 */
@IsTest
public with sharing class TestDataFactory {
    /**
     * @param count Number of accounts to create
     * @param doInsert Whether to insert the records
     * @return The accounts
     */
    public static List<Account> createAccounts(Integer count, Boolean doInsert) {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < count; i++) {
            accounts.add(new Account(Name = 'Test Account ' + i));
        }
        if (doInsert) {
            insert accounts;
        }
        return accounts;
    }

    /**
     * @param account Parent account
     * @param count Number of contracts to create
     * @param doInsert Whether to insert the records
     * @return The draft contracts
     */
    public static List<Contract> createContracts(Account account, Integer count, Boolean doInsert) {
        List<Contract> contracts = new List<Contract>();
        for (Integer i = 0; i < count; i++) {
            contracts.add(new Contract(AccountId = account.Id, Status = 'Draft', StartDate = Date.today(), ContractTerm = 12));
        }
        if (doInsert) {
            insert contracts;
        }
        return contracts;
    }

    /**
     * @param contract Parent contract
     * @param count Number of actions to create
     * @param doInsert Whether to insert the records
     * @return The contract actions, due dates ascending from today
     */
    public static List<Contract_Action__c> createContractActions(Contract contract, Integer count, Boolean doInsert) {
        List<Contract_Action__c> actions = new List<Contract_Action__c>();
        for (Integer i = 0; i < count; i++) {
            actions.add(new Contract_Action__c(
                Contract__c = contract.Id,
                Action_Description__c = 'Action ' + i,
                Due_Date__c = Date.today().addDays(i)
            ));
        }
        if (doInsert) {
            insert actions;
        }
        return actions;
    }
}
