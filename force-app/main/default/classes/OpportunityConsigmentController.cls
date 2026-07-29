public class OpportunityConsigmentController {
    
    public static void getOpportunityRecords(list<Opportunity> opps)
    {
        map<Id,list<Account>> mapAccounts= new map<Id,list<Account>>();
        set<Id> accountId = new set<Id>();
        list<Account> accounts = new list<Account>();
        for(Opportunity opp:opps)
        {
            accountId.add(opp.AccountId);
           
        }
        for(Account acc:[SELECT Id,Total_Number_of_Opportunities_Won__c,Latest_SR_Number__c FROM Account WHERE Id IN:accountId])
        {
            if(acc.Latest_SR_Number__c == null)
            {
                acc.Latest_SR_Number__c = acc.Total_Number_of_Opportunities_Won__c;
            }
            if(mapAccounts.get(acc.Id)==null)
            {
                mapAccounts.put(acc.Id, new list<Account>());
            }
            mapAccounts.get(acc.Id).add(acc);
           
        }
        for(Opportunity opp:opps)
        {
            if(mapAccounts.containsKey(opp.AccountId))
            {
                for(Account acc :mapAccounts.get(opp.AccountId))
                {
                    acc.Latest_SR_Number__c = acc.Latest_SR_Number__c+1;
                    opp.Consignment_Number__c = 'SR-'+String.valueOf(acc.Latest_SR_Number__c);
                    accounts.add(acc);
                }
            }
        }  
        update accounts;
    }
    public static void getOpportunities(list<Opportunity> opps)
    {
        set<Id> accountIds = new set<Id>();
        set<Id> freightId = new set<Id>();
        map<Id,Id> mapAccountFreight = new map<Id,Id>();
        map<Id,Id> mapFreightAgent = new map<Id,Id>();
        for(Opportunity opp:opps)
        {
            accountIds.add(opp.AccountId);	
        }
        system.debug('Account_Freight__c ==============>'+accountIds);
        if(accountIds.size()>0)
        {
            for(Account_Freight__c accFreight:[SELECT Id,Account__c, Freight_Agent__c FROM Account_Freight__c WHERE Account__c IN:accountIds ORDER BY createddate Desc LIMIT 1])
            {
                
                freightId.add(accFreight.Freight_Agent__c);
                mapAccountFreight.put(accFreight.Account__c,accFreight.Id);
                mapFreightAgent.put(accFreight.Account__c,accFreight.Freight_Agent__c);
            }
        }
       
        for(Opportunity opp:opps)
        {
            if(mapAccountFreight.containsKey(opp.AccountId))
            {
                opp.Account_Freight__c = mapAccountFreight.get(opp.AccountId);
            }
            if(mapFreightAgent.containsKey(opp.AccountId))
            {
                opp.Freight_Agent__c = mapFreightAgent.get(opp.AccountId);
            }
            
        }
    }

}