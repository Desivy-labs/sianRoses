public class DeleteOpportunityController {
    
    public static void getOpportunity(list<Opportunity> opps)
    {
        set<id> oppId = new set<Id>();
        for(Opportunity opp:opps)
        {
            oppId.add(opp.Id);
        }
        DELETE [SELECT Id FROM Order__c WHERE Opportunity__c IN:oppId];
        DELETE [SELECT Id FROM Original_Order__c WHERE Opportunity__c IN:oppId];
    }

}