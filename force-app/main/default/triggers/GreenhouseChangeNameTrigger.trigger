trigger GreenhouseChangeNameTrigger on Greenhouse__c (before insert,before update) {
    
    list<Greenhouse__c> greenhouses = new list<Greenhouse__c>();
    if(Trigger.isInsert)
    {
        for(Greenhouse__c gh:Trigger.new)
        {
            greenhouses.add(gh);
        }
    }
    if(Trigger.isUpdate)
    {
        for(Greenhouse__c gh:Trigger.New)
        {
            //if(gh.Name!=Trigger.OldMap.get(gh.Id).Name || gh.Variety_Name__c!=Trigger.OldMap.get(gh.Id).Variety_Name__c )
            //{
                greenhouses.add(gh);
            //}
        }
    }
    if(!greenhouses.isEmpty())
    {
        GreenhouseChangeController.getGreenhouseRecord(greenhouses);
    }

}