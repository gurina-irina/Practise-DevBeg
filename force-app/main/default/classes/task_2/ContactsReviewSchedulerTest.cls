@IsTest
private with sharing class ContactsReviewSchedulerTest {
    
    public static String CRON_EXP = '0 0 10 * * ?';
    @IsTest
    static void testScheduledJob() {
        List<Contact> contacts = new List<Contact>();

        List<User> users = [SELECT Id, Email FROM User WHERE IsActive = true LIMIT 3];
  
        for (Integer i = 0; i<2; i++) {
            Contact contact = new Contact(LastName = 'Test Contact ' + i, OwnerId = users[i].Id, Possible_Outdated_Record__c = true);
            contacts.add(contact);
        }
        insert as user contacts;

        Test.startTest();
        String jobId = System.schedule('Test Contacts Review', CRON_EXP, new ContactsReviewScheduler());
        Test.stopTest();

        Assert.areEqual(2, Limits.getEmailInvocations(), 'Должно быть 2 письма');
    }
}