trigger MixedRainbowOrderTrigger on Mixed_Rainbow__c (after insert, after update) {
    
    list<Mixed_Rainbow__c> mixRainbows = new list<Mixed_Rainbow__c>();
    if(Trigger.isInsert)
    {
        for(Mixed_Rainbow__c mixRainbw:Trigger.New)
        {
            mixRainbows.add(mixRainbw);
        }
    }
    if(Trigger.isUpdate)
    {
        for(Mixed_Rainbow__c mixRainbw:Trigger.New)
        {
            mixRainbows.add(mixRainbw);
        }
    }
    if(!mixRainbows.isEmpty())
    {
        MixedRainbowOrderController.mixedRainbowRecord(mixRainbows);
    }

}