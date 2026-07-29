public class MapSAPContactAccountTriggerController {
    
    public static void getContactRecords(list<Contact> conts)
    {
        set<String> AccountNumber =  new  set<String>();
        list<Contact> contacts=new list<Contact>();
        map<String, list<Account>> mapAccounts = new map<String, list<Account>>();
        for(Contact cont: conts)
        {
            AccountNumber.add(cont.Account_Number__c);
        }
        for(Account acc:[SELECT Id, Account_Number__c,ERP_ID__c FROM Account where ERP_ID__c IN:AccountNumber])
        {
            if(mapAccounts.get(acc.ERP_ID__c)==null)
            {
                mapAccounts.put(acc.ERP_ID__c, new list<Account>());
            }
            mapAccounts.get(acc.ERP_ID__c).add(acc);
            
        }
        for(Contact cont: conts)
        {
            if(mapAccounts.containsKey(cont.Account_Number__c))
            {
                for(Account acc:mapAccounts.get(cont.Account_Number__c))
                {
                    cont.AccountId = acc.Id;
                }
            }
        }
        
    }

}