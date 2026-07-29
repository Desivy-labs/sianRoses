trigger AllOrderTrigger on Order__c (after update, after insert, before update) 
{
	List<Order__c> ordrList = new List<Order__c>();
    List<Order__c> addOrderNo = new List<Order__c>();
    
    if(Trigger.isUpdate)
    {
        if(Trigger.isAfter)
        {
            For(Order__c ord: Trigger.New)
            {
                if(ord.Status__c != Trigger.oldMap.get(ord.Id).Status__c)
                {
                    ordrList.add(ord);
                }
                if(ord.Delivery_Date__c != null && ord.Delivery_Date__c != Trigger.oldMap.get(ord.Id).Delivery_Date__c)
                {
                    ordrList.add(ord);
                }
                
                if(ord.Shipping_Date__c != null && ord.Shipping_Date__c != Trigger.oldMap.get(ord.Id).Shipping_Date__c)
                {
                    ordrList.add(ord);
                }
            }
        }
        
        if(Trigger.isBefore)
        {
            For(Order__c ordr: Trigger.New)
            {
                if((ordr.Status__c != 'Partially confirmated' || ordr.Status__c != 'Fully Confirmed' )  && ordr.Status__c != Trigger.oldMap.get(ordr.Id).Status__c )
                {
                    addOrderNo.add(ordr);
                }
                
            }
            
        }
        
    }
    if(Trigger.isInsert)
    {
        For(Order__c ord: Trigger.New)
        {
            if(ord.Status__c == 'Awaiting Farm Confirmation' && ord.Type__c!='Auction' )
            {
                ordrList.add(ord);
            }
            if(ord.Delivery_Date__c != null && ord.Type__c!='Auction')
            {
                ordrList.add(ord); 
            }
            if(ord.Shipping_Date__c != null && ord.Type__c!='Auction')
            {
                ordrList.add(ord); 
            }
            

        }
    }
    if(!ordrList.isEmpty())
    {
        SynOrderAndOpportunity.synOrder(ordrList);
    }
}