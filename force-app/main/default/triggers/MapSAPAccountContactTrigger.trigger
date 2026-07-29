trigger MapSAPAccountContactTrigger on Account (After insert, After update,before update, before insert) {
    
    list<Account> accounts = new list<Account>();
    list<Account> updateAccounts = new list<Account>();
    if(Trigger.isAfter)
    {
        if(Trigger.IsInsert)
        {
            for(Account acc:Trigger.New)
            {  
                if(acc.ERP_ID__c!=null)
                {
                    accounts.add(acc);   
                }
            }
        }
        if(Trigger.Isupdate)
        {
            for(Account acc:Trigger.New)
            {
                if(acc.ERP_ID__c!=Trigger.OldMap.get(acc.Id).ERP_ID__c && acc.ERP_ID__c!=null)
                {
                    accounts.add(acc);
                }
            }
        }
    }
    if(Trigger.isBefore)
    {
        for(Account acc:Trigger.New)
        {
            if(acc.ERP_ID__c!=null && acc.ParentId ==null && acc.Parent_Id__c!=null && acc.Parent_Id__c!='NULL')
            {
                updateAccounts.add(acc);
            }
        }
    }
    if(!accounts.isEmpty())
    {
        MapSAPAccountContactTriggerController.getAccountRecords(accounts);
    }
    if(!updateAccounts.isEmpty())
    {
         MapSAPAccountContactTriggerController.updateAccountHierarchy(updateAccounts);
    }

}