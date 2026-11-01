public class StockAvailabilitySummary {
    
    public List<WrapStockAvailabilitySummary> fetchStocksRecords{get;set;}
    public List<WrapStockClassification> fetchRemStocksRecords{get;set;}
    public list<WrapDisplayDetails> fetchStocksPerFarm{get;set;}
    public StockAvailabilitySummary()
    {
        String searchDate = apexpages.currentpage().getparameters().get('searchDate');
        String selectedFarm = apexpages.currentpage().getparameters().get('selectedFarm');
        String stockPerFarm = apexpages.currentpage().getparameters().get('stockPerFarm');
        String includeHours = apexpages.currentpage().getparameters().get('includeHours');
        fetchStocksRecords = new list<WrapStockAvailabilitySummary>();
        fetchRemStocksRecords = new list<WrapStockClassification>();
        fetchStocksPerFarm = new list<WrapDisplayDetails>();
        if(String.isNotBlank(searchDate))
        {
            fetchStocksRecords = getStockAvailabilitySummary(searchDate,selectedFarm,'',stockPerFarm, Boolean.valueOf(includeHours));
            fetchRemStocksRecords = getRemstockAvailabilitySummary(searchDate,selectedFarm,'',stockPerFarm, Boolean.valueOf(includeHours));
            fetchStocksPerFarm = getStocksPerFarm(searchDate, selectedFarm, '',stockPerFarm, Boolean.valueOf(includeHours));
            
        }
        
    }
    
    @AuraEnabled
    public static list<WrapStockAvailabilitySummary> getStockAvailabilitySummary(String deliveryDate, String selectedFarm,String variety, String farmOption, boolean includeHours)   
    {
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        if(String.isNotBlank(selectedFarm))
        {
            farm = selectedFarm;
        }
        System.debug(farm);
        
        list<Order_Product__c> orderProducts = new  list<Order_Product__c>();
        set<Id> productIds = new set<Id>();
        list<AggregateResult> stockAggregate = new list<AggregateResult>();
        list<AggregateResult> orderproductAggregate = new list<AggregateResult>();
        map<String,AggregateResult> mapOrderProdResults = new map<String,AggregateResult>();
        map<String,AggregateResult> mapStockResults = new map<String,AggregateResult>();
        map<String,AggregateResult> mapStockResultsPerFarm = new map<String,AggregateResult>();
        list<WrapStockAvailabilitySummary> summaryResult = new list<WrapStockAvailabilitySummary>();
        //Date updatedDeliveryDate=Date.valueOf(deliveryDate).addDays(-2);
		Date updatedDeliveryDate=Date.valueOf(deliveryDate);
        String stockQueryString =
                'SELECT Product__c, ' +
                'Product__r.Name Name, ' +
                'Product__r.Classification__c Classification, ' +
                'Product__r.Color__c Color, ' +
                'SUM(HQ_Reserved_Quantity__c) HQ_Reserved_Quantity__c, ' +
                'SUM(Reserved_Quantity__c) Reserved_Quantity__c, ' +
                'SUM(Overall_Available_Quantity__c) Available_Qauntity__c, ' +
                'SUM(HQ_Available_Quantity__c) HQ_Available_Quantity__c ';
        if(selectedFarm == 'Group' && farmOption == 'stockPerFarm'){
            stockQueryString += ', Farm__c Farm ';
        }
        stockQueryString += ' FROM stock_In__c WHERE Overall_Available_Quantity__c > 0 AND Inventory__r.Type__c = \'Cold Store\'  AND Time_Diff_in_Minute__c > 240  ';
        
        String ordProdQueryString =
            'SELECT Product__c, ' +
            'Product__r.Name Name, ' +
            'Product__r.Classification__c Classification, ' +
            'Product__r.Color__c Color, ' +
            'SUM(Farm_Quantity__c) Farm_Quantity ';
        if(selectedFarm == 'Group' && farmOption == 'stockPerFarm'){
            ordProdQueryString += ', Farm__c Farm ';
        }
        ordProdQueryString += ' FROM Order_Product__c WHERE Quantity__c > 0 AND Opportunity__r.StageName != \'Cancelled\' AND (Status__c = \'Confirmed\' or Status__c = \'Partial\') ';
        system.debug('==========================>'+variety);                   
		if(String.isNotBlank(variety)){
            stockQueryString += ' AND Variety__c LIKE \'%'+variety+'%\'';
			ordProdQueryString += ' AND Variety_Name__c LIKE \'%'+variety+'%\'';
        }
        if(farm != null){
            if(selectedFarm!='Group'){
                stockQueryString += ' AND Farm__c = \''+farm+'\'';
                ordProdQueryString += ' AND Farm__c= \''+farm+'\'';
            }
        }
		if(deliveryDate != null){
            Date stockinDeliveryDate = Date.valueOf(deliveryDate).addDays(-7);
			stockQueryString += ' AND createddate = LAST_N_DAYS:30';
            if(includeHours){
                ordProdQueryString += ' AND Delivery_Date__c = NEXT_N_DAYS:2';
            } else{
                ordProdQueryString += ' AND Delivery_Date__c =:updatedDeliveryDate';
            }
			
		}
        stockQueryString +=
            ' GROUP BY Product__c, ' +
            'Product__r.Name, ' +
            'Product__r.Color__c, ' +
            'Product__r.Classification__c';
        if(selectedFarm == 'Group' && farmOption == 'stockPerFarm'){
            stockQueryString += ', Farm__c';
        }
        stockQueryString += ' ORDER BY Product__r.Classification__c, Product__r.Name';
        if(selectedFarm == 'Group' && farmOption == 'stockPerFarm'){
            stockQueryString += ', Farm__c';
        }
        stockQueryString += ', Product__r.Classification__c';
        ordProdQueryString +=
            ' GROUP BY Product__c, ' +
            'Product__r.Name, ' +
            'Product__r.Color__c, ' +
            'Product__r.Classification__c';
        if(selectedFarm == 'Group' && farmOption == 'stockPerFarm'){
            ordProdQueryString += ', Farm__c';
        }
        ordProdQueryString += ' ORDER BY Product__r.Classification__c, Product__r.Name'; 
        if(selectedFarm == 'Group' && farmOption == 'stockPerFarm'){
            ordProdQueryString += ', Farm__c';
        }
        ordProdQueryString += ', Product__r.Classification__c';
        system.debug('=======================>'+ordProdQueryString);
        for(AggregateResult Agskn:Database.query(stockQueryString)){
            productIds.add((Id)Agskn.get('Product__c'));
            stockAggregate.add(Agskn);
            if(selectedFarm == 'Group' && farmOption == 'stockPerFarm'){
            	mapStockResultsPerFarm.put((String)Agskn.get('Product__c') + '|' + (String)Agskn.get('Farm'), Agskn);
            } 
            mapStockResults.put((String)Agskn.get('Product__c'),Agskn);
           
        }
        system.debug('=======================>'+ordProdQueryString);
        for(AggregateResult orderProdAggrgt:Database.query(ordProdQueryString)){
            String orderProductId = (String)orderProdAggrgt.get('Product__c');
            String orderFarmName = selectedFarm == 'Group' && farmOption == 'stockPerFarm' ? (String)orderProdAggrgt.get('Farm') : null;
            String orderMapKey = selectedFarm == 'Group' && farmOption == 'stockPerFarm' ? orderProductId + '|' + String.valueOf(orderFarmName) : orderProductId;
            mapOrderProdResults.put(orderMapKey, orderProdAggrgt);  
            orderproductAggregate.add(orderProdAggrgt);
        }
        
        system.debug('=================================>'+stockAggregate);
        system.debug('=================================>The stock size is'+stockAggregate.size());
         system.debug('=================================>'+orderproductAggregate);
        /*
        * HEAD SIZE / CUT STAGE / NO OF BUDS come from the Farm Variety matching Product + farm.
        * Per-farm rows use the row's farm, a single selected farm uses that farm,
        * and Group rows combining all farms only show a value all farms agree on.
        */
        Set<Id> attributeProductIds = new Set<Id>(productIds);
        for(AggregateResult orderProdAggrgt:orderproductAggregate){
            attributeProductIds.add((Id)orderProdAggrgt.get('Product__c'));
        }
        FarmVarietyAttributeLookup farmVarietyAttributes = new FarmVarietyAttributeLookup(attributeProductIds);
        String attributeFarm = selectedFarm != 'Group' ? farm : null;

        for(AggregateResult aggrgt:orderproductAggregate){
            FarmVarietyAttributes attrs = farmVarietyAttributes.get(
                (Id)aggrgt.get('Product__c'),
                selectedFarm == 'Group' && farmOption == 'stockPerFarm' ? (String)aggrgt.get('Farm') : attributeFarm
            );
            if(selectedFarm == 'Group' && farmOption == 'stockPerFarm'){
                if( mapStockResultsPerFarm.containsKey((String)aggrgt.get('Product__c') + '|' + (String)aggrgt.get('Farm')) && mapStockResults.containsKey((String)aggrgt.get('Product__c'))){
                    summaryResult.add(new WrapStockAvailabilitySummary((String)mapStockResults.get((String)aggrgt.get('Product__c')).get('Name'),
                                                                       (Decimal)aggrgt.get('Farm_Quantity'),
                                                                       (Decimal)mapStockResultsPerFarm.get((String)aggrgt.get('Product__c') + '|' + (String)aggrgt.get('Farm')).get('Available_Qauntity__c') != null ? (Decimal)mapStockResultsPerFarm.get((String)aggrgt.get('Product__c') + '|' + (String)aggrgt.get('Farm')).get('Available_Qauntity__c') :0,
                                                                       (String)aggrgt.get('Color'),
                                                                       (String)aggrgt.get('Classification'),
                                                                       (String)aggrgt.get('Farm'),
                                                                       attrs.headSize,
                                                                        attrs.cutStage,
                                                                       attrs.noOfBuds));
                } else {
                    summaryResult.add(new WrapStockAvailabilitySummary((String)aggrgt.get('Name'),
                                                                       (Decimal)aggrgt.get('Farm_Quantity'),
                                                                       0,
                                                                       (String)aggrgt.get('Color'),
                                                                       (String)aggrgt.get('Classification'),
                                                                       (String)aggrgt.get('Farm'),
                                                                       attrs.headSize,
                                                                       attrs.cutStage,
                                                                       attrs.noOfBuds));
                }
            } else { 
                if(mapStockResults.containsKey((String)aggrgt.get('Product__c')))
                {
                    summaryResult.add(new WrapStockAvailabilitySummary((String)mapStockResults.get((String)aggrgt.get('Product__c')).get('Name'),
                                                                       (Decimal)aggrgt.get('Farm_Quantity'),
                                                                       (Decimal)mapStockResults.get((String)aggrgt.get('Product__c')).get('Available_Qauntity__c'),
                                                                       (String)aggrgt.get('Color'),
                                                                       (String)aggrgt.get('Classification'),
                                                                       attrs.headSize,
                                                                       attrs.cutStage,
                                                                       attrs.noOfBuds));
                } else {
                    summaryResult.add(new WrapStockAvailabilitySummary((String)aggrgt.get('Name'),
                                                                       (Decimal)aggrgt.get('Farm_Quantity'),
                                                                       0,
                                                                       (String)aggrgt.get('Color'),
                                                                       (String)aggrgt.get('Classification'),
                                                                       attrs.headSize,
                                                                       attrs.cutStage,
                                                                       attrs.noOfBuds));
                }
            }
            
        }
        for(AggregateResult aggrgt:stockAggregate){
            String stockProductId = (String)aggrgt.get('Product__c');
            String stockFarmName = selectedFarm == 'Group' && farmOption == 'stockPerFarm' ? (String)aggrgt.get('Farm') : null;
            String stockMapKey = selectedFarm == 'Group' && farmOption == 'stockPerFarm' ? stockProductId + '|' + String.valueOf(stockFarmName) : stockProductId;
            if(!mapOrderProdResults.containsKey(stockMapKey))
            {
                FarmVarietyAttributes attrs = farmVarietyAttributes.get(
                    (Id)stockProductId,
                    selectedFarm == 'Group' && farmOption == 'stockPerFarm' ? stockFarmName : attributeFarm
                );
                if(selectedFarm == 'Group' && farmOption == 'stockPerFarm'){
                	summaryResult.add(new WrapStockAvailabilitySummary((String)aggrgt.get('Name'),
                                                                   0.0,
                                                                   (Decimal)aggrgt.get('Available_Qauntity__c'),
                                                                   (String)aggrgt.get('Color'),
                                                                   (String)aggrgt.get('Classification'), 
                                                                   (String)aggrgt.get('Farm'),
                                                                   attrs.headSize,
                                                                   attrs.cutStage,
                                                                       attrs.noOfBuds));
                } else {
                    summaryResult.add(new WrapStockAvailabilitySummary((String)aggrgt.get('Name'),
                                                                   0.0,
                                                                   (Decimal)aggrgt.get('Available_Qauntity__c'),
                                                                   (String)aggrgt.get('Color'),
                                                                   (String)aggrgt.get('Classification'),
                                                                   attrs.headSize,
                                                                   attrs.cutStage,
                                                                       attrs.noOfBuds));
                }
            }
        }
        
        
        System.debug('The summary of the results are as follows=======================>'+summaryResult);
        return summaryResult;
        
        
    }
    
    @AuraEnabled
    public static list<WrapStockAgeing> getStockAgeing(String deliveryDate, String selectedFarm,String variety){
        
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        if(String.isNotBlank(selectedFarm))
        {
            farm = selectedFarm;
        }
        System.debug(farm);
        
        list<Order_Product__c> orderProducts = new  list<Order_Product__c>();
        set<Id> productIds = new set<Id>();
        list<Stock_In__c> stockAggregate = new list<Stock_In__c>();
        list<AggregateResult> orderproductAggregate = new list<AggregateResult>();
        Map<String,Stock_In__c> aggregateMapStocks=new Map<String,Stock_In__c>();
        map<String,AggregateResult> mapOrderProdResults = new map<String,AggregateResult>();        
        list<WrapStockAvailabilitySummary> summaryResult = new list<WrapStockAvailabilitySummary>();
        List<WrapStockAgeing> wrapStockAgeing=new List<WrapStockAgeing>();
        //Date.valueOf(deliveryDate).addDays(-2) 
        
        if(String.isNotBlank(variety)){
            if(selectedFarm!='Group'){
                String newSearchText = '%'+variety+'%'; 
                for(Stock_In__c Agskn:[SELECT Product__c, X24_Hours__c,X48_Hours__c,X72_Hours__c,Product__r.Name ,Above_72_Hours__c FROM stock_In__c 
                                       WHERE Variety__c LIKE :newSearchText AND  Overall_Available_Quantity__c > 0 AND Inventory__r.Type__c = 'Cold Store' AND Farm__c=:farm AND Time_Diff_in_Minute__c > 240 AND createddate = LAST_N_DAYS:30
                                      ])
                {
                    
                    stockAggregate.add(Agskn);
                    aggregateMapStocks.put((String)Agskn.get('Product__c'),Agskn);  
                    
                    
                    //(String)Agskn.get('Product__c');
                }
                
                
            }else{
                String newSearchText = '%'+variety+'%'; 
                for(Stock_In__c Agskn:[SELECT Product__c, X24_Hours__c,X48_Hours__c,X72_Hours__c,Product__r.Name ,Above_72_Hours__c FROM stock_In__c 
                                       WHERE Variety__c LIKE :newSearchText AND  Overall_Available_Quantity__c > 0 AND Inventory__r.Type__c = 'Cold Store' AND  Farm__c=:'Maasai' AND Time_Diff_in_Minute__c > 240 AND createddate = LAST_N_DAYS:30
                                      ])
                {
                    
                    stockAggregate.add(Agskn);
                    aggregateMapStocks.put((String)Agskn.get('Product__c'),Agskn);
                    
                    //(String)Agskn.get('Product__c');
                }
                
                
            }
            
        }else{
            if(selectedFarm!='Group'){
                for(Stock_In__c Agskn:[SELECT Product__c, X24_Hours__c,X48_Hours__c,X72_Hours__c,Product__r.Name ,Above_72_Hours__c FROM stock_In__c WHERE   Overall_Available_Quantity__c > 0 AND  Inventory__r.Type__c = 'Cold Store'AND Farm__c=:farm AND Time_Diff_in_Minute__c > 240 AND createddate = LAST_N_DAYS:30
                                      ])
                {
                    
                    stockAggregate.add(Agskn);
                    aggregateMapStocks.put((String)Agskn.get('Product__c'),Agskn);
                    
                    
                    //(String)Agskn.get('Product__c');
                }
                
                
            }else{
                for(Stock_In__c Agskn:[SELECT Product__c,X24_Hours__c,X48_Hours__c,X72_Hours__c,Product__r.Name ,Above_72_Hours__c FROM stock_In__c WHERE  Farm__c=:'Maasai' AND  Overall_Available_Quantity__c > 0 AND Inventory__r.Type__c = 'Cold Store' AND Time_Diff_in_Minute__c > 240 AND createddate = LAST_N_DAYS:30
                                      ])
                {
                    
                    stockAggregate.add(Agskn);
                    aggregateMapStocks.put((String)Agskn.get('Product__c'),Agskn);
                    
                    //(String)Agskn.get('Product__c');
                }
                
                
            }
            
        }
        system.debug('=================================>'+stockAggregate);
        Map<String, WrapStockAgeing> aggregateMapStocksmap = new Map <String, WrapStockAgeing>();
        
        for(Stock_In__c aggrgt:stockAggregate)
        {
            System.debug('The aggregate stocks are as follows=======>'+(String)aggrgt.get('Product__c'));
            if(aggregateMapStocks.containsKey((String)aggrgt.get('Product__c'))){
                
                if (aggregateMapStocksmap.containsKey((String)aggrgt.Product__r.Name))
                {
                    
                    WrapStockAgeing wrapper = aggregateMapStocksmap.get(((String)aggrgt.Product__r.Name));
                                     
                    wrapper.x24Hours = wrapper.x24Hours + (Integer)aggrgt.X24_Hours__c;
                    wrapper.x48Hours = wrapper.x48Hours +   (Integer)aggrgt.X48_Hours__c;
                    wrapper.x72Hours = wrapper.x72Hours+(Integer)aggrgt.X72_Hours__c;
                    wrapper.xAbove72Hours =  wrapper.xAbove72Hours+ (Integer)aggrgt.Above_72_Hours__c;      
                    
                    //put it back to the map
                    
                    aggregateMapStocksmap.put(((String)aggrgt.Product__r.Name), wrapper);
                    
                }
                else
                {
                    
                    aggregateMapStocksmap.put((String)aggrgt.Product__r.Name, new WrapStockAgeing((String)aggrgt.Product__r.Name,(Integer)aggrgt.X24_Hours__c,(Integer)aggrgt.X48_Hours__c,(Integer)aggrgt.X72_Hours__c,(Integer)aggrgt.Above_72_Hours__c)); 
                    
                    
                }
            }
            
        }
        System.debug('The wrapStockAgeing================>'+aggregateMapStocksmap.values());
        
        
        return aggregateMapStocksmap.values();
        
    }

    @AuraEnabled
    public static list<WrapStockClassification> getRemstockAvailabilitySummary(String deliveryDate, String selectedFarm,String variety, String farmOption, boolean includeHours)
    {
        list<WrapStockClassification> stockClassifications = new list<WrapStockClassification>();
        list<WrapDisplayDetails> results = new list<WrapDisplayDetails>();
        map<String,map<String,map<Decimal,String>>> mapFlowerNameLength = new map<String,map<String,map<Decimal,String>>>();
        map<String,map<String,list<WrapRemainingStocks>>> mapRemainingStocks = new map<String,map<String,list<WrapRemainingStocks>>>();
        for(WrapStockAvailabilitySummary availableStock: getStockAvailabilitySummary(deliveryDate,selectedFarm,variety,farmOption, includeHours))
        {
            WrapRemainingStocks remstocks = new WrapRemainingStocks();
            String recordName = availableStock.FlowerName;
            String regexString = '[a-zA-Z]{1,}|\\-';
            String regexNumber = '[0-9]{1,}|\\-';
            String flowerLength = recordName.replaceAll(regexString, '').trim();
            String flowerName = recordName.replaceAll(regexNumber, '').trim();
            remstocks.flowerName = flowerName;
            remstocks.flowerLength = flowerLength;
            remstocks.flowerColor = availableStock.color;
            remstocks.headSize = availableStock.headSize;
            remstocks.cutStage = availableStock.cutStage;
            remstocks.noOfBuds = availableStock.noOfBuds;
            remstocks.stock = availableStock.StockQuantity - availableStock.confirmedQuantity;
            remstocks.classification = availableStock.classification;
            mapFlowerNameLength.put(flowerName,new map<String,map<Decimal,String>>());
            mapFlowerNameLength.get(flowerName).put(flowerLength,new map<Decimal,String>());
            mapFlowerNameLength.get(flowerName).get(flowerLength).put(availableStock.StockQuantity - availableStock.confirmedQuantity,availableStock.color);
            if(mapRemainingStocks.get(flowerName)==null)
            {
                mapRemainingStocks.put(flowerName, new map<String,list<WrapRemainingStocks>>());
            }
            if(mapRemainingStocks.get(flowerName).get(availableStock.classification)==null)
            {
                mapRemainingStocks.get(flowerName).put(availableStock.classification, new list<WrapRemainingStocks>());
            }
            mapRemainingStocks.get(flowerName).get(availableStock.classification).add(remstocks);
        }
        
        map<String,list<String>> mapLengthDetails =  new  map<String,list<String>>();
        map<String,list<WrapDisplayDetails>> mapStockClassification = new map<String,list<WrapDisplayDetails>>();
        for(String flwrName:mapRemainingStocks.keySet())
        {
            WrapDisplayDetails recrds = new WrapDisplayDetails();
            recrds.flowerName = flwrName;
            
            for(String classific: mapRemainingStocks.get(flwrName).keySet())
            {
                Decimal total = 0;
                for(WrapRemainingStocks stck: mapRemainingStocks.get(flwrName).get(classific))
                {
                    recrds.flowerColor = stck.flowerColor;
                    recrds.headSize = stck.headSize;
                    recrds.cutStage = stck.cutStage;
                    recrds.noOfBuds = stck.noOfBuds;
                    if(stck.flowerLength.contains('35'))
                    {
                        recrds.length35 = stck.stock !=null ? stck.stock: 0;
                    }
                    else if(stck.flowerLength.contains('40'))
                    {
                        recrds.length40 = stck.stock !=null ? stck.stock: 0;
                    }
                    else if(stck.flowerLength.contains('50'))
                    {
                        recrds.length50 = stck.stock !=null ? stck.stock: 0;
                    }
                    else if(stck.flowerLength.contains('60'))
                    {
                        recrds.length60 = stck.stock !=null ? stck.stock: 0;
                    }
                    else if(stck.flowerLength.contains('70'))
                    {
                        recrds.length70 = stck.stock !=null ? stck.stock: 0;
                    }
                    else if(stck.flowerLength.contains('80'))
                    {
                        recrds.length80 = stck.stock !=null ? stck.stock: 0;
                    }
                    else if(stck.flowerLength.contains('90'))
                    {
                        recrds.length90 = stck.stock !=null ? stck.stock: 0;
                    }
                    else if(stck.flowerLength.contains('100'))
                    {
                        recrds.length100 = stck.stock !=null ? stck.stock: 0;
                    }
                    total = total + stck.stock;
                }
                recrds.Total = total;
                if(mapStockClassification.get(classific) == null)
                {
                    mapStockClassification.put(classific, new list<WrapDisplayDetails>());
                }
                mapStockClassification.get(classific).add(recrds);
                results.add(recrds);
            }
            
        }
        
        for(String clsic:mapStockClassification.keySet())
        {
            WrapStockClassification stcks = new WrapStockClassification();
            stcks.classification = clsic;
            stcks.stockDetails = mapStockClassification.get(clsic);
            stockClassifications.add(stcks);
        }
        return stockClassifications;
    }
    
    @AuraEnabled
    public static list<WrapDisplayDetails> getStocksPerFarm(String deliveryDate, String selectedFarm, String variety,String farmOption, boolean includeHours){
        list<WrapDisplayDetails> stocksPerFarm = new list<WrapDisplayDetails>();
        map<String, map<String,map<String,list<WrapRemainingStocks>>>> mapRemainingStocks = new map<String, map<String,map<String,list<WrapRemainingStocks>>>>();
        for(WrapStockAvailabilitySummary availableStock: getStockAvailabilitySummary(deliveryDate,selectedFarm,variety,farmOption, includeHours))
        {
            WrapRemainingStocks remstocks = new WrapRemainingStocks();
            String recordName = availableStock.FlowerName;
            String regexString = '[a-zA-Z]{1,}|\\-';
            String regexNumber = '[0-9]{1,}|\\-';
            String flowerLength = recordName.replaceAll(regexString, '').trim();
            String flowerName = recordName.replaceAll(regexNumber, '').trim();
            String farmName = availableStock.FarmName ?? selectedFarm;
            system.debug('The farm name is as follows==================>'+farmName);
            remstocks.flowerName = flowerName;
            remstocks.flowerLength = flowerLength;
            remstocks.flowerColor = availableStock.color;
            remstocks.headSize = availableStock.headSize;
            remstocks.cutStage = availableStock.cutStage;
            remstocks.noOfBuds = availableStock.noOfBuds;
            Decimal remainingStockValue = availableStock.StockQuantity - availableStock.confirmedQuantity;
            remstocks.stock = remainingStockValue > 0 ? remainingStockValue:0;
            remstocks.classification = availableStock.classification;
            if(mapRemainingStocks.get(farmName)==null)
            {
                mapRemainingStocks.put(farmName, new map<String, map<String,list<WrapRemainingStocks>>>());
            }
            if(mapRemainingStocks.get(farmName).get(flowerName)==null)
            {
                mapRemainingStocks.get(farmName).put(flowerName, new map<String, list<WrapRemainingStocks>>());
            }
            if(mapRemainingStocks.get(farmName).get(flowerName).get(availableStock.classification)==null)
            {
                mapRemainingStocks.get(farmName).get(flowerName).put(availableStock.classification, new list<WrapRemainingStocks>());
            }
            mapRemainingStocks.get(farmName).get(flowerName).get(availableStock.classification).add(remstocks);
            system.debug('The remaining stocks are as follows==================>'+mapRemainingStocks);
        }
        for(String frmName:mapRemainingStocks.keySet())
        {
            for(String flwrName:mapRemainingStocks.get(frmName).keySet())
            {
                WrapDisplayDetails recrds = new WrapDisplayDetails();
                recrds.farm = frmName;
                recrds.flowerName = flwrName;
                
                for(String classific: mapRemainingStocks.get(frmName).get(flwrName).keySet())
                {
                    recrds.classification = classific;
                    Decimal total = 0;
                    for(WrapRemainingStocks stck: mapRemainingStocks.get(frmName).get(flwrName).get(classific))
                    {
                        recrds.flowerColor = stck.flowerColor;
                    recrds.headSize = stck.headSize;
                    recrds.cutStage = stck.cutStage;
                    recrds.noOfBuds = stck.noOfBuds;
                        if(stck.flowerLength.contains('35'))
                        {
                            recrds.length35 = stck.stock !=null ? stck.stock: 0;
                        }
                        else if(stck.flowerLength.contains('40'))
                        {
                            recrds.length40 = stck.stock !=null ? stck.stock: 0;
                        }
                        else if(stck.flowerLength.contains('50'))
                        {
                            recrds.length50 = stck.stock !=null ? stck.stock: 0;
                        }
                        else if(stck.flowerLength.contains('60'))
                        {
                            recrds.length60 = stck.stock !=null ? stck.stock: 0;
                        }
                        else if(stck.flowerLength.contains('70'))
                        {
                            recrds.length70 = stck.stock !=null ? stck.stock: 0;
                        }
                        else if(stck.flowerLength.contains('80'))
                        {
                            recrds.length80 = stck.stock !=null ? stck.stock: 0;
                        }
                        else if(stck.flowerLength.contains('90'))
                        {
                            recrds.length90 = stck.stock !=null ? stck.stock: 0;
                        }
                        else if(stck.flowerLength.contains('100'))
                        {
                            recrds.length100 = stck.stock !=null ? stck.stock: 0;
                        } 
                        total = total + stck.stock;
                    }
                    recrds.Total = total;
                    stocksPerFarm.add(recrds);
                }
            }
        }
        
        return stocksPerFarm;
    }

    public class FarmVarietyAttributes
    {
        public String headSize{get;set;}
        public String cutStage{get;set;}
        public String noOfBuds{get;set;}
    }

    /*
    * Head Size, Cut Stage and No of Buds per Product + farm, read from Farm_Variety__c.
    * Stock In / Order Product have no Farm Variety lookup, so the Farm Variety is matched on
    * Product__c + Farm_Name__c. Where a farm has several Farm Varieties for a product,
    * the active, most recently modified one wins.
    */
    public class FarmVarietyAttributeLookup
    {
        private map<String, FarmVarietyAttributes> mapByProductFarm = new map<String, FarmVarietyAttributes>();
        private map<Id, list<FarmVarietyAttributes>> mapByProduct = new map<Id, list<FarmVarietyAttributes>>();

        public FarmVarietyAttributeLookup(Set<Id> productIds)
        {
            if(productIds == null || productIds.isEmpty())
            {
                return;
            }
            for(Farm_Variety__c fv : [SELECT Product__c, Farm_Name__c, Head_Size__c, Cut_Stage__c, No_of_Buds__c
                                      FROM Farm_Variety__c
                                      WHERE Product__c IN :productIds AND Farm_Name__c != null
                                      ORDER BY Is_Active__c DESC, LastModifiedDate DESC])
            {
                String key = fv.Product__c + '|' + fv.Farm_Name__c;
                if(mapByProductFarm.containsKey(key))
                {
                    continue;
                }
                FarmVarietyAttributes attrs = new FarmVarietyAttributes();
                attrs.headSize = fv.Head_Size__c;
                attrs.cutStage = fv.Cut_Stage__c;
                attrs.noOfBuds = fv.No_of_Buds__c;
                mapByProductFarm.put(key, attrs);
                if(!mapByProduct.containsKey(fv.Product__c))
                {
                    mapByProduct.put(fv.Product__c, new list<FarmVarietyAttributes>());
                }
                mapByProduct.get(fv.Product__c).add(attrs);
            }
        }

        // farmName blank = row combines all farms: keep a value only when every farm that has one agrees
        public FarmVarietyAttributes get(Id productId, String farmName)
        {
            if(String.isNotBlank(farmName))
            {
                FarmVarietyAttributes attrs = mapByProductFarm.get(productId + '|' + farmName);
                return attrs != null ? attrs : new FarmVarietyAttributes();
            }
            FarmVarietyAttributes combined = new FarmVarietyAttributes();
            list<FarmVarietyAttributes> perFarm = mapByProduct.get(productId);
            if(perFarm == null)
            {
                return combined;
            }
            Set<String> headSizes = new Set<String>();
            Set<String> cutStages = new Set<String>();
            Set<String> noOfBuds = new Set<String>();
            for(FarmVarietyAttributes attrs : perFarm)
            {
                if(String.isNotBlank(attrs.headSize)) headSizes.add(attrs.headSize);
                if(String.isNotBlank(attrs.cutStage)) cutStages.add(attrs.cutStage);
                if(String.isNotBlank(attrs.noOfBuds)) noOfBuds.add(attrs.noOfBuds);
            }
            combined.headSize = headSizes.size() == 1 ? new list<String>(headSizes)[0] : null;
            combined.cutStage = cutStages.size() == 1 ? new list<String>(cutStages)[0] : null;
            combined.noOfBuds = noOfBuds.size() == 1 ? new list<String>(noOfBuds)[0] : null;
            return combined;
        }
    }

    public class WrapStockAvailabilitySummary
    {
        @AuraEnabled public string FlowerName{get;set;}
        @AuraEnabled public string color{get;set;}
        @AuraEnabled public string classification{get;set;}
        @AuraEnabled public Decimal confirmedQuantity{get;set;}
        @AuraEnabled public Decimal StockQuantity{get;set;}
        @AuraEnabled public Decimal remainingStocks{get;set;}
        @AuraEnabled public string FarmName{get;set;}
        @AuraEnabled public String headSize { get; set; }
        @AuraEnabled public String cutStage { get; set; }
        @AuraEnabled public String noOfBuds { get; set; }
        //@AuraEnabled public Integer  flowerAgeing{get;set;}
        public WrapStockAvailabilitySummary(string FName,Decimal conQty,Decimal stckQty,String colr,String classific)
        {
            this.FlowerName = FName;
            this.confirmedQuantity = conQty;
            this.StockQuantity = stckQty;
            this.remainingStocks = stckQty - conQty;
            this.color = colr;
            this.classification = classific;           
            //this.flowerAgeing= (system.today()).daysBetween(Date.valueOf(createdDate));
        }
        public WrapStockAvailabilitySummary(string FName,Decimal conQty,Decimal stckQty,String colr,String classific, String frmName)
        {
            this.FlowerName = FName;
            this.confirmedQuantity = conQty;
            this.StockQuantity = stckQty;
            this.remainingStocks = stckQty - conQty;
            this.color = colr;
            this.classification = classific;   
            this.FarmName = frmName;
            //this.flowerAgeing= (system.today()).daysBetween(Date.valueOf(createdDate));
        }
        // Constructor for summary rows without farm-level grouping.
        public WrapStockAvailabilitySummary(
            String FName,
            Decimal conQty,
            Decimal stckQty,
            String colr,
            String classific,
            String headSize,
            String cutStage,
            String noOfBuds
        ) {
            this.FlowerName = FName;
            this.confirmedQuantity = conQty;
            this.StockQuantity = stckQty;
            this.remainingStocks = stckQty - conQty;
            this.color = colr;
            this.classification = classific;
            this.headSize = headSize;
            this.cutStage = cutStage;
            this.noOfBuds = noOfBuds;
        }

        public WrapStockAvailabilitySummary(
            String FName,
            Decimal conQty,
            Decimal stckQty,
            String colr,
            String classific,
            String frmName,
            String headSize,
            String cutStage,
            String noOfBuds
        ) {
            this.FlowerName = FName;
            this.confirmedQuantity = conQty;
            this.StockQuantity = stckQty;
            this.remainingStocks = stckQty - conQty;
            this.color = colr;
            this.classification = classific;
            this.FarmName = frmName;
            this.headSize = headSize;
            this.cutStage = cutStage;
            this.noOfBuds = noOfBuds;
        }
    }
    public class WrapRemainingStocks
    {
        @AuraEnabled public String flowerName{get;set;}
        @AuraEnabled public String flowerLength{get;set;}
        @AuraEnabled public String flowerColor{get;set;}
        @AuraEnabled public String headSize{get;set;}
        @AuraEnabled public String cutStage{get;set;}
        @AuraEnabled public String noOfBuds{get;set;}
        @AuraEnabled public String classification{get;set;}
        @AuraEnabled public Decimal stock{get;set;}
        
    }
    public class WrapStockClassification
    {
        @AuraEnabled public String classification{get;set;}
        @AuraEnabled public String farm{get;set;}
        @AuraEnabled public list<WrapDisplayDetails> stockDetails{get;set;}
    }
    public class WrapDisplayDetails
    {
        @AuraEnabled public String classification{get;set;}
        @AuraEnabled public String farm{get;set;}
        @AuraEnabled public String flowerName{get;set;}
        @AuraEnabled public String flowerColor{get;set;}
        @AuraEnabled public String headSize{get;set;}
        @AuraEnabled public String cutStage{get;set;}
        @AuraEnabled public String noOfBuds{get;set;}
        @AuraEnabled public Decimal length35{get;set;}
        @AuraEnabled public Decimal length40{get;set;}
        @AuraEnabled public Decimal length50{get;set;}
        @AuraEnabled public Decimal length60{get;set;}
        @AuraEnabled public Decimal length70{get;set;}
        @AuraEnabled public Decimal length80{get;set;}
        @AuraEnabled public Decimal length90{get;set;}
        @AuraEnabled public Decimal length100{get;set;}
        @AuraEnabled public Decimal Total{get;set;}
    }
    
    public class WrapStockAgeing
    {
        @AuraEnabled public string FlowerVariety{get;set;}
        @AuraEnabled public Integer x24Hours{get;set;}
        @AuraEnabled public Integer x48Hours{get;set;}
        @AuraEnabled public Integer x72Hours{get;set;}
        @AuraEnabled public Integer  xAbove72Hours{get;set;}
        public WrapStockAgeing(string FlowerVariety,Integer x24Hours,Integer x48Hours,Integer x72Hours,Integer  xAbove72Hours)
        {
            this.FlowerVariety = FlowerVariety;
            this.x24Hours = x24Hours;
            this.x48Hours = x48Hours;
            this.x72Hours = x72Hours;
            this.xAbove72Hours = xAbove72Hours;           
            //this.flowerAgeing= (system.today()).daysBetween(Date.valueOf(createdDate));
        }
    }
    
    
}