/**
 * @description       : 
 * @author            : 
 * @group             : 
 * @last modified on  : 10-28-2024
 * @last modified by  : 
**/
@isTest
public class QRCodeTracker_UnitTest {
    
    static testmethod void testLoadData() 
    {
        List<sObject> accs = Test.loadData(Account.sObjectType, 'testAccount');
        List<sObject> conts = Test.loadData(Contact.sObjectType, 'testContacts');
        List<sObject> prod = Test.loadData(Product2.sObjectType, 'testProduct2');
        List<sObject> priceBook = Test.loadData(pricebook2.sObjectType, 'testPricebook');
        Id pricebookIds = Test.getStandardPricebookId();
        List<sObject> freight = Test.loadData(Freight_Agent__c.sObjectType, 'testFreightAgent');
        List<sObject> opp = Test.loadData(opportunity.sObjectType, 'testOpportunities');
        List<sObject> ords = Test.loadData(Order__c.sObjectType, 'testOrders');
        List<sObject> flowerVariety = Test.loadData(Flower_Variety__c.sObjectType, 'testFlowerVariety');
        List<sObject> farmVariety = Test.loadData(Farm_Variety__c.sObjectType, 'testFarmVariety');
        List<sObject> warehouse = Test.loadData(Warehouse__c.sObjectType, 'testWarehouse');
        List<sObject> greenhouse = Test.loadData(Greenhouse__C.sObjectType, 'testGreenhouse');
        List<sObject> inventory = Test.loadData(Inventory__c.sObjectType, 'testInventory');           
        List<sObject> stockin = Test.loadData(Stock_In__c.sObjectType, 'testStockIn');
        List<sObject> harvestDetails = Test.loadData(Harvester_Detail__c.sObjectType, 'testHavesterDetails');
        List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');
        List<sObject> stockManagemnt = Test.loadData(Stock_Management__c.sObjectType, 'testStockManagement');
        List<sObject> stockout = Test.loadData(Stock_out__c.sObjectType, 'testStockout');
        
        Warehouse__c wh = new  Warehouse__c();
        wh.Farm__c = 'Maasai';
        wh.Warehouse_Code__c = 'RCS001MA';
        wh.Name = 'Receiving Cold Store';
        wh.Type__c = 'Cold Store';
        
        insert wh;
        
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        list<Stock_in__c> stocks = new list<Stock_in__c>();
        list<Stock_in__c> stocks1 = new list<Stock_in__c>();
        list<Stock_in__c> stocks2 = new list<Stock_in__c>();
        list<Stock_in__c> stocks3 = new list<Stock_in__c>();
        list<Stock_in__c> stocks4 = new list<Stock_in__c>();
        list<Stock_in__c> stocks6 = new list<Stock_in__c>();
        list<Inventory__c> invents = new list<Inventory__c>();
        list<Flower_Variety__c> flwrVrtys = new list<Flower_Variety__c>();
        for(sObject skObj:stockin)
        {
            Stock_In__c  sckIn = (Stock_In__c)skObj;
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01942')
            {
                sckIn.BUCKET_ID__C = 'BKT-MFL-05964';
                stocks.add(sckIn);
            }
            
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01670')
            {
                sckIn.BUCKET_ID__C = null;
                stocks1.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-05395')
            {
                sckIn.Quantity__c = null;
                stocks2.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01894')
            {
                sckIn.Flower_Variety__c = null;
                stocks3.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01602')
            {
                inventory__c invt = new inventory__c();
                invt.Farm__c = sckin.Farm__c;
                invt.Flower_Variety__c = sckIn.Flower_Variety__c;
                invt.Product__c = sckIn.Product__c;
                invt.Type__c = 'Cold Store';
                invt.Warehouse__c = wh.id;
                invents.add(invt);
                
                
                /*Flower_Variety__c fv = new Flower_Variety__c();
fv.Name = sckIn.Flower_Name__c;
fv.Product__c = sckIn.Product__c;
flwrVrtys.add(fv);*/
                stocks4.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-02655')
            {
                sckIn.BUCKET_ID__C = 'BKT-MFL-02538';
                
                stocks6.add(sckIn);
            }
            
            stckIns.add(sckIn);
            
        }
        update stocks;
        update stocks1;
        insert invents;
        list<Stock_In__c> stckIn5 = new list<Stock_In__c>();
        for(Stock_in__c stck: stocks4)
        {
            stock_in__c newStck = stck.clone(false, false, false, false);
            newStck.Inventory__c = invents[0].Id;
            stckIn5.add(newStck);
        }
        update stocks4;
        //insert flwrVrtys;
        map<Id,id> mapFlowerVarietyid = new map<Id,id>();
        map<Id,id> mapProductid = new map<Id,id>();
        for(sObject objFarmVariety: farmVariety)
        {
            Farm_Variety__c fv = (Farm_Variety__c)objFarmVariety;
            mapProductid.put(fv.id,fv.Product__c);
            mapFlowerVarietyid.put(fv.Id,fv.Flower_Variety__c);
            
        }
        list<Harvest__c> harvests =  new list<Harvest__c>();
        list<Harvest__c> emptyBucket =  new list<Harvest__c>();
        list<Harvest__c> updateStock =  new list<Harvest__c>();
        list<Inventory__c> inventories =  new list<Inventory__c>();
        
        
        for(sObject hrvst:harvest)
        {
            Harvest__c hv = (Harvest__c)hrvst;
            if(hv.Bucket_ID__c == 'BKT-MFL-06334')
            {
                hv.Stock_In__c = null;
                harvests.add(hv);
                inventory__c invt = new inventory__c();
                invt.Farm__c = 'Maasai';
                invt.Flower_Variety__c = mapFlowerVarietyid.get(hv.Variety__c);
                invt.Product__c = mapProductid.get(hv.Variety__c);
                invt.Type__c = 'Cold Store';
                invt.Warehouse__c = wh.id;
                inventories.add(invt); 
                
            }
            if(hv.Bucket_ID__c == 'BKT-MFL-02538')
            {
                hv.Stock_In__c = null;
                updateStock.add(hv);
            }
        }
        update harvests;
        update updateStock;
        insert inventories;
        
        ApexPages.StandardController sc = new ApexPages.StandardController(stckIns[1]);
        QRCodeTrackerController QRcodeTrack = new QRCodeTrackerController(sc);
        QRcodeTrack.bucketId = '';
        QRcodeTrack.trackQRcodeUsage();
        
        ApexPages.StandardController sc2 = new ApexPages.StandardController(stckIns[2]);
        QRCodeTrackerController QRcodeTrack2 = new QRCodeTrackerController(sc2);
        QRcodeTrack2.bucketId = 'RRs';
        QRcodeTrack2.trackQRcodeUsage();
        
        
        
    }
    static testmethod void testLoadDat2() 
    {
        List<sObject> accs = Test.loadData(Account.sObjectType, 'testAccount');
        List<sObject> conts = Test.loadData(Contact.sObjectType, 'testContacts');
        List<sObject> prod = Test.loadData(Product2.sObjectType, 'testProduct2');
        List<sObject> priceBook = Test.loadData(pricebook2.sObjectType, 'testPricebook');
        Id pricebookIds = Test.getStandardPricebookId();
        List<sObject> freight = Test.loadData(Freight_Agent__c.sObjectType, 'testFreightAgent');
        List<sObject> opp = Test.loadData(opportunity.sObjectType, 'testOpportunities');
        List<sObject> ords = Test.loadData(Order__c.sObjectType, 'testOrders');
        List<sObject> flowerVariety = Test.loadData(Flower_Variety__c.sObjectType, 'testFlowerVariety');
        List<sObject> farmVariety = Test.loadData(Farm_Variety__c.sObjectType, 'testFarmVariety');
        List<sObject> warehouse = Test.loadData(Warehouse__c.sObjectType, 'testWarehouse');
        List<sObject> greenhouse = Test.loadData(Greenhouse__C.sObjectType, 'testGreenhouse');
        List<sObject> inventory = Test.loadData(Inventory__c.sObjectType, 'testInventory');           
        List<sObject> stockin = Test.loadData(Stock_In__c.sObjectType, 'testStockIn');
        List<sObject> harvestDetails = Test.loadData(Harvester_Detail__c.sObjectType, 'testHavesterDetails');
        List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');
        List<sObject> stockManagemnt = Test.loadData(Stock_Management__c.sObjectType, 'testStockManagement');
        List<sObject> stockout = Test.loadData(Stock_out__c.sObjectType, 'testStockout');
        
        Warehouse__c wh = new  Warehouse__c();
        wh.Farm__c = 'Maasai';
        wh.Warehouse_Code__c = 'RCS001MA';
        wh.Name = 'Receiving Cold Store';
        wh.Type__c = 'Cold Store';
        
        insert wh;
        
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        list<Stock_in__c> stocks = new list<Stock_in__c>();
        list<Stock_in__c> stocks1 = new list<Stock_in__c>();
        list<Stock_in__c> stocks2 = new list<Stock_in__c>();
        list<Stock_in__c> stocks3 = new list<Stock_in__c>();
        list<Stock_in__c> stocks4 = new list<Stock_in__c>();
        list<Stock_in__c> stocks6 = new list<Stock_in__c>();
        list<Inventory__c> invents = new list<Inventory__c>();
        list<Flower_Variety__c> flwrVrtys = new list<Flower_Variety__c>();
        for(sObject skObj:stockin)
        {
            Stock_In__c  sckIn = (Stock_In__c)skObj;
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01942')
            {
                sckIn.BUCKET_ID__C = 'BKT-MFL-05964';
                stocks.add(sckIn);
            }
            
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01670')
            {
                sckIn.BUCKET_ID__C = null;
                stocks1.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-05395')
            {
                sckIn.Quantity__c = null;
                stocks2.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01894')
            {
                sckIn.Flower_Variety__c = null;
                stocks3.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01602')
            {
                inventory__c invt = new inventory__c();
                invt.Farm__c = sckin.Farm__c;
                invt.Flower_Variety__c = sckIn.Flower_Variety__c;
                invt.Product__c = sckIn.Product__c;
                invt.Type__c = 'Cold Store';
                invt.Warehouse__c = wh.id;
                invents.add(invt);
                
                
                /*Flower_Variety__c fv = new Flower_Variety__c();
                fv.Name = sckIn.Flower_Name__c;
                fv.Product__c = sckIn.Product__c;
                flwrVrtys.add(fv);*/
                stocks4.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-02655')
            {
                sckIn.BUCKET_ID__C = 'BKT-MFL-02538';
                
                stocks6.add(sckIn);
            }
            
            stckIns.add(sckIn);
            
        }
        update stocks;
        update stocks1;
        insert invents;
        list<Stock_In__c> stckIn5 = new list<Stock_In__c>();
        for(Stock_in__c stck: stocks4)
        {
            stock_in__c newStck = stck.clone(false, false, false, false);
            newStck.Inventory__c = invents[0].Id;
            stckIn5.add(newStck);
        }
        update stocks4;
        //insert flwrVrtys;
        map<Id,id> mapFlowerVarietyid = new map<Id,id>();
        map<Id,id> mapProductid = new map<Id,id>();
        for(sObject objFarmVariety: farmVariety)
        {
            Farm_Variety__c fv = (Farm_Variety__c)objFarmVariety;
            mapProductid.put(fv.id,fv.Product__c);
            mapFlowerVarietyid.put(fv.Id,fv.Flower_Variety__c);
            
        }
        list<Harvest__c> harvests =  new list<Harvest__c>();
        list<Harvest__c> emptyBucket =  new list<Harvest__c>();
        list<Harvest__c> updateStock =  new list<Harvest__c>();
        list<Inventory__c> inventories =  new list<Inventory__c>();
        
        set<Id> stockInId = new set<Id>();
        set<Id> stockInId2 = new set<Id>();
        set<Id> stockInId3 = new set<Id>();
        set<Id> stockInId4 = new set<Id>();
        for(sObject hrvst:harvest)
        {
            Harvest__c hv = (Harvest__c)hrvst;
            system.debug('==========================================>Bucketid '+hv.Stock_In__c +'  '+hv.Bucket_ID__c);
            if(hv.Bucket_ID__c == 'BKT-MFL-06334')
            {
                hv.Stock_In__c = null;
                harvests.add(hv);
                inventory__c invt = new inventory__c();
                invt.Farm__c = 'Maasai';
                invt.Flower_Variety__c = mapFlowerVarietyid.get(hv.Variety__c);
                invt.Product__c = mapProductid.get(hv.Variety__c);
                invt.Type__c = 'Cold Store';
                invt.Warehouse__c = wh.id;
                inventories.add(invt); 
                
            }
            if(hv.Bucket_ID__c == 'BKT-MFL-02538')
            {
                hv.Stock_In__c = null;
                updateStock.add(hv);
            }
            if(hv.Bucket_ID__c == 'BKT-MFL-05981')
            {
                stockInId.add(hv.Stock_In__c);
            }
            if(hv.Bucket_ID__c ==  'BKT-MFL-04721')
            {
                stockInId2.add(hv.Stock_In__c);
            }
            if(hv.Bucket_ID__c ==  'BKT-MFL-05387')
            {
                hv.isHarvested__c = false;
                harvests.add(hv);
                stockInId3.add(hv.Stock_In__c);
            }
            if(hv.Bucket_ID__c ==  'BKT-MFL-09114')
            {
                stockInId4.add(hv.Stock_In__c);
            }
            
            
        }
        update harvests;
        update updateStock;
        insert inventories;
        list<Stock_In__c> updateStockIns = new list<Stock_In__c>();
        for(Stock_In__c sck:[SELECT id,isStocked_In__c FROM Stock_In__c WHERE Id IN:stockInId ])
        {
            sck.isStocked_In__c = true;
            sck.Type__c = 'Rejects';
            sck.Restock__c = true;
            sck.Bucket_ID__c = 'BKT-MFL-05981';
            updateStockIns.add(sck);
        }
        update updateStockIns;
        
        list<Stock_Out__c> updateStockouts = new list<Stock_Out__c>();
  
        list<Stock_In__c> updateStockIns2 = new list<Stock_In__c>();
        for(Stock_In__c sck:[SELECT id,isStocked_In__c,Restock__c,Bucket_ID__c FROM Stock_In__c WHERE Id IN:stockInId2 ])
        {
            sck.isStocked_In__c = true;
            sck.Restock__c = true;
            sck.Bucket_Id__c = 'BKT-MFL-04721';
            updateStockIns2.add(sck);
        }
        
        update updateStockIns2;
       
        set<Id> sckIds = new set<Id>();
        list<Stock_In__c> updateStockIns3 = new list<Stock_In__c>();
        for(Stock_In__c sck:[SELECT id,isStocked_In__c FROM Stock_In__c WHERE Id IN:stockInId3 ])
        {
            sckIds.add(sck.id);
            sck.isStocked_In__c = false;
            sck.Restock__c = true;
            sck.Bucket_Id__c = 'BKT-MFL-05387';
            updateStockIns3.add(sck);
        }
        update updateStockIns3;
        
        list<Stock_Out__c> insertStockouts = new list<Stock_Out__c>();
        for(Stock_Out__c sckout:[SELECT Id, Bucket_ID__c,stock_in__c ,Farm__c, Order__c, Flower_Variety__c,Inventory__c,Order_Product__c,Type__c,Product__c FROM Stock_Out__c WHERE Stock_In__c IN:sckIds ])
        { 
            Stock_Out__c sckoutnw = new Stock_Out__c();
            sckoutnw.Bucket_ID__c = 'BKT-MFL-05387';
            sckoutnw.Farm__c = sckout.Farm__c;
            insertStockouts.add(sckout);
        }
        update insertStockouts;
        list<Stock_In__c> updateStockIns4 = new list<Stock_In__c>();
        for(Stock_In__c sck:[SELECT id,isStocked_In__c,Restock__c,Bucket_ID__c FROM Stock_In__c WHERE Id IN:stockInId4 ])
        {
            sck.isStocked_In__c = true;
            sck.Restock__c = true;
            sck.Bucket_ID__c = 'BKT-MFL-09114';
            updateStockIns4.add(sck);
        }
        
        update updateStockIns4;
        
     
        
        system.debug('====================================>StockIn '+updateStockouts);
        system.debug('====================================>StockIn '+updateStockIns3[0]);
        
        ApexPages.StandardController sc = new ApexPages.StandardController(updateStockIns[0]);
        QRCodeTrackerController QRcodeTrack = new QRCodeTrackerController(sc);
        QRcodeTrack.bucketId = 'BKT-MFL-05981';
        QRcodeTrack.trackQRcodeUsage();
        
        ApexPages.StandardController sc2 = new ApexPages.StandardController(stckIns[1]);
        QRCodeTrackerController QRcodeTrack2 = new QRCodeTrackerController(sc2);
        QRcodeTrack2.bucketId = 'BKT-MFL-06334';
        QRcodeTrack2.trackQRcodeUsage();
        
        ApexPages.StandardController sc3 = new ApexPages.StandardController(updateStockIns2[0]);
        QRCodeTrackerController QRcodeTrack3 = new QRCodeTrackerController(sc3);
        QRcodeTrack3.bucketId = 'BKT-MFL-04721';
        QRcodeTrack3.trackQRcodeUsage();
       
        ApexPages.StandardController sc4 = new ApexPages.StandardController(updateStockIns3[0]);
        QRCodeTrackerController QRcodeTrack4 = new QRCodeTrackerController(sc4);
        QRcodeTrack4.bucketId = 'BKT-MFL-05387';
        QRcodeTrack4.trackQRcodeUsage();
        
        ApexPages.StandardController sc5 = new ApexPages.StandardController(updateStockIns4[0]);
        QRCodeTrackerController QRcodeTrack5 = new QRCodeTrackerController(sc5);
        QRcodeTrack5.bucketId = 'BKT-MFL-09114';
        QRcodeTrack5.trackQRcodeUsage();
        
        
        
        
        
    }
    static testmethod void testLoadDat5() 
    {
        List<sObject> accs = Test.loadData(Account.sObjectType, 'testAccount');
        List<sObject> conts = Test.loadData(Contact.sObjectType, 'testContacts');
        List<sObject> prod = Test.loadData(Product2.sObjectType, 'testProduct2');
        List<sObject> priceBook = Test.loadData(pricebook2.sObjectType, 'testPricebook');
        Id pricebookIds = Test.getStandardPricebookId();
        List<sObject> freight = Test.loadData(Freight_Agent__c.sObjectType, 'testFreightAgent');
        List<sObject> opp = Test.loadData(opportunity.sObjectType, 'testOpportunities');
        List<sObject> ords = Test.loadData(Order__c.sObjectType, 'testOrders');
        List<sObject> flowerVariety = Test.loadData(Flower_Variety__c.sObjectType, 'testFlowerVariety');
        List<sObject> farmVariety = Test.loadData(Farm_Variety__c.sObjectType, 'testFarmVariety');
        List<sObject> warehouse = Test.loadData(Warehouse__c.sObjectType, 'testWarehouse');
        List<sObject> greenhouse = Test.loadData(Greenhouse__C.sObjectType, 'testGreenhouse');
        List<sObject> inventory = Test.loadData(Inventory__c.sObjectType, 'testInventory');           
        List<sObject> stockin = Test.loadData(Stock_In__c.sObjectType, 'testStockIn');
        List<sObject> harvestDetails = Test.loadData(Harvester_Detail__c.sObjectType, 'testHavesterDetails');
        List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');
        List<sObject> stockManagemnt = Test.loadData(Stock_Management__c.sObjectType, 'testStockManagement');
        List<sObject> stockout = Test.loadData(Stock_out__c.sObjectType, 'testStockout');
        
        Warehouse__c wh = new  Warehouse__c();
        wh.Farm__c = 'Maasai';
        wh.Warehouse_Code__c = 'RCS001MA';
        wh.Name = 'Receiving Cold Store';
        wh.Type__c = 'Cold Store';
        
        insert wh;
        
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        list<Stock_in__c> stocks = new list<Stock_in__c>();
        list<Stock_in__c> stocks1 = new list<Stock_in__c>();
        list<Stock_in__c> stocks2 = new list<Stock_in__c>();
        list<Stock_in__c> stocks3 = new list<Stock_in__c>();
        list<Stock_in__c> stocks4 = new list<Stock_in__c>();
        list<Stock_in__c> stocks6 = new list<Stock_in__c>();
        list<Inventory__c> invents = new list<Inventory__c>();
        list<Flower_Variety__c> flwrVrtys = new list<Flower_Variety__c>();
        for(sObject skObj:stockin)
        {
            Stock_In__c  sckIn = (Stock_In__c)skObj;
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01942')
            {
                sckIn.BUCKET_ID__C = 'BKT-MFL-05964';
                stocks.add(sckIn);
            }
            
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01670')
            {
                sckIn.BUCKET_ID__C = null;
                stocks1.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-05395')
            {
                sckIn.Quantity__c = null;
                stocks2.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01894')
            {
                sckIn.Flower_Variety__c = null;
                stocks3.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01602')
            {
                inventory__c invt = new inventory__c();
                invt.Farm__c = sckin.Farm__c;
                invt.Flower_Variety__c = sckIn.Flower_Variety__c;
                invt.Product__c = sckIn.Product__c;
                invt.Type__c = 'Cold Store';
                invt.Warehouse__c = wh.id;
                invents.add(invt);
                
                
                /*Flower_Variety__c fv = new Flower_Variety__c();
                fv.Name = sckIn.Flower_Name__c;
                fv.Product__c = sckIn.Product__c;
                flwrVrtys.add(fv);*/
                stocks4.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-02655')
            {
                sckIn.BUCKET_ID__C = 'BKT-MFL-02538';
                
                stocks6.add(sckIn);
            }
            
            stckIns.add(sckIn);
            
        }
        update stocks;
        update stocks1;
        insert invents;
        list<Stock_In__c> stckIn5 = new list<Stock_In__c>();
        for(Stock_in__c stck: stocks4)
        {
            stock_in__c newStck = stck.clone(false, false, false, false);
            newStck.Inventory__c = invents[0].Id;
            stckIn5.add(newStck);
        }
        update stocks4;
        //insert flwrVrtys;
        map<Id,id> mapFlowerVarietyid = new map<Id,id>();
        map<Id,id> mapProductid = new map<Id,id>();
        for(sObject objFarmVariety: farmVariety)
        {
            Farm_Variety__c fv = (Farm_Variety__c)objFarmVariety;
            mapProductid.put(fv.id,fv.Product__c);
            mapFlowerVarietyid.put(fv.Id,fv.Flower_Variety__c);
            
        }
        list<Harvest__c> harvests =  new list<Harvest__c>();
        list<Harvest__c> emptyBucket =  new list<Harvest__c>();
        list<Harvest__c> updateStock =  new list<Harvest__c>();
        list<Inventory__c> inventories =  new list<Inventory__c>();
        
        set<Id> stockInId = new set<Id>();
        set<Id> stockInId2 = new set<Id>();
        set<Id> stockInId3 = new set<Id>();
        set<Id> stockInId4 = new set<Id>();
        for(sObject hrvst:harvest)
        {
            Harvest__c hv = (Harvest__c)hrvst;
            system.debug('==========================================>Bucketid '+hv.Stock_In__c +'  '+hv.Bucket_ID__c);
            if(hv.Bucket_ID__c == 'BKT-MFL-06334')
            {
                hv.Stock_In__c = null;
                harvests.add(hv);
                inventory__c invt = new inventory__c();
                invt.Farm__c = 'Maasai';
                invt.Flower_Variety__c = mapFlowerVarietyid.get(hv.Variety__c);
                invt.Product__c = mapProductid.get(hv.Variety__c);
                invt.Type__c = 'Cold Store';
                invt.Warehouse__c = wh.id;
                inventories.add(invt); 
                
            }
            if(hv.Bucket_ID__c == 'BKT-MFL-02538')
            {
                hv.Stock_In__c = null;
                updateStock.add(hv);
            }
            if(hv.Bucket_ID__c == 'BKT-MFL-05981')
            {
                stockInId.add(hv.Stock_In__c);
            }
            if(hv.Bucket_ID__c ==  'BKT-MFL-04721')
            {
                stockInId2.add(hv.Stock_In__c);
            }
            if(hv.Bucket_ID__c ==  'BKT-MFL-05387')
            {
                hv.isHarvested__c = false;
                harvests.add(hv);
                stockInId3.add(hv.Stock_In__c);
            }
            if(hv.Bucket_ID__c ==  'BKT-MFL-09114')
            {
                stockInId4.add(hv.Stock_In__c);
            }
            
            
        }
        update harvests;
        update updateStock;
        insert inventories;
        list<Stock_In__c> updateStockIns = new list<Stock_In__c>();
        for(Stock_In__c sck:[SELECT id,isStocked_In__c FROM Stock_In__c WHERE Id IN:stockInId ])
        {
            sck.isStocked_In__c = true;
            sck.Type__c = 'Rejects';
            sck.Restock__c = true;
            sck.Bucket_ID__c = 'BKT-MFL-05981';
            updateStockIns.add(sck);
        }
        update updateStockIns;
        
        list<Stock_Out__c> updateStockouts = new list<Stock_Out__c>();
  
        list<Stock_In__c> updateStockIns2 = new list<Stock_In__c>();
        for(Stock_In__c sck:[SELECT id,isStocked_In__c,Restock__c,Bucket_ID__c FROM Stock_In__c WHERE Id IN:stockInId2 ])
        {
            sck.isStocked_In__c = true;
            sck.Restock__c = true;
            sck.Type__c = 'Rejects';
            sck.Bucket_Id__c = 'BKT-MFL-04721';
            updateStockIns2.add(sck);
        }
        
        update updateStockIns2;
       
        set<Id> sckIds = new set<Id>();
        list<Stock_In__c> updateStockIns3 = new list<Stock_In__c>();
        for(Stock_In__c sck:[SELECT id,isStocked_In__c FROM Stock_In__c WHERE Id IN:stockInId3 ])
        {
            sckIds.add(sck.id);
            sck.isStocked_In__c = false;
            sck.Restock__c = true;
            sck.Type__c = 'Rejects';
            sck.Bucket_Id__c = 'BKT-MFL-05387';
            updateStockIns3.add(sck);
        }
        update updateStockIns3;
        
        list<Stock_Out__c> insertStockouts = new list<Stock_Out__c>();
        for(Stock_Out__c sckout:[SELECT Id, Bucket_ID__c,stock_in__c ,Farm__c, Order__c, Flower_Variety__c,Inventory__c,Order_Product__c,Type__c,Product__c FROM Stock_Out__c WHERE Stock_In__c IN:sckIds ])
        { 
            Stock_Out__c sckoutnw = new Stock_Out__c();
            sckoutnw.Bucket_ID__c = 'BKT-MFL-05387';
            sckoutnw.Farm__c = sckout.Farm__c;
            insertStockouts.add(sckout);
        }
        update insertStockouts;
        list<Stock_In__c> updateStockIns4 = new list<Stock_In__c>();
        for(Stock_In__c sck:[SELECT id,isStocked_In__c,Restock__c,Bucket_ID__c FROM Stock_In__c WHERE Id IN:stockInId4 ])
        {
            sck.isStocked_In__c = true;
            sck.Restock__c = true;
            sck.Type__c = 'Rejects';
            sck.Bucket_ID__c = 'BKT-MFL-09114';
            updateStockIns4.add(sck);
        }
        
        update updateStockIns4;
        
     
        
        system.debug('====================================>StockIn '+updateStockouts);
        system.debug('====================================>StockIn '+updateStockIns3[0]);
        
        ApexPages.StandardController sc = new ApexPages.StandardController(updateStockIns[0]);
        QRCodeTrackerController QRcodeTrack = new QRCodeTrackerController(sc);
        QRcodeTrack.bucketId = 'BKT-MFL-05981';
        QRcodeTrack.trackQRcodeUsage();
        
        ApexPages.StandardController sc2 = new ApexPages.StandardController(stckIns[1]);
        QRCodeTrackerController QRcodeTrack2 = new QRCodeTrackerController(sc2);
        QRcodeTrack2.bucketId = 'BKT-MFL-06334';
        QRcodeTrack2.trackQRcodeUsage();
        
        ApexPages.StandardController sc3 = new ApexPages.StandardController(updateStockIns2[0]);
        QRCodeTrackerController QRcodeTrack3 = new QRCodeTrackerController(sc3);
        QRcodeTrack3.bucketId = 'BKT-MFL-04721';
        QRcodeTrack3.trackQRcodeUsage();
       
        ApexPages.StandardController sc4 = new ApexPages.StandardController(updateStockIns3[0]);
        QRCodeTrackerController QRcodeTrack4 = new QRCodeTrackerController(sc4);
        QRcodeTrack4.bucketId = 'BKT-MFL-05387';
        QRcodeTrack4.trackQRcodeUsage();
        
        ApexPages.StandardController sc5 = new ApexPages.StandardController(updateStockIns4[0]);
        QRCodeTrackerController QRcodeTrack5 = new QRCodeTrackerController(sc5);
        QRcodeTrack5.bucketId = 'BKT-MFL-09114';
        QRcodeTrack5.trackQRcodeUsage();
        
        
        
        
        
    }
    static testmethod void testLoadDat3() 
    {
        List<sObject> accs = Test.loadData(Account.sObjectType, 'testAccount');
        List<sObject> conts = Test.loadData(Contact.sObjectType, 'testContacts');
        List<sObject> prod = Test.loadData(Product2.sObjectType, 'testProduct2');
        List<sObject> priceBook = Test.loadData(pricebook2.sObjectType, 'testPricebook');
        Id pricebookIds = Test.getStandardPricebookId();
        List<sObject> freight = Test.loadData(Freight_Agent__c.sObjectType, 'testFreightAgent');
        List<sObject> opp = Test.loadData(opportunity.sObjectType, 'testOpportunities');
        List<sObject> ords = Test.loadData(Order__c.sObjectType, 'testOrders');
        List<sObject> flowerVariety = Test.loadData(Flower_Variety__c.sObjectType, 'testFlowerVariety');
        List<sObject> farmVariety = Test.loadData(Farm_Variety__c.sObjectType, 'testFarmVariety');
        List<sObject> warehouse = Test.loadData(Warehouse__c.sObjectType, 'testWarehouse');
        List<sObject> greenhouse = Test.loadData(Greenhouse__C.sObjectType, 'testGreenhouse');
        List<sObject> inventory = Test.loadData(Inventory__c.sObjectType, 'testInventory');           
        List<sObject> stockin = Test.loadData(Stock_In__c.sObjectType, 'testStockIn');
        List<sObject> harvestDetails = Test.loadData(Harvester_Detail__c.sObjectType, 'testHavesterDetails');
        List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');
        List<sObject> stockManagemnt = Test.loadData(Stock_Management__c.sObjectType, 'testStockManagement');
        List<sObject> stockout = Test.loadData(Stock_out__c.sObjectType, 'testStockout');
        
        Warehouse__c wh = new  Warehouse__c();
        wh.Farm__c = 'Maasai';
        wh.Warehouse_Code__c = 'RCS001MA';
        wh.Name = 'Receiving Cold Store';
        wh.Type__c = 'Cold Store';
        
        insert wh;
        
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        list<Stock_in__c> stocks = new list<Stock_in__c>();
        list<Stock_in__c> stocks1 = new list<Stock_in__c>();
        list<Stock_in__c> stocks2 = new list<Stock_in__c>();
        list<Stock_in__c> stocks3 = new list<Stock_in__c>();
        list<Stock_in__c> stocks4 = new list<Stock_in__c>();
        list<Stock_in__c> stocks6 = new list<Stock_in__c>();
        list<Inventory__c> invents = new list<Inventory__c>();
        list<Flower_Variety__c> flwrVrtys = new list<Flower_Variety__c>();
        for(sObject skObj:stockin)
        {
            Stock_In__c  sckIn = (Stock_In__c)skObj;
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01942')
            {
                sckIn.BUCKET_ID__C = 'BKT-MFL-05964';
                stocks.add(sckIn);
            }
            
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01670')
            {
                sckIn.BUCKET_ID__C = null;
                stocks1.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-05395')
            {
                sckIn.Quantity__c = null;
                stocks2.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01894')
            {
                sckIn.Flower_Variety__c = null;
                stocks3.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01602')
            {
                inventory__c invt = new inventory__c();
                invt.Farm__c = sckin.Farm__c;
                invt.Flower_Variety__c = sckIn.Flower_Variety__c;
                invt.Product__c = sckIn.Product__c;
                invt.Type__c = 'Cold Store';
                invt.Warehouse__c = wh.id;
                invents.add(invt);
                
                
                /*Flower_Variety__c fv = new Flower_Variety__c();
                fv.Name = sckIn.Flower_Name__c;
                fv.Product__c = sckIn.Product__c;
                flwrVrtys.add(fv);*/
                stocks4.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-02655')
            {
                sckIn.BUCKET_ID__C = 'BKT-MFL-02538';
                
                stocks6.add(sckIn);
            }
            
            stckIns.add(sckIn);
            
        }
        update stocks;
        update stocks1;
        insert invents;
        list<Stock_In__c> stckIn5 = new list<Stock_In__c>();
        for(Stock_in__c stck: stocks4)
        {
            stock_in__c newStck = stck.clone(false, false, false, false);
            newStck.Inventory__c = invents[0].Id;
            stckIn5.add(newStck);
        }
        update stocks4;
        //insert flwrVrtys;
        map<Id,id> mapFlowerVarietyid = new map<Id,id>();
        map<Id,id> mapProductid = new map<Id,id>();
        for(sObject objFarmVariety: farmVariety)
        {
            Farm_Variety__c fv = (Farm_Variety__c)objFarmVariety;
            mapProductid.put(fv.id,fv.Product__c);
            mapFlowerVarietyid.put(fv.Id,fv.Flower_Variety__c);
            
        }
        list<Harvest__c> harvests =  new list<Harvest__c>();
        list<Harvest__c> emptyBucket =  new list<Harvest__c>();
        list<Harvest__c> updateStock =  new list<Harvest__c>();
        list<Inventory__c> inventories =  new list<Inventory__c>();
        
        set<Id> stockInId = new set<Id>();
        set<Id> stockInId2 = new set<Id>();
        set<Id> stockInId3 = new set<Id>();
        set<Id> stockInId4 = new set<Id>();
        for(sObject hrvst:harvest)
        {
            Harvest__c hv = (Harvest__c)hrvst;
            system.debug('==========================================>Bucketid '+hv.Stock_In__c +'  '+hv.Bucket_ID__c);
            if(hv.Bucket_ID__c == 'BKT-MFL-06334')
            {
                hv.Stock_In__c = null;
                harvests.add(hv);
                inventory__c invt = new inventory__c();
                invt.Farm__c = 'Maasai';
                invt.Flower_Variety__c = mapFlowerVarietyid.get(hv.Variety__c);
                invt.Product__c = mapProductid.get(hv.Variety__c);
                invt.Type__c = 'Cold Store';
                invt.Warehouse__c = wh.id;
                inventories.add(invt); 
                
            }
            if(hv.Bucket_ID__c == 'BKT-MFL-02538')
            {
                hv.Stock_In__c = null;
                updateStock.add(hv);
            }
            if(hv.Bucket_ID__c == 'BKT-MFL-05981')
            {
                stockInId.add(hv.Stock_In__c);
            }
            if(hv.Bucket_ID__c ==  'BKT-MFL-04721')
            {
                stockInId2.add(hv.Stock_In__c);
            }
            if(hv.Bucket_ID__c ==  'BKT-MFL-05387')
            {
                hv.isHarvested__c = false;
                harvests.add(hv);
                stockInId3.add(hv.Stock_In__c);
            }
            if(hv.Bucket_ID__c ==  'BKT-MFL-09114')
            {
                stockInId4.add(hv.Stock_In__c);
            }
            
            
        }
        update harvests;
        update updateStock;
        insert inventories;
        list<Stock_In__c> updateStockIns = new list<Stock_In__c>();
        for(Stock_In__c sck:[SELECT id,isStocked_In__c FROM Stock_In__c WHERE Id IN:stockInId ])
        {
            sck.isStocked_In__c = false;
            sck.Type__c = 'Rejects';
            sck.Restock__c = true;
            sck.Bucket_ID__c = 'BKT-MFL-05981';
            updateStockIns.add(sck);
        }
        update updateStockIns;
        
        list<Stock_Out__c> updateStockouts = new list<Stock_Out__c>();
  
        list<Stock_In__c> updateStockIns2 = new list<Stock_In__c>();
        for(Stock_In__c sck:[SELECT id,isStocked_In__c,Restock__c,Bucket_ID__c FROM Stock_In__c WHERE Id IN:stockInId2 ])
        {
            sck.isStocked_In__c = false;
            sck.Restock__c = true;
            sck.Bucket_Id__c = 'BKT-MFL-04721';
            updateStockIns2.add(sck);
        }
        
        update updateStockIns2;
       
        set<Id> sckIds = new set<Id>();
        list<Stock_In__c> updateStockIns3 = new list<Stock_In__c>();
        for(Stock_In__c sck:[SELECT id,isStocked_In__c FROM Stock_In__c WHERE Id IN:stockInId3 ])
        {
            sckIds.add(sck.id);
            sck.isStocked_In__c = false;
            
            sck.Restock__c = true;
            sck.Bucket_Id__c = 'BKT-MFL-05387';
            updateStockIns3.add(sck);
        }
        update updateStockIns3;
        
        list<Stock_Out__c> insertStockouts = new list<Stock_Out__c>();
        for(Stock_Out__c sckout:[SELECT Id, Bucket_ID__c,Quantity__c,stock_in__c ,Farm__c, Order__c, Flower_Variety__c,Inventory__c,Order_Product__c,Type__c,Product__c FROM Stock_Out__c WHERE Stock_In__c IN:sckIds ])
        { 
            Stock_Out__c sckoutnw = new Stock_Out__c();
            sckoutnw.Bucket_ID__c = 'BKT-MFL-05387';
            sckoutnw.Farm__c = sckout.Farm__c;
            sckoutnw.Quantity__c = sckout.Quantity__c;
            insertStockouts.add(sckout);
        }
        update insertStockouts;
        list<Stock_In__c> updateStockIns4 = new list<Stock_In__c>();
        for(Stock_In__c sck:[SELECT id,isStocked_In__c,Restock__c,Bucket_ID__c FROM Stock_In__c WHERE Id IN:stockInId4 ])
        {
            sck.isStocked_In__c = true;
            sck.Restock__c = true;
            sck.Bucket_ID__c = 'BKT-MFL-09114';
            updateStockIns4.add(sck);
        }
        
        update updateStockIns4;
        
     
        
        system.debug('====================================>StockIn '+updateStockouts);
        system.debug('====================================>StockIn '+updateStockIns3[0]);
        
        ApexPages.StandardController sc = new ApexPages.StandardController(updateStockIns[0]);
        QRCodeTrackerController QRcodeTrack = new QRCodeTrackerController(sc);
        QRcodeTrack.bucketId = 'BKT-MFL-05981';
        QRcodeTrack.trackQRcodeUsage();
        
        ApexPages.StandardController sc2 = new ApexPages.StandardController(stckIns[1]);
        QRCodeTrackerController QRcodeTrack2 = new QRCodeTrackerController(sc2);
        QRcodeTrack2.bucketId = 'BKT-MFL-06334';
        QRcodeTrack2.trackQRcodeUsage();
        
        ApexPages.StandardController sc3 = new ApexPages.StandardController(updateStockIns2[0]);
        QRCodeTrackerController QRcodeTrack3 = new QRCodeTrackerController(sc3);
        QRcodeTrack3.bucketId = 'BKT-MFL-04721';
        QRcodeTrack3.trackQRcodeUsage();
       
        ApexPages.StandardController sc4 = new ApexPages.StandardController(updateStockIns3[0]);
        QRCodeTrackerController QRcodeTrack4 = new QRCodeTrackerController(sc4);
        QRcodeTrack4.bucketId = 'BKT-MFL-05387';
        QRcodeTrack4.trackQRcodeUsage();
        
        ApexPages.StandardController sc5 = new ApexPages.StandardController(updateStockIns4[0]);
        QRCodeTrackerController QRcodeTrack5 = new QRCodeTrackerController(sc5);
        QRcodeTrack5.bucketId = 'BKT-MFL-09114';
        QRcodeTrack5.trackQRcodeUsage();
        
        
        
        
        
    }


    static testmethod void testLoadData4() 
    {
        List<sObject> accs = Test.loadData(Account.sObjectType, 'testAccount');
        List<sObject> conts = Test.loadData(Contact.sObjectType, 'testContacts');
        List<sObject> prod = Test.loadData(Product2.sObjectType, 'testProduct2');
        List<sObject> priceBook = Test.loadData(pricebook2.sObjectType, 'testPricebook');
        Id pricebookIds = Test.getStandardPricebookId();
        List<sObject> freight = Test.loadData(Freight_Agent__c.sObjectType, 'testFreightAgent');
        List<sObject> opp = Test.loadData(opportunity.sObjectType, 'testOpportunities');
        List<sObject> ords = Test.loadData(Order__c.sObjectType, 'testOrders');
        List<sObject> flowerVariety = Test.loadData(Flower_Variety__c.sObjectType, 'testFlowerVariety');
        List<sObject> farmVariety = Test.loadData(Farm_Variety__c.sObjectType, 'testFarmVariety');
        List<sObject> warehouse = Test.loadData(Warehouse__c.sObjectType, 'testWarehouse');
        List<sObject> greenhouse = Test.loadData(Greenhouse__C.sObjectType, 'testGreenhouse');
        List<sObject> inventory = Test.loadData(Inventory__c.sObjectType, 'testInventory');           
        List<sObject> stockin = Test.loadData(Stock_In__c.sObjectType, 'testStockIn');
        List<sObject> harvestDetails = Test.loadData(Harvester_Detail__c.sObjectType, 'testHavesterDetails');
        List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');
        List<sObject> stockManagemnt = Test.loadData(Stock_Management__c.sObjectType, 'testStockManagement');
        List<sObject> stockout = Test.loadData(Stock_out__c.sObjectType, 'testStockout');
        
        Warehouse__c wh = new  Warehouse__c();
        wh.Farm__c = 'Maasai';
        wh.Warehouse_Code__c = 'RCS001MA';
        wh.Name = 'Receiving Cold Store';
        wh.Type__c = 'Cold Store';
        
        insert wh;
        
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        list<Stock_in__c> stocks = new list<Stock_in__c>();
        list<Stock_in__c> stocks1 = new list<Stock_in__c>();
        list<Stock_in__c> stocks2 = new list<Stock_in__c>();
        list<Stock_in__c> stocks3 = new list<Stock_in__c>();
        list<Stock_in__c> stocks4 = new list<Stock_in__c>();
        list<Stock_in__c> stocks6 = new list<Stock_in__c>();
        list<Inventory__c> invents = new list<Inventory__c>();
        list<Flower_Variety__c> flwrVrtys = new list<Flower_Variety__c>();
        for(sObject skObj:stockin)
        {
            Stock_In__c  sckIn = (Stock_In__c)skObj;
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01942')
            {
                sckIn.BUCKET_ID__C = 'BKT-MFL-05964';
                stocks.add(sckIn);
            }
            
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01670')
            {
                sckIn.BUCKET_ID__C = null;
                stocks1.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-05395')
            {
                sckIn.Quantity__c = null;
                stocks2.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01894')
            {
                sckIn.Flower_Variety__c = null;
                stocks3.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01602')
            {
                inventory__c invt = new inventory__c();
                invt.Farm__c = sckin.Farm__c;
                invt.Flower_Variety__c = sckIn.Flower_Variety__c;
                invt.Product__c = sckIn.Product__c;
                invt.Type__c = 'Cold Store';
                invt.Warehouse__c = wh.id;
                invents.add(invt);
                
                
    
                stocks4.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-02655')
            {
                sckIn.BUCKET_ID__C = 'BKT-MFL-02538';
                
                stocks6.add(sckIn);
            }
            
            stckIns.add(sckIn);
            
        }
        update stocks;
        update stocks1;
        insert invents;
        list<Stock_In__c> stckIn5 = new list<Stock_In__c>();
        for(Stock_in__c stck: stocks4)
        {
            stock_in__c newStck = stck.clone(false, false, false, false);
            newStck.Inventory__c = invents[0].Id;
            newStck.Type__c = 'Rejects';
            stckIn5.add(newStck);
        }
        update stocks4;
        //insert flwrVrtys;
        map<Id,id> mapFlowerVarietyid = new map<Id,id>();
        map<Id,id> mapProductid = new map<Id,id>();
        for(sObject objFarmVariety: farmVariety)
        {
            Farm_Variety__c fv = (Farm_Variety__c)objFarmVariety;
            mapProductid.put(fv.id,fv.Product__c);
            mapFlowerVarietyid.put(fv.Id,fv.Flower_Variety__c);
            
        }
        list<Harvest__c> harvests =  new list<Harvest__c>();
        list<Harvest__c> emptyBucket =  new list<Harvest__c>();
        list<Harvest__c> updateStock =  new list<Harvest__c>();
        list<Inventory__c> inventories =  new list<Inventory__c>();
        
        
        for(sObject hrvst:harvest)
        {
            Harvest__c hv = (Harvest__c)hrvst;
            if(hv.Bucket_ID__c == 'BKT-MFL-06334')
            {
                hv.Stock_In__c = null;
                harvests.add(hv);
                inventory__c invt = new inventory__c();
                invt.Farm__c = 'Maasai';
                invt.Flower_Variety__c = mapFlowerVarietyid.get(hv.Variety__c);
                invt.Product__c = mapProductid.get(hv.Variety__c);
                invt.Type__c = 'Cold Store';
                invt.Warehouse__c = wh.id;
                inventories.add(invt); 
                
            }
            if(hv.Bucket_ID__c == 'BKT-MFL-02538')
            {
                hv.Stock_In__c = null;
                updateStock.add(hv);
            }
        }
        update harvests;
        update updateStock;
        insert inventories;
        
        ApexPages.StandardController sc = new ApexPages.StandardController(stckIns[1]);
        QRCodeTrackerController QRcodeTrack = new QRCodeTrackerController(sc);
        QRcodeTrack.bucketId = '';
        QRcodeTrack.trackQRcodeUsage();
        
        ApexPages.StandardController sc2 = new ApexPages.StandardController(stckIns[2]);
        QRCodeTrackerController QRcodeTrack2 = new QRCodeTrackerController(sc2);
        QRcodeTrack2.bucketId = 'RRs';
        QRcodeTrack2.trackQRcodeUsage();
        
        
        
    }
}