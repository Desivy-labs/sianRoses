public class MapSAPAccountContactTriggerController {
    
    public static void getAccountRecords(list<Account> accs)
    {
        set<String> AccountNumber =  new  set<String>();
       
        list<Contact> conts=new list<Contact>();
        map<String,Id> mapParentId = new map<String,Id>();
        list<Account> accounts = new list<Account>();
        map<String, list<Account>> mapAccounts = new map<String, list<Account>>();
        for(Account acc: accs)
        {
            AccountNumber.add(acc.ERP_ID__c);
            if(mapAccounts.get(acc.ERP_ID__c)==null)
            {
                mapAccounts.put(acc.ERP_ID__c, new list<Account>());
            }
            mapAccounts.get(acc.ERP_ID__c).add(acc);
            
            
        }
        
        for(Contact cont:[SELECT Id, Account_Number__c,AccountId FROM Contact where Account_Number__c IN:AccountNumber])
        {
            if(mapAccounts.containsKey(cont.Account_Number__c))
            {
                for(Account acc:mapAccounts.get(cont.Account_Number__c))
                {
                    cont.AccountId = acc.Id;
                    conts.add(cont);
                }
            }
        }
        update conts;
    }
    public static void updateAccountHierarchy(list<Account> accs)
    {
         set<String> parentIds = new set<String>();
        map<String,Id> mapParentId = new map<String,Id>();
        list<Account> accounts = new list<Account>();
        for(Account acc: accs)
        {
            if(acc.Parent_Id__c !=null)
            {
                if(acc.Parent_Id__c !='NULL')
                {
                    parentIds.add(acc.Parent_Id__c);
                }
            }
        }
         for(Account acc:[select id,Parent_Id__c,ERP_ID__c,createddate from Account WHERE ERP_ID__c IN:parentIds])
        {
            mapParentId.put(acc.ERP_ID__c, acc.Id);
        }
        for(Account acc:accs)
        {
            if(mapParentId.containsKey(acc.Parent_Id__c))
            {
                acc.ParentId = mapParentId.get(acc.Parent_Id__c);
            }
        }
        
    }

}