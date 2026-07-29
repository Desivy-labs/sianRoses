public class updateOrderProdInventory {
    
    public static void getOrderProduct(list<Order_Product__c> orderProducts)
    {
        map<Id,Inventory__c> mapInventory = new map<Id,Inventory__c>();
        set<Id> productIds = new set<Id>();
        for(Order_Product__c orderProd:orderProducts)
        {
            productIds.add(orderProd.Product__c);
        }
        for(Inventory__c inv:[SELECT Id,Type__c,Product__c FROM Inventory__c WHERE Type__c = 'Cold Store' AND Product__c IN:productIds])
        {
            mapInventory.put(inv.Product__c,inv);
        }
        for(Order_Product__c ordProd:orderProducts)
        {
            if(mapInventory.containsKey(ordProd.Product__c))
            {
                ordProd.Inventory__c = mapInventory.get(ordProd.Product__c).Id;
            }
        }
    }

}