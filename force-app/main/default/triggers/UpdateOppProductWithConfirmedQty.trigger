trigger UpdateOppProductWithConfirmedQty on Order_Product__c (after insert, after update) {
    
    list<Order_Product__c> orderprods = new list<Order_Product__c>();
    if(Trigger.isInsert)
    {
        for(Order_Product__c orderprod: Trigger.New)
        {
            if(orderprod.Farm_Quantity__c!=null || orderprod.Farm_Quantity__c>0 )
            {
                 orderprods.add(orderprod);
            }
           
        }
    }
    if(Trigger.isUpdate)
    {
        for(Order_Product__c orderprod: Trigger.New)
        {
            if(Trigger.oldMap.get(orderprod.Id).Farm_Quantity__c != orderprod.Farm_Quantity__c)
            {
                orderprods.add(orderprod);
            }
        }
    }
    if(!orderprods.isEmpty())
    {
        UpdateOppProductWithConfirmedQty.updateFarmQuantity(orderprods);
    }

}