trigger MapFarmFlowerVarietyTrigger on Farm_Variety__c (after insert, after update) {
    if(UtilityClass.bypassMapFarmFlowerVarietyTrigger) {return;}
    
    set<Id> farmVarietiesIds = new set<Id>();
    if(Trigger.IsInsert)
    {
       for(Farm_Variety__c fv:Trigger.New)
       {   
           if(fv.Flower_Variety__c==null && fv.Flower_Code__c!=null)
           {
               farmVarietiesIds.add(fv.Id);
           }
       }
    }
    if(Trigger.Isupdate)
    {
       for(Farm_Variety__c fv:Trigger.New)
       {
           if(fv.Flower_Variety__c!=null && fv.Flower_Code__c!=null)
           {
               farmVarietiesIds.add(fv.Id);
           }
           if(fv.Flower_Code__c != Trigger.OldMap.get(fv.Id).Flower_Code__c)
           {
               farmVarietiesIds.add(fv.Id); 
           }
       }
    }
     
    if(!farmVarietiesIds.isEmpty() && !System.isFuture() )
    {
       MapFlowerFarmVarietyController.getFarmVariery(farmVarietiesIds);
    }

}