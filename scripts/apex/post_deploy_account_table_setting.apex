// Post-deploy entry point (GitHub Actions). Logic and unit tests live in
// AccountTableSettingPostDeploy / AccountTableSettingPostDeployTest.
// Deploy the classes first, then run:
//   sf apex run --file scripts/apex/post_deploy_account_table_setting.apex --target-org <alias>
AccountTableSettingPostDeploy.run();
