public class opportunityPricebookController {
    
    public static void getOpportunityRecord(list<Opportunity> opportunities)
    {
        set<Id> accountId = new set<Id>();
        map<String, Id> mapPricebook = new map<String, Id>();
        map<Id, list<Account>> mapAccounts = new map<Id, list<Account>>();
        for(Opportunity opp:opportunities)
        {
            accountId.add(opp.AccountId);
        }
        for(Account acc:[SELECT Id, ERP_ID__c FROM Account WHERE Id IN:accountId ])
        {
            if(mapAccounts.get(acc.Id)==null)
            {
                mapAccounts.put(acc.Id, new list<Account>());
            }
            mapAccounts.get(acc.Id).add(acc); 
        }
        for(Pricebook2 pb:[SELECT Id,IsActive,Name FROM Pricebook2 WHERE IsActive = true AND IsStandard = false])
        {	
            mapPricebook.put(pb.Name, pb.Id);
        }
        for(Opportunity opp:opportunities)
        {
            if(mapAccounts.containsKey(opp.AccountId))
            {
                for(Account acc:mapAccounts.get(opp.AccountId))
                {
                    if(mapPricebook.containsKey(acc.ERP_ID__c))
                    {
                        opp.Pricebook2Id = mapPricebook.get(acc.ERP_ID__c);
                    }
                }
            }
        }
        
    }

}