trigger updateOrderProdInvTrigger on Order_Product__c (before insert,before update) {

    list<Order_Product__c> orderproducts = new list<Order_Product__c>();
    if(Trigger.isUpdate || Trigger.isInsert)
    {
        for(Order_Product__c ordprod:Trigger.New)
        {
            if(ordprod.Inventory__c==null && ordprod.Opportunity__c !=null && ordprod.Product__c !=null && ordprod.Name!='Mixed' && ordprod.Name !='Rainbow')
            {
                orderproducts.add(ordprod);
            }
        }
    }
    if(orderproducts.size()>0)
    {
        updateOrderProdInventory.getOrderProduct(orderproducts);
    }

}