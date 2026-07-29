trigger OpportunityTrigger on Opportunity (after update) 
{
	List<Opportunity> updateOpps = New List<Opportunity>();
    
    For(Opportunity opp: Trigger.New)
    {
        if(opp.Delivery_Date__c != null && opp.Delivery_Date__c != Trigger.oldMap.get(opp.Id).Delivery_Date__c)
        {
            updateOpps.add(opp);
        }
        
        if(opp.Shipping_Date__c != null && opp.Shipping_Date__c != Trigger.oldMap.get(opp.Id).Shipping_Date__c)
        {
            updateOpps.add(opp);
        }
    }
    if(!updateOpps.isEmpty())
    {
        SyncOpportunityAndOrder.synOpportunity(updateOpps);
    }
    
}