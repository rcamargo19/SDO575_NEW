@IsTest
private class Test1MessagesControllerTest {
    @IsTest
    static void getMessages_returnsOneEntryPerRecordSortedByName() {
        // Custom metadata records are deployed data, so assert against getAll()
        // rather than assuming specific record names exist in every org.
        List<Test1__mdt> expected = Test1__mdt.getAll().values();

        Test.startTest();
        List<Test1MessagesController.Message> actual = Test1MessagesController.getMessages();
        Test.stopTest();

        System.assertEquals(expected.size(), actual.size(), 'One message per Test1__mdt record');

        Map<String, Test1__mdt> byName = new Map<String, Test1__mdt>();
        for (Test1__mdt r : expected) {
            byName.put(r.DeveloperName, r);
        }
        for (Integer i = 0; i < actual.size(); i++) {
            Test1MessagesController.Message m = actual[i];
            System.assertEquals(byName.get(m.name).msg__c, m.msg, 'msg should map from msg__c');
            System.assertEquals(byName.get(m.name).MasterLabel, m.label, 'label should map from MasterLabel');
            if (i > 0) {
                System.assert(actual[i - 1].name <= m.name, 'Messages should be sorted by DeveloperName');
            }
        }
    }
}
