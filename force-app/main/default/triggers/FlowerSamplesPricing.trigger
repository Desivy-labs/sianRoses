trigger FlowerSamplesPricing on Flower_Samples__c (after insert, after update) 
{
    List<Flower_Samples__c> samples = new List<Flower_Samples__c>();
    
    if(Trigger.IsUpdate)
    {
        For(Flower_Samples__c smp: Trigger.New)
        {
            if(smp.Product__c != null && smp.Product__c != Trigger.oldMap.get(smp.Id).Product__c)
            {
                samples.add(smp);
            }
        }
    }
    
    if(Trigger.isInsert)
    {
        system.debug('niko niko niko insert');
        For(Flower_Samples__c sample: Trigger.New)
        {
            if(sample.Product__c != null)
            {
                system.debug('prod not null');
                samples.add(sample);
            }
        }
        
        system.debug('Samples' + samples);
    }
    
    if(!samples.isEmpty())
    {
        PopulateFlowerSamplePrice.populatePricing(samples);
    }
}