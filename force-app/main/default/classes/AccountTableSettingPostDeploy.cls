/**
 * Post-deploy step that populates the org-default row of the
 * Account_Table_Setting__c hierarchy custom setting.
 *
 * Custom setting values are data, not metadata, so they do not travel with a
 * deployment. A CI/CD pipeline (GitHub Actions) calls this class after the
 * metadata deploy via scripts/apex/post_deploy_account_table_setting.apex.
 *
 * Idempotent: updates the org-default row when it exists, otherwise creates it.
 * Runs with sharing; custom setting DML is not governed by record sharing.
 */
public with sharing class AccountTableSettingPostDeploy {
    /** Default org domain written by {@link #run()}. */
    public static final String DEFAULT_ORG_DOMAIN = 'rcamargo-250314-446-demo.my.salesforce.com';
    /** Default number of rows written by {@link #run()}. */
    public static final Integer DEFAULT_NUMBER_OF_ROWS = 10;

    /** Raised when the supplied values are not valid for the setting. */
    public class AccountTableSettingPostDeployException extends Exception {
    }

    /**
     * Populates the org-default row with the default domain and row count.
     *
     * @return The saved org-default setting row.
     * @example
     * AccountTableSettingPostDeploy.run();
     */
    public static Account_Table_Setting__c run() {
        return populate(DEFAULT_ORG_DOMAIN, DEFAULT_NUMBER_OF_ROWS);
    }

    /**
     * Creates or updates the org-default row with the supplied values.
     *
     * @param orgDomain Org domain shown in the Account table header. Must not be blank.
     * @param numberOfRows Rows loaded per query. Must be greater than zero.
     * @return The saved org-default setting row.
     * @throws AccountTableSettingPostDeployException when a value is invalid.
     */
    public static Account_Table_Setting__c populate(String orgDomain, Integer numberOfRows) {
        if (String.isBlank(orgDomain)) {
            throw new AccountTableSettingPostDeployException('orgDomain must not be blank.');
        }
        if (numberOfRows == null || numberOfRows < 1) {
            throw new AccountTableSettingPostDeployException('numberOfRows must be greater than zero.');
        }

        Account_Table_Setting__c setting = Account_Table_Setting__c.getOrgDefaults();
        setting.orgDomain__c = orgDomain.trim();
        setting.numberOfRows__c = numberOfRows;
        upsert setting;

        return Account_Table_Setting__c.getOrgDefaults();
    }
}
