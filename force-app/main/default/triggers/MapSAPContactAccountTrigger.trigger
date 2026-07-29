trigger MapSAPContactAccountTrigger on Contact (before insert, before update) {
    
    list<Contact> contacts = new list<Contact>();
    if(Trigger.IsInsert)
    {
       for(Contact cont:Trigger.New)
       {   
           if(cont.AccountId==null && cont.Account_Number__c!=null)
           {
               contacts.add(cont);
           }
         
       }
    }
    if(Trigger.Isupdate)
    {
       for(Contact cont:Trigger.New)
       {
           if(cont.AccountId==null && cont.Account_Number__c!=null)
           {
               contacts.add(cont);
           }
           if(cont.Account_Number__c != Trigger.OldMap.get(cont.Id).Account_Number__c)
           {
               contacts.add(cont); 
           }
       }
    }
    if(!contacts.isEmpty())
    {
        MapSAPContactAccountTriggerController.getContactRecords(contacts);
    }


}