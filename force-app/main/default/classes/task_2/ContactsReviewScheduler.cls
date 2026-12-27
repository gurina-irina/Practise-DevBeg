public with sharing class ContactsReviewScheduler implements Schedulable{

    public void execute(SchedulableContext context) {
        List<Contact> contacts = [SELECT Id, Name, OwnerId FROM Contact WHERE Possible_Outdated_Record__c = true];
        Map<Id, List<Contact>> contactsByOwner = new Map<Id, List<Contact>>();
        for(Contact c : contacts) {
            if (!contactsByOwner.containsKey(c.OwnerId)) {
                contactsByOwner.put(c.OwnerId, new List<Contact>());
            }
            contactsByOwner.get(c.OwnerId).add(c);
        }

        Map<Id, String> ownerEmails = new Map<Id, String>();
        for (User user : [
            SELECT Id, Email
            FROM User
            WHERE Id IN :contactsByOwner.keySet() AND Email != null
        ]) {
            ownerEmails.put(user.Id, user.Email);
        }
        String baseUrl = URL.getOrgDomainUrl().toExternalForm();
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        for (Id ownerId : contactsByOwner.keySet()) {
            String body = 'Contacts that need review:<br/>';
            for (Contact c : contactsByOwner.get(ownerId)) {
                body += 'Contact <a href="' + baseUrl + '/' + c.Id + '">' + c.Name + '</a><br/>';
            }

            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[] { ownerEmails.get(ownerId) });
            mail.setSubject('The list of possible outdated Contacts that needs review!');
            mail.setHtmlBody(body);
            emails.add(mail);
        }
            Messaging.sendEmail(emails);
    }
}