/**
 * Apex support for the contractActions LWC. Reads are served here; create,
 * update and delete are handled in the LWC through Lightning Data Service.
 */
public with sharing class ContractActionsController {
    private static final Integer MAX_ACTIONS = 200;

    /**
     * Returns the actions that belong to a contract, soonest due date first.
     *
     * @param contractId Id of the Contract record the component is placed on
     * @return Contract actions for that contract, or an empty list when the Id is null
     * @throws AuraHandledException when the query fails (for example, no access)
     */
    @AuraEnabled(cacheable=true)
    public static List<Contract_Action__c> getActions(Id contractId) {
        if (contractId == null) {
            return new List<Contract_Action__c>();
        }
        try {
            return [
                SELECT Id, Name, Action_Description__c, Due_Date__c, Contract__c
                FROM Contract_Action__c
                WHERE Contract__c = :contractId
                WITH USER_MODE
                ORDER BY Due_Date__c ASC NULLS LAST, CreatedDate DESC
                LIMIT :MAX_ACTIONS
            ];
        } catch (QueryException e) {
            throw new AuraHandledException('Unable to load contract actions. Check your access and try again.');
        }
    }
}
