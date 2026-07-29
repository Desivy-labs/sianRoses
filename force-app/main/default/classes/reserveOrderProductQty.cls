public class reserveOrderProductQty {
    
    public static void rollupReserveQty(list<Order_Product__c> orderProds)
    {
        set<Id> inventoryId = new set<Id>();
        map<Id, list<Inventory__c>> invntMap = new map<Id, list<Inventory__c>>();
        set<Id> stockinId = new set<Id>();
        list<Inventory__c> inventList = new list<Inventory__c>();
        map<Id, list<stock_In__c>> mapstockin = new map<Id, list<stock_In__c>>();
        list<stock_In__c> stockinlist = new list<stock_In__c>();
        set<Id> flowerVarietyId = new set<Id>();
        set<String> farmName = new set<String>();
        map<String,Order_Product__c> updateForecastInv =  new map<String,Order_Product__c>();
        map<String,Order_Product__c> updateOrderProdRecord =  new map<String,Order_Product__c>();
        set<Date> deliverydate = new set<Date>();
        for(Order_Product__c orderprod: orderProds)
        {
            stockinId.add(orderprod.Forecast_Stock_in__c);
            inventoryId.add(orderprod.Forecast_Inventory__c);
            flowerVarietyId.add(orderprod.Flower_Variety__c);
            farmName.add(orderprod.Farm__c);
            updateForecastInv.put(orderprod.Flower_Variety__c+'_'+orderprod.Farm__c, orderprod);
            updateOrderProdRecord.put(orderprod.Flower_Variety__c+'_'+orderprod.Farm__c+'_'+orderprod.Delivery_Date__c.addDays(-2), orderprod);
            deliverydate.add(orderprod.Delivery_Date__c.addDays(-2));
        }
        system.debug('==================================================>'+inventoryId);
        if(inventoryId.contains(null))
        {
            system.debug('==================================================>'+inventoryId);
            for(Inventory__c inv : [SELECT Id, Reserved_Quantity__c,Flower_Variety__c,Farm__c FROM Inventory__c WHERE Flower_Variety__c IN:flowerVarietyId AND Farm__c IN:farmName AND Type__c = 'Forecasting' ])
            {
                if(updateForecastInv.containsKey(inv.Flower_Variety__c+'_'+inv.Farm__c))
                {
                    Order_Product__c orderProd = updateForecastInv.get(inv.Flower_Variety__c+'_'+inv.Farm__c);
                    orderProd.Forecast_Inventory__c = inv.Id;
                    if(invntMap.get(inv.Id)==null)
                    {
                        invntMap.put(inv.Id, new list<Inventory__c>());
                    }
                    invntMap.get(inv.Id).add(inv);
                    inventoryId.add(inv.Id);
                }
            }
        }
        else
        {
            system.debug('==================================================>'+inventoryId);
            for(Inventory__c inv : [SELECT Id, Reserved_Quantity__c FROM Inventory__c WHERE Id in:inventoryId   ])
            {
                
                if(invntMap.get(inv.Id)==null)
                {
                    invntMap.put(inv.Id, new list<Inventory__c>());
                }
                invntMap.get(inv.Id).add(inv);
            }
        }
        
        for(AggregateResult ar: [SELECT SUM(Farm_Quantity__c) qty, Forecast_Inventory__c Id FROM Order_Product__c WHERE Forecast_Inventory__c in : inventoryId  AND createddate = THIS_WEEK group by Forecast_Inventory__c ])
        {
            if(invntMap.containsKey((Id)ar.get('Id')))
            {
                for(Inventory__c invt:invntMap.get((Id)ar.get('Id')))
                {
                    invt.Reserved_Quantity__c = (Decimal)ar.get('qty');
                    inventList.add(invt);
                }
            } 
        }
        
        update inventList;
        
        if(stockinId.contains(null))
        {
            system.debug('==================================================>stockinId'+stockinId);
            for(stock_In__c skn:[SELECT Id,Product__c, Farm__c, HQ_Reserved_Quantity__c,Reserved_Quantity__c,Available_Qauntity__c,Inventory__c,Flower_Variety__c,Forecast_Date__c
                                  FROM stock_In__c 
                             	 WHERE Inventory__c in:inventoryId AND Inventory__r.Type__c = 'Forecasting'  
                                 AND Forecast_Date__c IN: deliverydate AND Flower_Variety__c IN:flowerVarietyId ])
            {
                Order_Product__c orderProduct = updateOrderProdRecord.get(skn.Flower_Variety__c+'_'+skn.Farm__c+'_'+skn.Forecast_Date__c);
                orderProduct.Forecast_Stock_in__c = skn.Id;
                if(mapstockin.get(skn.Id)==null)
                {
                    mapstockin.put(skn.Id, new list<stock_In__c>());
                }
                mapstockin.get(skn.Id).add(skn);
            }
        }
        else
        {
            system.debug('==================================================>stockinId'+stockinId);
            for( stock_In__c stkin:[SELECT Id,Name,	Farm__c,Flower_Age__c,Greenhouse__c,Greenhouse__r.Name,Inventory__c,HQ_Available_Quantity__c,Reserved_Quantity__c,
                                    Product__c,Product__r.Name,Remaining_Allocated_Quantity__c,Flower_Variety__r.Name,Forecast_Volume__c,Forecast_Volume__r.Week__c,
                                    Forecast__c,Forecast__r.Week__c,Forecast_Date__c 
                                    FROM stock_In__c WHERE Id in:stockinId ])
            {
                if(mapstockin.get(stkin.Id)==null)
                {
                    mapstockin.put(stkin.Id, new list<stock_In__c>());
                }
                mapstockin.get(stkin.Id).add(stkin);
            }
        }
        system.debug('==================================================>stockinId'+mapstockin);
        for(AggregateResult ar: [SELECT SUM(Farm_Quantity__c) qty, Forecast_Stock_in__c Id FROM Order_Product__c WHERE Forecast_Stock_in__c in : stockinId and Createddate = THIS_WEEK group by Forecast_Stock_in__c  ])
        {
            if(mapstockin.containsKey((Id)ar.get('Id')))
            {
                for(stock_In__c stkin: mapstockin.get((Id)ar.get('Id')))
                {
                    stkin.Reserved_Quantity__c = (Decimal)ar.get('qty');
                    stockinlist.add(stkin);
                }
            }
        }
        update stockinlist;
    }
    /*public static void rollupReserveForecastQty(list<Order_Product__c> orderProds) 
{
set<Id> stockinId = new set<Id>();
map<Id, list<stock_In__c>> mapstockin = new map<Id, list<stock_In__c>>();
list<stock_In__c> stockinlist = new list<stock_In__c>();
for(Order_Product__c orderprod: orderProds)
{
stockinId.add(orderprod.Forecast_Stock_in__c);
}
for( stock_In__c stkin:[SELECT Id,Name,	Farm__c,Flower_Age__c,Greenhouse__c,Greenhouse__r.Name,Inventory__c,HQ_Available_Quantity__c,
Product__c,Product__r.Name,Remaining_Allocated_Quantity__c,Flower_Variety__r.Name,Forecast_Volume__c,Forecast_Volume__r.Week__c,Forecast__c,Forecast__r.Week__c,Forecast_Date__c 
FROM stock_In__c WHERE Id in:stockinId ])
{
if(mapstockin.get(stkin.Id)==null)
{
mapstockin.put(stkin.Id, new list<stock_In__c>());
}
mapstockin.get(stkin.Id).add(stkin);
}
for(AggregateResult ar: [SELECT SUM(Quantity__c) qty, Forecast_Stock_in__c Id FROM Order_Product__c WHERE Forecast_Stock_in__c in : stockinId group by Forecast_Stock_in__c ])
{
if(mapstockin.containsKey((Id)ar.get('Id')))
{
for(stock_In__c stkin: mapstockin.get((Id)ar.get('Id')))
{
stkin.HQ_Reserved_Quantity__c = (Decimal)ar.get('qty');
stockinlist.add(stkin);
}
}
}
system.debug('GGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG'+stockinlist);
update stockinlist;
}*/
    
}