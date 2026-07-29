trigger createOppProdFromMixRainbwTrigger on Order_Product__c (before insert, before update) {
    
    list<Order_Product__c> orderProducts = new list<Order_Product__c>();
    if(Trigger.isInsert)
    {
        /*for(Order_Product__c orderprod:Trigger.New)
        {
            if(orderprod.isMixedRainbow__c)
            {
                orderProducts.add(orderprod);
            }
            
        }*/
    }
    if(Trigger.isUpdate)
    {
        for(Order_Product__c orderprod: Trigger.New)
        {
            if(orderprod.isMixedRainbow__c && (orderprod.Status__c =='Confirmed' || orderprod.Status__c == 'Partial') &&  Trigger.OldMap.get(orderprod.Id).Status__c != orderprod.Status__c)
            {
                orderProducts.add(orderprod);
            }
        }
    }
    if(!orderProducts.isEmpty())
    {
        createOppProdFromMixRainbwController.getOrderProductRecords(orderProducts);
    }
}