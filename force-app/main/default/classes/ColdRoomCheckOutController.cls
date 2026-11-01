public class ColdRoomCheckOutController {
    
    
    public Stock_In__c  stockIn { get; set; }
    public Stock_Out__c  stockOut { get; set; }
    public Stock_Out__c  savedStockOut { get; set; }
    public Order_Product__c   orderProduct { get; set; }
    public String bucketId { get; set; }
    public String userFarm{ get; set; }
    public Date selectedDate{ get; set; }
    public Id selectedAccountId{ get; set; }
    public Id selectedOrderProduct{ get; set; }
    public List<SelectOption>selectedAccounts {get;set;}
    public List<SelectOption>selectedOrderProducts{get;set;}
    public integer isError {get;set;}
    public String errorMsg {get;set;}
    public String inventory {get;set;}
    public String product {get;set;}
    public String greenhouse {get;set;}
    public List<SelectOption> warehouses{get;set;}
    public string selectedWarehouse {get;set;}    
    
    public ColdRoomCheckOutController(ApexPages.StandardController controller) 
    {
        warehouses = New List<SelectOption>();
        //  warehouses.add(new SelectOption('PackHouse_NORMAL', 'NORMAL - Scan to Pack House'));
        warehouses.add(new SelectOption('PackHouse_EXPRESS', 'Scan to Pack House'));
        warehouses.add(new SelectOption('Rejects_NORMAL', 'NORMAL - Scan to Rejects Warehouse'));
        warehouses.add(new SelectOption('Rejects_EXPRESS', 'EXPRESS - Scan to Rejects Warehouse'));
        
        
        
        selectedWarehouse = 'PackHouse_NORMAL';
        errorMsg = 'Scan buckets out of Coldroom...';
        isError = 2;
        
        stockOut = (Stock_Out__c) controller.getRecord();
        system.debug('Stock Out=======================>'+stockOut);
        userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;   
    }
    
    public void selectOrderProducts()
    {
        isError = 0;
        errorMsg  = '';
        selectedOrderProducts = null;
        selectedOrderProduct = null;
        selectedOrderProducts = New List<SelectOption>();
        
        for ( Order_Product__c thisOrderProd : [select Id, Flower_Variety__r.Name ,  Scanned_Allocated_Balance__c, Allocated_Quantity__c, Scanned_Allocated_Quantity__c , Farm__c , Farm_Quantity__c,Variety_To_Cutback__c  from Order_Product__c  
                                                WHERE Order__r.Account__c   = :selectedAccountId 
                                                AND Farm__c = :userFarm 
                                                //new change request 12/7/19 to show all orders
                                                //  AND Scanned_Allocated_Balance__c > 0
                                                AND Allocated_Quantity__c  > 0
                                                AND Order__r.Delivery_Date__c  = :selectedDate 
                                                ORDER by Name])
        {
            if (thisOrderProd.Scanned_Allocated_Quantity__c  == null) 
            {
                thisOrderProd.Scanned_Allocated_Quantity__c  = 0;
            }
            selectedOrderProducts.add(new SelectOption(thisOrderProd.Id, thisOrderProd.Flower_Variety__r.Name+' - Processed:  '+ thisOrderProd.Scanned_Allocated_Quantity__c  + '/'+ thisOrderProd.Farm_Quantity__c ));
            if(String.isNotBlank(thisOrderProd.Variety_To_Cutback__c))
            {
                for(String cutBck:thisOrderProd.Variety_To_Cutback__c.split(';'))
                {
                    String fvName=cutBck.split('##')[0].split('FVNM#')[1];
                    selectedOrderProducts.add(new SelectOption(thisOrderProd.Id, fvName+' - Processed:  '+ cutBck.split('##')[1] + '/'+ thisOrderProd.Farm_Quantity__c ));
                }
                
            }
            
        }
        
    }
    
    
    public void warmRoomselectOrderProducts()
    {
        isError = 0;
        errorMsg  = '';
        selectedOrderProducts = null;
        selectedOrderProduct = null;
        selectedOrderProducts = New List<SelectOption>();
        System.debug('IN HEEERRRRR');
        system.debug('========================>'+selectedAccountId);
        for ( Order_Product__c thisOrderProd : [select Id, Flower_Variety__r.Name ,  Scanned_Allocated_Balance__c, Allocated_Quantity__c, Scanned_Allocated_Quantity__c , Farm__c , Farm_Quantity__c,Variety_To_Cutback__c  from Order_Product__c  
                                                WHERE Order__r.Account__c   = :selectedAccountId 
                                                AND Farm__c = :userFarm 
                                                //new change request 12/7/19 to show all orders
                                                //  AND Scanned_Allocated_Balance__c > 0
                                                AND Allocated_Quantity__c  > 0
                                                AND Order__r.Delivery_Date__c  = :selectedDate 
                                                AND  Flower_Variety__r.Warm_Room__c = 'Yes'     
                                                ORDER by Name])
        {
            System.debug(thisOrderProd);
            
            
            if (thisOrderProd.Scanned_Allocated_Quantity__c  == null) 
            {
                thisOrderProd.Scanned_Allocated_Quantity__c  = 0;
            }
            selectedOrderProducts.add(new SelectOption(thisOrderProd.Id, thisOrderProd.Flower_Variety__r.Name+' - Processed:  '+ thisOrderProd.Scanned_Allocated_Quantity__c  + '/'+ thisOrderProd.Farm_Quantity__c ));
            if(String.isNotBlank(thisOrderProd.Variety_To_Cutback__c))
            {
                for(String cutBck:thisOrderProd.Variety_To_Cutback__c.split(';'))
                {
                    String fvName=cutBck.split('##')[0].split('FVNM#')[1];
                    selectedOrderProducts.add(new SelectOption(thisOrderProd.Id, fvName+' - Processed:  '+ cutBck.split('##')[1] + '/'+ thisOrderProd.Farm_Quantity__c ));
                }
                
            }
            
        }
        
        system.debug(selectedOrderProducts);
        
    }
    
    
    public void selectAccount()
    {
        isError = 0;
        errorMsg  = '';
        selectedAccountId = null;
        selectedAccounts = null;
        selectedOrderProducts = null;
        selectedOrderProduct = null;
        
        selectedAccounts = New List<SelectOption>();
        Set<Id> accountIds = new set<Id>();
        
        
        for ( Order__c thisOrder : [select Id, Account__c , Name from Order__c WHERE Delivery_Date__c  = :selectedDate  order by Name ])
        {
            accountIds.add(thisOrder.Account__c);
        }
        
        
        for ( Account acc : [select Id, Name from Account WHERE Id  in :accountIds  ])
        {
            selectedAccounts.add(new SelectOption(acc.Id, acc.Name));
            
        }
        
    }
    
    public PageReference selectActivity()  
    {
        isError = 0;
        errorMsg  = '';
        
        
        if (selectedWarehouse == 'PackHouse_NORMAL' || selectedWarehouse == 'PackHouse_EXPRESS')
        {
            
            return Page.ColdRoomCheckOut_PackhouseSelectProd_HW;  
        }
        else if (selectedWarehouse == 'Rejects_NORMAL' )
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,  'Please Start scanning to rejects warehouse...'));
            errorMsg =  'Please Start scanning to rejects warehouse...';
            isError = 2;
            
            return Page.ColdRoomCheckOut_RejectsScan_HW;
        }
        else if (selectedWarehouse == 'Rejects_EXPRESS')
        {
            
            
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,  'Start scanning, rejects shall be saved Automatically.'));
            errorMsg =  'Start scanning, rejects shall be saved Automatically.';
            isError = 2;
            
            stockOut = new Stock_Out__c();
            
            return Page.ColdRoomCheckOut_RejectsScan_Express_HW;
        }
        
        
        return null;
        
    }
    
    
    public pagereference gotoWarmroomrejects()
    {
        ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,  'Start scanning, rejects shall be saved Automatically.'));
        errorMsg =  'Start scanning, rejects shall be saved Automatically.';
        isError = 2;
        
        stockOut = new Stock_Out__c();
        
        return Page.WarmRoomCheckOut_Rejects;    
    }
    
    
    public pagereference gotoWarmroomToColdRoom()
    {
        ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,  'Start scanning, Coldroom stock ins shall be saved Automatically.'));
        errorMsg =  'Start scanning, Coldroom stock ins shall be saved Automatically.';
        isError = 2;
        
        stockOut = new Stock_Out__c();
        
        return Page.WarmRoomBackColdRoom_HW;    
    }
    
    
    public PageReference selectOrder()
    {
        isError = 0;
        errorMsg  = '';
        selectOrderProducts();
        
        return Page.ColdRoomCheckOut_PackhouseSelectProd_HW;  
        
    }
    
    public PageReference warmRoomselectOrder()
    {
        isError = 0;
        errorMsg  = '';
        warmRoomselectOrderProducts();
        
        return Page.WarmRoomCheckOut_PackhouseSelectProd;  
        
    }
    
    
    
    public PageReference packHouseScan()
    {
        isError = 0;
        errorMsg  = '';
        if (selectedOrderProduct == null)
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING, 'No flower variety selected!'));
            errorMsg = 'No flower variety selected!';
            isError = 1;
            return selectOrder();
            
        }
        
        orderProduct = new Order_Product__c();
        orderProduct = [select Id,  Processing_Status__c,Flower_Variety__c, Flower_Variety__r.Name , Scanned_Allocated_Balance__c,  Buckets_Allocated__c ,  Allocated_Quantity__c, Scanned_Allocated_Quantity__c,Variety_To_Cutback__c  from Order_Product__c WHERE Id = :selectedOrderProduct];
        if (orderProduct.Scanned_Allocated_Quantity__c == null) orderProduct.Scanned_Allocated_Quantity__c  = 0;
        if (orderProduct.Allocated_Quantity__c == null) orderProduct.Allocated_Quantity__c  = 0;
        
        
        if (selectedWarehouse == 'PackHouse_NORMAL')
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,  'Please start scanning into packhouse.'));
            errorMsg =  'Please start scanning into packhouse.';
            isError = 2;
            
            return Page.ColdRoomCheckOut_Save_HW;  
            
        }
        else if (selectedWarehouse == 'PackHouse_EXPRESS')
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,  'Start scanning, Packhouse Stocks  shall be saved Automatically.'));
            errorMsg =  'Start scanning, Packhouse Stocks  shall be saved Automatically.';
            isError = 2;
            
            
            return Page.ColdRoomCheckOut_Scan_Express_HW;  
            
        }
        
        return null;
        
    }
    
    
    
    public PageReference warmroompackHouseScan()
    {
        isError = 0;
        errorMsg  = '';
        isWarmRoom = false;
        if (selectedOrderProduct == null)
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING, 'No flower variety selected!'));
            errorMsg = 'No flower variety selected!';
            isError = 1;
            return warmRoomselectOrder();
            
        }
        
        orderProduct = new Order_Product__c();
        orderProduct = [select Id,  Processing_Status__c,Flower_Variety__c, Flower_Variety__r.Name , Scanned_Allocated_Balance__c,  Buckets_Allocated__c ,  Allocated_Quantity__c, Scanned_Allocated_Quantity__c,Variety_To_Cutback__c  from Order_Product__c WHERE Id = :selectedOrderProduct];
        if (orderProduct.Scanned_Allocated_Quantity__c == null) orderProduct.Scanned_Allocated_Quantity__c  = 0;
        if (orderProduct.Allocated_Quantity__c == null) orderProduct.Allocated_Quantity__c  = 0;
        
        ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,  'Start scanning, Packhouse Stocks  shall be saved Automatically.'));
        errorMsg =  'Start scanning, Packhouse Stocks  shall be saved Automatically.';
        isError = 2;
        
        isWarmRoom = true;
        return Page.WarmroomCheckOut_Scan_HW;  
        
        
    }
    
    boolean isWarmRoom = false;
    
    public void warmroom_captureScan_PackHouse_express()
    {
        isWarmRoom = true;
        savedStockOut = new Stock_Out__c();
        
        if (scanToPackHouse() != null)
        {
            isWarmRoom = true;
            saveStockOutToPackHouse();
            
        }
        
        
    }
    
    
    
    public void captureScan_PackHouse_express()
    {
        savedStockOut = new Stock_Out__c();
        
        if (scanToPackHouse() != null)
        {
            saveStockOutToPackHouse();
            
        }
        
        
    }
    
    
    public void warmroomScantoColdRoom()
    {
        
        Savepoint sp = Database.setSavepoint();
        
        isError = 0;
        errorMsg  = '';
        Set<String>stockOutVarieties = New Set<String>();
        try
        {
            
            List<Stock_In__c>  stockInToUpdate= new List<Stock_In__c>();
            
            
            stockInToUpdate =  [SELECT Allocated_Quantity__c, Overall_Available_Quantity__c, Bucket_Id__c, Farm__c, Flower_Age__c, 
                                Greenhouse__c, Inventory__c, Product__c, Flower_Variety__c,Flower_Variety__r.Name,
                                ProductId__c, Quantity__c, Name, Id, Product__r.name, Greenhouse__r.name, Inventory__r.name
                                FROM Stock_In__c 
                                WHERE Bucket_ID__c = :bucketId 
                                AND Inventory__r.Warehouse__r.Type__c  =:'Warm Room'
                                AND Overall_Available_Quantity__c > 0
                                AND  Has_been_to_Warm_Room__c = true
                                AND  Flower_Variety__r.Warm_Room__c = 'Yes'                                
                               ];
            
            System.debug('bucketId --'+bucketId);
            
            System.debug('stockInToUpdate =====>'+stockInToUpdate);
            
            
            if (stockInToUpdate.size() > 1)
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'System Error. Kindly contact Admin immediately. (Error code: Duplicate buckets in coldRoom)'));
                errorMsg = 'System Error. Kindly contact Admin immediately. (Error code: Duplicate buckets in coldRoom)';
                isError = 1;
                return;
            }
            
            
            if (stockInToUpdate.isEmpty())
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'No matching bucket found in the system OR manager has not allocated the inventory.'));
                errorMsg = 'No matching bucket found in the system OR manager has not allocated the inventory.';
                isError = 1;
                return;
            }
            
            
            
            if (stockInToUpdate[0].Overall_Available_Quantity__c  == 0 )
            {    
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'This bucket has already be scanned into the PackHouse!'));
                errorMsg = 'This bucket has already be scanned into the PackHouse!';
                isError = 1;
                return;
                
            }
            
            
            stockIn = stockInToUpdate[0];
            
            stockOut = new Stock_Out__c();
            stockOut.Farm__c =  stockIn.Farm__c;
            stockOut.Greenhouse__c = stockIn.Greenhouse__c;
            stockOut.Inventory__c = stockIn.Inventory__c;
            stockOut.Product__c = stockIn.Product__c;
            stockOut.Quantity__c = stockIn.Overall_Available_Quantity__c;
            stockOut.Stock_In__c = stockIn.Id;
            stockOut.Bucket_ID__c =stockIn.Bucket_ID__c;
            stockOut.Flower_Variety__c =stockIn.Flower_Variety__c;
            stockOut.Order_Product__c  = selectedOrderProduct;
            
            inventory = stockIn.Inventory__r.name;
            product = stockIn.Product__r.name;
            greenhouse = stockIn.Greenhouse__r.name;
            
            string bucketId = '%'+stockOut.Bucket_Id__c+'%';
            string bucketIdString = stockOut.Bucket_Id__c;
            
            Stock_In__c coldRoomstockIn = new Stock_In__c();
            
            
            List<Inventory__c> inventories = [SELECT Id, Flower_Variety__r.name FROM Inventory__c  
                                              WHERE Warehouse__r.Farm__c  = :stockOut.Farm__c 
                                              AND Warehouse__r.Type__c  ='Cold Store'
                                              AND Product__c  = :stockOut.Product__c
                                              AND Flower_Variety__c = :stockOut.Flower_Variety__c
                                              AND Farm__c = :stockOut.Farm__c ];
            
            if (inventories.isEmpty())
            {
                List<Warehouse__c> csWhs = [SELECT Id FROM Warehouse__c WHERE Farm__c = :stockOut.Farm__c AND Type__c = 'Cold Store' LIMIT 1];
                if (!csWhs.isEmpty())
                {
                    Inventory__c newInv = new Inventory__c();
                    newInv.Farm__c = stockOut.Farm__c;
                    newInv.Flower_Variety__c = stockOut.Flower_Variety__c;
                    newInv.Product__c = stockOut.Product__c;
                    newInv.Warehouse__c = csWhs[0].Id;
                    newInv.Type__c = 'Cold Store';
                    insert newInv;
                    inventories = [SELECT Id, Flower_Variety__r.name FROM Inventory__c WHERE Id = :newInv.Id];
                }
            }
            
            if (inventories.isEmpty())
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'No matching inventory found. Contact Admin.'));
                errorMsg = 'No matching inventory found. Contact Admin.';
                isError = 1;
                Database.rollback(sp);
                
                return;
            }
            
            
            coldRoomstockIn.Bucket_Id__c =  stockOut.Bucket_ID__c;
            coldRoomstockIn.Farm__c =  stockOut.Farm__c ;
            coldRoomstockIn.Greenhouse__c = stockOut.Greenhouse__c;
            coldRoomstockIn.Inventory__c = inventories[0].Id;
            coldRoomstockIn.Product__c = stockOut.Product__c;
            coldRoomstockIn.Quantity__c =stockOut.Quantity__c;
            coldRoomstockIn.PH_Available_Qty__c = stockOut.Quantity__c;
            coldRoomstockIn.Flower_Variety__c =stockOut.Flower_Variety__c;
            coldRoomstockIn.isStocked_In__c = true;
            coldRoomstockIn.Order_Product__c = stockOut.Order_Product__c;
            
            system.debug('coldRoomstockIn======'+coldRoomstockIn);
            
            insert coldRoomstockIn;
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,'Bucket No:'+ bucketIdString +' for '+inventories[0].Flower_Variety__r.name+' stocked out successfully!'));
            errorMsg = 'Bucket No:'+  bucketIdString+' for '+inventories[0].Flower_Variety__r.name+' stocked out successfully!';
            isError = 2;
            
            savedStockOut = stockOut;
            stockOut = new Stock_Out__c();
            
            
            bucketId= '';
            
        } 
        catch(Exception e) 
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
            errorMsg =e.getMessage();
            isError = 1;
            isWarmRoom = false;
            return ;
        }  
        
        
        
        
    }
    
    
    
    public PageReference scanToPackHouse()
    {
        
        
        isError = 0;
        errorMsg  = '';
        Set<String>stockOutVarieties = New Set<String>();
        try
        {
            
            orderProduct = new Order_Product__c();
            orderProduct = [select Id,  Processing_Status__c,Flower_Variety__c, Flower_Variety__r.Name , Scanned_Allocated_Balance__c,  Buckets_Allocated__c ,  Allocated_Quantity__c, Scanned_Allocated_Quantity__c,Variety_To_Cutback__c  from Order_Product__c WHERE Id = :selectedOrderProduct];
            if (orderProduct.Scanned_Allocated_Quantity__c == null) orderProduct.Scanned_Allocated_Quantity__c  = 0;
            if (orderProduct.Allocated_Quantity__c == null) orderProduct.Allocated_Quantity__c  = 0;
            
            System.debug('bucketId =====>'+bucketId);
            System.debug('isWarmRoom =====>'+isWarmRoom);
            System.debug('selectedOrderProduct =====>'+selectedOrderProduct);
            System.debug('orderProduct =====>'+orderProduct);
            System.debug('Scanned_Allocated_Quantity__c =====>'+orderProduct.Scanned_Allocated_Quantity__c);
            System.debug('Buckets_Allocated__c =====>'+orderProduct.Buckets_Allocated__c);
            List<Stock_In__c>  stockInToUpdate= new List<Stock_In__c>();
            
            
            if (isWarmRoom)
            {
                stockInToUpdate =  [SELECT Allocated_Quantity__c, Overall_Available_Quantity__c, Bucket_Id__c, Farm__c, Flower_Age__c, 
                                    Greenhouse__c, Inventory__c, Product__c, Flower_Variety__c,Flower_Variety__r.Name,
                                    ProductId__c, Quantity__c, Name, Id, Product__r.name, Greenhouse__r.name, Inventory__r.name                                
                                    FROM Stock_In__c 
                                    WHERE Bucket_ID__c = :bucketId 
                                    AND Inventory__r.Warehouse__r.Type__c  =:'Warm Room'
                                    AND Overall_Available_Quantity__c > 0
                                    
                                   ];
                
            }
            else
            {
                
                stockInToUpdate =  [SELECT Allocated_Quantity__c, Overall_Available_Quantity__c, Bucket_Id__c, Farm__c, Flower_Age__c, 
                                    Greenhouse__c, Inventory__c, Product__c, Flower_Variety__c,Flower_Variety__r.Name,
                                    ProductId__c, Quantity__c, Name, Id, Product__r.name, Greenhouse__r.name, Inventory__r.name                                
                                    FROM Stock_In__c 
                                    WHERE Bucket_ID__c = :bucketId 
                                    AND Inventory__r.Warehouse__r.Type__c  =:'Cold Store'
                                    AND Overall_Available_Quantity__c > 0
                                    
                                   ];
            }
            
            isWarmRoom = false;
            
            System.debug('stockInToUpdate =====>'+stockInToUpdate);
            
            
            if (stockInToUpdate.size() > 1)
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'System Error. Kindly contact Admin immediately. (Error code: Duplicate buckets in coldRoom)'));
                errorMsg = 'System Error. Kindly contact Admin immediately. (Error code: Duplicate buckets in coldRoom)';
                isError = 1;
                return null;
            }
            
            
            if (stockInToUpdate.isEmpty())
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'No matching bucket found in the system OR manager has not allocated the inventory.'));
                errorMsg = 'No matching bucket found in the system OR manager has not allocated the inventory.';
                isError = 1;
                return null;
            }
            
            System.debug('111---'+stockInToUpdate[0].Flower_Variety__c );
            System.debug('222---'+orderProduct.Flower_Variety__c );
            
            stockOutVarieties.add(orderProduct.Flower_Variety__c);
            if(String.isNotBlank(orderProduct.Variety_To_Cutback__c))
            {
                if(stockInToUpdate[0].Overall_Available_Quantity__c  == 0 )
                {    
                    ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'This bucket has already be scanned into the PackHouse!'));
                    errorMsg = 'This bucket has already be scanned into the PackHouse!';
                    isError = 1;
                    return null;
                    
                }
                
                system.debug('Stock out varieties set11111:' + stockOutVarieties);
                for(String cutBck:orderProduct.Variety_To_Cutback__c.split(';'))
                {
                    String fvId=cutBck.split('##')[0].split('FVNM#')[0];
                    stockOutVarieties.add(fvId);
                    
                }
                
                if(!stockOutVarieties.contains(stockInToUpdate[0].Flower_Variety__c))
                {    
                    ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'This bucket does not match the variety selected!' + stockInToUpdate[0].Flower_Variety__r.Name +' VS '+orderProduct.Flower_Variety__r.Name));
                    errorMsg = 'This bucket does not match the variety selected! '+ stockInToUpdate[0].Flower_Variety__r.Name +' VS '+orderProduct.Flower_Variety__r.Name;
                    isError = 1;
                    return null;
                    
                }
                
            }
            else If(stockInToUpdate[0].Flower_Variety__c  != orderProduct.Flower_Variety__c )
            {    
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'This bucket does not match the variety selected!' + stockInToUpdate[0].Flower_Variety__r.Name +' VS '+orderProduct.Flower_Variety__r.Name));
                errorMsg = 'This bucket does not match the variety selected! '+ stockInToUpdate[0].Flower_Variety__r.Name +' VS '+orderProduct.Flower_Variety__r.Name;
                isError = 1;
                return null;
                
            }
            
            
            if (stockInToUpdate[0].Overall_Available_Quantity__c  == 0 )
            {    
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'This bucket has already be scanned into the PackHouse!'));
                errorMsg = 'This bucket has already be scanned into the PackHouse!';
                isError = 1;
                return null;
                
            }
            
            /*            
//check if there is a red stock in
List<Stock_In__c> previousStockIn = [SELECT Id, Bucket_ID__c,  Bucket_Day_Color__c FROM Stock_In__c 
WHERE Flower_Variety__c = :stockInToUpdate[0].Flower_Variety__c
AND Overall_Available_Quantity__c  > 0 
AND Inventory__r.Warehouse__r.Type__c  =:'Cold Store'
AND Bucket_Day_Color__c = : 'Red (Re-stock)'];


if  (!previousStockIn.isEmpty())
{
ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING, 'There is an existing Red (Re-stock) bucket in the cold room. Use that first before this bucket.'));
errorMsg = 'There is an existing Red (Re-stock) bucket in the cold room. Use that first before this bucket.';
isError = 1;
return null;

}


//check if there is a TODAY - 2 BUCKET
previousStockIn = [SELECT Id, Bucket_ID__c,  Bucket_Day_Color__c FROM Stock_In__c 
WHERE Flower_Variety__c = :stockInToUpdate[0].Flower_Variety__c
AND Overall_Available_Quantity__c  > 0 
AND Inventory__r.Warehouse__r.Type__c  =:'Cold Store'
AND Days_since_CreatedDate__c  = 2];



if  (!previousStockIn.isEmpty())
{
ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING, 'There is an existing '+previousStockIn[0].Bucket_Day_Color__c+'  bucket in the cold room. Use that first before this bucket.'));
errorMsg = 'There is an existing '+previousStockIn[0].Bucket_Day_Color__c+' bucket in the cold room. Use that first before this bucket.';
isError = 1;
return null;

}


System.debug('query ---'+[SELECT Id, Bucket_ID__c,  Bucket_Day_Color__c FROM Stock_In__c 
WHERE Flower_Variety__c = :stockInToUpdate[0].Flower_Variety__c
AND Overall_Available_Quantity__c  > 0 
AND Inventory__r.Warehouse__r.Type__c  =:'Cold Store'
AND Days_since_CreatedDate__c  = 1]);

//check if there is a TODAY - 1 BUCKET
previousStockIn = [SELECT Id, Bucket_ID__c,  Bucket_Day_Color__c FROM Stock_In__c 
WHERE Flower_Variety__c = :stockInToUpdate[0].Flower_Variety__c
AND Overall_Available_Quantity__c  > 0 
AND Inventory__r.Warehouse__r.Type__c  =:'Cold Store'
AND Days_since_CreatedDate__c  = 1];


if  (!previousStockIn.isEmpty())
{
ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING, 'There is an existing '+previousStockIn[0].Bucket_Day_Color__c+' bucket in the cold room. Use that first before this bucket.'));
errorMsg = 'There is an existing '+previousStockIn[0].Bucket_Day_Color__c+' bucket in the cold room. Use that first before this bucket.';
isError = 1;
return null;

}

*/          
            
            stockIn = stockInToUpdate[0];
            
            stockOut = new Stock_Out__c();
            stockOut.Farm__c =  stockIn.Farm__c;
            stockOut.Greenhouse__c = stockIn.Greenhouse__c;
            stockOut.Inventory__c = stockIn.Inventory__c;
            stockOut.Product__c = stockIn.Product__c;
            stockOut.Quantity__c = stockIn.Overall_Available_Quantity__c;
            stockOut.Stock_In__c = stockIn.Id;
            stockOut.Bucket_ID__c =stockIn.Bucket_ID__c;
            stockOut.Flower_Variety__c =stockIn.Flower_Variety__c;
            stockOut.Order_Product__c  = selectedOrderProduct;
            
            inventory = stockIn.Inventory__r.name;
            product = stockIn.Product__r.name;
            greenhouse = stockIn.Greenhouse__r.name;
            
        } 
        catch(Exception e) 
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
            errorMsg =e.getMessage();
            isError = 1;
            isWarmRoom = false;
            return null;
        }  
        
        if (isWarmRoom)
        {
            isWarmRoom = false;      
            return Page.WarmRoomCheckOut_Save_HW;
        }
        
        
        return Page.ColdRoomCheckOut_Save_HW;
        
        
    }
    
    
    
    public PageReference saveStockOutToPackHouse() 
    {
        isError = 0;
        errorMsg  = '';
        
        if (stockOut.Quantity__c == null  || stockOut.Quantity__c == 0 )
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Please enter flower quantity'));
            errorMsg = 'Please enter flower quantity';
            isError = 1;
            return null;
        }
        
        Savepoint sp = Database.setSavepoint();
        
        try 
        {
            
            //insert stock out
            stockOut.isStocked_Out__c = true;
            
            insert stockOut;
            
            Id variety;
            
            if (orderProduct.Scanned_Allocated_Quantity__c == null) orderProduct.Scanned_Allocated_Quantity__c = 0;
            orderProduct.Scanned_Allocated_Quantity__c   += stockOut.Quantity__c;
            if (orderProduct.Buckets_Allocated__c == null) 
            {
                orderProduct.Buckets_Allocated__c   = stockOut.Bucket_Id__c;
            }
            else
            {
                orderProduct.Buckets_Allocated__c += ', '+stockOut.Bucket_Id__c;
            }
            
            orderProduct.Processing_Status__c = 'In Grading';
            
            update orderProduct;
            
            orderProduct = new Order_Product__c();
            
            variety =  stockIn.Flower_Variety__c;
            update stockIn;
            
            string bucketId = '%'+stockOut.Bucket_Id__c+'%';
            string bucketIdString = stockOut.Bucket_Id__c;
            
            Stock_In__c PackHousestockIn = new Stock_In__c();
            
            
            List<Inventory__c> inventories = [SELECT Id, Flower_Variety__r.name FROM Inventory__c  
                                              WHERE Warehouse__r.Farm__c  = :stockOut.Farm__c 
                                              AND Warehouse__r.Type__c  ='Pack House'
                                              AND Product__c  = :stockOut.Product__c
                                              AND Flower_Variety__c = :variety
                                              AND Farm__c = :stockOut.Farm__c ];
            
            if (inventories.isEmpty())
            {
                List<Warehouse__c> phWhs = [SELECT Id FROM Warehouse__c WHERE Farm__c = :stockOut.Farm__c AND Type__c = 'Pack House' LIMIT 1];
                if (!phWhs.isEmpty())
                {
                    Inventory__c newInv = new Inventory__c();
                    newInv.Farm__c = stockOut.Farm__c;
                    newInv.Flower_Variety__c = variety;
                    newInv.Product__c = stockOut.Product__c;
                    newInv.Warehouse__c = phWhs[0].Id;
                    newInv.Type__c = 'Pack House';
                    insert newInv;
                    inventories = [SELECT Id, Flower_Variety__r.name FROM Inventory__c WHERE Id = :newInv.Id];
                }
            }
            
            if (inventories.isEmpty())
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'No matching inventory found. Contact Admin.'));
                errorMsg = 'No matching inventory found. Contact Admin.';
                isError = 1;
                Database.rollback(sp);
                
                return null;
            }
            
            
            
            
            PackHousestockIn.Bucket_Id__c =  stockOut.Bucket_ID__c;
            PackHousestockIn.Farm__c =  stockOut.Farm__c ;
            PackHousestockIn.Greenhouse__c = stockOut.Greenhouse__c;
            PackHousestockIn.Inventory__c = inventories[0].Id;
            PackHousestockIn.Product__c = stockOut.Product__c;
            PackHousestockIn.Quantity__c =stockOut.Quantity__c;
            PackHousestockIn.PH_Available_Qty__c = stockOut.Quantity__c;
            PackHousestockIn.Flower_Variety__c =stockOut.Flower_Variety__c;
            PackHousestockIn.isStocked_In__c = true;
            PackHousestockIn.Order_Product__c = stockOut.Order_Product__c;
            
            system.debug('PackHousestockIn======'+PackHousestockIn);
            
            insert PackHousestockIn;
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,'Bucket No:'+ bucketIdString +' for '+inventories[0].Flower_Variety__r.name+' stocked out successfully!'));
            errorMsg = 'Bucket No:'+  bucketIdString+' for '+inventories[0].Flower_Variety__r.name+' stocked out successfully!';
            isError = 2;
            
            
            
            
            stockIn =  [SELECT Id, Overall_Available_Quantity__c FROM Stock_in__c WHERE Id =:stockIn.Id];
            if (stockIn.Overall_Available_Quantity__c   == 0)
            {	
                stockIn.isStocked_In__c = false;
                
                
                
                //release harvest bucket
                List<Harvest__c> harvests = new List<Harvest__c>();
                
                //release bucket if qty is zero
                for (Harvest__c harvest : [SELECT Id, isHarvested__c from Harvest__c where isHarvested__c = true and Bucket_ID__c = :stockOut.Bucket_ID__c] )
                {
                    harvest.isHarvested__c = false;
                    harvests.add(harvest);
                }
                
                
                update harvests;
                
                
            }
            update stockIn;
            
            
            savedStockOut = stockOut;
            stockOut = new Stock_Out__c();
            
            
            
            bucketId= '';
            orderProduct = new Order_Product__c();
            orderProduct = [select Id,  Processing_Status__c,Flower_Variety__c, Flower_Variety__r.Name , Scanned_Allocated_Balance__c,  Buckets_Allocated__c ,  Allocated_Quantity__c, Scanned_Allocated_Quantity__c  from Order_Product__c WHERE Id = :selectedOrderProduct];
            if (orderProduct.Scanned_Allocated_Quantity__c == null) orderProduct.Scanned_Allocated_Quantity__c  = 0;
            if (orderProduct.Allocated_Quantity__c == null) orderProduct.Allocated_Quantity__c  = 0;
            
            
            
        } 
        catch(dmlexception e) 
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
            errorMsg =e.getMessage();
            isError = 1;  
            Database.rollback(sp);
            return null;
        }
        
        return Page.ColdRoomCheckOut_Save_HW;
    }
    
    
    
    
    public PageReference warmRoomnewScan_HW() 
    {
        errorMsg = 'Scan buckets out of Warm room to Rejects...';
        isError = 2;
        selectedAccountId = null;
        selectedAccounts = null;
        selectedOrderProducts = null;
        selectedOrderProduct = null;
        
        return Page.warmroomcheckout_Start_hw;
    }
    
    
    
    
    public PageReference newScan_HW() 
    {
        errorMsg = 'Scan buckets out of Coldroom to Rejects...';
        isError = 2;
        selectedAccountId = null;
        selectedAccounts = null;
        selectedOrderProducts = null;
        selectedOrderProduct = null;
        
        return Page.ColdRoomCheckOut_scan_HW;
    }
    
    
    
    public void warmroomScantoRejects()
    {
        isWarmRoom = true;
        savedStockOut = new Stock_Out__c();
        
        if (captureScan_Rejects() != null)
        {
            
            isWarmRoom = true;
            saveStockOut_Rejects();
            
        }
        
        
    }
    
    public void captureScan_Rejects_express()
    {
        savedStockOut = new Stock_Out__c();
        isWarmRoom = false;
        if (captureScan_Rejects() != null)
        {
            isWarmRoom = false;
            saveStockOut_Rejects();
            
        }
        
        
    }
    
    
    public void captureScan_Rejects_normal()
    {
        savedStockOut = new Stock_Out__c();
        
        captureScan_Rejects();
        
        
        
    }
    
    
    
    public string captureScan_Rejects() 
    {
        isError = 0;
        errorMsg  = '';
        try
        {
            
            List<Stock_In__c>  stockInToUpdate= new List<Stock_In__c>();
            if (bucketId == '')
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'System Error. QR Code not captured correctly. Please try again.'));
                errorMsg = 'System Error. QR Code not captured correctly. Please try again.';
                isError = 1;
                return null;
                
            }
            
            system.debug('====================================>'+bucketId);
            
            if (isWarmRoom)
            {
                stockInToUpdate =  [SELECT Allocated_Quantity__c, Bucket_Id__c, Farm__c, Flower_Age__c, Overall_Available_Quantity__c,
                                    Greenhouse__c, Inventory__c, Product__c, Flower_Variety__c,
                                    ProductId__c, Quantity__c, Name, Id, Product__r.name, Greenhouse__r.name, Inventory__r.name                                
                                    FROM Stock_In__c 
                                    WHERE Bucket_ID__c = :bucketId 
                                    AND Inventory__r.Warehouse__r.Type__c  =:'Warm Room'
                                    AND Quantity__c  > 0 
                                    AND Overall_Available_Quantity__c > 0];
                
                
            }
            else
            {
                stockInToUpdate =  [SELECT Allocated_Quantity__c, Bucket_Id__c, Farm__c, Flower_Age__c, Overall_Available_Quantity__c,
                                    Greenhouse__c, Inventory__c, Product__c, Flower_Variety__c,
                                    ProductId__c, Quantity__c, Name, Id, Product__r.name, Greenhouse__r.name, Inventory__r.name                                
                                    FROM Stock_In__c 
                                    WHERE Bucket_ID__c = :bucketId 
                                    AND Inventory__r.Warehouse__r.Type__c  =:'Cold Store'
                                    AND Quantity__c  > 0 
                                    AND Overall_Available_Quantity__c > 0];
                
                
            }
            
            isWarmRoom = false;
            system.debug('====================================>'+stockInToUpdate);
            if (stockInToUpdate.size() > 1)
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'System Error. Kindly contact Admin immediately. (Error code: Duplicate buckets in coldRoom)'));
                errorMsg = 'System Error. Kindly contact Admin immediately. (Error code: Duplicate buckets in coldRoom)';
                isError = 1;
                return null;
            }
            
            
            
            if (stockInToUpdate.isEmpty())
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'No matching bucket found in the system OR manager has not allocated the inventory.'));
                errorMsg = 'No matching bucket found in the system OR manager has not allocated the inventory.';
                isError = 1;
                return null;
            }
            
            stockIn = stockInToUpdate[0];
            
            stockOut = new Stock_Out__c();
            stockOut.Farm__c =  stockIn.Farm__c;
            stockOut.Greenhouse__c = stockIn.Greenhouse__c;
            stockOut.Inventory__c = stockIn.Inventory__c;
            stockOut.Product__c = stockIn.Product__c;
            stockOut.Quantity__c = stockIn.Overall_Available_Quantity__c;
            stockOut.Stock_In__c = stockIn.Id;
            stockOut.Bucket_ID__c =stockIn.Bucket_ID__c;
            stockOut.Flower_Variety__c =stockIn.Flower_Variety__c;
            inventory = stockIn.Inventory__r.name;
            product = stockIn.Product__r.name;
            greenhouse = stockIn.Greenhouse__r.name;
            
        } 
        catch(Exception e) 
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
            errorMsg =e.getMessage();
            isError = 1;
            return null;
        }  
        
        
        return '1';
        
    }
    
    
    public PageReference saveStockOut_Rejects() 
    {
        isError = 0;
        errorMsg  = '';
        
        if (stockOut.Quantity__c == null  || stockOut.Quantity__c == 0 )
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Please enter flower quantity'));
            errorMsg = 'Please enter flower quantity';
            isError = 1;
            return null;
        }
        
        Savepoint sp = Database.setSavepoint();
        
        try 
        {
            
            system.debug('OrderProduct==============================================>'+stockOut);
            //insert stock out
            stockOut.isStocked_Out__c = true;
            
            insert stockOut;
            
            Id variety;
            
            
            stockIn.isStocked_In__c = false;
            variety =  stockIn.Flower_Variety__c; 
            update stockIn;
            system.debug('OrderProduct==============================================>'+stockIn);
            string bucketId = '%'+stockOut.Bucket_Id__c+'%';
            string bucketIdString = stockOut.Bucket_Id__c;
            
            Stock_In__c PackHousestockIn = new Stock_In__c();
            
            Id wareHouseId = [SELECT Id FROM Warehouse__c WHERE Farm__c = :userFarm AND Type__c = 'Rejects' LIMIT 1].Id;
            system.debug('============================>'+wareHouseId);
            system.debug('User Farm' + userFarm + 'Warehouse Id' + wareHouseId);
            List<Inventory__c> invList = [SELECT Id,  Flower_Variety__r.name FROM Inventory__c 
                                          WHERE Warehouse__c = :wareHouseId
                                          AND Farm__c = :userFarm
                                          AND Flower_Variety__c =:variety
                                          AND Type__c  = 'Rejects'];
            
            system.debug('Selected Variety' + variety + 'Warehouse' + wareHouseId + 'User Farm' + userFarm + 'Inventory' + invList);  
            if(invList.isEmpty())
            {
                Inventory__c newInv = new Inventory__c();
                newInv.Farm__c = userFarm;
                newInv.Flower_Variety__c = variety;
                newInv.Product__c = stockOut.Product__c;
                newInv.Warehouse__c = wareHouseId;
                newInv.Type__c = 'Rejects';
                insert newInv;
                invList = [SELECT Id, Flower_Variety__r.name FROM Inventory__c WHERE Id = :newInv.Id];
            }
            if(invList.isEmpty())
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'No matching inventory found. Please contact Admin/Maager.'));
                errorMsg = 'No matching inventory found. Please contact Admin/Manager.';  
                isError = 1;
                
                return null;
            }
            
            Reject_Analysis__c rejectAnalysis = new Reject_Analysis__c();
            rejectAnalysis.Warehouse__c = wareHouseId;
            rejectAnalysis.Inventory__c = invList[0].Id;
            rejectAnalysis.Farm__c = userFarm;
            if (iswarmRoom)
            {
                rejectAnalysis.Type_of_Rejects__c  = 'Cold Store';
                
            }
            else
            {
                rejectAnalysis.Type_of_Rejects__c  = 'Warm Room';
                
            }
            rejectAnalysis.Greenhouse__c = stockOut.Greenhouse__c; 
            rejectAnalysis.Market_Rejects__c = stockOut.Quantity__c; 
            rejectAnalysis.Flower_Variety__c = variety;
            
            insert rejectAnalysis;
            
            
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,'Bucket No:'+ bucketIdString +' for '+invList[0].Flower_Variety__r.name+' has been stocked out to rejects warehouse successfully!'));
            errorMsg = 'Bucket No:'+  bucketIdString+' for '+invList[0].Flower_Variety__r.name+' has been stocked out to rejects warehouse successfully!';
            isError = 2;
            
            
            
            
            
            stockIn =  [SELECT Id, Overall_Available_Quantity__c FROM Stock_in__c WHERE Id =:stockIn.Id];
            if (stockIn.Overall_Available_Quantity__c   == 0)
            {
                
                //release harvest bucket
                List<Harvest__c> harvests = new List<Harvest__c>();
                
                //release bucket if qty is zero
                for (Harvest__c harvest : [SELECT Id, isHarvested__c from Harvest__c where isHarvested__c = true and Bucket_ID__c = :stockOut.Bucket_ID__c] )
                {
                    harvest.isHarvested__c = false;
                    harvests.add(harvest);
                }
                
                
                update harvests;
                
                
            }
            
            
            savedStockOut = stockOut;
            
            stockOut = new Stock_Out__c();
            
            bucketId= '';
            
            iswarmRoom = false;
        } 
        catch(dmlexception e) 
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
            errorMsg =e.getMessage();
            isError = 1;  
            iswarmRoom = false;
            Database.rollback(sp);
            return null;
        }
        
        return Page.ColdRoomCheckOut_RejectsScan_HW;
    }
    
    public void newScan()
    {
        
    }
    public void captureScan()
    {
        
    }
    public void saveStockOut()
    {
        
    } 
    public void selectBucket()
    {
        
    }
    
    
}