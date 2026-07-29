trigger reserveOrderProductQtyTrigger on Order_Product__c (before update ) {
    
    list<Order_Product__c> orderProducts = new list<Order_Product__c>();
    if(Trigger.isBefore)
    {
        for(Order_Product__c orderProd: Trigger.New)
        {
            if(Trigger.oldMap.get(orderProd.Id).Farm_Quantity__c != orderProd.Farm_Quantity__c )
            {
                orderProducts.add(orderProd);
            }
        }
    }
    if(orderProducts.size()>0)
    {
        reserveOrderProductQty.rollupReserveQty(orderProducts);
    }


}