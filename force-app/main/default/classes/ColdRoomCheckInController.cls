public class ColdRoomCheckInController {
    
    public Stock_In__c  stockIn { get; set; }
    public String bucketId { get; set; }
    public integer isError {get;set;}
    public String errorMsg {get;set;}
    public List<AggregateResult> coldRoomStockInSummary{get;set;}
    public string userFarm {get;set;}
    
    public ColdRoomCheckInController(ApexPages.StandardController controller) 
    {
        
        stockIn = (Stock_In__c) controller.getRecord();
        
        errorMsg = 'Scan buckets to Coldroom...';
        isError = 2;
        
        pregradingStockout = new Stock_Out__c();
        pregradingTocoldroomStockIn= false;
        pregradingTowarmroomStockIn = false;
        userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        
    }
    public void newScan()
    {
        
    }
    
    
    public void saveStockIn()
    {
        
    }
    
    
    
    
    public PageReference pregradingTowarmroomStockIn() 
    {
        pregradingTowarmroomStockIn = true;
        pregradingTocoldroomStockIn = false;
        isPregrading = false;
        fetchgypsophylaVarieties();
        
        Return Page.PreGradingStockOut;
        
    }
    
    public  boolean pregradingTowarmroomStockIn {get;set;}
    public boolean pregradingTocoldroomStockIn {get;set;}
    
    
    public PageReference pregradingTocoldroomStockIn() 
    {
        pregradingTowarmroomStockIn = false;
        pregradingTocoldroomStockIn = true;
        isPregrading = false;
        fetchgypsophylaVarieties();
        
        Return Page.PreGradingStockOut;
    }
    
    
    public void capturePreGradingRoomStockIn() 
    {
        isPregrading = true;
        
        captureStockIn();
        
    }
    
    boolean isPregrading = false;
    
    public String flowerVariety {get;set;}
    public String grader {get;set;}
    public List<SelectOption> gypsophylaVarieties{get;set;}
    public Stock_Out__c pregradingStockout {get;set;}
    public void fetchgypsophylaVarieties()  
    {
        errorMsg= '';
        isError= 0;
        
        
        try
        {
            
            gypsophylaVarieties = New List<SelectOption>();
            List<Farm_Variety__c> varieties = New List<Farm_Variety__c>();
            
            //query stock ins
            Set<id> farmvarietiesStockins = new Set<Id>();
            List<Stock_In__c>  existingStockIns = new List<Stock_In__c>();
            
            if (pregradingTocoldroomStockIn)
            {  existingStockIns =  [SELECT  Farm__c,   Greenhouse__c, Inventory__c, Product__c, Flower_Variety__c,ProductId__c,  Id
                                    FROM Stock_In__c 
                                    WHERE Inventory__r.Warehouse__r.Name  = 'Pre-Order Grading'
                                    AND  Inventory__r.Warehouse__r.Farm__c  = :userfarm
                                    AND  Flower_Variety__r.Warm_Room__c  != 'yes'
                                    AND Overall_Available_Quantity__c > 0
                                    AND CreatedDate  >= LAST_N_DAYS:10];
             
             
            }
            else if(pregradingTowarmroomStockIn)
            {
                existingStockIns =  [SELECT  Farm__c,   Greenhouse__c, Inventory__c, Product__c, Flower_Variety__c,ProductId__c,  Id
                                     FROM Stock_In__c 
                                     WHERE Inventory__r.Warehouse__r.Name  = 'Pre-Order Grading'
                                     AND  Inventory__r.Warehouse__r.Farm__c  = :userfarm
                                     AND  Flower_Variety__r.Warm_Room__c  = 'yes'
                                     AND Overall_Available_Quantity__c > 0
                                     AND CreatedDate  >= LAST_N_DAYS:10];
                
                
            }
            
            
            
            
            
                for (Stock_In__c stockin: existingStockIns) 
            {
                farmvarietiesStockins.add(stockin.Flower_Variety__c);
            }
            
            varieties = [SELECT Id,Name,Flower_Variety__c, Flower_Variety__r.Name FROM Farm_Variety__c WHERE Farm_Name__c =:userFarm AND ( Flower_Variety__r.Name LIKE '%Gypsophyla%'  OR  Flower_Variety__r.Name LIKE '%Gypsophila%') ];
            system.debug('Varieties========================================>'+varieties);
            if(!varieties.isEmpty())
            {
                system.debug('Varieties NOt Empty ========================================>'+varieties + varieties.size());
                gypsophylaVarieties.add(new SelectOption('', '--Select Variety--'));
                For(Farm_Variety__c fv: varieties)
                {
                    if(fv.Flower_Variety__c!=null && farmvarietiesStockins.contains(fv.Flower_Variety__c))
                    {
                        gypsophylaVarieties.add(new SelectOption(fv.Flower_Variety__c, fv.Flower_Variety__r.Name));
                    }
                    
                }
                
            }
            else
            {
                gypsophylaVarieties.add(new SelectOption('', '--No Gypsophila Varieties--'));
                
            }
            
            
        }
        catch(Exception e) 
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
            errorMsg = e.getMessage();  
            isError = 1;
            gypsophylaVarieties = New List<SelectOption>();
        }
        
    }
    
    
    public void savePregradinganotherScan_HW() 
    {
        isError = 0;
        errorMsg  = '';
        
        system.debug('pregradingStockout.Bucket_ID__cs' + pregradingStockout.Bucket_ID__c);
        
        if (pregradingStockout.Bucket_ID__c == null || pregradingStockout.Bucket_ID__c  == '')
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Bucket QR not scanned successfully. Try again.'));
            errorMsg = 'Bucket QR not scanned successfully. Try again.';
            isError = 1;
            
            return;
        }
        
       
         for (Stock_In__c stockIn : [SELECT Id  FROM Stock_In__c  
                                    WHERE Bucket_ID__c = :pregradingStockout.Bucket_ID__c 
                                     AND Overall_Available_Quantity__c > 0
                                    AND (Inventory_Type__c = 'Warm Room' OR Inventory_Type__c = 'Cold Room') ])
        {
            
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'This bucket has already been used. Please select another bucket.'));
            errorMsg = 'This bucket has already been used. Please select another bucket.';
            isError = 1;
            return;
            
            
        }

        
        
        System.debug('pregradingStockout.Flower_Variety__c' +pregradingStockout.Flower_Variety__c);
        System.debug('userfarm '+userfarm);
        
        List<Stock_In__c>  existingStockIns =  [SELECT  Farm__c,Has_been_to_Warm_Room__c,   Overall_Available_Quantity__c, Greenhouse__c, Inventory__c, Product__c, Flower_Variety__c,ProductId__c,  Id
                                                FROM Stock_In__c 
                                                WHERE Inventory__r.Warehouse__r.Name  = 'Pre-Order Grading'
                                                AND Flower_Variety__c = :pregradingStockout.Flower_Variety__c
                                                AND  Inventory__r.Warehouse__r.Farm__c  = :userfarm
                                                AND Overall_Available_Quantity__c > 0 AND CreatedDate = LAST_N_DAYS:30 ];
        
        isPregrading = false;
        
        
        Decimal totalStocks =  0;
        for (Stock_In__c existingstock:existingStockIns)
        {
            totalStocks += existingstock.Overall_Available_Quantity__c;
        }
        
        //remove this check
        if ( pregradingStockout.Quantity__c >totalStocks)
        {
             ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'You cannot stock out more than the available quantity of stocks in the Pre-Grading. Available Quantity - '+totalStocks));
            errorMsg = 'You cannot stock out more than the available quantity of stocks in the Pre-Grading. Available Quantity - '+totalStocks;
            isError = 1;
            return;
        }
        
        
        System.debug('existingStockIns --'+existingStockIns);
        if (existingStockIns.isEmpty())
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'No previous variety found in the warehouse. Contact Admin'));
            errorMsg = 'No previous variety found in the warehouse. Contact Admin';
            isError = 1;
            return;
        }
        
        
        
        List<Inventory__c> inventories  = new List<Inventory__c>();
        List<Inventory__c> inventoriesToGo  = new List<Inventory__c>();
        
        if (pregradingTowarmroomStockIn)
        {
            inventoriesToGo  = [SELECT Id FROM Inventory__c  
                                WHERE Warehouse__r.Farm__c  = :userfarm
                                AND Warehouse__r.Name  = 'Warm Room'
                                AND Flower_Variety__c = :pregradingStockout.Flower_Variety__c
                                AND Farm__c = :userfarm];
            
        }
        else if(pregradingTocoldroomStockIn)
        {
            
            inventoriesToGo  = [SELECT Id FROM Inventory__c  
                                WHERE Warehouse__r.Farm__c  = :userfarm
                                AND Warehouse__r.Name  = 'Receiving Cold Store'
                                AND Flower_Variety__c = :pregradingStockout.Flower_Variety__c
                                AND Farm__c = :userfarm];
            
        }
        
        
        inventories  = [SELECT Id, Product__c FROM Inventory__c  
                        WHERE Warehouse__r.Farm__c  = :userfarm
                        AND Warehouse__r.Name  = 'Pre-Order Grading'
                        AND Flower_Variety__c = :pregradingStockout.Flower_Variety__c
                        AND Farm__c = :userfarm ];
        
        
        
        if (inventories.isEmpty())
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'No matching inventory found. Contact Admin.'));
            errorMsg = 'No matching inventory found. Contact Admin.';
            isError = 1;
            return;
        }
        
        
        if (inventoriesToGo.isEmpty())
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'No matching  warmroom or coldroom  inventory found. Contact Admin.'));
            errorMsg = 'No matching inventory found. Contact Admin.';
            isError = 1;
            return;
        }
        
        //move this code to the stock in
        pregradingStockout.Farm__c = userfarm;
        pregradingStockout.Inventory__c = inventories[0].Id;
        pregradingStockout.Product__c = inventories[0].Product__c;
        pregradingStockout.Stock_In__c =  existingStockIns[0].Id;
        pregradingStockout.Greenhouse__c =  existingStockIns[0].Greenhouse__c;
        
        
        stockIn.Bucket_Id__c =  pregradingStockout.Bucket_ID__c;
        stockIn.Buncher_Detail__c = pregradingStockout.Buncher_Detail__c;
        stockIn.Farm__c =  userfarm;
        stockIn.Greenhouse__c = existingStockIns[0].Greenhouse__c;
        stockIn.Inventory__c = inventoriesToGo[0].Id;
        stockIn.Product__c = inventories[0].Product__c;
        stockIn.Quantity__c = pregradingStockout.Quantity__c;
        stockIn.Flower_Variety__c = pregradingStockout.Flower_Variety__c;
        System.debug('The stockin====>'+stockIn);
        if (pregradingTowarmroomStockIn)
        {
            stockIn.Has_been_to_Warm_Room__c = true;
        }
        
        Savepoint sp = Database.setSavepoint();
        
        try 
        {
            stockIn.isStocked_In__c = true;
            
            insert stockIn;
            System.debug('THE STOCKIN IS =====>'+stockIn);
            
            insert pregradingStockout;
            
            List<Harvest__c> harvests = new List<Harvest__c>();
                
                //release bucket if qty is zero
                for (Harvest__c harvest : [SELECT Id, isHarvested__c from Harvest__c where isHarvested__c = true and Bucket_ID__c = :pregradingStockout.Bucket_ID__c] )
                {
                    harvest.isHarvested__c = false;
                    harvests.add(harvest);
                }
                
                
                update harvests;
                
            stockIn = new Stock_In__c();
            
            
            
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,'Bucket No:'+ pregradingStockout.Bucket_ID__c+ ' stocked in successfully!'));
            errorMsg ='Bucket No:'+ pregradingStockout.Bucket_ID__c+ ' stocked in successfully!';
            isError = 2;
            pregradingStockout = new Stock_Out__c();
            
            
        } 
        catch(dmlexception e) 
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
            errorMsg = e.getMessage();
            isError = 1;   
            Database.rollback(sp);
            isPregrading = false;
            return;
        }
        
        
    }
    
    
    
    public void captureStockIn() 
    {
        isError = 0;
        errorMsg  = '';
        
        system.debug('Bucket details' + bucketId);
        
        if (bucketId == null || bucketId == '')
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Bucket QR not scanned successfully. Try again.'));
            errorMsg = 'Bucket QR not scanned successfully. Try again.';
            isError = 1;
            
            return;
        }
        
          
       
        List<Harvest__c> harvestToUpdate = new List<Harvest__c>();
        
        
        if (isPregrading)
        {
            
            harvestToUpdate =[SELECT Id, Name,  Variety__r.Flower_Variety__r.Warm_Room__c , Stock_In__c,Stock_In__r.isStocked_In__c,  isHarvested__c, Variety__r.Flower_Variety__r.Product__c, Variety__c, Variety__r.name, createddate,
                              Greenhouse__r.Farm__c, Quantity__c, Bucket_ID__c, Greenhouse__c, Harvester_Name__c, Variety__r.Flower_Length__c 
                              FROM Harvest__c 
                              WHERE Bucket_ID__c = :bucketId
                              AND Stock_In__c  = NULL
                              AND (Variety__r.Flower_Variety__r.Name LIKE '%Gypsophyla%' OR Variety__r.Flower_Variety__r.Name LIKE '%Gypsophila%')];
            
        }
        else
        {
            harvestToUpdate =[SELECT Id, Name, Variety__r.Flower_Variety__r.Warm_Room__c , Stock_In__c,Stock_In__r.isStocked_In__c,  isHarvested__c, Variety__r.Flower_Variety__r.Product__c, Variety__c, Variety__r.name, createddate,
                              Greenhouse__r.Farm__c, Quantity__c, Bucket_ID__c, Greenhouse__c, Harvester_Name__c, Variety__r.Flower_Length__c 
                              FROM Harvest__c 
                              WHERE Bucket_ID__c = :bucketId
                              AND  Variety__r.Warm_Room__c != 'Yes'              
                              AND Stock_In__c  = NULL];
        }
        
        
        
        system.debug('Stock in result' + harvestToUpdate);
        if (harvestToUpdate.isEmpty())
        {
            
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'No harvest is associated with this Bucket.  Contact Admin/Manager.'));
            errorMsg = 'No harvest is associated with this Bucket.  Contact Admin/Manager.';
            isError = 1;
            
            return;
        }
        
        if (harvestToUpdate.size() > 1)
        {
            
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'This bucket has been used more than once!  Contact Admin/Manager.'));
            errorMsg = 'This bucket has been used more than once! Contact Admin/Manager.';
            isError = 1;
            
            return;
        }
        
        system.debug('Harvest To Update======' + harvestToUpdate);
        for (Harvest__c harvest : harvestToUpdate)
        {
            
            system.debug('Harvest Details======' + harvest + 'Warehouse Farm====' + harvest.Greenhouse__r.Farm__c + 'Product===='+ harvest.Variety__r.Flower_Variety__r.Product__c + 'Flower Variety====' + harvest.Variety__r.Flower_Variety__c + 'Farm===' +harvest.Greenhouse__r.Farm__c );
            if (harvest.Stock_In__c != NULL && harvest.Stock_In__r.isStocked_In__c)
            {
                system.debug('Harvest ===>'+harvest);
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'This bucket has already been stockedin to the cold room.'));
                errorMsg = 'This bucket has already been stocked into the cold room. For this Variety: ' +harvest.Variety__r.name+ ' Quantity: ' + harvest.Quantity__c;
                isError = 1;
                return; 
                
            }
            
            stockIn = new Stock_In__c();
            
            List<Inventory__c> inventories  = new List<Inventory__c>();
            
            
            boolean isGypsophyla = false;
            
            if (harvest.Variety__r.name.contains('Gypsophyla') || harvest.Variety__r.name.contains('Gypsophila'))    
            {
                isGypsophyla = true;
                inventories  = [SELECT Id FROM Inventory__c  
                                WHERE Warehouse__r.Farm__c  = :harvest.Greenhouse__r.Farm__c
                                AND Warehouse__r.Name  = 'Pre-Order Grading'
                                AND Product__c  = :harvest.Variety__r.Flower_Variety__r.Product__c
                                AND Flower_Variety__c = :harvest.Variety__r.Flower_Variety__c
                                AND Farm__c = :harvest.Greenhouse__r.Farm__c ];
                
            }
            else
            {
                
                inventories  = [SELECT Id FROM Inventory__c  
                                WHERE Warehouse__r.Farm__c  = :harvest.Greenhouse__r.Farm__c
                                AND Warehouse__r.Name  = 'Receiving Cold Store'
                                AND Product__c  = :harvest.Variety__r.Flower_Variety__r.Product__c
                                AND Flower_Variety__c = :harvest.Variety__r.Flower_Variety__c
                                AND Farm__c = :harvest.Greenhouse__r.Farm__c ];
                
            }
            
            
            if (inventories.isEmpty())
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'No matching inventory found. Contact Admin.'));
                errorMsg = 'No matching inventory found. Contact Admin.';
                isError = 1;
                return;
            }
            
            if (isGypsophyla)
            {
                stockIn.Bucket_Id__c =  '';
            }
            else
            {
                stockIn.Bucket_Id__c =  harvest.Bucket_ID__c; 
            }
            
            stockIn.Farm__c =  harvest.Greenhouse__r.Farm__c;
            stockIn.Greenhouse__c = harvest.Greenhouse__c;
            stockIn.Inventory__c = inventories[0].Id;
            stockIn.Product__c = harvest.Variety__r.Flower_Variety__r.Product__c;
            stockIn.Quantity__c = harvest.Quantity__c;
            stockIn.Flower_Variety__c = harvest.Variety__r.Flower_Variety__c;
             if (!isPregrading && harvest.Variety__r.Flower_Variety__r.Warm_Room__c == 'Yes')
            {
                 ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'This is a warm room variety. You cannot stock into coldroom. Contact Admin.'));
                errorMsg = 'This is a warm room variety. You cannot stock into coldroom. Contact Admin.';
                isError = 1;
                return;
  
            }
            
           if (isPregrading)
            {
                stockIn.Bucket_Id__c = '';
                harvest.Bucket_Id__c = '';
            }
            
            Savepoint sp = Database.setSavepoint();
            
            try 
            {
                stockIn.isStocked_In__c = true;
                
                insert stockIn;
                
                
                harvest.Stock_In__c  = stockIn.Id;
                harvest.isHarvested__c = true;
             
             
                
                stockIn = new Stock_In__c();
                system.debug('Harvest Details ====================================================>'+harvest);
                
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,'Bucket No:'+ harvest.Bucket_ID__c+' for '+harvest.Variety__r.name+' stocked in successfully!'));
                errorMsg = 'Bucket No:'+ harvest.Bucket_ID__c+' for '+harvest.Variety__r.name+' stocked in successfully!';
                isError = 2;
                
                
            } 
            catch(dmlexception e) 
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
                errorMsg = e.getMessage();
                isError = 1;   
                Database.rollback(sp);
                isPregrading = false;
                return;
            }
            
            
        }
        
        if (harvestToUpdate.isEmpty())
        {
            
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'No harvest is associated with this Bucket.  Contact Admin/Manager.'));
            errorMsg = 'No harvest is associated with this Bucket.  Contact Admin/Manager.';
            isError = 1;
            isPregrading = false;
            return;
        }
        else
        {
            try
            {
                System.debug('harvestToUpdate ==>'+harvestToUpdate);
                System.debug('harvestToUpdate isHarvested__c ==>'+harvestToUpdate[0].isHarvested__c);
                isPregrading = false;
                update harvestToUpdate;
            }
            catch(dmlexception e) 
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
                errorMsg = e.getMessage();
                isPregrading = false;
                isError = 1;   
                return;
            }
        }
        
        
        isPregrading = false;
    }
    
    
    public pageReference newStockIn()
    {
        isError = 0;
        errorMsg  = '';
        
        return  Page.newColdRoomStockIn;
        
    }
    
    public pageReference coldroomStockIn()
    {
        isError = 0;
        errorMsg  = '';
        
        return  Page.ColdRoomCheckIn_scan_HW;
        
    }
    
    public pageReference pregradingStockin()
    {
        isError = 0;
        errorMsg  = '';
        
        return  Page.pregradingStockin_HW;
        
    }
    
    
    public pageReference QRCodeTracker_HW()
    {
        return  Page.QRCodeTracker_Scan_HW;
    }
    public pageReference scanAnother()
    {
        errorMsg = 'Scan buckets to Coldroom...';
        isError = 2;
        
        
        return  Page.ColdRoomCheckIn_Scan_HW;
        
    }
    
    public pageReference stockinSummary()
    {
        
        
        errorMsg= '';
        isError= 0;
        
        
        coldRoomStockInSummary = [SELECT    SUM(Quantity__c) qty, Greenhouse__r.name greenhouse, Flower_Variety__r.name variety
                                  FROM Stock_In__c 
                                  WHERE Farm__c = :userFarm
                                  AND (  Inventory__r.Warehouse__r.Name  = 'Warm Room' OR  Inventory__r.Warehouse__r.Name  = 'Receiving Cold Store' OR  Inventory__r.Warehouse__r.Name   = 'Pre-Order Grading')
                                  AND createddate = TODAY
                                  GROUP BY  Greenhouse__r.name, Flower_Variety__r.name
                                  order by Greenhouse__r.name, Flower_Variety__r.name ];
        
        return  Page.ColdRoomStockinSummary;
    }
    
    
    
    public void saveNewStock()
    {
        isError = 0;
        errorMsg  = '';
        
        Savepoint sp = Database.setSavepoint();
        
        try 
            
            
        {
            
            System.debug('stockIn  ==='+stockIn);
            System.debug('stockIn Flower_Variety__c  ==='+stockIn.Flower_Variety__c);
            if (stockIn.Bucket_ID__c == null  || stockIn.Bucket_ID__c == '' )
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Error. Please scan bucket again.'));
                errorMsg = 'Error. Please scan bucket again.';
                isError = 1;
                return;
            }
            if (validateId(stockIn.Flower_Variety__c )== null  )
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Error. Please select variety again.'));
                errorMsg = 'Error. Please select variety again.';
                isError = 1;
                return;
            }
            
            if (stockIn.Quantity__c == null  || stockIn.Quantity__c == 0 )
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Please enter flower quantity'));
                errorMsg = 'Please enter flower quantity';
                isError = 1;
                return;
            }
            
            SYSTEM.DEBUG('Bucket_ID__c  =='+stockIn.Bucket_ID__c);
            System.debug('querry==== '+ [SELECT Id   FROM Harvest__c  WHERE Bucket_ID__c = :bucketId  AND Stock_In__c = null]);
            for (Harvest__c harvest : [SELECT Id 
                                       FROM Harvest__c 
                                       WHERE Bucket_ID__c = :stockIn.Bucket_ID__c
                                       AND Stock_In__c = null])
            {
                
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'This bucket is awaiting to be stocked into the Cold Room.'));
                errorMsg = 'This bucket is awaiting to be stocked into the Cold Room.';
                isError = 1;
                return;
                
                
            }
            
            
            
            
            
            
            for (Stock_In__c stockIn : [SELECT Id  FROM Stock_In__c  
                                        WHERE Bucket_ID__c = :stockIn.Bucket_ID__c 
                                        AND Inventory__r.Warehouse__r.Name  = 'Receiving Cold Store'
                                        AND Overall_Available_Quantity__c > 0])
            {
                
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'This bucket has already been Stocked In to the Cold Room.'));
                errorMsg = 'This bucket has already been Stocked In to the Cold Room.';
                isError = 1;
                return;
                
                
            }
            
            
            
            
            Flower_Variety__c variety = [SELECT Id, Name, Product__c from Flower_Variety__c  where Id =:stockIn.Flower_Variety__c  limit 1];
            List<Inventory__c> inventories  = [SELECT Id FROM Inventory__c  
                                               WHERE Warehouse__r.Farm__c  = :userFarm
                                               AND Warehouse__r.Name  = 'Receiving Cold Store'
                                               AND Product__c  = :variety.Product__c
                                               AND Flower_Variety__c = :stockIn.Flower_Variety__c 
                                               AND Farm__c = :userFarm];
            
            
            if (inventories.isEmpty())
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'No matching inventory found. Contact Admin.'));
                errorMsg = 'No matching inventory found. Contact Admin.';
                isError = 1;
                return;
            } 
            
            stockIn.Farm__c =userFarm;
            stockIn.Inventory__c = inventories[0].Id;
            stockIn.Product__c = variety.Product__c;
            stockIn.Restock__c = true;
            stockIn.isStocked_In__c = true;
            
            insert stockIn;
            
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,'Bucket No:'+ stockIn.Bucket_ID__c+' for '+variety.name+' stocked back in successfully!'));
            errorMsg = 'Bucket No:'+ stockIn.Bucket_ID__c+' for '+variety.name+' stocked back in successfully!';
            isError = 2;
            
            
            stockIn = new Stock_In__c();
            
        } 
        catch(Exception e) 
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
            errorMsg = e.getMessage();
            isError = 1;   
            Database.rollback(sp);
            return;
        }
        
        
        
        
    } 
    
    static public String validateId(String Idparam) {
        String id = String.escapeSingleQuotes(Idparam);
        if((id.length() == 15 || id.length() == 18) && Pattern.matches('^[a-zA-Z0-9]*$', id))
        {
            return id;
        }
        return null;
    }
    
    
}