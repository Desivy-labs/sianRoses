trigger substituteProduct on Order_Product__c (after update) 
{
    list<Order_Product__c> orderproducts=new list<Order_Product__c>();
    if(Trigger.isUpdate)
    {
        for(Order_Product__c orderProd: Trigger.New)
        {
            if(Trigger.oldMap.get(orderProd.Id).Name != orderProd.Name && Trigger.oldMap.get(orderProd.Id).Productid__c != orderProd.Productid__c && orderProd.isSubstitute__c )
            {
                orderproducts.add(orderProd);
            }
        }
            
    }
    if(orderproducts.size()>0)
    {
        substituteOrderProductController.getOrderProducts(orderproducts);
    }
}