@IsTest
private with sharing class LeadTaskRestServiceTest {

    @IsTest
    static void testGetLeadById() {
        Lead lead = new Lead(LastName = 'Test', Company = 'Test Comp', Email = 'test@example.com');
        insert lead;
        
        RestRequest req = new RestRequest();
        req.requestUri = 'https://MyDomain.my.salesforce.com/services/apexrest/Lead/' + lead.Id;
        req.httpMethod = 'GET';
        RestContext.request = req;
        Lead result = LeadTaskRestService.getLeadByIdOrEmail();
        Assert.isNotNull(result);
        Assert.areEqual(lead.Id, result.Id);
    }

    @IsTest
    static void testGetLeadByEmail() {
        Lead lead = new Lead(LastName = 'Test', Company = 'Test Co', Email = 'test@example.com');
        insert lead;

        RestRequest req = new RestRequest();
        req.requestUri = 'https://MyDomain.my.salesforce.com/services/apexrest/Lead/';
        req.httpMethod = 'GET';
        req.params.put('email', 'test@example.com');
        RestContext.request = req;
        Lead result = LeadTaskRestService.getLeadByIdOrEmail();
        Assert.isNotNull(result);
        Assert.areEqual(lead.Id, result.Id);
    }

    @IsTest
    static void testCreateTask() {
        Lead lead = new Lead(LastName = 'Test', Company = 'Test Co', Email = 'test@example.com');
        insert lead;

        RestRequest req = new RestRequest();
        req.requestUri = 'https://MyDomain.my.salesforce.com/services/apexrest/Lead/' + lead.Id;
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf( '{"subject":"Call back","description":"Test task","priority":"Normal","status":"Not Started"}');
        RestContext.request = req;
        Id taskId = LeadTaskRestService.createTask();
        Assert.isNotNull(taskId);
        Task task = [SELECT Id, WhoId, Subject FROM Task WHERE Id = :taskId];
        Assert.areEqual(lead.Id, task.WhoId);
    }
    @IsTest
    static void testCreateTaskByEmail() {
        Lead lead = new Lead(LastName = 'Test', Company = 'Test Co', Email = 'emailtask@example.com');
        insert lead;

        RestRequest req = new RestRequest();
        req.requestUri = 'https://MyDomain.my.salesforce.com/services/apexrest/Lead/';
        req.httpMethod = 'POST';
        req.params.put('email', 'emailtask@example.com');
        req.requestBody = Blob.valueOf(
            '{"subject":"Call back","description":"Test task","priority":"Normal","status":"Not Started"}'
        );
        RestContext.request = req;
        Id taskId = LeadTaskRestService.createTask();
        Assert.isNotNull(taskId);

        Task task = [SELECT Id, WhoId FROM Task WHERE Id = :taskId];
        Assert.areEqual(lead.Id, task.WhoId);
    }
}
