public without sharing class farmOrderManagment {
    @AuraEnabled
    public static Decimal getConfirmedBoxes( String selectedFarm,String deliveryDate){
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        if(String.isNotBlank(selectedFarm))
        {
            farm = selectedFarm;
        }
        Decimal totalConfirmedBoxes=0;
        List<Order_Product__c> orderProducts;
        if(selectedFarm != 'Group'){
            orderProducts=[SELECT Name,Boxes__c,Number_Of_Boxes__r.Boxes__c,Order__r.Total_Number_of_Boxes__c,Order__r.Id FROM Order_Product__c WHERE Delivery_Date__c=:Date.valueOf(deliveryDate) AND Farm__c=:farm AND Status__c='Confirmed' AND Quantity__c>0 AND Opportunity__r.StageName != 'Cancelled'];
            System.debug('*******************'+orderProducts);
        }else{
            orderProducts=[SELECT Name,Boxes__c,Number_Of_Boxes__r.Boxes__c,Order__r.Total_Number_of_Boxes__c,Order__r.Id FROM Order_Product__c WHERE Delivery_Date__c=:Date.valueOf(deliveryDate) AND Status__c='Confirmed' AND Quantity__c>0 AND Opportunity__r.StageName != 'Cancelled' ];
            System.debug('*******************'+orderProducts);
        }
        Map<Id,Decimal> orderVsBoxes =new Map<Id, Decimal>();
        for (Order_Product__c orderProduct:orderProducts){
            if (orderProduct.Order__r.Total_Number_of_Boxes__c != 0) {
                orderVsBoxes.put(orderProduct.Order__r.Id,orderProduct.Order__r.Total_Number_of_Boxes__c);
                if (orderVsBoxes.get(orderProduct.Order__r.Id) != null) {
                    System.debug('am here 1');
                    if (orderProduct.Number_Of_Boxes__r.Boxes__c != null) {
                        Decimal solidBoxes=orderVsBoxes.get(orderProduct.Order__r.Id);
                        orderVsBoxes.put(orderProduct.Order__r.Id,orderProduct.Number_Of_Boxes__r.Boxes__c+solidBoxes);
                    }

                }
            }else {
                if (orderVsBoxes.get(orderProduct.Order__r.Id) != null) {
                    System.debug('am here 2');
                    Decimal solidBoxes=orderVsBoxes.get(orderProduct.Order__r.Id);
                    orderVsBoxes.put(orderProduct.Order__r.Id,orderProduct.Number_Of_Boxes__r.Boxes__c+solidBoxes);
                }
                orderVsBoxes.put(orderProduct.Order__r.Id,orderProduct.Number_Of_Boxes__r.Boxes__c);
            }
        }
        for (Decimal numberOfBoxesPerOrder:orderVsBoxes.values()){
            totalConfirmedBoxes+=numberOfBoxesPerOrder;
        }
        System.debug('The map is =====>'+orderVsBoxes);
        System.debug('The number of boxes are=====>'+totalConfirmedBoxes);


        return totalConfirmedBoxes;
    }


    @AuraEnabled
    public static  map<String,map<string,list<wrapOrderProduct>>> getOrderProductPerFarm(String currentDate, String enddate,String Status, Id OrderId, String accountName,String selectedFarm)
    {
        list<wrapOrderProduct> wrapOrderProds = new list<wrapOrderProduct>();
        //system.debug('=================================>'+deliveryWeek);
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        if(String.isNotBlank(selectedFarm))
        {
            farm = selectedFarm;
        }
        System.debug('The farm is ====>'+farm);
        map<string,list<Inventory__c>> mapInventory = new map<string,list<Inventory__c>>();
        set<Id> prodId = new set<Id>();
        set<Id> flowerprodIds = new set<Id>();
        set<Id> stockinid = new set<Id>();
        set<Id> AccountIds = new set<Id>();
        set<Id> inventForecastId = new set<Id>();
        list<Order_Product__c> orderProducts = new  list<Order_Product__c>();
        list<Order_Product__c> orderProductsDisplay = new  list<Order_Product__c>();
        set<Integer> deliveryWeek = new set<Integer>();
        set<String> flowerCode = new set<String>();
        map<String,Decimal> mapForcastQty = new map<String,Decimal>();
        map<String,Decimal> mapWarmStockQty = new map<String,Decimal>();
        map<String,Decimal> mapMaxLengthForcatQty = new map<String,Decimal>();
        map<string,Decimal> mapForecastReserve = new map<String,Decimal>();
        map<Id,AggregateResult> mapStockins = new map<Id,AggregateResult>();
        map<String,map<string,list<wrapOrderProduct>>> maporderproduct =  new map<String,map<String,list<wrapOrderProduct>>>();
        map<String,map<Decimal,list<wrapOrderProduct>>> maporderproductboxes =  new map<String,map<Decimal,list<wrapOrderProduct>>>();
        map<Decimal,list<wrapOrderProduct>> mapOrderPerbox = new map<Decimal,list<wrapOrderProduct>>();
        map<String,  decimal> mapStockAtHand = new map<String, decimal>();
        map<String,String> recordTitle = new map<String,String>();
        set<String> flowerNames = new set<String>();
        /*for(Order_Product__c orderProd:[SELECT Id,Name,Boxes__c,Bunches__c, Bunching__c,Farm__c,Length__c,Headsize__c,Farm_Quantity__c,Order__r.Type__c,
Pack_rates__c, Quantity__c,UOM__c,UnitPrice__c,Total_Stems__c,Order__c,Order__r.Special_Instruction__c,Opportunity__c,Productid__c,Comments__c,
Order__r.Account__r.Name,Order__r.Delivery_Date__c,Status__c,Current_Stock__c,Flower_Food__c,Sleeve_Type__c,Tags__c,Inventory__c,
Inventory__r.Flower_Variety__r.Length__c,Mix_Box_No__c,Forecast_Inventory__c,Number_of_Bunches__c
FROM Order_Product__c where Farm__c =:farm AND Order__r.Delivery_Date__c =:Date.valueOf(currentDate)  AND Quantity__c >0  ])
{

}*/
        String queryString;
        if(selectedFarm!='Group'){
            queryString= 'SELECT Id,Name,Allocated_Boxes__c,Boxes__c,Bunches__c, Bunching__c,Farm__c,Length__c,Headsize__c,Farm_Quantity__c,Order__r.Type__c,Forecast_Stock_in__c,Reminder_Date__c,	Opportunity_Product_Id__c,Description__c, '+
                    'Pack_rates__c, Quantity__c,UOM__c,UnitPrice__c,Total_Stems__c,Order__c,Order__r.Owner.Email,Order__r.Special_Instruction__c,Opportunity__c,Opportunity__r.Name,Opportunity__r.Type_of_Order__c,Productid__c,Comments__c,Box_Type__c,Box_Type__r.Consumable_Stock_At_Hand__c,Box_Type__r.Flower_Code__c, '+
                    'Box_Type__r.Name,Order__r.Account__r.Name,Order__r.Delivery_Date__c,Status__c,Current_Stock__c,Flower_Food__c,Flower_Food__r.Name,Flower_Food__r.Consumable_Stock_At_Hand__c,Flower_Food__r.Flower_Code__c,'+
                    'Sleeve_Type__c,Sleeve_Type__r.Name,Sleeve_Type__r.Consumable_Stock_At_Hand__c,Sleeve_Type__r.Flower_Code__c,Tags__r.Consumable_Stock_At_Hand__c,Tags__c,Tags__r.Name,Inventory__c,Sleeve_Quantity__c,Number_of_Bunches__c,'+
                    'Flower_Food_Quantity__c,Tags_Quantity__c,Inventory__r.Flower_Variety__r.Flower_Length__c,Mix_Box_No__c,Forecast_Inventory__c,Flower_Variety__c,Flower_Variety__r.Flower_Code__c,Number_Of_Boxes__c,'+
                    'Number_Of_Boxes__r.Boxes__c,isMixedRainbow__c,Bunch_Number__c,isRainbow__c,isMixed__c,isSubstitute__c,Order__r.Account__c,Product__r.Default_Bucket_Size__c,Flower_Variety__r.Default_Bucket_Size__c,Variety_Name__c,Flower_Length__c '+
                    'FROM Order_Product__c WHERE Farm__c = \''+ farm+'\'  AND Quantity__c >'+0 +' AND Opportunity__r.StageName != \'Cancelled\' ';

        }else{
            queryString= 'SELECT Id,Name,Allocated_Boxes__c,Boxes__c,Bunches__c, Bunching__c,Farm__c,Length__c,Headsize__c,Farm_Quantity__c,Order__r.Type__c,Forecast_Stock_in__c,Reminder_Date__c,	Opportunity_Product_Id__c,Description__c, '+
                    'Pack_rates__c, Quantity__c,UOM__c,UnitPrice__c,Total_Stems__c,Order__c,Order__r.Owner.Email,Order__r.Special_Instruction__c,Opportunity__c,Opportunity__r.Name,Opportunity__r.Type_of_Order__c,Productid__c,Comments__c,Box_Type__c,Box_Type__r.Consumable_Stock_At_Hand__c,Box_Type__r.Flower_Code__c, '+
                    'Box_Type__r.Name,Order__r.Account__r.Name,Order__r.Delivery_Date__c,Status__c,Current_Stock__c,Flower_Food__c,Flower_Food__r.Name,Flower_Food__r.Consumable_Stock_At_Hand__c,Flower_Food__r.Flower_Code__c,'+
                    'Sleeve_Type__c,Sleeve_Type__r.Name,Sleeve_Type__r.Consumable_Stock_At_Hand__c,Sleeve_Type__r.Flower_Code__c,Tags__r.Consumable_Stock_At_Hand__c,Tags__c,Tags__r.Name,Inventory__c,Sleeve_Quantity__c,Number_of_Bunches__c,'+
                    'Flower_Food_Quantity__c,Tags_Quantity__c,Inventory__r.Flower_Variety__r.Flower_Length__c,Mix_Box_No__c,Forecast_Inventory__c,Flower_Variety__c,Flower_Variety__r.Flower_Code__c,Number_Of_Boxes__c,'+
                    'Number_Of_Boxes__r.Boxes__c,isMixedRainbow__c,Bunch_Number__c,isRainbow__c,isMixed__c,isSubstitute__c,Order__r.Account__c,Product__r.Default_Bucket_Size__c,Flower_Variety__r.Default_Bucket_Size__c,Variety_Name__c,Flower_Length__c '+
                    'FROM Order_Product__c WHERE Quantity__c >'+0 +' AND Opportunity__r.StageName != \'Cancelled\' ';
        }
        if(OrderId!=null)
        {

            queryString +=' AND Order__c = \''+OrderId+'\'';
            if(Status !=null)
            {
                if(Status == 'Confirmed')
                {
                    queryString +=' AND Status__c = \'Confirmed\'';
                }
                else if(Status == 'Partial')
                {
                    queryString +=' AND Status__c = \'Partial\'';
                }
                else
                {
                    queryString +=' AND Status__c = \'Confirmed\'';
                }

            }
            else
            {
                queryString +=' AND Status__c != \'Confirmed\'';
            }
        }
        else
        {

            if( !string.isBlank(currentDate) && !string.isBlank(enddate) && !string.isBlank(accountName))
            {
                queryString +=' AND Order__r.Account__r.Name like \''+accountName+'%\'';
                queryString +=' AND Order__r.Delivery_Date__c >='+currentDate+ ' AND  Order__r.Delivery_Date__c <='+enddate;
                //queryString +=' AND Status__c != \'Confirmed\'';
                if(Status !=null)
                {

                    if(Status == 'Confirmed')
                    {
                        queryString +=' AND Status__c = \'Confirmed\'';
                    }
                    else if(Status == 'Partial')
                    {
                        queryString +=' AND Status__c = \'Partial\'';
                    }
                    else
                    {
                        queryString +=' AND Status__c = \'Confirmed\'';
                    }
                }
                else
                {
                    queryString +=' AND Status__c != \'Confirmed\'';
                }
            }
            else if( !string.isBlank(currentDate) && !string.isBlank(enddate))
            {
                queryString +=' AND Order__r.Delivery_Date__c >='+currentDate+ ' AND  Order__r.Delivery_Date__c <='+enddate;
                //queryString +=' AND Status__c != \'Confirmed\'';
                if(Status !=null)
                {
                    if(Status == 'Confirmed')
                    {
                        queryString +=' AND Status__c = \'Confirmed\'';
                    }
                    else if(Status == 'Partial')
                    {
                        queryString +=' AND Status__c = \'Partial\'';
                    }
                    else
                    {
                        queryString +=' AND Status__c = \'Confirmed\'';
                    }
                }
                else
                {
                    queryString +=' AND Status__c != \'Confirmed\'';
                }
            }
            else if(!string.isBlank(currentDate) && !string.isBlank(accountName))
            {
                queryString +=' AND Order__r.Account__r.Name like \''+accountName+'%\'';
                queryString +=' AND Order__r.Delivery_Date__c ='+currentDate;
                // queryString +=' AND Status__c != \'Confirmed\'';
                if(Status !=null)
                {
                    if(Status == 'Confirmed')
                    {
                        queryString +=' AND Status__c = \'Confirmed\'';
                    }
                    else if(Status == 'Partial')
                    {
                        queryString +=' AND Status__c = \'Partial\'';
                    }
                    else
                    {
                        queryString +=' AND Status__c = \'Confirmed\'';
                    }
                }
                else
                {
                    queryString +=' AND Status__c != \'Confirmed\'';
                }
            }
            else if(!string.isBlank(currentDate))
            {
                queryString +=' AND Order__r.Delivery_Date__c ='+currentDate;
                // queryString +=' AND Status__c != \'Confirmed\'';
                if(Status !=null)
                {
                    if(Status == 'Confirmed')
                    {
                        queryString +=' AND Status__c = \'Confirmed\'';
                    }
                    else if(Status == 'Partial')
                    {
                        queryString +=' AND Status__c = \'Partial\'';
                    }
                    else
                    {
                        queryString +=' AND Status__c = \'Confirmed\'';
                    }
                }
                else
                {
                    queryString +=' AND Status__c != \'Confirmed\'';
                }
            }
        }
        queryString +=' ORDER BY Flower_Variety__r.Flower_Length__c';

        for(Order_Product__c orderProd: Database.query(queryString))
        {
            if(orderProd.Flower_Variety__r.Default_Bucket_Size__c!=null)
            {
                flowerNames.add(orderProd.Variety_Name__c+'%');
            }
            stockinid.add(orderProd.Forecast_Stock_in__c);
            inventForecastId.add(orderProd.Forecast_Inventory__c);

            //deliveryWeek.add(weekOfMonth(orderProd.Order__r.Delivery_Date__c));
            prodId.add(orderProd.Productid__c);
            flowerprodIds.add(orderProd.Flower_Variety__c);
            flowerCode.add(orderProd.Sleeve_Type__r.Flower_Code__c);
            flowerCode.add(orderProd.Flower_Food__r.Flower_Code__c);
            orderProducts.add(orderProd);
            AccountIds.add(orderProd.Order__r.Account__c);
        }
        set<Id> invId = new set<Id>();
        for(Inventory__c inventories:[SELECT Id, Farm__c, Flower_Variety__c,Product__c,Reserved_Quantity__c,Available_Quantity__c FROM Inventory__c WHERE  Product__c in :prodId  AND Type__c ='Forecasting' AND Farm__c=:farm])
        {
            invId.add(inventories.Id);
            if(mapInventory.get(inventories.Farm__c+'_'+inventories.Product__c)==null)
            {
                mapInventory.put(inventories.Farm__c+'_'+inventories.Product__c, new list<Inventory__c>());
            }
            mapInventory.get(inventories.Farm__c+'_'+inventories.Product__c).add(inventories);
        }
        map<Id,set<Id>> mapSleeves = new map<Id,set<Id>>();
        map<Id,set<Id>> mapFlowerfood = new map<Id,set<Id>>();
        map<Id,set<Id>> mapBoxes = new map<Id,set<Id>>();
        map<Id,set<Id>> mapTags = new map<Id,set<Id>>();
        for(Account_Consumable__c accConsum:[SELECT Id,Account__c, Consumable__c,Consumable__r.Family__c,Consumable__r.Name FROM Account_Consumable__c WHERE Account__c IN:AccountIds])
        {
            if(accConsum.Consumable__r.Family__c.contains('Sleeves'))
            {
                if(mapSleeves.get(accConsum.Account__c)!=null)
                {
                    mapSleeves.put(accConsum.Account__c, new set<Id>());
                }
                mapSleeves.get(accConsum.Account__c).add(accConsum.Consumable__c);
            }
            else if(accConsum.Consumable__r.Family__c.contains('Flower Food'))
            {
                if(mapFlowerfood.get(accConsum.Account__c)!=null)
                {
                    mapFlowerfood.put(accConsum.Account__c, new set<Id>());
                }
                mapFlowerfood.get(accConsum.Account__c).add(accConsum.Consumable__c);
            }
            else if(accConsum.Consumable__r.Family__c.contains('Boxes'))
            {
                if(mapBoxes.get(accConsum.Account__c)!=null)
                {
                    mapBoxes.put(accConsum.Account__c, new set<Id>());
                }
                mapBoxes.get(accConsum.Account__c).add(accConsum.Consumable__c);
            }
            else if(accConsum.Consumable__r.Family__c.contains('Tag'))
            {
                if(mapTags.get(accConsum.Account__c)!=null)
                {
                    mapTags.put(accConsum.Account__c, new set<Id>());
                }
                mapTags.get(accConsum.Account__c).add(accConsum.Consumable__c);
            }

        }
        for(Stock_Management__c stckMngnt:[SELECT Id, Quantity__c, Flower_Code__c,Warehouse__c FROM Stock_Management__c WHERE Flower_Code__c IN:flowerCode AND Warehouse__c Like 'PH%' AND Flower_Code__c like 'PC%' AND Farm_Name__c =:farm])
        {
            mapStockAtHand.put(stckMngnt.Flower_Code__c, stckMngnt.Quantity__c);
        }
        system.debug('=============================>'+inventForecastId+ 'Farm'+farm+ ' '+Date.valueOf(currentDate).addDays(-2));
        for(AggregateResult stckIn:[SELECT Product__c, Farm__c,Flower_Variety__c,SUM(Overall_Available_Quantity__c) qty FROM Stock_In__c
        WHERE  Inventory__r.Type__c = 'Warm Room' AND Flower_Variety__c in :flowerprodIds  AND Overall_Available_Quantity__c > 0
        AND CreatedDate  = LAST_N_DAYS:7 AND CreatedDate <: system.today().addDays(-3) AND Farm__c=:farm
        GROUP BY Flower_Variety__c,Product__c, Farm__c
        ])
        {
            mapWarmStockQty.put((Id)stckIn.get('Flower_Variety__c'),(Decimal)stckIn.get('qty'));
        }
        for(AggregateResult Agskn:[SELECT Product__c,Flower_Variety__c, Farm__c, SUM(HQ_Reserved_Quantity__c) HQ_Reserved_Quantity__c,SUM(Reserved_Quantity__c) Reserved_Quantity__c, SUM(Available_Qauntity__c) Available_Qauntity__c,SUM(HQ_Available_Quantity__c) HQ_Available_Quantity__c FROM stock_In__c
        WHERE Inventory__c IN: inventForecastId AND Inventory__r.Type__c = 'Forecasting' AND Farm__c=:farm  AND Forecast_Date__c =: Date.valueOf(currentDate).addDays(-2) GROUP BY Product__c,Flower_Variety__c, Farm__c ])
        {
            mapForcastQty.put((String)Agskn.get('Farm__c')+'_'+(String)Agskn.get('Product__c'),(Decimal)Agskn.get('Available_Qauntity__c'));
            mapForecastReserve.put((String)Agskn.get('Farm__c')+'_'+(String)Agskn.get('Product__c'),(Decimal)Agskn.get('Reserved_Quantity__c'));
            /*if(mapStockins.get(skn.Flower_Variety__c)==null)
            {
                mapStockins.put(skn.Flower_Variety__c, new list<stock_In__c>());
            }
            mapStockins.get(skn.Flower_Variety__c).add(skn);*/

            mapStockins.put((String)Agskn.get('Flower_Variety__c'),Agskn);
        }
        system.debug('=========================>'+mapStockins);
        for(stock_In__c skn:[SELECT Product__c, Farm__c, HQ_Reserved_Quantity__c,Variety__c,Reserved_Quantity__c,Available_Qauntity__c,HQ_Available_Quantity__c FROM stock_In__c
        WHERE Product__r.Name LIke:flowerNames AND Flower_Length__c = 80 AND Inventory__r.Type__c = 'Forecasting' AND Farm__c=:farm  AND Forecast_Date__c =: Date.valueOf(currentDate) ])
        {
            mapMaxLengthForcatQty.put(skn.Farm__c+'_'+skn.Variety__c,skn.Available_Qauntity__c);
        }
        system.debug('======================>'+mapMaxLengthForcatQty);
        for(Order_Product__c ordPrd:orderProducts)
        {
            String oppName ='';
            String mixedorder  = '';
            if(ordPrd.isRainbow__c && !ordPrd.isMixed__c)
            {
                oppName = ordPrd.Opportunity__r.Name+' Boxes '+ordPrd.Number_Of_Boxes__r.Boxes__c+' Bunch '+ordPrd.Bunch_Number__c;
                mixedorder = ordPrd.Opportunity__r.Name+' Boxes '+ordPrd.Number_Of_Boxes__r.Boxes__c+' Bunch '+ordPrd.Bunch_Number__c;
            }
            else if(ordPrd.isMixed__c && !ordPrd.isRainbow__c)
            {
                oppName = ordPrd.Opportunity__r.Name+' Boxes '+ordPrd.Number_Of_Boxes__r.Boxes__c;
                mixedorder = ordPrd.Opportunity__r.Name+' Boxes '+ordPrd.Number_Of_Boxes__c+'_'+ordPrd.Number_Of_Boxes__r.Boxes__c;
            }
            else
            {
                oppName = ordPrd.Opportunity__r.Name;
                mixedorder = ordPrd.Opportunity__r.Name;
            }
            if(mapStockins.containsKey(ordPrd.Flower_Variety__c))
            {

                AggregateResult skn = mapStockins.get(ordPrd.Flower_Variety__c);
                Decimal totalStock = (Decimal)skn.get('Available_Qauntity__c');
                if(mapWarmStockQty.containsKey(ordPrd.Flower_Variety__c))
                {
                    totalStock = totalStock + mapWarmStockQty.get(ordPrd.Flower_Variety__c);
                }

                wrapOrderProds.add(new wrapOrderProduct(ordPrd, totalStock, (Decimal)skn.get('Reserved_Quantity__c') ,
                        ordPrd.Id,mapStockAtHand.get(ordPrd.Flower_Food__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Sleeve_Type__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Box_Type__r.Flower_Code__c),
                        mapSleeves.get(ordPrd.Order__r.Account__c),
                        mapFlowerfood.get(ordPrd.Order__r.Account__c),
                        mapBoxes.get(ordPrd.Order__r.Account__c),
                        mapTags.get(ordPrd.Order__r.Account__c)));
                if(maporderproduct.get(oppName)==null)
                {
                    maporderproduct.put(oppName, new map<String,list<wrapOrderProduct>>());
                }
                if(maporderproduct.get(oppName).get(mixedorder)==null)
                {
                    maporderproduct.get(oppName).put(mixedorder, new list<wrapOrderProduct>());
                }
                Decimal totalForecastStck = 0;
                system.debug('===================>'+ordPrd.Flower_Variety__r.Default_Bucket_Size__c);
                /*if(ordPrd.Flower_Variety__r.Default_Bucket_Size__c!=null)
                {
                    if(ordPrd.Flower_Length__c < 80)
                    {
                        totalForecastStck = (Decimal)skn.get('Available_Qauntity__c');
                        totalForecastStck = totalForecastStck + (mapMaxLengthForcatQty.get(ordPrd.Farm__c+'_'+ordPrd.Variety_Name__c) !=null ? mapMaxLengthForcatQty.get(ordPrd.Farm__c+'_'+ordPrd.Variety_Name__c) : 0);
                    }
                }
                else
                {*/
                totalForecastStck = (Decimal)skn.get('Available_Qauntity__c');
                //}
                maporderproduct.get(oppName).get(mixedorder).add(new wrapOrderProduct(ordPrd, totalForecastStck,
                        (Decimal)skn.get('Reserved_Quantity__c') ,ordPrd.Id,
                        mapStockAtHand.get(ordPrd.Flower_Food__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Sleeve_Type__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Box_Type__r.Flower_Code__c),
                        mapSleeves.get(ordPrd.Order__r.Account__c),
                        mapFlowerfood.get(ordPrd.Order__r.Account__c),
                        mapBoxes.get(ordPrd.Order__r.Account__c),
                        mapTags.get(ordPrd.Order__r.Account__c)));
                if(mapOrderPerbox.get(ordPrd.Number_Of_Boxes__r.Boxes__c)==null)
                {
                    mapOrderPerbox.put(ordPrd.Number_Of_Boxes__r.Boxes__c, new list<wrapOrderProduct>());
                }
                mapOrderPerbox.get(ordPrd.Number_Of_Boxes__r.Boxes__c).add(new wrapOrderProduct(ordPrd, (Decimal)skn.get('Available_Qauntity__c'),
                        (Decimal)skn.get('Reserved_Quantity__c') ,
                        ordPrd.Id,mapStockAtHand.get(ordPrd.Flower_Food__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Sleeve_Type__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Box_Type__r.Flower_Code__c),
                        mapSleeves.get(ordPrd.Order__r.Account__c),
                        mapFlowerfood.get(ordPrd.Order__r.Account__c),
                        mapBoxes.get(ordPrd.Order__r.Account__c),
                        mapTags.get(ordPrd.Order__r.Account__c)));
                if(ordPrd.Number_Of_Boxes__c!=null)
                {
                    if(maporderproductboxes.get(ordPrd.Opportunity__r.Name)==null)
                    {
                        maporderproductboxes.put(ordPrd.Opportunity__r.Name, new map<Decimal,list<wrapOrderProduct>>());
                    }
                    if(maporderproductboxes.get(ordPrd.Opportunity__r.Name).get(ordPrd.Number_Of_Boxes__r.Boxes__c)==null)
                    {
                        maporderproductboxes.get(ordPrd.Opportunity__r.Name).put(ordPrd.Number_Of_Boxes__r.Boxes__c, new list<wrapOrderProduct>());
                    }
                    maporderproductboxes.get(ordPrd.Opportunity__r.Name).get(ordPrd.Number_Of_Boxes__r.Boxes__c).add(new wrapOrderProduct(ordPrd, (Decimal)skn.get('Available_Qauntity__c'),
                            (Decimal)skn.get('Reserved_Quantity__c'),ordPrd.Id,
                            mapStockAtHand.get(ordPrd.Flower_Food__r.Flower_Code__c),
                            mapStockAtHand.get(ordPrd.Sleeve_Type__r.Flower_Code__c),
                            mapStockAtHand.get(ordPrd.Box_Type__r.Flower_Code__c),
                            mapSleeves.get(ordPrd.Order__r.Account__c),
                            mapFlowerfood.get(ordPrd.Order__r.Account__c),
                            mapBoxes.get(ordPrd.Order__r.Account__c),
                            mapTags.get(ordPrd.Order__r.Account__c)));

                }



            }
            else
            {
                if(maporderproduct.get(oppName)==null)
                {
                    maporderproduct.put(oppName, new map<String,list<wrapOrderProduct>>());
                }
                if(maporderproduct.get(oppName).get(mixedorder)==null)
                {
                    maporderproduct.get(oppName).put(mixedorder, new list<wrapOrderProduct>());
                }
                maporderproduct.get(oppName).get(mixedorder).add(new wrapOrderProduct(ordPrd, 0, 0,ordPrd.Id,mapStockAtHand.get(ordPrd.Flower_Food__r.Flower_Code__c)
                        ,mapStockAtHand.get(ordPrd.Sleeve_Type__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Box_Type__r.Flower_Code__c),
                        mapSleeves.get(ordPrd.Order__r.Account__c),
                        mapFlowerfood.get(ordPrd.Order__r.Account__c),
                        mapBoxes.get(ordPrd.Order__r.Account__c),
                        mapTags.get(ordPrd.Order__r.Account__c)
                ));

                if(maporderproductboxes.get(ordPrd.Opportunity__r.Name)==null)
                {
                    maporderproductboxes.put(ordPrd.Opportunity__r.Name, new map<Decimal,list<wrapOrderProduct>>());
                }
                if(maporderproductboxes.get(ordPrd.Opportunity__r.Name).get(ordPrd.Number_Of_Boxes__r.Boxes__c)==null)
                {
                    maporderproductboxes.get(ordPrd.Opportunity__r.Name).put(ordPrd.Number_Of_Boxes__r.Boxes__c, new list<wrapOrderProduct>());
                }
                maporderproductboxes.get(ordPrd.Opportunity__r.Name).get(ordPrd.Number_Of_Boxes__r.Boxes__c).add(new wrapOrderProduct(ordPrd, 0, 0 ,ordPrd.Id,
                        mapStockAtHand.get(ordPrd.Flower_Food__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Sleeve_Type__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Box_Type__r.Flower_Code__c),
                        mapSleeves.get(ordPrd.Order__r.Account__c),
                        mapFlowerfood.get(ordPrd.Order__r.Account__c),
                        mapBoxes.get(ordPrd.Order__r.Account__c),
                        mapTags.get(ordPrd.Order__r.Account__c)));

            }


            orderProductsDisplay.add(ordPrd);
        }
        system.debug('GGGGGGGGGGGGGGGGGGGGGGG'+maporderproductboxes);
        getMixedOrderProd(maporderproductboxes);
        return maporderproduct;
    }


    @AuraEnabled
    public static Decimal getFulfilledBoxesPerFarm(String selectedFarm){

        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        if(String.isNotBlank(selectedFarm))
        {
            farm = selectedFarm;
        }
        Decimal sumBoxes = 0;
        if(selectedFarm!='Group'){
            for (AggregateResult result : [SELECT SUM(Quantity__c) BXS
            FROM Stock_In__c
            WHERE Farm__c = :farm
            AND Type__c = 'Export Box'
            AND CreatedDate = TODAY
            GROUP BY Order__r.Account__c, Order__r.Name]) {
                Decimal quantity = (Decimal)result.get('BXS');
                if (quantity != null) {
                    sumBoxes += quantity;
                }
            }
        }else{
            for (AggregateResult result : [SELECT SUM(Quantity__c) BXS
            FROM Stock_In__c
            WHERE
                    Type__c = 'Export Box'
                    AND CreatedDate = TODAY
            GROUP BY Order__r.Account__c, Order__r.Name]) {
                Decimal quantity = (Decimal)result.get('BXS');
                if (quantity != null) {
                    sumBoxes += quantity;
                }
            }
        }
        System.debug('The number of boxes are ========='+sumBoxes);
        return sumBoxes;
    }





    @AuraEnabled
    public static  map<String,map<string,list<wrapOrderProduct>>> getOrderProductPerFarmProcessed(String currentDate, String enddate,String Status, Id OrderId, String accountName,String selectedFarm)
    {
        System.debug('The status is '+Status);
        list<wrapOrderProduct> wrapOrderProds = new list<wrapOrderProduct>();
        //system.debug('=================================>'+deliveryWeek);
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        if(String.isNotBlank(selectedFarm))
        {
            farm = selectedFarm;
        }
        System.debug('The farm is ====>'+farm);
        map<string,list<Inventory__c>> mapInventory = new map<string,list<Inventory__c>>();
        set<Id> prodId = new set<Id>();
        set<Id> flowerprodIds = new set<Id>();
        set<Id> stockinid = new set<Id>();
        set<Id> AccountIds = new set<Id>();
        set<Id> inventForecastId = new set<Id>();
        list<Order_Product__c> orderProducts = new  list<Order_Product__c>();
        list<Order_Product__c> orderProductsDisplay = new  list<Order_Product__c>();
        set<Integer> deliveryWeek = new set<Integer>();
        set<String> flowerCode = new set<String>();
        map<String,Decimal> mapForcastQty = new map<String,Decimal>();
        map<String,Decimal> mapWarmStockQty = new map<String,Decimal>();
        map<String,Decimal> mapMaxLengthForcatQty = new map<String,Decimal>();
        map<string,Decimal> mapForecastReserve = new map<String,Decimal>();
        map<Id,AggregateResult> mapStockins = new map<Id,AggregateResult>();
        map<String,map<string,list<wrapOrderProduct>>> maporderproduct =  new map<String,map<String,list<wrapOrderProduct>>>();
        map<String,map<Decimal,list<wrapOrderProduct>>> maporderproductboxes =  new map<String,map<Decimal,list<wrapOrderProduct>>>();
        map<Decimal,list<wrapOrderProduct>> mapOrderPerbox = new map<Decimal,list<wrapOrderProduct>>();
        map<String,  decimal> mapStockAtHand = new map<String, decimal>();
        map<String,String> recordTitle = new map<String,String>();
        set<String> flowerNames = new set<String>();
        /*for(Order_Product__c orderProd:[SELECT Id,Name,Boxes__c,Bunches__c, Bunching__c,Farm__c,Length__c,Headsize__c,Farm_Quantity__c,Order__r.Type__c,
Pack_rates__c, Quantity__c,UOM__c,UnitPrice__c,Total_Stems__c,Order__c,Order__r.Special_Instruction__c,Opportunity__c,Productid__c,Comments__c,
Order__r.Account__r.Name,Order__r.Delivery_Date__c,Status__c,Current_Stock__c,Flower_Food__c,Sleeve_Type__c,Tags__c,Inventory__c,
Inventory__r.Flower_Variety__r.Length__c,Mix_Box_No__c,Forecast_Inventory__c,Number_of_Bunches__c
FROM Order_Product__c where Farm__c =:farm AND Order__r.Delivery_Date__c =:Date.valueOf(currentDate)  AND Quantity__c >0  ])
{

}*/
        String queryString= 'SELECT Id,Name,Boxes__c,Allocated_Boxes__c,Bunches__c, Bunching__c,Farm__c,Length__c,Headsize__c,Farm_Quantity__c,Order__r.Type__c,Forecast_Stock_in__c,Reminder_Date__c,	Opportunity_Product_Id__c,Description__c, '+
                'Pack_rates__c, Quantity__c,UOM__c,UnitPrice__c,Total_Stems__c,Order__c,Order__r.Owner.Email,Order__r.Special_Instruction__c,Opportunity__c,Opportunity__r.Name,Opportunity__r.Type_of_Order__c,Productid__c,Comments__c,Box_Type__c,Box_Type__r.Consumable_Stock_At_Hand__c,Box_Type__r.Flower_Code__c, '+
                'Box_Type__r.Name,Order__r.Account__r.Name,Order__r.Delivery_Date__c,Status__c,Current_Stock__c,Flower_Food__c,Flower_Food__r.Name,Flower_Food__r.Consumable_Stock_At_Hand__c,Flower_Food__r.Flower_Code__c,'+
                'Sleeve_Type__c,Sleeve_Type__r.Name,Sleeve_Type__r.Consumable_Stock_At_Hand__c,Sleeve_Type__r.Flower_Code__c,Tags__r.Consumable_Stock_At_Hand__c,Tags__c,Tags__r.Name,Inventory__c,Sleeve_Quantity__c,Number_of_Bunches__c,'+
                'Flower_Food_Quantity__c,Tags_Quantity__c,Inventory__r.Flower_Variety__r.Flower_Length__c,Mix_Box_No__c,Forecast_Inventory__c,Flower_Variety__c,Flower_Variety__r.Flower_Code__c,Number_Of_Boxes__c,'+
                'Number_Of_Boxes__r.Boxes__c,isMixedRainbow__c,Bunch_Number__c,isRainbow__c,isMixed__c,isSubstitute__c,Order__r.Account__c,Product__r.Default_Bucket_Size__c,Flower_Variety__r.Default_Bucket_Size__c,Variety_Name__c,Flower_Length__c '+
                'FROM Order_Product__c WHERE Farm__c = \''+ farm+'\'  AND Quantity__c >'+0 +' AND Opportunity__r.StageName != \'Cancelled\' ';


        if(OrderId!=null)
        {

            queryString +=' AND Order__c = \''+OrderId+'\'';
            if(Status !=null)
            {
                if(Status == 'Confirmed')
                {
                    queryString +=' AND Status__c = \'Confirmed\'';
                    queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                }
                else if(Status == 'Partial')
                {
                    queryString +=' AND Status__c = \'Partial\'';
                    queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                }
                else
                {
                    queryString +=' AND Status__c = \'Confirmed\'';
                    queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                }

            }
            else
            {
                queryString +=' AND Status__c != \'Confirmed\'';
                queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
            }
        }
        else
        {

            if( !string.isBlank(currentDate) && !string.isBlank(enddate) && !string.isBlank(accountName))
            {
                queryString +=' AND Order__r.Account__r.Name like \''+accountName+'%\'';
                queryString +=' AND Order__r.Delivery_Date__c >='+currentDate+ ' AND  Order__r.Delivery_Date__c <='+enddate;
                //queryString +=' AND Status__c != \'Confirmed\'';
                if(Status !=null)
                {

                    if(Status == 'Confirmed')
                    {
                        queryString +=' AND Status__c = \'Confirmed\'';
                        queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                    }
                    else if(Status == 'Partial')
                    {
                        queryString +=' AND Status__c = \'Partial\'';
                        queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                    }
                    else
                    {
                        queryString +=' AND Status__c = \'Confirmed\'';
                        queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                    }
                }
                else
                {
                    queryString +=' AND Status__c != \'Confirmed\'';
                    queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                }
            }
            else if( !string.isBlank(currentDate) && !string.isBlank(enddate))
            {
                queryString +=' AND Order__r.Delivery_Date__c >='+currentDate+ ' AND  Order__r.Delivery_Date__c <='+enddate;
                //queryString +=' AND Status__c != \'Confirmed\'';
                if(Status !=null)
                {
                    if(Status == 'Confirmed')
                    {
                        queryString +=' AND Status__c = \'Confirmed\'';
                        queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                    }
                    else if(Status == 'Partial')
                    {
                        queryString +=' AND Status__c = \'Partial\'';
                        queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                    }
                    else
                    {
                        queryString +=' AND Status__c = \'Confirmed\'';
                        queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                    }
                }
                else
                {
                    queryString +=' AND Status__c != \'Confirmed\'';
                    queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                }
            }
            else if(!string.isBlank(currentDate) && !string.isBlank(accountName))
            {
                queryString +=' AND Order__r.Account__r.Name like \''+accountName+'%\'';
                queryString +=' AND Order__r.Delivery_Date__c ='+currentDate;
                // queryString +=' AND Status__c != \'Confirmed\'';
                if(Status !=null)
                {
                    if(Status == 'Confirmed')
                    {
                        queryString +=' AND Status__c = \'Confirmed\'';
                        queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                    }
                    else if(Status == 'Partial')
                    {
                        queryString +=' AND Status__c = \'Partial\'';
                        queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                    }
                    else
                    {
                        queryString +=' AND Status__c = \'Confirmed\'';
                        queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                    }
                }
                else
                {
                    queryString +=' AND Status__c != \'Confirmed\'';
                    queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                }
            }
            else if(!string.isBlank(currentDate))
            {
                queryString +=' AND Order__r.Delivery_Date__c ='+currentDate;
                // queryString +=' AND Status__c != \'Confirmed\'';
                if(Status !=null)
                {
                    if(Status == 'Confirmed')
                    {
                        queryString +=' AND Status__c = \'Confirmed\'';
                        queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                    }
                    else if(Status == 'Partial')
                    {
                        queryString +=' AND Status__c = \'Partial\'';
                        queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                    }
                    else
                    {
                        queryString +=' AND Status__c = \'Confirmed\'';
                        queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                    }
                }
                else
                {
                    queryString +=' AND Status__c != \'Confirmed\'';
                    queryString += ' AND Processing_Status__c = \'Awaiting Delivery\'';
                }
            }
        }
        queryString +=' ORDER BY Flower_Variety__r.Flower_Length__c ';
        for(Order_Product__c orderProd: Database.query(queryString))
        {
            if(orderProd.Flower_Variety__r.Default_Bucket_Size__c!=null)
            {
                flowerNames.add(orderProd.Variety_Name__c+'%');
            }
            stockinid.add(orderProd.Forecast_Stock_in__c);
            inventForecastId.add(orderProd.Forecast_Inventory__c);

            //deliveryWeek.add(weekOfMonth(orderProd.Order__r.Delivery_Date__c));
            prodId.add(orderProd.Productid__c);
            flowerprodIds.add(orderProd.Flower_Variety__c);
            flowerCode.add(orderProd.Sleeve_Type__r.Flower_Code__c);
            flowerCode.add(orderProd.Flower_Food__r.Flower_Code__c);
            orderProducts.add(orderProd);
            AccountIds.add(orderProd.Order__r.Account__c);
        }
        set<Id> invId = new set<Id>();
        for(Inventory__c inventories:[SELECT Id, Farm__c, Flower_Variety__c,Product__c,Reserved_Quantity__c,Available_Quantity__c FROM Inventory__c WHERE  Product__c in :prodId  AND Type__c ='Export Store' AND Farm__c=:farm])
        {
            invId.add(inventories.Id);
            if(mapInventory.get(inventories.Farm__c+'_'+inventories.Product__c)==null)
            {
                mapInventory.put(inventories.Farm__c+'_'+inventories.Product__c, new list<Inventory__c>());
            }
            mapInventory.get(inventories.Farm__c+'_'+inventories.Product__c).add(inventories);
        }
        map<Id,set<Id>> mapSleeves = new map<Id,set<Id>>();
        map<Id,set<Id>> mapFlowerfood = new map<Id,set<Id>>();
        map<Id,set<Id>> mapBoxes = new map<Id,set<Id>>();
        map<Id,set<Id>> mapTags = new map<Id,set<Id>>();
        for(Account_Consumable__c accConsum:[SELECT Id,Account__c, Consumable__c,Consumable__r.Family__c,Consumable__r.Name FROM Account_Consumable__c WHERE Account__c IN:AccountIds])
        {
            if(accConsum.Consumable__r.Family__c.contains('Sleeves'))
            {
                if(mapSleeves.get(accConsum.Account__c)!=null)
                {
                    mapSleeves.put(accConsum.Account__c, new set<Id>());
                }
                mapSleeves.get(accConsum.Account__c).add(accConsum.Consumable__c);
            }
            else if(accConsum.Consumable__r.Family__c.contains('Flower Food'))
            {
                if(mapFlowerfood.get(accConsum.Account__c)!=null)
                {
                    mapFlowerfood.put(accConsum.Account__c, new set<Id>());
                }
                mapFlowerfood.get(accConsum.Account__c).add(accConsum.Consumable__c);
            }
            else if(accConsum.Consumable__r.Family__c.contains('Boxes'))
            {
                if(mapBoxes.get(accConsum.Account__c)!=null)
                {
                    mapBoxes.put(accConsum.Account__c, new set<Id>());
                }
                mapBoxes.get(accConsum.Account__c).add(accConsum.Consumable__c);
            }
            else if(accConsum.Consumable__r.Family__c.contains('Tag'))
            {
                if(mapTags.get(accConsum.Account__c)!=null)
                {
                    mapTags.put(accConsum.Account__c, new set<Id>());
                }
                mapTags.get(accConsum.Account__c).add(accConsum.Consumable__c);
            }

        }
        for(Stock_Management__c stckMngnt:[SELECT Id, Quantity__c, Flower_Code__c,Warehouse__c FROM Stock_Management__c WHERE Flower_Code__c IN:flowerCode AND Warehouse__c Like 'PH%' AND Flower_Code__c like 'PC%' AND Farm_Name__c =:farm])
        {
            mapStockAtHand.put(stckMngnt.Flower_Code__c, stckMngnt.Quantity__c);
        }
        system.debug('=============================>'+inventForecastId+ 'Farm'+farm+ ' '+Date.valueOf(currentDate).addDays(-2));
        for(AggregateResult stckIn:[SELECT Product__c, Farm__c,Flower_Variety__c,SUM(Overall_Available_Quantity__c) qty FROM Stock_In__c
        WHERE  Inventory__r.Type__c = 'Export Store' AND Flower_Variety__c in :flowerprodIds  AND Overall_Available_Quantity__c > 0
        AND CreatedDate  = LAST_N_DAYS:7 AND CreatedDate <: system.today().addDays(-3) AND Farm__c=:farm
        GROUP BY Flower_Variety__c,Product__c, Farm__c
        ])
        {
            mapWarmStockQty.put((Id)stckIn.get('Flower_Variety__c'),(Decimal)stckIn.get('qty'));
        }
        for(AggregateResult Agskn:[SELECT Product__c,Flower_Variety__c, Farm__c, SUM(HQ_Reserved_Quantity__c) HQ_Reserved_Quantity__c,SUM(Reserved_Quantity__c) Reserved_Quantity__c, SUM(Available_Qauntity__c) Available_Qauntity__c,SUM(HQ_Available_Quantity__c) HQ_Available_Quantity__c FROM stock_In__c
        WHERE Inventory__c IN: inventForecastId AND Inventory__r.Type__c = 'Export Store' AND Farm__c=:farm  AND Forecast_Date__c =: Date.valueOf(currentDate).addDays(-2) GROUP BY Product__c,Flower_Variety__c, Farm__c ])
        {
            mapForcastQty.put((String)Agskn.get('Farm__c')+'_'+(String)Agskn.get('Product__c'),(Decimal)Agskn.get('Available_Qauntity__c'));
            mapForecastReserve.put((String)Agskn.get('Farm__c')+'_'+(String)Agskn.get('Product__c'),(Decimal)Agskn.get('Reserved_Quantity__c'));
            /*if(mapStockins.get(skn.Flower_Variety__c)==null)
            {
                mapStockins.put(skn.Flower_Variety__c, new list<stock_In__c>());
            }
            mapStockins.get(skn.Flower_Variety__c).add(skn);*/

            mapStockins.put((String)Agskn.get('Flower_Variety__c'),Agskn);
        }
        system.debug('=========================>'+mapStockins);
        for(stock_In__c skn:[SELECT Product__c, Farm__c, HQ_Reserved_Quantity__c,Variety__c,Reserved_Quantity__c,Available_Qauntity__c,HQ_Available_Quantity__c FROM stock_In__c
        WHERE Product__r.Name LIke:flowerNames AND Flower_Length__c = 80 AND Inventory__r.Type__c = 'Forecasting' AND Farm__c=:farm  AND Forecast_Date__c =: Date.valueOf(currentDate) ])
        {
            mapMaxLengthForcatQty.put(skn.Farm__c+'_'+skn.Variety__c,skn.Available_Qauntity__c);
        }
        system.debug('======================>'+mapMaxLengthForcatQty);
        for(Order_Product__c ordPrd:orderProducts)
        {
            String oppName ='';
            String mixedorder  = '';
            if(ordPrd.isRainbow__c && !ordPrd.isMixed__c)
            {
                oppName = ordPrd.Opportunity__r.Name+' Boxes '+ordPrd.Number_Of_Boxes__r.Boxes__c+' Bunch '+ordPrd.Bunch_Number__c;
                mixedorder = ordPrd.Opportunity__r.Name+' Boxes '+ordPrd.Number_Of_Boxes__r.Boxes__c+' Bunch '+ordPrd.Bunch_Number__c;
            }
            else if(ordPrd.isMixed__c && !ordPrd.isRainbow__c)
            {
                oppName = ordPrd.Opportunity__r.Name+' Boxes '+ordPrd.Number_Of_Boxes__r.Boxes__c;
                mixedorder = ordPrd.Opportunity__r.Name+' Boxes '+ordPrd.Number_Of_Boxes__c+'_'+ordPrd.Number_Of_Boxes__r.Boxes__c;
            }
            else
            {
                oppName = ordPrd.Opportunity__r.Name;
                mixedorder = ordPrd.Opportunity__r.Name;
            }
            if(mapStockins.containsKey(ordPrd.Flower_Variety__c))
            {

                AggregateResult skn = mapStockins.get(ordPrd.Flower_Variety__c);
                Decimal totalStock = (Decimal)skn.get('Available_Qauntity__c');
                if(mapWarmStockQty.containsKey(ordPrd.Flower_Variety__c))
                {
                    totalStock = totalStock + mapWarmStockQty.get(ordPrd.Flower_Variety__c);
                }

                wrapOrderProds.add(new wrapOrderProduct(ordPrd, totalStock, (Decimal)skn.get('Reserved_Quantity__c') ,
                        ordPrd.Id,mapStockAtHand.get(ordPrd.Flower_Food__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Sleeve_Type__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Box_Type__r.Flower_Code__c),
                        mapSleeves.get(ordPrd.Order__r.Account__c),
                        mapFlowerfood.get(ordPrd.Order__r.Account__c),
                        mapBoxes.get(ordPrd.Order__r.Account__c),
                        mapTags.get(ordPrd.Order__r.Account__c)));
                if(maporderproduct.get(oppName)==null)
                {
                    maporderproduct.put(oppName, new map<String,list<wrapOrderProduct>>());
                }
                if(maporderproduct.get(oppName).get(mixedorder)==null)
                {
                    maporderproduct.get(oppName).put(mixedorder, new list<wrapOrderProduct>());
                }
                Decimal totalForecastStck = 0;
                system.debug('===================>'+ordPrd.Flower_Variety__r.Default_Bucket_Size__c);
                /*if(ordPrd.Flower_Variety__r.Default_Bucket_Size__c!=null)
                {
                    if(ordPrd.Flower_Length__c < 80)
                    {
                        totalForecastStck = (Decimal)skn.get('Available_Qauntity__c');
                        totalForecastStck = totalForecastStck + (mapMaxLengthForcatQty.get(ordPrd.Farm__c+'_'+ordPrd.Variety_Name__c) !=null ? mapMaxLengthForcatQty.get(ordPrd.Farm__c+'_'+ordPrd.Variety_Name__c) : 0);
                    }
                }
                else
                {*/
                totalForecastStck = (Decimal)skn.get('Available_Qauntity__c');
                //}
                maporderproduct.get(oppName).get(mixedorder).add(new wrapOrderProduct(ordPrd, totalForecastStck,
                        (Decimal)skn.get('Reserved_Quantity__c') ,ordPrd.Id,
                        mapStockAtHand.get(ordPrd.Flower_Food__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Sleeve_Type__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Box_Type__r.Flower_Code__c),
                        mapSleeves.get(ordPrd.Order__r.Account__c),
                        mapFlowerfood.get(ordPrd.Order__r.Account__c),
                        mapBoxes.get(ordPrd.Order__r.Account__c),
                        mapTags.get(ordPrd.Order__r.Account__c)));
                if(mapOrderPerbox.get(ordPrd.Number_Of_Boxes__r.Boxes__c)==null)
                {
                    mapOrderPerbox.put(ordPrd.Number_Of_Boxes__r.Boxes__c, new list<wrapOrderProduct>());
                }
                mapOrderPerbox.get(ordPrd.Number_Of_Boxes__r.Boxes__c).add(new wrapOrderProduct(ordPrd, (Decimal)skn.get('Available_Qauntity__c'),
                        (Decimal)skn.get('Reserved_Quantity__c') ,
                        ordPrd.Id,mapStockAtHand.get(ordPrd.Flower_Food__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Sleeve_Type__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Box_Type__r.Flower_Code__c),
                        mapSleeves.get(ordPrd.Order__r.Account__c),
                        mapFlowerfood.get(ordPrd.Order__r.Account__c),
                        mapBoxes.get(ordPrd.Order__r.Account__c),
                        mapTags.get(ordPrd.Order__r.Account__c)));
                if(ordPrd.Number_Of_Boxes__c!=null)
                {
                    if(maporderproductboxes.get(ordPrd.Opportunity__r.Name)==null)
                    {
                        maporderproductboxes.put(ordPrd.Opportunity__r.Name, new map<Decimal,list<wrapOrderProduct>>());
                    }
                    if(maporderproductboxes.get(ordPrd.Opportunity__r.Name).get(ordPrd.Number_Of_Boxes__r.Boxes__c)==null)
                    {
                        maporderproductboxes.get(ordPrd.Opportunity__r.Name).put(ordPrd.Number_Of_Boxes__r.Boxes__c, new list<wrapOrderProduct>());
                    }
                    maporderproductboxes.get(ordPrd.Opportunity__r.Name).get(ordPrd.Number_Of_Boxes__r.Boxes__c).add(new wrapOrderProduct(ordPrd, (Decimal)skn.get('Available_Qauntity__c'),
                            (Decimal)skn.get('Reserved_Quantity__c'),ordPrd.Id,
                            mapStockAtHand.get(ordPrd.Flower_Food__r.Flower_Code__c),
                            mapStockAtHand.get(ordPrd.Sleeve_Type__r.Flower_Code__c),
                            mapStockAtHand.get(ordPrd.Box_Type__r.Flower_Code__c),
                            mapSleeves.get(ordPrd.Order__r.Account__c),
                            mapFlowerfood.get(ordPrd.Order__r.Account__c),
                            mapBoxes.get(ordPrd.Order__r.Account__c),
                            mapTags.get(ordPrd.Order__r.Account__c)));

                }



            }
            else
            {
                if(maporderproduct.get(oppName)==null)
                {
                    maporderproduct.put(oppName, new map<String,list<wrapOrderProduct>>());
                }
                if(maporderproduct.get(oppName).get(mixedorder)==null)
                {
                    maporderproduct.get(oppName).put(mixedorder, new list<wrapOrderProduct>());
                }
                maporderproduct.get(oppName).get(mixedorder).add(new wrapOrderProduct(ordPrd, 0, 0,ordPrd.Id,mapStockAtHand.get(ordPrd.Flower_Food__r.Flower_Code__c)
                        ,mapStockAtHand.get(ordPrd.Sleeve_Type__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Box_Type__r.Flower_Code__c),
                        mapSleeves.get(ordPrd.Order__r.Account__c),
                        mapFlowerfood.get(ordPrd.Order__r.Account__c),
                        mapBoxes.get(ordPrd.Order__r.Account__c),
                        mapTags.get(ordPrd.Order__r.Account__c)
                ));

                if(maporderproductboxes.get(ordPrd.Opportunity__r.Name)==null)
                {
                    maporderproductboxes.put(ordPrd.Opportunity__r.Name, new map<Decimal,list<wrapOrderProduct>>());
                }
                if(maporderproductboxes.get(ordPrd.Opportunity__r.Name).get(ordPrd.Number_Of_Boxes__r.Boxes__c)==null)
                {
                    maporderproductboxes.get(ordPrd.Opportunity__r.Name).put(ordPrd.Number_Of_Boxes__r.Boxes__c, new list<wrapOrderProduct>());
                }
                maporderproductboxes.get(ordPrd.Opportunity__r.Name).get(ordPrd.Number_Of_Boxes__r.Boxes__c).add(new wrapOrderProduct(ordPrd, 0, 0 ,ordPrd.Id,
                        mapStockAtHand.get(ordPrd.Flower_Food__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Sleeve_Type__r.Flower_Code__c),
                        mapStockAtHand.get(ordPrd.Box_Type__r.Flower_Code__c),
                        mapSleeves.get(ordPrd.Order__r.Account__c),
                        mapFlowerfood.get(ordPrd.Order__r.Account__c),
                        mapBoxes.get(ordPrd.Order__r.Account__c),
                        mapTags.get(ordPrd.Order__r.Account__c)));

            }


            orderProductsDisplay.add(ordPrd);
        }
        system.debug('GGGGGGGGGGGGGGGGGGGGGGG'+maporderproductboxes);
        getMixedOrderProd(maporderproductboxes);
        return maporderproduct;
    }
    @AuraEnabled
    public static map<String,map<Decimal,list<wrapOrderProduct>>> getMixedOrderProd(map<String,map<Decimal,list<wrapOrderProduct>>> mapOrderProduct)
    {

        return mapOrderProduct;
    }

    @AuraEnabled
    public static map<String,map<string,list<wrapOrderProduct>>> updateOrderProducts(list<Order_Product__c> orderProds,String currentDate, String enddate,String Status, String ConfirmStatus )
    {
        list<wrapOrderProduct> wrapOrderProds = new list<wrapOrderProduct>();
        set<Id> prodId = new set<Id>();
        set<Id> invId = new set<Id>();
        list<Order_Product__c> orderProducts = new  list<Order_Product__c>();
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        map<string,list<Inventory__c>> mapInventory = new map<string,list<Inventory__c>>();
        map<Id,list<stock_In__c>> mapStockins = new map<Id,list<stock_In__c>>();
        map<String,map<string, list<Order_product__c>>> mapOrderProducts = new map<String,map<String, list<Order_product__c>>>();

        set<Id> stockinid = new set<Id>();
        try
        {
            for(Order_Product__c orderProd:orderProds)
            {
                stockinid.add(orderProd.Forecast_Stock_in__c);
                if(orderProd.Farm_Quantity__c == orderProd.Quantity__c)
                {
                    orderProd.Status__c = 'Confirmed';
                }
                if(orderProd.Farm_Quantity__c > orderProd.Quantity__c)
                {
                    orderProd.Status__c = 'Confirmed';
                }
                if(orderProd.Farm_Quantity__c > 0 && orderProd.Farm_Quantity__c < orderProd.Quantity__c )
                {
                    orderProd.Status__c = 'Partial';
                }
                if(orderProd.Farm_Quantity__c == 0 )
                {
                    orderProd.Status__c = 'Not available';
                }
                if(orderProd.Allocated_Quantity__c!=null && orderProd.Allocated_Quantity__c!=orderProd.Farm_Quantity__c)
                {
                    orderProd.Allocated_Quantity__c = orderProd.Farm_Quantity__c;
                }
                orderProd.Processing_Status__c = 'Farm Confirmation';
                prodId.add(orderProd.Productid__c);
                invId.add(orderProd.Forecast_Inventory__c);
                orderProducts.add(orderProd);
                if(mapOrderProducts.get(orderProd.Opportunity__r.Name)==null)
                {
                    mapOrderProducts.put(orderProd.Opportunity__r.Name,new map<String, list<Order_Product__c>>());
                }
                if(mapOrderProducts.get(orderProd.Opportunity__r.Name).get(orderProd.Opportunity__r.Type_of_Order__c)==null)
                {
                    mapOrderProducts.get(orderProd.Opportunity__r.Name).put(orderProd.Opportunity__r.Type_of_Order__c,new list<Order_Product__c>());
                }
                mapOrderProducts.get(orderProd.Opportunity__r.Name).get(orderProd.Opportunity__r.Type_of_Order__c).add(orderProd);

            }
            list<Database.saveResult> uprcd = Database.update(orderProducts, true);
            list<String> emailAddress = new list<String>();
            emailAddress.add('marketing@sianroses.co.ke');
            List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
            for(String opp:mapOrderProducts.keySet())
            {
                string msg='Dear Marketing, <br />'+
                        'The following Order: '+opp+' has been '+ConfirmStatus+' by the farm.';
                String emailMessage = '<table border="1"><thead><tr>';
                emailMessage += '<th>Farm Name</th>';
                emailMessage += '<th>Product Variety</th>';
                emailMessage += '<th>Bunching</th>';
                emailMessage += '<th>Pack Rate</th>';
                emailMessage += '<th>Boxes</th>';
                emailMessage += '<th>Total Stems</th>';
                emailMessage += '<th>Sales Price</th>';
                emailMessage += '</tr></thead>';
                String prodRecords = '<table border="1"><thead><tr><th>Variety</th><th>Ordered Qty</th><th>Confirmed Qty</th><th>Status</th><th>Farm</th><th>Type</th></tr></thead><tbody>';
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                for(String typ:mapOrderProducts.get(opp).keySet())
                {
                    if(typ!='Auction')
                    {
                         Order_Product__c orderprd = mapOrderProducts.get(opp).get(typ)[0];
                        if(orderprd.isRainbow__c || orderprd.isMixed__c){
                            emailMessage += '<tr><td colspan="3">Number of Boxes: '+orderprd.Number_Of_Boxes__r.Boxes__c+'</td></tr>';
                        }
                        for(Order_Product__c orderprod:mapOrderProducts.get(opp).get(typ))
                        {
                            if(orderprod.Order__r.Owner.Email!=null)
                            {
                                emailAddress.add(orderprod.Order__r.Owner.Email);
                            }
                            String orderType = orderprod.isRainbow__c ? 'RAINBOW ORDER' :orderprod.isMixed__c ? 'MIXED ORDER': '';
                            emailMessage += '<tr><td>'+orderProd.Farm__c+'</td>';
                            emailMessage += '<td>'+orderprod.Name+'</td>';
                            emailMessage += '<td>'+orderprod.Bunching__c+'</td>';
                            emailMessage += '<td>'+orderprod.Pack_rates__c+'</td>';
                            emailMessage += '<td>'+orderprod.Boxes__c+'</td>';
                            emailMessage += '<td>'+orderprod.Farm_Quantity__c+'</td>';
                            emailMessage += '<td>'+orderprod.UnitPrice__c+'</td></tr>';
                            prodRecords += '<tr><td>'+orderprod.Name+'</td><td>'+orderprod.Quantity__c+'</td><td>'+orderprod.Farm_Quantity__c+'</td><td>'+orderprod.Status__c+'</td><td>'+orderprod.Farm__c+'</td><td>'+orderType+'</td></tr>';
                        }
                        msg +=emailMessage; 
                        msg +='</tbody></table>';
                        /*'Click on the below link to confirm the order.<br />'+
						'Link: <a href="'+system.url.getSalesforceBaseUrl().+'">Order Management</a>';*/
                        mail.setSubject('Confirmed Orders for '+opp);
                        mail.setHtmlBody(msg);
                        mail.setToAddresses(emailAddress);
                        allmsg.add(mail);
                    }

                }

            }
            if(allmsg.size()>0)
            {
                // EMAIL_DISABLED
                if(false) {
                Messaging.sendEmail(allmsg,true);
                }
            }



        }
        catch(DMLException ex)
        {

            return null;
        }

        return  getOrderProductPerFarm(currentDate, enddate,Status,null,'','');
    }
    public class wrapOrderProduct {
        @AuraEnabled public Order_Product__c orderProduct {get; set;}
        @AuraEnabled public Decimal availableStock  {get; set;}
        @AuraEnabled public Decimal reservedStock  {get; set;}
        @AuraEnabled public Id orderProductId {get;set;}
        @AuraEnabled public Decimal flowerStock {get;set;}
        @AuraEnabled public Decimal sleeveStock {get;set;}
        @AuraEnabled public Decimal boxStock {get;set;}
        @AuraEnabled public set<Id> Sleeves{get;set;}
        @AuraEnabled public set<Id> FlowerFood{get;set;}
        @AuraEnabled public set<Id> boxes{get;set;}
        @AuraEnabled public set<Id> Tags{get;set;}

        public wrapOrderProduct(Order_Product__c ordprod, Decimal available, Decimal Reserved, Id orderProdId,Decimal flowerstk, Decimal Sleevestk, Decimal bxstck,set<Id> sleevs,set<Id> flowrFood,set<Id> box,set<Id> tag) {
            orderProduct = ordprod;
            availableStock = available;
            reservedStock = Reserved;
            orderProductId = orderProdId;
            flowerStock = flowerstk;
            sleeveStock = Sleevestk;
            boxStock = bxstck;
            Sleeves = sleevs;
            FlowerFood = flowrFood;
            boxes = box;
            Tags = tag;
        }
    }
    @AuraEnabled
    public static map<String,map<string,list<wrapOrderProduct>>>  upsertMixedRainbowRecords(Order_Product__c orderproduct,String currentDate, string mixedRainbow, Decimal numberofboxes,String mixedType)
    {
        try
        {
            //List<object> listToSave = (List<object>)JSON.deserialize(mixedRainbow, List<object>.class);
            list<Object> mixedOrder = (list<Object>) JSON.deserializeUntyped(mixedRainbow);
            list<wrapFlowerVariety> flowerVarietyWraplist= new list<wrapFlowerVariety>();
            list<Order_Product__c> ordprds = new list<Order_Product__c>();
            String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
            set<Id> flowerVarietyId= new set<Id>();
            map<Id,id> mapFlowerProductId = new map<Id,id>();
            map<Id,Id> mapInventory = new map<Id,Id>();
            map<Id,Id> mapboxes = new map<Id,Id>();
            map<Id,Id> mapBunches = new map<Id,Id>();
            map<Decimal, list<Order_Product__c>> mapBoxesAndOrderProduct = new map<Decimal, list<Order_Product__c>>();
            set<Decimal> numberofboxesEntered= new set<Decimal>();
            set<Decimal> numberofBunchesEntered= new set<Decimal>();
            map<Decimal,set<Decimal>> mapBoxesAndBunched = new map<Decimal,set<Decimal>>();
            map<Decimal,Id> mapBoxQtyAndId = new map<Decimal,Id>();
            map<Decimal,Id> mapBunchQtyAndId = new map<Decimal,Id>();
            map<Id,Id> mapOpportunityId = new map<Id,Id>();
            for(Order__c ord:[SELECT Id,OpportunityId__c FROM Order__c WHERE Id=:orderproduct.Order__c])
            {
                mapOpportunityId.put(ord.Id,ord.OpportunityId__c);
            }
            for(Integer m=0; m<mixedOrder.size(); m++)
            {
                Map<String, Object> records = (Map<String, Object>)mixedOrder[m];
                numberofboxesEntered.add((Decimal)records.get('numberofboxes'));
                numberofBunchesEntered.add((Decimal)records.get('BunchNumber'));
                if(mapBoxesAndBunched.get((Decimal)records.get('numberofboxes'))==null)
                {
                    mapBoxesAndBunched.put((Decimal)records.get('numberofboxes'),new set<Decimal>());
                }
                mapBoxesAndBunched.get((Decimal)records.get('numberofboxes')).add((Decimal)records.get('BunchNumber'));
                List<Object> fv = (List<Object>)records.get('bunchVariety');

                if(m==0 && orderproduct.Number_Of_Boxes__c==null)
                {
                    if(mixedType == 'Rainbow')
                    {

                        for(Integer x =0;x<fv.size(); x++)
                        {
                            Map<String, Object> flowers = (Map<String, Object>)fv[x];
                            map<String, object> flwrs=( map<String, object>)flowers.get('flowerVrty');
                            system.debug('=====================================================>'+flwrs);
                            if(x==0)
                            {
                                Order_Product__c orderprod = new Order_Product__c();
                                orderprod.Id = orderproduct.Id;
                                orderprod.Farm_Quantity__c = (Decimal)flwrs.get('Farm_Quantity__c');
                                orderprod.Name = (String)flwrs.get('Name');
                                orderprod.Flower_Variety__c = (Id)flwrs.get('Id');
                                orderprod.Quantity__c = (Decimal)flwrs.get('Farm_Quantity__c');
                                orderprod.Forecast_Inventory__c = (Id)records.get('inventory');
                                orderprod.Farm__c = orderproduct.Farm__c;
                                orderprod.Headsize__c = orderproduct.Headsize__c;
                                orderprod.Order__c  = orderproduct.Order__c;
                                orderprod.Opportunity__c  = orderproduct.Opportunity__c;
                                orderprod.OpportunityId__c = mapOpportunityId.get(orderproduct.Order__c);
                                orderprod.Status__c = orderproduct.Status__c;
                                orderprod.Bunching__c = (Decimal)flwrs.get('Bunching__c');
                                orderprod.Pack_rates__c = (Decimal)flwrs.get('Pack_rates__c');
                                orderprod.Product_UniqueId__c = (Id)flwrs.get('Id')+'_'+orderproduct.Farm__c;
                                orderprod.UnitPrice__c = orderproduct.UnitPrice__c;
                                orderprod.isMixedRainbow__c = true;
                                orderprod.isRainbow__c = true;
                                orderprod.Bunch_Number__c = (Decimal)records.get('BunchNumber');
                                if(mapBoxesAndOrderProduct.get((Decimal)records.get('numberofboxes'))==null)
                                {
                                    mapBoxesAndOrderProduct.put((Decimal)records.get('numberofboxes'), new list<Order_Product__c>());
                                }
                                mapBoxesAndOrderProduct.get((Decimal)records.get('numberofboxes')).add(orderprod);
                                ordprds.add(orderprod);
                            }
                            else
                            {
                                Order_Product__c orderprod = new Order_Product__c();
                                orderprod.Farm_Quantity__c = (Decimal)flwrs.get('Farm_Quantity__c');
                                orderprod.Name = (String)flwrs.get('Name');
                                orderprod.Flower_Variety__c = (Id)flwrs.get('Id');
                                orderprod.Quantity__c = (Decimal)flwrs.get('Farm_Quantity__c');
                                orderprod.Forecast_Inventory__c = (Id)records.get('inventory');
                                orderprod.Farm__c = orderproduct.Farm__c;
                                orderprod.Headsize__c = orderproduct.Headsize__c;
                                orderprod.Order__c  = orderproduct.Order__c;
                                orderprod.Opportunity__c  = orderproduct.Opportunity__c;
                                orderprod.OpportunityId__c = mapOpportunityId.get(orderproduct.Order__c);
                                orderprod.Status__c = orderproduct.Status__c;
                                orderprod.Bunching__c = (Decimal)flwrs.get('Bunching__c');
                                orderprod.Pack_rates__c = (Decimal)flwrs.get('Pack_rates__c');
                                orderprod.Product_UniqueId__c = (Id)flwrs.get('Id')+'_'+orderproduct.Farm__c;
                                orderprod.UnitPrice__c = orderproduct.UnitPrice__c;
                                orderprod.isMixedRainbow__c = true;
                                orderprod.isRainbow__c = true;
                                orderprod.Bunch_Number__c = (Decimal)records.get('BunchNumber');
                                if(mapBoxesAndOrderProduct.get((Decimal)records.get('numberofboxes'))==null)
                                {
                                    mapBoxesAndOrderProduct.put((Decimal)records.get('numberofboxes'), new list<Order_Product__c>());
                                }
                                mapBoxesAndOrderProduct.get((Decimal)records.get('numberofboxes')).add(orderprod);
                                ordprds.add(orderprod);
                            }

                        }
                    }
                    else if(mixedType == 'Mixed')
                    {
                        map<String, object> mixedFlwrs=(map<String, object>)records.get('flowerVrty');
                        system.debug('=================================>'+mixedFlwrs);
                        Order_Product__c orderprod = new Order_Product__c();
                        orderprod.Id = orderproduct.Id;
                        orderprod.Farm_Quantity__c = (Decimal)mixedFlwrs.get('Farm_Quantity__c');
                        orderprod.Name = (String)mixedFlwrs.get('Name');
                        orderprod.Flower_Variety__c = (Id)mixedFlwrs.get('Id');
                        orderprod.Quantity__c = (Decimal)mixedFlwrs.get('Farm_Quantity__c');
                        orderprod.Forecast_Inventory__c = (Id)records.get('inventory');
                        orderprod.Farm__c = orderproduct.Farm__c;
                        orderprod.Headsize__c = orderproduct.Headsize__c;
                        orderprod.Order__c  = orderproduct.Order__c;
                        orderprod.Opportunity__c  = orderproduct.Opportunity__c;
                        orderprod.OpportunityId__c = mapOpportunityId.get(orderproduct.Order__c);
                        orderprod.Status__c = orderproduct.Status__c;
                        orderprod.Bunching__c = (Decimal)mixedFlwrs.get('Bunching__c');
                        orderprod.Pack_rates__c = (Decimal)mixedFlwrs.get('Pack_rates__c');
                        orderprod.Product_UniqueId__c = (Id)mixedFlwrs.get('Id')+'_'+orderproduct.Farm__c;
                        orderprod.UnitPrice__c = orderproduct.UnitPrice__c;
                        orderprod.isMixedRainbow__c = true;
                        orderprod.isMixed__c = true;
                        if(mapBoxesAndOrderProduct.get((Decimal)records.get('numberofboxes'))==null)
                        {
                            mapBoxesAndOrderProduct.put((Decimal)records.get('numberofboxes'), new list<Order_Product__c>());
                        }
                        mapBoxesAndOrderProduct.get((Decimal)records.get('numberofboxes')).add(orderprod);
                        ordprds.add(orderprod);
                    }
                }
                else
                {
                    if(mixedType == 'Rainbow')
                    {
                        for(Integer x =0;x<fv.size(); x++)
                        {
                            Map<String, Object> flowers = (Map<String, Object>)fv[x];
                            map<String, object> flwrs=( map<String, object>)flowers.get('flowerVrty');
                            Order_Product__c orderprd = new Order_Product__c();
                            orderprd.Name =(String)flwrs.get('Name');
                            orderprd.Flower_Variety__c = (Id)flwrs.get('Id');
                            orderprd.Farm_Quantity__c = (Decimal)flwrs.get('Farm_Quantity__c');
                            orderprd.Quantity__c = (Decimal)flwrs.get('Farm_Quantity__c');
                            orderprd.Forecast_Inventory__c = (Id)records.get('inventory');
                            orderprd.Farm__c = orderproduct.Farm__c;
                            orderprd.Headsize__c = orderproduct.Headsize__c;
                            if((Id)flwrs.get('OrderProductId') !=null)
                            {
                                orderprd.Id = (Id)flwrs.get('OrderProductId');
                            }
                            orderprd.Order__c = orderproduct.Order__c;
                            orderprd.Status__c = orderproduct.Status__c;
                            orderprd.Bunching__c = (Decimal)flwrs.get('Bunching__c');
                            orderprd.Pack_rates__c = (Decimal)flwrs.get('Pack_rates__c');
                            orderprd.isRainbow__c = true;
                            orderprd.Opportunity__c = orderproduct.Opportunity__c;
                            orderprd.OpportunityId__c = mapOpportunityId.get(orderproduct.Order__c);
                            orderprd.Product_UniqueId__c = (Id)flwrs.get('Id')+'_'+orderproduct.Farm__c;
                            orderprd.UnitPrice__c = orderproduct.UnitPrice__c;
                            orderprd.Bunch_Number__c = (Decimal)records.get('BunchNumber');
                            orderprd.isMixedRainbow__c = true;
                            if(mapBoxesAndOrderProduct.get((Decimal)records.get('numberofboxes'))==null)
                            {
                                mapBoxesAndOrderProduct.put((Decimal)records.get('numberofboxes'), new list<Order_Product__c>());
                            }
                            mapBoxesAndOrderProduct.get((Decimal)records.get('numberofboxes')).add(orderprd);
                            ordprds.add(orderprd);
                        }
                    }
                    else if(mixedType == 'Mixed')
                    {
                        map<String, object> mixedFlwrs=(map<String, object>)records.get('flowerVrty');
                        system.debug('===========================================>'+mixedFlwrs);
                        system.debug('===========================================>'+(Id)mixedFlwrs.get('Id'));

                        Order_Product__c orderprd = new Order_Product__c();
                        orderprd.Name =(String)mixedFlwrs.get('Name');
                        orderprd.Flower_Variety__c = (Id)mixedFlwrs.get('Id');
                        orderprd.Farm_Quantity__c = (Decimal)mixedFlwrs.get('Farm_Quantity__c');
                        orderprd.Quantity__c = (Decimal)mixedFlwrs.get('Farm_Quantity__c');
                        orderprd.Forecast_Inventory__c = (Id)records.get('inventory');
                        orderprd.Farm__c = orderproduct.Farm__c;
                        orderprd.Headsize__c = orderproduct.Headsize__c;
                        orderprd.Order__c = orderproduct.Order__c;
                        orderprd.Status__c = orderproduct.Status__c;
                        orderprd.Bunching__c = (Decimal)mixedFlwrs.get('Bunching__c');
                        orderprd.Pack_rates__c = (Decimal)mixedFlwrs.get('Pack_rates__c');
                        orderprd.Opportunity__c = orderproduct.Opportunity__c;
                        orderprd.OpportunityId__c = mapOpportunityId.get(orderproduct.Order__c);
                        orderprd.Product_UniqueId__c = (Id)mixedFlwrs.get('Id')+'_'+orderproduct.Farm__c;
                        orderprd.UnitPrice__c = orderproduct.UnitPrice__c;
                        orderprd.isMixedRainbow__c = true;
                        orderprd.isMixed__c = true;
                        if((Id)mixedFlwrs.get('OrderProductId') !=null)
                        {
                            orderprd.Id = (Id)mixedFlwrs.get('OrderProductId');
                        }
                        if(mapBoxesAndOrderProduct.get((Decimal)records.get('numberofboxes'))==null)
                        {
                            mapBoxesAndOrderProduct.put((Decimal)records.get('numberofboxes'), new list<Order_Product__c>());
                        }
                        mapBoxesAndOrderProduct.get((Decimal)records.get('numberofboxes')).add(orderprd);
                        ordprds.add(orderprd);

                    }
                }


            }

            list<Number_Of_Boxes__c> numberofboxesList = new list<Number_Of_Boxes__c>();
            system.debug('=====================>'+numberofboxesEntered);
            system.debug('=====================>'+ordprds);
            for(Decimal boxes:numberofboxesEntered)
            {
                Number_Of_Boxes__c numberofbox = new Number_Of_Boxes__c();
                numberofbox.Boxes__c = boxes;
                numberofbox.Order__c = orderproduct.Order__c;
                numberofbox.Opportunity__c = orderproduct.Opportunity__c;
                numberofbox.Farm__c = orderproduct.Farm__c;
                if(orderproduct.Number_Of_Boxes__c !=null)
                {
                    numberofbox.Id = orderproduct.Number_Of_Boxes__c;
                }
                numberofboxesList.add(numberofbox);
            }

            if(orderproduct.Number_Of_Boxes__c==null)
            {
                Database.UpsertResult[] sr= Database.upsert(numberofboxesList);
                for(Integer x=0; x<sr.size() ; x++)
                {
                    if(sr[x].isSuccess())
                    {
                        mapBoxQtyAndId.put(numberofboxesList[x].Boxes__c,sr[x].getId());
                    }
                }

            }

            list<Number_of_Bunches__c> numberofbunchesList = new list<Number_of_Bunches__c>();
            for(Decimal boxKeys:mapBoxesAndBunched.keySet())
            {
                for(Decimal bunch:mapBoxesAndBunched.get(boxKeys))
                {
                    Number_of_Bunches__c nob = new Number_of_Bunches__c();
                    nob.Opportunity__c = orderproduct.Opportunity__c;
                    nob.Order__c = orderproduct.Order__c;
                    nob.Farm__c = orderproduct.Farm__c;
                    nob.Quantity__c = bunch;
                    nob.Number_Of_Boxes__c = mapBoxQtyAndId.get(boxKeys);
                    if(orderproduct.Number_of_Bunches__c !=null)
                    {
                        nob.Id = orderproduct.Number_of_Bunches__c;
                    }
                    numberofbunchesList.add(nob);
                }
            }
            system.debug('=========================>'+numberofbunchesList);
            system.debug('=========================>'+orderproduct.Number_of_Bunches__c);
            if(orderproduct.Number_of_Bunches__c==null)
            {
                Database.UpsertResult[] bn= Database.upsert(numberofbunchesList);
                system.debug('======================>'+bn);
                for(Integer x=0; x<bn.size() ; x++)
                {
                    if(bn[x].isSuccess())
                    {
                        mapBunchQtyAndId.put(numberofbunchesList[x].Quantity__c,bn[x].getId());
                    }
                }
            }
            system.debug('=========================>'+numberofbunchesList);


            system.debug('Number =======================>'+numberofboxesList);

            //numberofbox.Mixed_Rainbow_Qty__c = OrderedQty;


            list<Order_Product__c> orderProds = new list<Order_Product__c>();
            for(Order_Product__c ordprod: ordprds)
            {
                if(ordprod.Flower_Variety__c!=null)
                {
                    flowerVarietyId.add(ordprod.Flower_Variety__c);
                }
            }
            for(Inventory__c inv:[SELECT Id,Name, Product__c, Flower_Variety__C FROM Inventory__c WHERE Flower_Variety__c IN: flowerVarietyId AND Type__c='Cold Store' AND Farm__c =: farm ])
            {
                mapInventory.put(inv.Flower_Variety__c, inv.Id);
            }
            for(Flower_Variety__c fv:[SELECT Product__c,Id FROM Flower_Variety__c WHERE Id IN:flowerVarietyId])
            {
                mapFlowerProductId.put(fv.Id, fv.Product__c);
            }


            for(Number_Of_Boxes__c box:numberofboxesList)
            {
                if(mapBoxesAndOrderProduct.containsKey(box.Boxes__c))
                {
                    for(Order_Product__c ordprod: mapBoxesAndOrderProduct.get(box.Boxes__c))
                    {
                        if(mapFlowerProductId.containsKey(ordprod.Flower_Variety__c))
                        {
                            ordprod.Product__c = mapFlowerProductId.get(ordprod.Flower_Variety__c);
                            ordprod.Productid__c = mapFlowerProductId.get(ordprod.Flower_Variety__c);
                        }
                        if(ordprod.Flower_Variety__c!=null)
                        {
                            if(mapInventory.containsKey(ordprod.Flower_Variety__c))
                            {
                                ordprod.Inventory__c = mapInventory.get(ordprod.Flower_Variety__c);
                            }
                        }
                        ordprod.Number_Of_Boxes__c = box.Id;
                        if(mapBunchQtyAndId.containsKey(ordprod.Bunch_Number__c))
                        {
                            ordprod.Number_of_Bunches__c = mapBunchQtyAndId.get(ordprod.Bunch_Number__c);
                        }
                        orderProds.add(ordprod);
                    }
                }

            }
            /*for(Order_Product__c ordprod: ordprds)
            {

            if(mapFlowerProductId.containsKey(ordprod.Flower_Variety__c))
            {

            ordprod.Product__c = mapFlowerProductId.get(ordprod.Flower_Variety__c);
            ordprod.Productid__c = mapFlowerProductId.get(ordprod.Flower_Variety__c);
            }
            if(mapInventory.containsKey(ordprod.Flower_Variety__c))
            {
            ordprod.Inventory__c = mapInventory.get(ordprod.Flower_Variety__c);
            }

            ordprod.Number_Of_Boxes__c = mapboxes.get(ordprod.Order__c);
            orderProds.add(ordprod);
            } */

            // Schema.SObjectField f = Order_Product__c.Fields.Product_UniqueId__c;
            system.debug('Mixed Order=============>'+orderProds);
            Boolean isSucess = false;
            if(orderProds.size()>0)
            {
                Database.UpsertResult [] cr = Database.upsert(orderProds );
                for(Database.UpsertResult upsrt:cr)
                {
                    if(upsrt.isSuccess())
                    {
                        isSucess = upsrt.isSuccess();
                    }
                }
            }

            list<Original_Order__c> updateOrderProd =new list<Original_Order__c>();
            if(isSucess)
            {
                system.debug('Mixed order Id=================>'+orderproduct);
                system.debug('Mixed order Id=================>'+[SELECT Id,	Mixed_Created__c,Opportunity_Product_Id__c FROM Original_Order__c WHERE Opportunity_Product_Id__c =:orderproduct.Opportunity_Product_Id__c]);
                for(Original_Order__c origOrder:[SELECT Id,	Mixed_Created__c,Opportunity_Product_Id__c FROM Original_Order__c WHERE Opportunity_Product_Id__c =:orderproduct.Opportunity_Product_Id__c])
                {
                    origOrder.Mixed_Created__c = true;
                    updateOrderProd.add(origOrder);
                }
                list<Database.SaveResult> updateInitialOrig=Database.update(updateOrderProd);
            }
        }
        catch(DMLException ex)
        {

            throw new AuraHandledException('Error:'+ ex.getLineNumber() +' '+ex.getMessage());
        }

        return  getOrderProductPerFarm(currentDate, '',null,null,'','');

    }
    @AuraEnabled
    public static list<Order_Product__c> fetchOtherFarmOrders(String currentDate,String OrderId, String Variety)
    {
        list<Order_Product__c> orderprds=new list<Order_Product__c>();
        for(Order_Product__c orderProd:[SELECT Id,Name,Boxes__c,Bunches__c, Bunching__c,Farm__c,Length__c,Headsize__c,Farm_Quantity__c,Number_of_Bunches__c,
                Pack_rates__c, Quantity__c,UOM__c,UnitPrice__c,Total_Stems__c,Order__c,Opportunity__c,Productid__c,Comments__c,
                Order__r.Account__r.Name,Order__r.Delivery_Date__c,Status__c,Current_Stock__c,Flower_Food__c,Sleeve_Type__c,Inventory__c,Mix_Box_No__c
        FROM Order_Product__c where   Order__c =:OrderId AND Name =:Variety ])
        {
            orderprds.add(orderProd);
        }
        return orderprds;
    }
    @AuraEnabled
    public static String updateOrderProductComment(Order_Product__c orderProd)
    {

        try
        {


            update orderProd;
            /*system.debug('GGGGGGGGGGGGGGGGGGGGGGGGGGGG'+orderProd);
String body = 'The following comment(s) were added: \n to '+orderProd.Order__r.Name+' for '+ orderProd.Farm__c;
FeedItem post = new FeedItem();
post.ParentId = orderProd.Id;
post.Body = body;
post.LinkUrl ='/'+orderProd.Order__c;
insert post;*/

        }
        catch(DMLException de)
        {

            Integer numErrors = de.getNumDml();
            string dmlExcep  = 'getNumDml : ' + numErrors;
            for( Integer i = 0; i < numErrors; i ++ )
            {
                dmlExcep += 'getDmlFieldNames=' + de.getDmlFieldNames(i);
                dmlExcep += 'getDmlMessage=' + de.getDmlMessage(i);
            }
            dmlExcep += de.getMessage( ) + ' LINE_NUMBER : ' + de.getLineNumber( ) + 'STACKTRACE : ' + de.getStacktraceString( ) + ' try to update : ' + orderProd;
            return dmlExcep;
        }

        return 'Record Created';
    }

    @AuraEnabled
    public static list<wrapInventory> fetchInventory(String color)
    {
        list<wrapInventory> wrapInvent= new list<wrapInventory>();
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        for(Inventory__c inventoryVarty:[SELECT Id, Name, Farm__c,Product__c,Product__r.Name, Product__r.Color__c,Available_Quantity__c,Allocated_Qty__c,
                Flower_Variety__c,Reserved_Quantity__c FROM Inventory__c WHERE Product__r.Color__c Like : color+'%' AND Farm__c =:farm  ])
        {
            wrapInvent.add(new wrapInventory(inventoryVarty, 0));
        }
        return wrapInvent;
    }
    public class wrapInventory {
        @AuraEnabled public Inventory__c inventory {get; set;}
        @AuraEnabled public Decimal quantity  {get; set;}

        public wrapInventory(Inventory__c inv, Decimal qty) {
            inventory = inv;
            quantity = qty;
        }
    }
    @AuraEnabled
    public static list<wrapFlowerVariety> populateLookupField(list<wrapFlowerVariety> varieties,String DeliveryDate)
    {
        system.debug('=======================>'+varieties);
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        //Color__c =: varietyColor AND
        map<Id,list<Flower_Variety__c>> mapFlowerVariety=new map<Id,list<Flower_Variety__c>>();
        set<Id> flowerVarietyIds= new set<Id>();
        list<wrapFlowerVariety> flowerVarietyWraplist= new list<wrapFlowerVariety>();
        set<String> farmVarietyName = new set<String>();
        map<String, list<Farm_Variety__c>> mapVariety = new map<String, list<Farm_Variety__c>>();
        map<String,wrapFlowerVariety> mapName = new map<String,wrapFlowerVariety>();
        //list<Flower_Variety__c> flowerVariety=[SELECT Id,Color__c,Flower_Code__c,Name,Length__c,Product__c FROM Flower_Variety__c WHERE  Farms__c includes(:farm)  ];
        try
        {

            for(wrapFlowerVariety fv:varieties)
            {
                farmVarietyName.add('%'+fv.flowerVrty.Name+'%');
            }

            for(Flower_Variety__c flowerVariety:[SELECT Id,Color__c,Flower_Code__c,Name,Length__c,Product__c,Farms__c,Head_size__c,Breeder__c FROM Flower_Variety__c
            WHERE  Farms__c includes(:farm) AND Name Like :farmVarietyName ])
            {
                flowerVarietyIds.add(flowerVariety.Id);
                if(mapFlowerVariety.get(flowerVariety.Id)==null)
                {
                    mapFlowerVariety.put(flowerVariety.Id, new list<Flower_Variety__c>());
                }
                mapFlowerVariety.get(flowerVariety.Id).add(flowerVariety);
            }
            for(Inventory__c inv:[SELECT Id, Name, Farm__c,Product__c,Available_Quantity__c,Allocated_Qty__c,
                    Flower_Variety__c,Reserved_Quantity__c,(SELECT Id, Quantity__c FROM Stock_In__r
            WHERE Flower_Variety__c IN:flowerVarietyIds AND Farm__c =:farm AND Forecast_Date__c =:Date.valueOf(DeliveryDate))
            FROM Inventory__c WHERE Flower_Variety__c IN:flowerVarietyIds AND Farm__c =:farm AND Type__c ='Forecasting'  ])
            {
                system.debug('========================================>'+inv);
                if(mapFlowerVariety.containsKey(inv.Flower_Variety__c))
                {
                    for(Flower_Variety__c fv:mapFlowerVariety.get(inv.Flower_Variety__c))
                    {
                        if(inv.Stock_In__r.size() > 0)
                        {
                            for(Stock_in__c stockin : inv.Stock_In__r)
                            {
                                wrapFlowerVariety wfv =  new wrapFlowerVariety();
                                wfv.flowerVrty = fv;
                                wfv.availableQuantity = stockin.Quantity__c;
                                wfv.inventory =  inv.Id;
                                flowerVarietyWraplist.add(wfv);

                            }
                        }
                        else
                        {
                            wrapFlowerVariety wfv =  new wrapFlowerVariety();
                            wfv.flowerVrty = fv;
                            wfv.availableQuantity = 0;
                            wfv.inventory =  inv.Id;
                            flowerVarietyWraplist.add(wfv);
                        }
                    }
                }

            }
        }
        catch(DMLException de)
        {

            Integer numErrors = de.getNumDml();
            return null;
        }
        system.debug('flower variety==========================>'+flowerVarietyWraplist);
        return flowerVarietyWraplist;

    }
    @AuraEnabled
    public static list<wrapFlowerVariety> fetchFlowerVariety(Integer length, String colorvalue, String Variety, String DeliveryDate)
    {
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        //Color__c =: varietyColor AND
        map<Id,list<Flower_Variety__c>> mapFlowerVariety=new map<Id,list<Flower_Variety__c>>();
        set<Id> flowerVarietyIds= new set<Id>();
        list<wrapFlowerVariety> flowerVarietyWraplist= new list<wrapFlowerVariety>();
        //list<Flower_Variety__c> flowerVariety=[SELECT Id,Color__c,Flower_Code__c,Name,Length__c,Product__c FROM Flower_Variety__c WHERE  Farms__c includes(:farm)  ];
        try
        {
            string queryString ='SELECT Id,Color__c,Flower_Code__c,Name,Length__c,Product__c,Farms__c,Head_size__c,Breeder__c FROM Flower_Variety__c WHERE Farms__c includes(\''+farm+'\' )';
            if(length!=null)
            {
                queryString +=' AND Flower_Length__c ='+length;
            }
            if(String.isNotBlank(colorvalue))
            {
                queryString +=' AND Color__c LIKE \''+colorvalue+'%\'';
            }
            /*if(String.isNotBlank(Variety))
            {
                queryString +=' AND Name LIKE \'%'+Variety+'%\'';
            }*/
            if(String.isNotBlank(Variety))
            {
                system.debug('=======================>'+Variety.isAlpha());
                if(Variety.isAlpha())
                {
                    queryString +=' AND Name Like \'%'+Variety+'%\' AND Is_Active__c = true ';
                }
                else
                {
                    String regex = '[0-9]{1,}|\\-';
                    String flowervariety = Variety.replaceAll(regex, '').trim();
                    queryString +=' AND Variety_Name__c Like \''+flowervariety+'%\' AND Is_Active__c = true ';
                    String regex2 = '[a-zA-Z]{1,}|\\-';
                    String leng = Variety.replaceAll(regex2, '').trim();
                    if(String.isNotBlank(leng))
                    {
                        queryString +=' AND Flower_Length__c = '+leng;
                    }
                }

            }
            queryString +=' Order by Flower_length__c DESC LIMIT 100';
            system.debug('==========================================>'+queryString);
            for(Flower_Variety__c flowerVariety:Database.query(queryString))
            {
                flowerVarietyIds.add(flowerVariety.Id);
                if(mapFlowerVariety.get(flowerVariety.Id)==null)
                {
                    mapFlowerVariety.put(flowerVariety.Id, new list<Flower_Variety__c>());
                }
                mapFlowerVariety.get(flowerVariety.Id).add(flowerVariety);
            }
            /*for(Flower_Variety__c flowerVariety:[SELECT Id,Color__c,Flower_Code__c,Name,Length__c,Product__c,Farms__c FROM Flower_Variety__c
                                                 WHERE  Farms__c includes(:farm) AND Length__c =:length Order by Name DESC  ])
            {

            }*/
            for(Inventory__c inv:[SELECT Id, Name, Farm__c,Product__c,Available_Quantity__c,Allocated_Qty__c,
                    Flower_Variety__c,Reserved_Quantity__c,(SELECT Id, Quantity__c FROM Stock_In__r
            WHERE Flower_Variety__c IN:flowerVarietyIds AND Farm__c =:farm AND Forecast_Date__c =:Date.valueOf(DeliveryDate))
            FROM Inventory__c WHERE Flower_Variety__c IN:flowerVarietyIds AND Farm__c =:farm AND Type__c ='Forecasting'  ])
            {
                system.debug('========================================>'+inv);
                if(mapFlowerVariety.containsKey(inv.Flower_Variety__c))
                {
                    for(Flower_Variety__c fv:mapFlowerVariety.get(inv.Flower_Variety__c))
                    {
                        if(inv.Stock_In__r.size() > 0)
                        {
                            for(Stock_in__c stockin : inv.Stock_In__r)
                            {
                                wrapFlowerVariety wfv =  new wrapFlowerVariety();
                                wfv.flowerVrty = fv;
                                wfv.availableQuantity = stockin.Quantity__c;
                                wfv.inventory =  inv.Id;
                                flowerVarietyWraplist.add(wfv);
                            }
                        }
                        else
                        {
                            wrapFlowerVariety wfv =  new wrapFlowerVariety();
                            wfv.flowerVrty = fv;
                            wfv.availableQuantity = 0;
                            wfv.inventory =  inv.Id;
                            flowerVarietyWraplist.add(wfv);
                        }
                    }
                }

            }
        }
        catch(DMLException de)
        {

            Integer numErrors = de.getNumDml();
            return null;
        }
        system.debug('flower variety==========================>'+flowerVarietyWraplist);
        return flowerVarietyWraplist;

    }
    public class wrapFlowerVariety
    {
        @AuraEnabled public Flower_Variety__c flowerVrty {get; set;}
        @AuraEnabled public Decimal availableQuantity  {get; set;}
        @AuraEnabled public string inventory{get;set;}
        @AuraEnabled public String Bunching{get;set;}
        @AuraEnabled public String Pack_ratesh{get;set;}
        /*public wrapFlowerVariety(Flower_Variety__c fv, Decimal qty,string invnt) {
            this.flowerVrty = fv;
            this.availableQuantity = qty;
            this.inventory = invnt;
        }*/
    }
    @AuraEnabled
    public static list<wrapBoxMixRainbowDetails> fetchMixedRainbowRecords(String OrderId, String opportunityId,String NumberOfBoxesId, String DeliveryDate)
    {
        system.debug('================================>'+DeliveryDate);
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        set<Id> flowerVarietyIds = new set<Id>();
        map<Id,list<Flower_Variety__c>> mapFlowerVariety=new map<Id,list<Flower_Variety__c>>();
        map<Id,list<Order_Product__c>> mapOrderProducts = new map<Id,list<Order_Product__c>>();
        map<Id,Decimal> mapBoxes = new map<Id,Decimal>();
        map<Id,Decimal> mapBunchNumber = new map<Id,Decimal>();
        list<wrapBoxMixRainbowDetails> mixedRainbowRecords = new list<wrapBoxMixRainbowDetails>();

        for(Order_Product__c ordeProd:[SELECT id, name, isMixedRainbow__c,Flower_Variety__c,Flower_Variety__r.Flower_Code__c,Flower_Variety__r.Name,Flower_Variety__r.Length__c,Product__c,Farm__c,Pack_rates__c,
                Farm_Quantity__c,Bunching__c,Number_Of_Boxes__c,Boxes__c,Number_Of_Boxes__r.Boxes__c,Bunch_Number__c,Flower_Variety__r.Farms__c
        FROM Order_Product__c WHERE isMixedRainbow__c = true AND Order__c =:OrderId AND Opportunity__c =:opportunityId AND Farm__c=:farm AND Number_Of_Boxes__c=:NumberOfBoxesId])
        {
            flowerVarietyIds.add(ordeProd.Flower_Variety__c);
            if(ordeProd.Flower_Variety__c!=null)
            {
                if(mapOrderProducts.get(ordeProd.Flower_Variety__c)==null)
                {
                    mapOrderProducts.put(ordeProd.Flower_Variety__c, new list<Order_Product__c>());
                }
                mapOrderProducts.get(ordeProd.Flower_Variety__c).add(ordeProd);
            }
            mapBoxes.put(ordeProd.Number_Of_Boxes__c,ordeProd.Number_Of_Boxes__r.Boxes__c);
            mapBunchNumber.put(ordeProd.Number_Of_Boxes__c,ordeProd.Bunch_Number__c);
        }
        system.debug('=========================================>'+mapOrderProducts);
        map<Id,list<wrapMixRainbowVariety>> mapMixedDetails = new map<Id,list<wrapMixRainbowVariety>>();
        map<Id,map<Decimal,list<wrapMixRainbowVariety>>> mapRainbowDetails = new map<Id,map<Decimal,list<wrapMixRainbowVariety>>>();
        for(Inventory__c inv:[SELECT Id, Name, Farm__c,Product__c,Available_Quantity__c,Allocated_Qty__c,
                Flower_Variety__c,Reserved_Quantity__c,(SELECT Id, Quantity__c FROM Stock_In__r
        WHERE Flower_Variety__c IN:flowerVarietyIds AND Farm__c =:farm AND Forecast_Date__c =:Date.valueOf(DeliveryDate))
        FROM Inventory__c WHERE Flower_Variety__c IN:flowerVarietyIds AND Farm__c =:farm AND Type__c ='Forecasting'  ])
        {
            system.debug('========================================>'+inv);
            if(mapOrderProducts.containsKey(inv.Flower_Variety__c))
            {
                for(Order_Product__c ordprod:mapOrderProducts.get(inv.Flower_Variety__c))
                {
                    Flower_Variety__c flowerVariety = new Flower_Variety__c();
                    flowerVariety.Id = ordprod.Flower_Variety__c;
                    flowerVariety.Name = ordprod.Flower_Variety__r.Name;
                    flowerVariety.Flower_Code__c = ordprod.Flower_Variety__r.Flower_Code__c;
                    flowerVariety.Product__c = ordprod.Product__c;
                    flowerVariety.Length__c = ordprod.Flower_Variety__r.Length__c;
                    flowerVariety.Farms__c = ordprod.Flower_Variety__r.Farms__c;
                    wrapMixRainbowVariety mixrainbow = new wrapMixRainbowVariety();
                    mixrainbow.flowerVrty = flowerVariety;
                    if(inv.Stock_In__r.size()>0)
                    {
                        for(Stock_In__c stockin : inv.Stock_In__r)
                        {
                            mixrainbow.availableQuantity = stockin.Quantity__c;
                        }
                    }
                    else
                    {
                        mixrainbow.availableQuantity = 0;
                    }
                    mixrainbow.inventory = inv.Id;
                    mixrainbow.orderProduct = ordprod;
                    if(mapMixedDetails.get(ordprod.Number_Of_Boxes__c)==null)
                    {
                        mapMixedDetails.put(ordprod.Number_Of_Boxes__c, new list<wrapMixRainbowVariety>());
                    }
                    mapMixedDetails.get(ordprod.Number_Of_Boxes__c).add(mixrainbow);

                    if(ordprod.Bunch_Number__c!=null)
                    {
                        if(mapRainbowDetails.get(ordprod.Number_Of_Boxes__c)==null)
                        {
                            mapRainbowDetails.put(ordprod.Number_Of_Boxes__c, new map<Decimal,list<wrapMixRainbowVariety>>());
                        }
                        if(mapRainbowDetails.get(ordprod.Number_Of_Boxes__c).get(ordprod.Bunch_Number__c)==null)
                        {
                            mapRainbowDetails.get(ordprod.Number_Of_Boxes__c).put(ordprod.Bunch_Number__c, new list<wrapMixRainbowVariety>());
                        }
                        mapRainbowDetails.get(ordprod.Number_Of_Boxes__c).get(ordprod.Bunch_Number__c).add(mixrainbow);
                    }
                }
            }

        }
        for(Id numbBxId:mapMixedDetails.keySet())
        {
            wrapBoxMixRainbowDetails details = new wrapBoxMixRainbowDetails();
            details.boxes = mapBoxes.get(numbBxId);
            if(mapRainbowDetails.containsKey(numbBxId))
            {
                for(Decimal bunchNum:mapRainbowDetails.get(numbBxId).keySet())
                {
                    details.bunchNumber = bunchNum;
                    details.selectedType = 'Rainbow';
                    details.mixedRainbowRecords = mapRainbowDetails.get(numbBxId).get(bunchNum);
                    mixedRainbowRecords.add(details);
                }

            }
            else
            {
                details.selectedType = 'Mixed';
                details.mixedRainbowRecords = mapMixedDetails.get(numbBxId);
                mixedRainbowRecords.add(details);
            }
        }

        return mixedRainbowRecords;
    }
    public class wrapBoxMixRainbowDetails
    {
        @AuraEnabled public Decimal boxes{get; set;}
        @AuraEnabled public Decimal bunchNumber{get; set;}
        @AuraEnabled public String selectedType{get; set;}
        @AuraEnabled public list<wrapMixRainbowVariety> mixedRainbowRecords{get; set;}
    }
    public class wrapMixRainbowVariety
    {
        @AuraEnabled public Flower_Variety__c flowerVrty {get; set;}
        @AuraEnabled public Decimal availableQuantity  {get; set;}
        @AuraEnabled public string inventory{get;set;}
        @AuraEnabled public Order_Product__c orderProduct{get;set;}
    }
    @AuraEnabled
    public static list<Inventory__c> createOrderOppProduct(list<Inventory__c> inventories, Order_Product__c orderProduct)
    {

        set<Id> pricebookId=new set<Id>();
        map<String,PricebookEntry> priceBookEntryMap = new  map<String,PricebookEntry>();
        map<string,Id> mapSleeveType = new  map<String,Id>();
        map<string,Id> mapFlowerfood = new  map<String,Id>();
        map<Id,list<Inventory__c>> mapInventory = new  map<Id,list<Inventory__c>>();
        list<OpportunityLineItem> oppLin= new list<OpportunityLineItem>();
        list<Order_Product__c> orderProdList= new list<Order_Product__c>();
        map<Id,Id> mapOppPriceBook= new map<Id,Id>();
        for(Opportunity opp:[SELECT Pricebook2Id,id FROM Opportunity WHERE Id=:orderProduct.Opportunity__c ])
        {
            pricebookId.add(opp.Pricebook2Id);
            mapOppPriceBook.put(opp.Id,opp.Pricebook2Id);
        }
        for(PricebookEntry pe: [SELECT Id,Product2Id,Pricebook2Id,UnitPrice FROM PricebookEntry WHERE Pricebook2Id in:pricebookId])
        {
            priceBookEntryMap.put(pe.Product2Id+'_'+pe.Pricebook2Id,pe);
        }
        for(Product2 prod:[SELECT Id,Name FROM Product2 WHERE Name like : orderProduct.Sleeve_Type__c+'%'])
        {
            mapSleeveType.put(prod.Name,prod.id);
        }
        for(Product2 prod:[SELECT Id,Name FROM Product2 WHERE Name like : orderProduct.Flower_Food__c+'%'])
        {
            mapFlowerfood.put(prod.Name,prod.id);
        }
        set<Id> productId= new set<Id>();
        for(Inventory__c inv: inventories)
        {
            productId.add(inv.Product__c);
            if(mapInventory.get(inv.Product__c)==null)
            {
                mapInventory.put(inv.Product__c, new list<Inventory__c>());
            }
            mapInventory.get(inv.Product__c).add(inv);
            OpportunityLineItem oppProd=new OpportunityLineItem();
            //oppProd.Boxes__c = orderProduct.Boxes__c;
            oppProd.Bunching__c=orderProduct.Bunching__c;
            if(mapFlowerfood.containsKey(orderProduct.Flower_Food__c))
            {
                oppProd.Flower_Food__c=mapFlowerfood.get(orderProduct.Flower_Food__c);
            }
            oppProd.Headsize__c=orderProduct.Headsize__c;
            oppProd.OpportunityId=orderProduct.Opportunity__c;
            oppProd.Product2Id=inv.Product__c;
            if(mapSleeveType.containsKey(orderProduct.Sleeve_Type__c))
            {
                oppProd.Sleeve_Type__c=mapSleeveType.get(orderProduct.Sleeve_Type__c);
            }

            oppProd.Quantity=inv.Allocated_Qty__c;
            if(mapOppPriceBook.containsKey(orderProduct.Opportunity__c))
            {
                if(priceBookEntryMap.containsKey(inv.Product__c+'_'+mapOppPriceBook.get(orderProduct.Opportunity__c)))
                {
                    oppProd.PricebookEntryId = priceBookEntryMap.get(inv.Product__c+'_'+mapOppPriceBook.get(orderProduct.Opportunity__c)).Id;
                    oppProd.UnitPrice = priceBookEntryMap.get(inv.Product__c+'_'+mapOppPriceBook.get(orderProduct.Opportunity__c)).UnitPrice;
                }
            }

            oppLin.add(oppProd);

        }
        upsert oppLin;
        system.debug('RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR'+oppLin);
        for(OpportunityLineItem opportunityline:oppLin)
        {
            if(mapInventory.containskey(opportunityline.Product2Id))
            {
                for(Inventory__c inv:mapInventory.get(opportunityline.Product2Id))
                {
                    Order_Product__c orderprd=new Order_Product__c();
                    orderprd.Boxes__c =opportunityline.Boxes__c;
                    orderprd.Bunching__c = opportunityline.Bunching__c;
                    orderprd.Farm__c = inv.Farm__c ;
                    orderprd.Farm_Quantity__c = inv.Allocated_Qty__c;
                    orderprd.Flower_Food__c = orderProduct.Flower_Food__c;
                    orderprd.Headsize__c = opportunityline.Headsize__c;
                    orderprd.Inventory__c =inv.Id ;
                    orderprd.Opportunity__c=opportunityline.OpportunityId;
                    orderprd.Opportunity_Product_Id__c=opportunityline.Id;
                    orderprd.Order__c = orderProduct.Order__c;
                    orderprd.Name = inv.Product__r.Name;
                    orderprd.Product_UniqueId__c= opportunityline.Id+'_'+inv.Farm__c;
                    orderprd.Productid__c = opportunityline.product2Id;
                    orderprd.Sleeve_Type__c= orderProduct.Sleeve_Type__c;
                    orderprd.Status__c = inv.Allocated_Qty__c == orderProduct.Quantity__c ? 'Confirmed' : inv.Allocated_Qty__c < orderProduct.Quantity__c && inv.Allocated_Qty__c > 0  ?  'Partial' : '' ;
                    orderprd.Quantity__c =orderProduct.Quantity__c;
                    orderProdList.add(orderprd);
                }
            }

        }
        system.debug('gggggggggggggggggggggggggggggggggggggggg'+oppLin);

        Schema.SObjectField f = Order_Product__c.Fields.Product_UniqueId__c;
        Database.UpsertResult [] cr = Database.upsert(orderProdList , f, false);
/**/

return inventories;
}
@AuraEnabled
public static User userInfo()
{
User usr = [Select Id,Farm__c From User Where Id = :UserInfo.getUserId()];
return usr;
}
@AuraEnabled
public static list<stock_In__c> getforecastedStock(String forecastinventoryId,String deliverydate)
{
String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
list<stock_In__c> stockin =[SELECT Id,Name, Farm__c,Flower_Age__c,Greenhouse__c,Greenhouse__r.Name,Inventory__c,Product__c,Product__r.Name,
                            Remaining_Allocated_Quantity__c,Flower_Variety__r.Name,Week__c,Quantity__c,Forecast__c,Forecast__r.Week__c,Forecast_Volume__r.Week__c FROM stock_In__c WHERE Inventory__c =:forecastinventoryId AND Farm__c =:farm  AND Forecast_Date__c =: Date.valueOf(deliverydate) ];

return stockin;
}
@AuraEnabled
public static list<Id> fetchUploadOrderFiles(Id OrderId)
{
list<Id> contentDocumentIds = new list<Id>();
for(ContentDocumentLink content:[SELECT ContentDocumentId, LinkedEntityId  FROM ContentDocumentLink where LinkedEntityId =: OrderId])
{
    contentDocumentIds.add(content.ContentDocumentId);
}
return contentDocumentIds;
}
public static Integer weekOfMonth( Date dat){
Date currentDate = dat;
Integer weekCount = 0;
Integer startWeekResidue = 0;
Integer endWeekResidue = 0;
//Calculating startWeekResidue
Date dt = currentDate.toStartOfMonth().addDays(-1);
Date dtFirstWeekend = dt.toStartOfWeek().addDays(6);
startWeekResidue = dt.daysBetween(dtFirstWeekend);
//Calculating endWeekResidue
Date dtLastWeekend = currentDate.toStartOfWeek().addDays(-1);
endWeekResidue = dtLastWeekend.daysBetween(currentDate);
//Counting the weeks
weekCount = (currentDate.day() - (startWeekResidue + endWeekResidue))/7;
weekCount += (startWeekResidue > 0 ? 1:0)+(endWeekResidue > 0 ? 1:0);
System.debug(weekCount);
return weekCount;
}
@AuraEnabled
public static list<Flower_Variety__c> fetchConsumables(String searchKeyWord,String ProdType,String flowerIds,list<Id> flwrIds)
{
string queryString = 'SELECT Id,Name, Flower_Code__c,Family__c, Is_Active__c FROM Flower_Variety__c WHERE ';
if(ProdType!=null)
{
    queryString +=' Family__c like \''+ProdType+'%\'';
}
if(searchKeyWord!=null)
{
    queryString +=' AND Name like \'%'+searchKeyWord+'%\'';
}
if(flowerIds!=null)
{
    queryString +=' Id = \''+flowerIds+'\'';
}
else
{
    if(!flwrIds.isEmpty())
    {
        queryString +=' Id IN: flwrIds';
    }
}

queryString +=' AND Is_Active__c = true';
//list<Flower_Variety__c> prods = [SELECT Id,Name, Flower_Code__c,Family__c, 	Is_Active__c FROM Flower_Variety__c WHERE Family__c =:ProdType AND Name Like : searchKeyWord+'%'];
system.debug('GGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG'+ queryString);
return Database.query(queryString);

}
@AuraEnabled
public static list<order_Product__c> updateOrderProductConsumables(list<order_Product__c> orderprods)
{
try
{
    set<Id> sleeveTypeId = new set<Id>();
    set<Id> flowerfoodId = new set<Id>();
    set<Id> consumablesId = new set<Id>();
    set<String> consumablesCode = new set<String>();
    map<Id,String> mapConsumables = new map<Id,String>();
    map<String,Id> mapStockManagement = new map<String,Id>();
    map<string,Id> mapFarmVariety = new map<string,Id>();
    String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
    list<Consumable__c> consumableList = new list<Consumable__c>();
    //orderprod.Farm_Quantity__c = null;

    system.debug('FFFFFFFFFFFFFFFFFFFFFFFFFF'+orderprods);
    for(Order_Product__c orderprod: orderprods)
    {
        consumablesId.add(orderprod.Sleeve_Type__c);
        consumablesId.add(orderprod.Flower_Food__c);
        consumablesId.add(orderprod.Box_Type__c);

        consumablesCode.add(orderprod.Sleeve_Type__r.Flower_Code__c);
        consumablesCode.add(orderprod.Flower_Food__r.Flower_Code__c);
        consumablesCode.add(orderprod.Box_Type__r.Flower_Code__c);
    }


    for(Flower_variety__c fv : [SELECT Id,Name FROM Flower_variety__c WHERE Id in:consumablesId])
    {
        mapConsumables.put(fv.Id, fv.Name);
    }
    for(Stock_Management__c stm: [SELECT Id, Name,Flower_Code__c FROM Stock_Management__c WHERE Flower_Code__c in:consumablesCode AND Farm_Name__c =: farm  ])
    {
        mapStockManagement.put(stm.Flower_Code__c, stm.Id);
    }
    for(Farm_Variety__c farmvarty:[SELECT Flower_Variety__c,Greenhouse__c,Name,Farm_Name__c,Id  FROM Farm_Variety__c WHERE Flower_Variety__c in:consumablesId AND Farm_Name__c =:farm ])
    {
        mapFarmVariety.put(farmvarty.Flower_Variety__c,farmvarty.Id);
    }
    for(Order_Product__c orderprod: orderprods)
    {
        if(orderprod.Sleeve_Type__c != null)
        {
            Consumable__c cons = new Consumable__c();
            if(mapFarmVariety.containsKey(orderprod.Sleeve_Type__c))
            {
                cons.Farm_Variety__c = mapFarmVariety.get(orderprod.Sleeve_Type__c);
            }
            cons.Farm__c = farm;
            if(mapStockManagement.containsKey(orderprod.Sleeve_Type__r.Flower_Code__c))
            {
                 cons.Stock_Management__c = mapStockManagement.get(orderprod.Sleeve_Type__r.Flower_Code__c);
            }
            cons.Flower_Variety__c =orderprod.Sleeve_Type__c;
            cons.Quantity__c = orderprod.Sleeve_Quantity__c;
            cons.Unique_Identifier__c = orderprod.Sleeve_Type__c+'_'+farm+'_'+orderprod.Id;
            if(mapConsumables.get(orderprod.Sleeve_Type__c)!=null)
            {
                cons.Name = mapConsumables.get(orderprod.Sleeve_Type__c);
            }

            consumableList.add(cons);
        }
        if(orderprod.Flower_Food__c !=null)
        {
            Consumable__c cons2 = new Consumable__c();
            if(mapFarmVariety.containsKey(orderprod.Flower_Food__c))
            {
                cons2.Farm_Variety__c = mapFarmVariety.get(orderprod.Flower_Food__c);
            }
            cons2.Farm__c = farm;
            if(mapStockManagement.containsKey(orderprod.Flower_Food__r.Flower_Code__c))
            {
                cons2.Stock_Management__c = mapStockManagement.get(orderprod.Flower_Food__r.Flower_Code__c) ;
            }
            cons2.Quantity__c = orderprod.Flower_Food_Quantity__c;
            cons2.Flower_Variety__c = orderprod.Flower_Food__c;
            cons2.Unique_Identifier__c = orderprod.Flower_Food__c+'_'+farm+'_'+orderprod.Id;
            if(mapConsumables.containsKey(orderprod.Flower_Food__c))
            {
                cons2.Name = mapConsumables.get(orderprod.Flower_Food__c);
            }

            consumableList.add(cons2);
        }
        if(orderprod.Box_Type__c !=null)
        {
            Consumable__c cons3 = new Consumable__c();
            if(mapFarmVariety.containsKey(orderprod.Box_Type__c))
            {
                cons3.Farm_Variety__c = mapFarmVariety.get(orderprod.Box_Type__c);
            }
            cons3.Farm__c = farm;
            if(mapStockManagement.containsKey(orderprod.Box_Type__r.Flower_Code__c))
            {
                cons3.Stock_Management__c = mapStockManagement.get(orderprod.Box_Type__r.Flower_Code__c);
            }

            cons3.Quantity__c = orderprod.Boxes__c;
            cons3.Flower_Variety__c = orderprod.Box_Type__c;
            cons3.Unique_Identifier__c = orderprod.Box_Type__c+'_'+farm+'_'+orderprod.Id;
            if(mapConsumables.containsKey(orderprod.Box_Type__c))
            {
                cons3.Name = mapConsumables.get(orderprod.Box_Type__c);
            }

            consumableList.add(cons3);
        }
    }
    Schema.SObjectField f = Consumable__c.Fields.Unique_Identifier__c;
    Database.UpsertResult [] cr = Database.upsert(consumableList , f, false);


}
catch(DMLException de)
{

    Integer numErrors = de.getNumDml();
    return null;
}
return orderprods;
}
}