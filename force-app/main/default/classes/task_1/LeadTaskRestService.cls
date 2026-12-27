@RestResource(urlMapping = '/Lead/*')
global with sharing class LeadTaskRestService {
    @HttpGet
    global static Lead getLeadByIdOrEmail() {
        RestRequest request = RestContext.request;
        String lastSegment = request.requestURI.substring(request.requestURI.lastIndexOf('/') + 1);
        String email = request.params.get('email');
        Lead lead;
        if(String.isNotBlank(email)) {
            lead = [SELECT Id, Name, Email FROM Lead WHERE Email = :email LIMIT 1];
        }
        else if(String.isNotBlank(lastSegment)) {
            lead = [SELECT Id, Name, Email FROM Lead WHERE Id = :lastSegment LIMIT 1];
        }
        
        return lead;
    }

    @HttpPost
    global static Id createTask() {
        RestRequest request = RestContext.request;
        String lastSegment = request.requestURI.substring(request.requestURI.lastIndexOf('/') + 1);
        String email = request.params.get('email');
        Lead lead;
        if(String.isNotBlank(email)) {
            lead = [SELECT Id, Name, Email FROM Lead WHERE Email = :email LIMIT 1];
        }
        else if(String.isNotBlank(lastSegment)) {
            lead = [SELECT Id, Name, Email FROM Lead WHERE Id = :lastSegment LIMIT 1];
        }

        String body = RestContext.request.requestBody.toString();
        Map<String, Object> taskData = (Map<String, Object>) JSON.deserializeUntyped(body);
        Task task = new Task(
            WhoId = lead.Id,
            Subject = (String) taskData.get('subject'),
            Description = (String) taskData.get('description'),
            Priority = (String) taskData.get('priority'),
            Status = (String) taskData.get('status')
        );
        insert task;
        return task.Id;
    }
}