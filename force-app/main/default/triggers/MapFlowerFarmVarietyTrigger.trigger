trigger MapFlowerFarmVarietyTrigger on Flower_Variety__c (after insert, after update) {
    
    list<Flower_Variety__c> flowerVarieties = new list<Flower_Variety__c>();
    set<Id> flowerVarietyId = new set<Id>();
    if(Trigger.isInsert)
    {
        for(Flower_Variety__c fv:Trigger.New)
        {
            if(fv.Flower_Code__c!=null)
            {
                flowerVarieties.add(fv);
                flowerVarietyId.add(fv.Id);
            }
        }
    }
    if(Trigger.isUpdate)
    {
        for(Flower_Variety__c fv:Trigger.New)
        {
            if(fv.Flower_Code__c!=Trigger.OldMap.get(fv.Id).Flower_Code__c && fv.Flower_Code__c!=null)
            {
                flowerVarieties.add(fv);
                flowerVarietyId.add(fv.Id);
            }
        }
    }
    if(!flowerVarieties.isEmpty())
    {
        MapFlowerFarmVarietyController.getFlowerVariety(flowerVarieties);
    }
    
    

}