public class AllocationController {
    
    @AuraEnabled
    public static User getCurrentUser() {
        User toReturn = [SELECT Id, Name, Farm__c FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        return toReturn;
    }
     
    @AuraEnabled
    public static Map<String, list<wrapOrderProducts>> getUnallocatedOrders(String selectedDate, String selectedFarm, String status)
    {
        Map<String, list<Order_Product__c>>  accountNameToOrderProductList = new map <String, list<Order_Product__c>>(); 
        map<String, list<wrapOrderProducts>> mapOrderProdStock = new  map<String, list<wrapOrderProducts>>();
        Map<string, Map<String, list<Order_Product__c>>>  accountNameOppotunityToOrderProductList = new Map<string, Map<String, list<Order_Product__c>>>(); 
        map<Id, list<Inventory__c>> mapInventory = new map<Id, list<Inventory__c>>();
        set<Id> flowervarieties = new set<Id>();
        system.debug('SSSSSSSSSSSS     0000000000000  '+ selectedDate + '  selectedFarm  '+selectedFarm);
        //AND Status__c = 'HQ Confirmed'
        /*[SELECT Id,Name, Farm__c, Processing_Status__c, Productid__c, Order__c,Order__r.Name, Order__r.Delivery_Date__c, Order__r.Account__r.Name, Allocation_Remaining_Qty__c, Allocated_Quantity__c, Buckets_Allocated__c, Farm_Quantity__c, 
                                                Quantity__c,Unapproved_Buckets__c,Inventory__c,Order__r.Owner.Email,Opportunity__r.Name,Flower_Variety__c
                                                FROM Order_Product__c
                                                WHERE Order__r.Delivery_Date__c =:Date.valueOf(selectedDate)
                                                AND Farm__c =: selectedFarm 
                                                AND Farm_Quantity__c >0
                                                AND Opportunity__r.StageName != 'Cancelled'
                                                //   AND Processing_Status__c = 'Farm Confirmation'  //Debating whether to add In Grading & Farm confirmation
                                                AND Allocation_Remaining_Qty__c > 0
                                               ];  */ 
        
        
        //system.debug('SSSSSSSSSSSS     1111111 '+currentOrders);
        String queryString = 'SELECT Id,Name, Farm__c, Processing_Status__c, Productid__c, Product__c,Order__c,Order__r.Name, Order__r.Delivery_Date__c, Order__r.Account__r.Name, Allocation_Remaining_Qty__c, Allocated_Quantity__c, Buckets_Allocated__c, Farm_Quantity__c, '+
                                                ' Quantity__c,Unapproved_Buckets__c,Inventory__c,Order__r.Owner.Email,Opportunity__r.Name,Flower_Variety__c,Order__r.Team__c'+
                                                ' FROM Order_Product__c WHERE Farm_Quantity__c >0 ';
        Datetime sdt = datetime.newInstance(Date.valueOf(selectedDate).year(), Date.valueOf(selectedDate).month(),Date.valueOf(selectedDate).day());
        String startTimeFormat = sdt.format('yyyy-MM-dd');
        queryString  +=' AND Order__r.Delivery_Date__c = '+startTimeFormat;
        queryString +=' AND Opportunity__r.StageName != \'Cancelled\'';
        queryString  +=' AND  Farm__c = \''+selectedFarm+'\'';
        if(string.isNotBlank(status))
        {
            if(status=='Allocated')
            {
               queryString +=' AND Allocated_Quantity__c > 0 ';
            }
            if(status == 'Unallocated')
            {
               queryString +=' AND Allocation_Remaining_Qty__c > 0 ';
            }
        }
        system.debug('==========================================================>'+queryString);
        system.debug('=========================================================>'+Database.query(queryString));
        list<Order_Product__c> currentOrders = Database.query(queryString);
        for(Order_Product__c op: currentOrders)
        {
            String accountName;
            
            system.debug('SSSSSSSSSSSSSSSS 3333 '+op.Order__r.Account__r.Name );
            
            accountName = op.Opportunity__r.Name;
            if(op.Flower_Variety__c!=null)
            {
                flowervarieties.add(op.Flower_Variety__c);
            }
            
            if(accountNameToOrderProductList.get(accountName) == null)
            {
                accountNameToOrderProductList.put(accountName,  new list<Order_Product__c>());                
            }
            accountNameToOrderProductList.get(accountName).add(op);
            
        }
        
        system.debug('SSSSSSSSSSSS     777777777 flowervarieties '+flowervarieties);
		for(Inventory__c invent:[SELECT Id,Available_Quantity__c, Flower_Variety__c  FROM Inventory__c WHERE Type__c = 'Cold Store' AND Farm__c =:selectedFarm  AND  Flower_Variety__c IN:flowervarieties])
        {
            if(invent.Flower_Variety__c!=null)
            {
                if(mapInventory.get(invent.Flower_Variety__c)==null)
                {
                    mapInventory.put(invent.Flower_Variety__c, new list<Inventory__c>());
                }
                mapInventory.get(invent.Flower_Variety__c).add(invent);
            }
        }
        
        map<id,Decimal> mapStockIns = new map<id,Decimal>();
        // Cold store stock from the last 7 days, plus longer-lived varieties (Gypsophila: 10 days) still within their shelf life
        for(AggregateResult stckIn:[SELECT Flower_Variety__c,SUM(Overall_Available_Quantity__c) qty FROM Stock_In__c
                                   			 WHERE Inventory__r.Type__c = 'Cold Store' AND Farm__c =:selectedFarm and Flower_Variety__c IN:flowervarieties AND Overall_Available_Quantity__c > 0 AND (CreatedDate  = LAST_N_DAYS:7 OR Extended_Shelf_Life__c = true)
                                    		 GROUP BY Flower_Variety__c
                                   ])
        {
            mapStockIns.put((String)stckIn.get('Flower_Variety__c'),(Decimal)stckin.get('qty'));
        }
        map<id,Decimal> mapWarmStockQty = new map<id,Decimal>();
        for(AggregateResult stckIn:[SELECT Product__c, Farm__c,Flower_Variety__c,SUM(Overall_Available_Quantity__c) qty FROM Stock_In__c 
                                    WHERE  Inventory__r.Type__c = 'Warm Room' AND Flower_Variety__c in :flowervarieties  AND Overall_Available_Quantity__c > 0 
                                    AND CreatedDate  = LAST_N_DAYS:7 AND CreatedDate <: system.today().addDays(-3) AND Farm__c=:selectedFarm
                                    GROUP BY Flower_Variety__c,Product__c, Farm__c
                                   ])
        {
            mapWarmStockQty.put((Id)stckIn.get('Flower_Variety__c'),(Decimal)stckIn.get('qty'));
        }
        system.debug('SSSSSSSSSSSS     8888888888888 flowervarieties '+mapInventory);
        for(Order_Product__c ordrprod: currentOrders)
        {
            Decimal totalStocks = 0;
            if(mapStockIns.containsKey(ordrprod.Flower_Variety__c) && mapWarmStockQty.containsKey(ordrprod.Flower_Variety__c))
            {
                totalStocks = mapStockIns.get(ordrprod.Flower_Variety__c) +  mapWarmStockQty.get(ordrprod.Flower_Variety__c);
            }
            else
            {
                totalStocks = mapStockIns.containsKey(ordrprod.Flower_Variety__c) ? mapStockIns.get(ordrprod.Flower_Variety__c) : mapWarmStockQty.containsKey(ordrprod.Flower_Variety__c) ? mapWarmStockQty.get(ordrprod.Flower_Variety__c) : 0;
            }
            
            if(mapOrderProdStock.get(ordrprod.Opportunity__r.Name)==null)
            {
                mapOrderProdStock.put(ordrprod.Opportunity__r.Name, new list<wrapOrderProducts>());
            }
            mapOrderProdStock.get(ordrprod.Opportunity__r.Name).add(new wrapOrderProducts(ordrprod,
                                                                                          totalStocks,
                                                                                          ordrprod.Allocated_Quantity__c!=null && totalStocks >0 && totalStocks > ordrprod.Allocated_Quantity__c   ? totalStocks - ordrprod.Allocated_Quantity__c: ordrprod.Allocated_Quantity__c!=null && totalStocks >0 && ordrprod.Allocated_Quantity__c > totalStocks ? ordrprod.Allocated_Quantity__c - totalStocks:totalStocks,
                                                                                          ordrprod.Order__c));
            
            /*if(mapStockIns.containsKey(ordrprod.Flower_Variety__c))
            {
                Decimal totalStocks = mapStockIns.get(ordrprod.Flower_Variety__c);
                system.debug('==================>'+totalStocks+' '+ordrprod.Flower_Variety__c);
                if(mapOrderProdStock.get(ordrprod.Opportunity__r.Name)==null)
                {
                    mapOrderProdStock.put(ordrprod.Opportunity__r.Name, new list<wrapOrderProducts>());
                }
                mapOrderProdStock.get(ordrprod.Opportunity__r.Name).add(new wrapOrderProducts(ordrprod,totalStocks,ordrprod.Allocated_Quantity__c!=null  ? totalStocks - ordrprod.Allocated_Quantity__c:totalStocks,ordrprod.Order__c));
                
            }
            else
            {
                if(mapOrderProdStock.get(ordrprod.Opportunity__r.Name)==null)
                {
                    mapOrderProdStock.put(ordrprod.Opportunity__r.Name, new list<wrapOrderProducts>());
                }
                mapOrderProdStock.get(ordrprod.Opportunity__r.Name).add(new wrapOrderProducts(ordrprod,0,0,ordrprod.Order__c));
            }*/
            
        }
         
        
        return mapOrderProdStock;        
    }
    @AuraEnabled
    public static list<Order_Product__c> updateOrderProducts(list<Order_Product__c> orderProds, String selectedFarm,String selectedDate, String OrderProdMap)
    {
        system.debug('=======================================================> '+OrderProdMap);
        list<object> orderProductMap = (list<object>)JSON.deserializeUntyped(OrderProdMap);
        //List<wrapOrderProducts> orderProductMap = (List<wrapOrderProducts>)JSON.deserializeUntyped(OrderProdMap,wrapOrderProducts.class);
        map<Id,Decimal> mapOrderProdStcks = new map<Id,Decimal>();
        for(object recd:orderProductMap)
        {
            Map<String, Object> records = (Map<String, Object>)recd;
            //Order_Product__c ordprd = ;
            //mapOrderProdStcks.put(ordprd.Id,(Decimal)records.get('availableStock'));
            map<String, Object> maporderProds = (Map<String, Object>)records.get('orderproducts');
            mapOrderProdStcks.put((Id)maporderProds.get('Id'),(Decimal)records.get('availableStockAfterIssue'));
            system.debug('=======================================================> '+(Object)records.get('orderproducts'));
            
        }
        
        list<Order_Product__c> orderproducts = new list<Order_Product__c>();
        
        for(Order_Product__c ordprod:orderProds)
        {
            /*if(mapOrderProdStcks.containsKey(ordprod.Id))
            {
                if(ordprod.Allocated_Quantity__c==null || ordprod.Allocated_Quantity__c ==0)
                {
                    if(mapOrderProdStcks.get(ordprod.Id)>ordprod.Farm_Quantity__c)
                    {
                        ordprod.Allocated_Quantity__c = ordprod.Farm_Quantity__c;
                    }
                    if(mapOrderProdStcks.get(ordprod.Id)<ordprod.Farm_Quantity__c)
                    {
                        ordprod.Allocated_Quantity__c = mapOrderProdStcks.get(ordprod.Id);
                    } 
                }
                else
                {
                    if(mapOrderProdStcks.get(ordprod.Id)>ordprod.Allocated_Quantity__c)
                    {
                        ordprod.Allocated_Quantity__c = ordprod.Allocated_Quantity__c + ordprod.Allocation_Remaining_Qty__c;
                    }
                    
                }
                
            }*/
            ordprod.Allocated_Quantity__c = ordprod.Farm_Quantity__c;
            ordprod.Farm__c =selectedFarm;
            ordprod.Processing_Status__c = 'Awaiting Grading';
            orderproducts.add(ordprod);
        }
        
        update orderproducts;
        system.debug('=======================================================> '+orderproducts);
        return orderProds;
    }
    //Wrapper to capture order product and the available quantity
    public class wrapOrderProducts
    {
        @AuraEnabled public decimal availableStock{get;set;}
        @AuraEnabled public decimal availableStockAfterIssue{get;set;}
        @AuraEnabled public Order_Product__c orderproducts{get;set;}
        @AuraEnabled public Id OrderId{get;set;}
        public wrapOrderProducts(Order_Product__c orderprods, decimal stock,decimal afterStock,Id ordId)
        {
            this.availableStock = stock;
            this.orderproducts = orderprods;
            this.availableStockAfterIssue = afterStock;
            this.OrderId = ordId;
        }
    }

    @AuraEnabled
    public static Order_Product__c selectedOrder(Id currentId)
    {
        Order_Product__c currentOrder = [SELECT Name, Farm__c, Order__c, Order__r.Delivery_Date__c, Productid__c, Allocation_Remaining_Qty__c, Order__r.Account__r.Name, Allocated_Quantity__c, Buckets_Allocated__c, Farm_Quantity__c, Quantity__c, Order__r.Owner.Email 
                                         FROM Order_Product__c
                                         WHERE Id =: currentId];
        
        return currentOrder;          
    }
    
    @AuraEnabled
    public static void getStockorders(list<Order_Product__c> orderProds,String selectedFarm)
    {
        set<Id> productId = new set<Id>();
        map<Id,list<Order_Product__c>> mapOrderProduct = new map<Id,list<Order_Product__c>>();
        map<id, list<Stock_in__c>> mapstockins = new map<id, list<Stock_in__c>>();
        list<Stock_In__c> allocateStocks = new  list<Stock_In__c>();
        for(Order_Product__c ordprod:orderProds)
        {
            productId.add(ordprod.Productid__c);
            if(mapOrderProduct.get(ordprod.Productid__c)==null)
            {
                mapOrderProduct.put(ordprod.Productid__c, new list<Order_Product__c>());
            }
            mapOrderProduct.get(ordprod.Productid__c).add(ordprod);
        }
         list<Stock_In__c> currentStock = [SELECT Id, Stock_Age__c, Farm__c, Inventory__c, Flower_Variety__r.Length__c,Flower_Variety__c, Inventory__r.Type__c,Time_Diff_in_Created_Date__c, Flower_Age__c, New_Allocation__c, ProductId__c, Bucket_Id__c, CreatedDate, Quantity__c, Allocated_Quantity__c, Remaining_Allocated_Quantity__c 
                                          FROM Stock_In__c  
                                          WHERE Remaining_Allocated_Quantity__c > 0
                                          AND Bucket_Id__c != null
                                          AND ProductId__c in:productId
                                          AND Farm__c =: selectedFarm
                                          //AND Time_Diff_in_Created_Date__c <= 10
                                          AND Inventory__r.Type__c = 'Cold Store'
                                          ORDER BY createdDate ASC
                                         ];
         for(Stock_In__c si: currentStock)
         {
             if(mapstockins.get(si.ProductId__c)==null)
             {
                 mapstockins.put(si.ProductId__c,new list<Stock_In__c>());
             }
             mapstockins.get(si.ProductId__c).add(si);
         }
        
        for(Order_Product__c ordPrd:orderProds)
        {
             if(mapstockins.containsKey(ordPrd.Productid__c))
             {
                 Integer allocatedQty = 0;
                 Integer totalQty = Integer.valueOf(ordPrd.Allocation_Remaining_Qty__c);
                 for(Stock_In__c si:mapstockins.get(ordPrd.Productid__c))
                 {
                    Integer stockQty =  Integer.valueOf(si.Remaining_Allocated_Quantity__c);
                     if(allocatedQty < ordPrd.Allocation_Remaining_Qty__c)
                     {
                         if(si.Remaining_Allocated_Quantity__c <= ordPrd.Allocation_Remaining_Qty__c)
                         {
                             si.New_Allocation__c =stockQty;
                             allocatedQty =allocatedQty + stockQty;
                             totalQty = totalQty - stockQty;
                         }
                         else
                         {
                             si.New_Allocation__c = totalQty;
                             allocatedQty =allocatedQty + totalQty;
                             totalQty = 0;
                         }
                     }
                     allocateStocks.add(si);
                 }
             }
        }
      system.debug('RRRRRRRRRRRRRRRRRRRRRRRRR'+allocateStocks);  
        //reurn currentStock ;
        
    }
    
   /* @AuraEnabled
    public static  Map<String, list<Stock_In__c>> getCurrentStockOrders(Date selectedDate, String selectedFarm, Id productId, Integer requiredAmount)
    {
        system.debug('SSSSSS    productId   '+productId);
        system.debug('SSSSSS    selectedFarm   '+selectedFarm);
        system.debug('SSSSSS    requiredAmount   '+requiredAmount);
        
        list<Stock_In__c> autoAllocateStock = new  list<Stock_In__c>();
         Map<String, list<Stock_In__c>> dateToStockMap = new Map<String, list<Stock_In__c>>();
        
        //Need to order by the oldest bucket
        list<Stock_In__c> currentStock = [SELECT Id, Stock_Age__c, Farm__c, Inventory__c, Flower_Variety__r.Length__c,Flower_Variety__c, Inventory__r.Type__c,Time_Diff_in_Created_Date__c, 
                                          Flower_Age__c, New_Allocation__c, ProductId__c, Bucket_Id__c, CreatedDate, Quantity__c, Allocated_Quantity__c, Remaining_Allocated_Quantity__c,Restock__c
                                          FROM Stock_In__c  
                                          WHERE Remaining_Allocated_Quantity__c > 0
                                          AND Bucket_Id__c != null
                                          AND ProductId__c =:productId
                                          AND Farm__c =: selectedFarm
                                          //AND Time_Diff_in_Created_Date__c <= 3
                                          AND Inventory__r.Type__c = 'Cold Store'
                                          ORDER BY createdDate ASC
                                         ];
        system.debug('SSSSSSSSSSSSSSSSS    STOCK IN  '+currentStock);
        
          list<Stock_In__c> restockedStock = new list<Stock_In__c>();
        
           list<Stock_In__c> normalStock = new list<Stock_In__c>();
        
        Integer totalQty = Integer.valueOf(requiredAmount); 
        system.debug('SSSSSSSSSSSSSSSSS    totalQty '+totalQty);
        if(totalQty > 0)
        {
            
            Integer allocatedQty = 0; 
            Integer remainingQtyToAllocate = totalQty;
            system.debug('SSSSSSSSSSSSSSSSS 22222   AUTO ALLOCATE totalQty:  '+totalQty + 'allocatedQty: '+allocatedQty + 'remainingQtyToAllocate: '+remainingQtyToAllocate );
            
            //RESTOCK 
            for(Stock_In__c si: currentStock)
            {
                if(si.Restock__c)
                {
                    Integer stockQty =  Integer.valueOf(si.Remaining_Allocated_Quantity__c); 
                    if(allocatedQty < totalQty)
                    {
                        system.debug('SSSSSSSSSSSSSSSSS    AUTO ALLOCATE totalQty:  '+totalQty + 'allocatedQty: '+allocatedQty + 'remainingQtyToAllocate: '+remainingQtyToAllocate );
                        
                        if(si.Remaining_Allocated_Quantity__c <= remainingQtyToAllocate)
                        {
                            si.New_Allocation__c =stockQty;
                            allocatedQty =allocatedQty + stockQty;
                            remainingQtyToAllocate = remainingQtyToAllocate - stockQty;
                        }
                        else
                        {
                            si.New_Allocation__c = remainingQtyToAllocate;
                            allocatedQty =allocatedQty + remainingQtyToAllocate;
                            remainingQtyToAllocate = 0;
                        }                       
                    }
                    
                    autoAllocateStock.add(si);
                    DateTime dT = si.CreatedDate;
                    
                    Date myDate = date.newinstance(dT.year(), dT.month(), dT.day());
                    if(dateToStockMap.get(String.valueOf(myDate)) == null)
                    {
                        dateToStockMap.put(String.valueOf(myDate),  new list<Stock_In__c>());                
                    }
                    dateToStockMap.get(String.valueOf(myDate)).add(si);

                }
                                
            }
            
            
            //NORMAL OPP
            for(Stock_In__c si: currentStock)
            {
                if(!si.Restock__c)
                {
                    Integer stockQty =  Integer.valueOf(si.Remaining_Allocated_Quantity__c); 
                    if(allocatedQty < totalQty)
                    {
                        system.debug('SSSSSSSSSSSSSSSSS    AUTO ALLOCATE totalQty:  '+totalQty + 'allocatedQty: '+allocatedQty + 'remainingQtyToAllocate: '+remainingQtyToAllocate );
                        
                        if(si.Remaining_Allocated_Quantity__c <= remainingQtyToAllocate)
                        {
                            si.New_Allocation__c =stockQty;
                            allocatedQty =allocatedQty + stockQty;
                            remainingQtyToAllocate = remainingQtyToAllocate - stockQty;
                        }
                        else
                        {
                            si.New_Allocation__c = remainingQtyToAllocate;
                            allocatedQty =allocatedQty + remainingQtyToAllocate;
                            remainingQtyToAllocate = 0;
                        }                       
                    }
                    
                    autoAllocateStock.add(si);
                    
                    DateTime dT = si.CreatedDate;
                    
                    Date myDate = date.newinstance(dT.year(), dT.month(), dT.day());
                    
                    if(dateToStockMap.get(String.valueOf(myDate)) == null)
                    {
                        dateToStockMap.put(String.valueOf(myDate),  new list<Stock_In__c>());                
                    }
                    dateToStockMap.get(String.valueOf(myDate)).add(si);
                } 
                
            }
        }
        return dateToStockMap;            
    }*/
    
    
    /*@AuraEnabled
    public static list <Order_Product__c> updateOrders(Order_Product__c selectedOrder, list<Stock_In__c> currentStock, Integer newAllocatedQty)
    {   
        system.debug('WWWWWWWWWWWWWWWWWWWW  1111: '+selectedOrder);
        system.debug('WWWWWWWWWWWWWWWWWWWW  2222: '+currentStock);
        system.debug('WWWWWWWWWWWWWWWWWWWW  yyyy: '+newAllocatedQty);
        
        Integer allocatedQty = Integer.valueOf(newAllocatedQty);
        Set<String> setOfBuckets = new set<String>();
        
        String selectedBuckets = '';
        List<Stock_In__c> stockInToUpdate = new list<Stock_In__c>();
        List<Order_Product__c> ordersToUpdate = new list<Order_Product__c>();
        
        for(Stock_In__c si: currentStock)
        {
             system.debug('WWWWWWWWWWWWWWWWWWWW  333333 : '+si);
            if(si.New_Allocation__c > 0)
            {                
                if(si.Allocated_Quantity__c == null)
                {
                    si.Allocated_Quantity__c =   si.New_Allocation__c;
                }
                else
                {
                    si.Allocated_Quantity__c = si.Allocated_Quantity__c + si.New_Allocation__c;
                }
                system.debug('WWWWWWWWWWWWWWWWWWWW  444: '+ si.Bucket_Id__c);
                setOfBuckets.add(si.Bucket_Id__c);   
                si.New_Allocation__c = 0;
                stockInToUpdate.add(si);
            }            
        } 
        
        Order_Product__c thisOrderProd =   [SELECT Inventory__c ,  Inventory__r.Id, Inventory__r.Reserved_Quantity__c, Allocated_Quantity__c, Farm_Quantity__c ,Unapproved_Buckets__c, Buckets_Allocated__c FROM Order_Product__c WHERE Id =: selectedOrder.Id];
        
        Inventory__c thisInv =  new  Inventory__c();
        
        if(thisOrderProd.Inventory__r.Id != null)
        {
            thisInv =   [SELECT Id  , Reserved_Quantity__c FROM Inventory__c WHERE Id =: thisOrderProd.Inventory__r.Id];
            if(  thisInv.Reserved_Quantity__c == null)
            {
                thisInv.Reserved_Quantity__c = 0;
            }
            thisInv.Reserved_Quantity__c = thisInv.Reserved_Quantity__c + allocatedQty; 
        }
        
        if(selectedOrder != null)
        {
            if( thisOrderProd.Buckets_Allocated__c  == null)
            {
                thisOrderProd.Buckets_Allocated__c  = '';
            }
            else
            {
                for(String bucket:  thisOrderProd.Buckets_Allocated__c.split(','))
                {
                    setOfBuckets.add(bucket.trim());
                }
            }            
            if(!setOfBuckets.isEmpty())
            {
                selectedBuckets = String.join(new List<String>(setOfBuckets), ',');
            }
            if(selectedBuckets != null || selectedBuckets != '')
            {  
                thisOrderProd.Buckets_Allocated__c = selectedBuckets;
            }
            
            if(allocatedQty > 0)
            {
                if(thisOrderProd.Allocated_Quantity__c > 0)
                {
                    thisOrderProd.Allocated_Quantity__c = thisOrderProd.Allocated_Quantity__c  + allocatedQty;
                }
                else
                {
                    thisOrderProd.Allocated_Quantity__c = allocatedQty;
                }
                
                //thisOrderProd.Allocated_Quantity__c =  thisOrderProd.Inventory__r.Reserved_Quantity__c
                
                if(thisOrderProd.Allocated_Quantity__c == thisOrderProd.Farm_Quantity__c)
                {
                    thisOrderProd.Processing_Status__c = 'Awaiting Grading';
                }
                
            }
        }
        
        ordersToUpdate.add(thisOrderProd);
        
        
        if(thisInv != null)
        {
            update thisInv;
        }
        
        if(!ordersToUpdate.isEmpty())
        {
            update ordersToUpdate;
            
        } 
        
        if(!stockInToUpdate.isEmpty())
        {
           update stockInToUpdate;
        }
        return ordersToUpdate;      
        
    } */
    @AuraEnabled
    public static Order_Product__c sendEmailForRollover(Order_Product__c orderProds, String deliverydate, Decimal expectedQty, String message )
    {
         Order__c ord = [SELECT Id,OwnerId,Owner.Name,Owner.email FROM Order__c WHERE Id =: orderProds.Order__c LIMIT 1];
        string msg='Dear '+ord.Owner.Name +',<br />'+
                   'The following Order: '+orderProds.Order__r.Name+' has a  request for roll over for '+orderProds.Name+' variety .'+
                   '<br />Farm Confirmed Qty: '+orderProds.Farm_Quantity__c+', <br />Issued: '+orderProds.Allocated_Quantity__c+' <br />Balance: '+orderProds.Allocation_Remaining_Qty__c+
                   '<br />Proposed date of delivery '+deliverydate+'<br />'+
                   'Expected Quantity '+expectedQty+
                   '<br />Reason: '+message;
       
        list<String> emailAddress = new list<String>();
        list<String> emailCcAddress = new list<String>();
        emailAddress.add(ord.Owner.Email);
        emailAddress.add('marketing@sianroses.co.ke');
        emailCcAddress.add(userinfo.getUserEmail());
        //emailAddress.add('bckdemo@gmail.com');
        EmailTemplate templateId = [Select id,body from EmailTemplate where name = 'Shortfall Template'];
        List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        //mail.setTemplateID(templateId.Id); 
        //mail.setSaveAsActivity(false);
        mail.setHtmlBody(msg);
        mail.setToAddresses(emailAddress);
        mail.setCcAddresses(emailCcAddress);
        //mail.setTargetObjectId(UserInfo.getUserId());
        allmsg.add(mail);
        try
        {
            // EMAIL_DISABLED
            if(false) {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            }
        }
        catch(exception e)
        {
            //apexpages.addmessage(new apexpages.message(apexpages.severity.error,e.getMessage()));
        }
        //Messaging.sendEmail(allmsg,false);
        
        return orderProds; 
    }
    @AuraEnabled
    public static Order_Product__c sendEmailForShortFall(Order_Product__c orderProds, String message, string shortfallQty)
    {
        
        Order__c ord = [SELECT Id,OwnerId,Owner.Name,Owner.email FROM Order__c WHERE Id =: orderProds.Order__c LIMIT 1];
        string msg='Dear '+ord.Owner.Name +',<br />'+
                   'The following Order: '+orderProds.Order__r.Name+' has a shortfall for '+orderProds.Name+' variety .'+
                   '<br />Farm Confirmed Qty: '+orderProds.Farm_Quantity__c+', <br />Issued: '+orderProds.Allocated_Quantity__c+
            	   ' <br />Balance: '+orderProds.Allocation_Remaining_Qty__c+
            		'<br />Shortfall:'+shortfallQty+
            	   '<br />Reason: '+message;
       
        list<String> emailAddress = new list<String>();
        list<String> emailCcAddress = new list<String>();
        emailAddress.add(ord.Owner.Email);
        emailAddress.add('marketing@sianroses.co.ke');
        emailCcAddress.add(userinfo.getUserEmail());
        //emailAddress.add('bckdemo@gmail.com');
        EmailTemplate templateId = [Select id,body from EmailTemplate where name = 'Shortfall Template'];
        List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        //mail.setTemplateID(templateId.Id); 
        //mail.setSaveAsActivity(false);
        mail.setHtmlBody(msg);
        mail.setToAddresses(emailAddress);
        mail.setCcAddresses(emailCcAddress);
        //mail.setTargetObjectId(UserInfo.getUserId());
        allmsg.add(mail);
        try
        {
            // EMAIL_DISABLED
            if(false) {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            }
            Order_Product__c ordprd = new Order_Product__c();
            ordprd.Shortfall_Quantity__c = Integer.valueOf(shortfallQty);
            ordprd.Id = orderProds.Id;
            update ordprd;
            
        }
        catch(exception e)
        {
            //apexpages.addmessage(new apexpages.message(apexpages.severity.error,e.getMessage()));
        }
        //Messaging.sendEmail(allmsg,false);
       
        return orderProds; 
    }
    @AuraEnabled
    public static list<Stock_in__c> getCutback(String Productid, String varietyName)
    {
        list<Stock_In__c> cutbackStock = new list<Stock_In__c>();
        if(String.isNotBlank(varietyName))
        {
            system.debug('GGGGGGGGGGGGGGGGGGGGGGGGGGGG'+varietyName.replaceAll('[^A-Za-z- ]', ''));
            String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
            //Decimal lens =[SELECT Id,Name, Length__c,Flower_Length__c FROM Flower_Variety__c WHERE Product__c =:Productid limit 1].Flower_Length__c;
            system.debug('FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF'+Integer.valueOf(varietyName.replaceAll('\\s+','').replaceAll('[^0-9- ]', '')));
            
            for(Stock_In__c stck:[SELECT Id, Stock_Age__c, Farm__c, Inventory__c,Flower_Variety__c,Flower_Variety__r.Length__c,Flower_Variety__r.Name,Greenhouse__r.Name, Inventory__r.Type__c,Time_Diff_in_Created_Date__c, 
                                  Flower_Age__c, New_Allocation__c, ProductId__c, Bucket_Id__c, CreatedDate, Quantity__c, Allocated_Quantity__c, Remaining_Allocated_Quantity__c,Cut_back_Length__c
                                  FROM Stock_In__c  
                                  WHERE Remaining_Allocated_Quantity__c > 0
                                  AND Inventory__r.Type__c = 'Cold Store'
                                  AND Farm__c = : farm
                                  AND Bucket_Id__c != null
                                  AND Flower_Variety__r.Name like:varietyName.replaceAll('[^A-Za-z- ]', '')+'%'
                                  AND Flower_Variety__r.Flower_Length__c >: Integer.valueOf(varietyName.replaceAll('\\s+','').replaceAll('[^0-9- ]', ''))
                                  //AND Time_Diff_in_Created_Date__c <= 3
                                  ORDER BY Flower_Variety__r.Name,createdDate ASC
                                 ])   
            {
                cutbackStock.add(stck);
            }
        }
        system.debug('HHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHH'+cutbackStock);
        return cutbackStock;
    }
    @AuraEnabled
   	public static Order_Product__c updateBuckets(list<Stock_In__c> Stockins, Order_Product__c orderprod)
    {
        
        try 
        {
            String buckets = '';
            Decimal qty=0;
            list<Stock_In__c> updateStockin = new  list<Stock_In__c>();
            set<String> flowerVarietyids =  new set<String>();
            map<String, list<Decimal>> mapFlowerVarityQty = new map<String, list<Decimal>>();
            Id userId = UserInfo.getUserId();
            for(Stock_In__c stckin:Stockins)
            {
                if(stckin.New_Allocation__c>0)
                {
                    system.debug('==================>qty'+stckin.New_Allocation__c);
                    buckets += stckin.Bucket_Id__c+',';
                    qty = qty+stckin.New_Allocation__c;
                    system.debug('==================>qty'+qty);
                    if(mapFlowerVarityQty.get(stckin.Flower_Variety__c+'FVNM#'+stckin.Flower_Variety__r.Name)==null)
                    {
                        mapFlowerVarityQty.put(stckin.Flower_Variety__c+'FVNM#'+stckin.Flower_Variety__r.Name, new list<Decimal>());
                    }
                    mapFlowerVarityQty.get(stckin.Flower_Variety__c+'FVNM#'+stckin.Flower_Variety__r.Name).add(stckin.New_Allocation__c);
                    if(stckin.Allocated_Quantity__c == null)
                    {
                        stckin.Allocated_Quantity__c =   stckin.New_Allocation__c;
                    }
                    else
                    {
                        stckin.Allocated_Quantity__c = stckin.Allocated_Quantity__c + stckin.New_Allocation__c;
                    }
                    stckin.New_Allocation__c = 0;
                    stckin.Cut_back_Length__c = orderprod.Name.replaceAll('\\s+','').replaceAll('[^0-9- ]', '');
                   
                    flowerVarietyids.add(stckin.Flower_Variety__c);
                    updateStockin.add(stckin);
                }
                
            }
            system.debug('========================================>'+mapFlowerVarityQty);
            
            Inventory__c  Inv = new Inventory__c();
            if(orderprod.Inventory__c!=null)
            {
                Inv  = [SELECT Id   , Reserved_Quantity__c FROM Inventory__c WHERE Id =: orderprod.Inventory__c limit 1];
            }
            else
            {
                Inv  = [SELECT Id, Farm__c, Flower_Variety__c,Product__c,Reserved_Quantity__c,Available_Quantity__c FROM Inventory__c WHERE Flower_variety__c = :orderprod.Flower_Variety__c AND Type__c = 'Cold Store' AND Farm__c =: orderprod.Farm__c limit 1];
            }
            
            if(  Inv.Reserved_Quantity__c == null)
            {
                Inv.Reserved_Quantity__c = 0;
            }
            string flowerVarietyId = '';
            for(String flwid:mapFlowerVarityQty.keySet())
            {
                Decimal total=0;
                for(Decimal qt:mapFlowerVarityQty.get(flwid))
                {
                    total = total+qt;
                }
                system.debug('==================================>'+flwid+' '+total);
                flowerVarietyId += flwid+'##'+total+';';
            }
           
            Inv.Reserved_Quantity__c = Inv.Reserved_Quantity__c + qty; 
            buckets.removeEnd(',');
            //orderprod.Approval_Status__c = '';
            orderprod.Unapproved_Quantity__c = qty;
            orderprod.Unapproved_Buckets__c = buckets.removeEnd(',');
            orderprod.Variety_To_Cutback__c = flowerVarietyId.removeEnd(';');
            orderprod.Cutback_Approval__c = true;
            orderprod.Inventory__c = Inv.Id;
            if(orderprod!=null)
            {
                update orderprod;
            }
            if(updateStockin!=null)
            {
                update updateStockin;
            }
            if(Inv!=null)
            {
                update Inv;
            }
            list<ProcessInstance> existingApprovals = new list<ProcessInstance>();
            for(ProcessInstance pinst:[SELECT Id, TargetObjectId
                                       FROM ProcessInstance 
                                       WHERE TargetObjectId = :orderprod.Id
                                       AND Status = 'Pending'])
            {
                existingApprovals.add(pinst);
            }
            system.debug('======================================>'+existingApprovals.size());
            // if(existingApprovals.size()>0)
            // {
            //     AuraHandledException auraex = new AuraHandledException(orderprod.Name+' is already in the approvel process');
            //     auraex.setMessage(orderprod.Name+' is already in the approvel process');
            //     throw auraex;
            // }
            // else
            // {
            //     //NO APPROVAL SIAN ROSES SAID IT SHOULD BE REMOVED
            //     // if(orderprod.Unapproved_Buckets__c!=null && orderprod.Unapproved_Quantity__c!=null && orderprod.Cutback_Approval__c )
            //     // {
            //     //     Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
            //     //     req.setComments('Submitting request for cut back Approval');
            //     //     req.setObjectId(orderprod.Id);
            //     //     req.setSubmitterId(userId);
            //     //     req.setProcessDefinitionNameOrId('Cutback_Approval_Process_per_Farm');// provide approval process name
            //     //     req.setSkipEntryCriteria(false);
            //     //     Approval.ProcessResult result = Approval.process(req);
                    
            //     //     if (result.isSuccess())
            //     //     {
            //     //         //orderprod.Submitted_for_Approval__c =  true; 
            //     //     }
                   
            //     // }
            //     // if(orderprod!=null)
            //     // {
            //     //     //update orderprod;
            //     // }
            // }
            
        }
        catch(DMLException ex)
        {
            
            AuraHandledException auraex = new AuraHandledException(ex.getMessage());
            auraex.setMessage(ex.getMessage());
            throw auraex;
        }
        catch(Exception ex)
        {
            
            AuraHandledException auraex = new AuraHandledException(ex.getMessage());
            auraex.setMessage(ex.getMessage());
            throw auraex;
        }
       
        return orderprod;
    }
    
    @AuraEnabled
    public static Order__c createOrderTeam(Order__c orderRecord)
    {
        try
        {
            update orderRecord;
        }
        catch(Exception e)
        {
            System.debug('Error: ' + e.getMessage()); 
            throw new AuraHandledException('Error:'+e.getMessage());   
        }
         return orderRecord;
    }
    
    
}