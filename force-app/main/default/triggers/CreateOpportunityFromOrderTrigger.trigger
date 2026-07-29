trigger CreateOpportunityFromOrderTrigger on Order__c ( before update) {
    
    list<Order__c> orders = new list<Order__c>();
    if(Trigger.isUpdate)
    {
        for(Order__c ord:Trigger.New)
        {
            if(ord.Auction__c && Trigger.OldMap.get(ord.Id).Total_Quantity__c != ord.Total_Quantity__c)
            {
                orders.add(ord);
            }
            
        }
        
    }
    
    if(orders.size()>0)
    {
        
        CreateOpportunityFrmOrderController.getOrderRecords(orders);
    }

}