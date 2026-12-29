public with sharing class Test1MessagesController {
    public class Message {
        @AuraEnabled
        public String name;
        @AuraEnabled
        public String label;
        @AuraEnabled
        public String msg;
    }

    @AuraEnabled(cacheable=true)
    public static List<Message> getMessages() {
        List<Test1__mdt> records = Test1__mdt.getAll().values();
        records.sort(new DeveloperNameComparator());

        List<Message> messages = new List<Message>();
        for (Test1__mdt record : records) {
            Message m = new Message();
            m.name = record.DeveloperName;
            m.label = record.MasterLabel;
            m.msg = record.msg__c;
            messages.add(m);
        }
        return messages;
    }

    private class DeveloperNameComparator implements System.Comparator<Test1__mdt> {
        public Integer compare(Test1__mdt a, Test1__mdt b) {
            return a.DeveloperName.compareTo(b.DeveloperName);
        }
    }
}
