public without sharing class AuctionFlowerController {
    
    @AuraEnabled
    public static list<wrapActionStock> fetchAvailableStockIn(String flowerName)
    {
        list<wrapActionStock> wrapStocks = new list<wrapActionStock>();
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        /*list<Stock_In__c> autionStockIns = [SELECT Id,Flower_Age__c,Flower_Variety__c,Flower_Variety__r.Name,Greenhouse__c,Greenhouse__r.Name,Remaining_Allocated_Quantity__c,Inventory__c FROM Stock_In__c 
                                            WHERE Stock_Age__c>36 AND Remaining_Allocated_Quantity__c > 0 AND Inventory__r.Type__c='Cold Store' ORDER BY createddate ASC ];*/
        /*[SELECT Id,Flower_Age__c,Flower_Variety__c,Product__c,Flower_Variety__r.Name,Greenhouse__c,Greenhouse__r.Name,Remaining_Allocated_Quantity__c,Inventory__c,Bucket_Id__c FROM Stock_In__c 
                                            WHERE Stock_Age__c>36 AND Remaining_Allocated_Quantity__c > 0 AND Inventory__r.Type__c='Cold Store' AND Flower_Variety__c!=null AND Farm__c =:farm ORDER BY Flower_Variety__r.Name, createddate ASC LIMIT 100 ]*/
        
        
        String queryString = 'SELECT Id,Flower_Age__c,Flower_Variety__c,Product__c,Flower_Variety__r.Name,Greenhouse__c,Greenhouse__r.Name,Remaining_Allocated_Quantity__c,Inventory__c,Bucket_Id__c FROM Stock_In__c '+
            				 ' WHERE  Overall_Available_Quantity__c > 0 AND Allocated_Quantity__c = null AND Inventory__r.Type__c=\'Cold Store\' AND Flower_Variety__c!=null AND  Farm__c =\''+farm+'\' AND createddate = LAST_N_DAYS:5 ' ;
        if(String.isNotBlank(flowerName))
        {
            queryString +=' AND Flower_Variety__r.Name like \'%'+flowerName+'%\'';
        }
        queryString += ' ORDER BY Flower_Variety__r.Name, createddate ASC ';
        if(String.isBlank(flowerName))
        {
            queryString +=' LIMIT 50 ';
        }
        system.debug('Query String ==========================================>'+queryString);
        for(Stock_In__c stcks:Database.query(queryString))
        {
            wrapStocks.add(new wrapActionStock(stcks,stcks.Remaining_Allocated_Quantity__c,stcks.Id));
        }
            
        return wrapStocks;
        
    }
    public class wrapActionStock
    {
        @AuraEnabled public Stock_In__c Auctionstock{get;set;}
        @AuraEnabled Public decimal QuantityAllocation{get;set;}
        @AuraEnabled Public Id stockId{get;set;}
        public wrapActionStock(Stock_In__c stock, decimal qty, Id stckId)
        {
            this.Auctionstock = stock;
            this.QuantityAllocation = qty;
            this.stockId = stckId;
        }
    }
    @AuraEnabled
    public static List<wrapActionStock>  createAuctionOrderRecords(String stocks, string deliverydate, String accountid ,String accountName) 
    {
        List<wrapActionStock> auctionStocks = (List<wrapActionStock>)JSON.deserialize(stocks, List<wrapActionStock>.class);
        try
        {
            list<Stock_In__c> stockIns = new list<Stock_In__c>();
            list<Stock_In__c> updateStockIns = new list<Stock_In__c>();
            String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
            set<Id> stockId = new set<Id>();
            set<Id> productIds = new set<Id>();
            set<Id> opplnIds = new set<Id>();
            map<Id,Id> mapOrderId = new map<Id,Id>();
            map<Id,Id> mapProds = new map<Id,Id>();
            map<Id,decimal> mapProdPrice = new map<Id,decimal>();
            map<Id,set<String>> mapBuckets = new map<Id,set<String>>();
            list<OpportunityLineItem> opplns = new list<OpportunityLineItem>();
            
            map<Id,Id> mapFlowerStockIds = new map<Id,Id>();
            map<Id,Id> stockIdCheck = new map<Id,Id>();
            for(wrapActionStock stock: auctionStocks)
            {
                productIds.add(stock.Auctionstock.Product__c);
                stock.Auctionstock.Allocated_Quantity__c = stock.QuantityAllocation;
                mapFlowerStockIds.put(stock.Auctionstock.Flower_Variety__c,stock.Auctionstock.Id);
                stockIns.add(stock.Auctionstock);
                
            }
            system.debug('Stock in================================>'+stockIns);
            list<Database.SaveResult> saveStck = Database.update(stockIns);
            for(Database.SaveResult sr:saveStck)
            {
                if(sr.isSuccess())
                {
                    stockId.add(sr.getId());
                }
            }
            if(!stockId.isEmpty())
            {
                list<Order__c> orders = new list<Order__c>();
                list<Order_Product__c> orderprods = new list<Order_Product__c>();
                set<Id> oppIds = new set<Id>();
                set<Id> orderIds = new set<Id>();
                map<String, Id> mapBoxType = new map<String, Id>();
                map<String, list<Order_Product__c>> mapFlowerVarOrderPrd = new map<String, list<Order_Product__c>>();
                for(Flower_Variety__c flowrvarty :[select id,Family__c from Flower_Variety__c where name = 'SSB KE ( 97.8cmx36.8cmx24.4cm)'])
                {
                    mapBoxType.put(flowrvarty.Family__c, flowrvarty.Id);
                }
                list<Order__c> existingOrder = [SELECT Id,Account__c FROM Order__c WHERE Name =:accountName+' '+deliverydate.replaceAll('-','') LIMIT 1];
                if(existingOrder.size()>0)
                {
                    for(Order__c extngOrd:existingOrder)
                    {
                        mapOrderId.put(extngOrd.Account__c,extngOrd.Id);
                        orderIds.add(extngOrd.Id);
                    }
                }
                else
                {
                    Order__c order = new Order__c();
                    order.Name = accountName+' '+deliverydate.replaceAll('-','');
                    order.Account__c = accountid;
                    order.Delivery_Date__c = Date.valueOf(deliverydate);
                    order.Type__c = 'Auction';
                    order.Auction__c = true;
                    order.Status__c = 'Fully Confirmed';
                    order.Progression_Status__c = 'Farm Confirmation';
                    // order.Opportunity__c = ds.getId();
                    //order.OpportunityId__c = ds.getId();
                    orders.add(order); 
                    
                    list<Database.SaveResult> saveOrder = Database.insert(orders);
                    for(Database.SaveResult ds:saveOrder)
                    {
                        if(ds.isSuccess())
                        {
                            orderIds.add(ds.getId());
                            mapOrderId.put(accountid,ds.getId());
                        }
                    }
                }
                for(Order_Product__c ordprod:[SELECT Id, Name, Order__c,Flower_Variety__c,Product__c,Quantity__c,Farm_Quantity__c,Farm__c FROM Order_Product__c WHERE Order__c IN:orderIds])
                {
                    if(mapFlowerVarOrderPrd.get(ordprod.Flower_Variety__c+'_'+ordprod.Farm__c)==null)
                    {
                        mapFlowerVarOrderPrd.put(ordprod.Flower_Variety__c+'_'+ordprod.Farm__c,new list<Order_Product__c>());
                    }
                    mapFlowerVarOrderPrd.get(ordprod.Flower_Variety__c+'_'+ordprod.Farm__c).add(ordprod);
                }
                for(AggregateResult ar: [SELECT SUM(Allocated_Quantity__c) Allocated, Flower_Variety__c,Product__c,Flower_Variety__r.Name variety,Farm__c FROM Stock_In__c WHERE Farm__c = : farm AND Id IN:stockId GROUP BY Flower_Variety__c,Product__c,Flower_Variety__r.Name,Farm__c])
                {
                    String uniqueKey = (String)ar.get('Flower_Variety__c')+'_'+(String)ar.get('Farm__c');
                    if(mapFlowerVarOrderPrd.containsKey(uniqueKey))
                    {
                        for(Order_Product__c ordPrd:mapFlowerVarOrderPrd.get(uniqueKey))
                        {
                            ordPrd.Farm_Quantity__c = ordPrd.Farm_Quantity__c+(Decimal)ar.get('Allocated');
                            ordPrd.Quantity__c = ordPrd.Quantity__c+(Decimal)ar.get('Allocated');
                            stockIdCheck.put(mapFlowerStockIds.get(ordPrd.Flower_Variety__c),ordPrd.Flower_Variety__c);
                            orderprods.add(ordPrd);
                        }
                    }
                    else
                    {
                        Order_Product__c orderProd = new Order_Product__c();
                        orderProd.Order__c = mapOrderId.get(accountid);
                        orderProd.Productid__c = (String)ar.get('Product__c');
                        orderProd.Quantity__c = (Decimal)ar.get('Allocated');
                        orderProd.Farm_Quantity__c = (Decimal)ar.get('Allocated');
                        orderProd.Flower_Variety__c = (String)ar.get('Flower_Variety__c');
                        orderProd.Product__c = (String)ar.get('Product__c');
                        orderProd.UnitPrice__c = mapProdPrice.get((String)ar.get('Product__c'));
                        orderProd.Name = (String)ar.get('variety');
                        orderProd.Farm__c = farm;
                        orderProd.Status__c = 'Awaiting Confirmation';
                        orderProd.Bunching__c = 10;
                        orderProd.Box_Type__c = mapBoxType.get('Boxes Roses');
                        stockIdCheck.put(mapFlowerStockIds.get((String)ar.get('Flower_Variety__c')),(String)ar.get('Flower_Variety__c'));
                        orderprods.add(orderProd);
                    }
                }
                set<Id> OrderProductIds = new set<Id>();
                system.debug('==================================================>Order Prorduct'+orderprods);
                list<Database.UpsertResult> upsertOrderProd = Database.upsert(orderprods);
                for(Database.UpsertResult upsrtOrder:upsertOrderProd)
                {
                    if(upsrtOrder.isSuccess())
                    {
                        OrderProductIds.add(upsrtOrder.getId());
                    }
                }
                if(!OrderProductIds.isEmpty())
                {
                    
                }
            }
            
            for(Stock_In__c stckin:stockIns)
            {
                system.debug('==============================>'+stckin.Id);
                if(!stockIdCheck.containsKey(stckin.Id))
                {
                    system.debug('==============================>'+stockIdCheck);
                    stckin.Allocated_Quantity__c = null;
                    updateStockIns.add(stckin);
                }
            }
            system.debug('==============================>'+updateStockIns);
            update updateStockIns;
        }
        catch(DmlException e) 
        {
            //get DML exception message
            throw new AuraHandledException('Error'+e.getMessage());
        }
        catch(Exception e)
        {
            //get exception message
            throw new AuraHandledException('Error'+e.getMessage());
        }
       
        
        return auctionStocks;
    }
    @AuraEnabled
    public static list<Account> fetchAccount(String searchKeyWord)
    {
        list<Account> accs=[SELECT Id,Name FROM account WHERE Name like : searchKeyWord+'%' AND Group_Type__c = 'Auction' ];
        return accs;
    }
}