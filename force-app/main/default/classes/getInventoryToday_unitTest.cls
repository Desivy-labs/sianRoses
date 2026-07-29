@isTest
public class getInventoryToday_unitTest {
    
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
        list<Flower_Variety__c> k = new list<Flower_Variety__c>();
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
        
       String filter = '[{"variety":"Magic Avalanche","greenhouse":"GHMF0101"},{"variety":"Lady Bombastic","greenhouse":"GHMF4001"},{"variety":"Cheyenne","greenhouse":"GHMF0307"}]';
        
        getInventoryToday getInv = new getInventoryToday();
        Reject_Analysis__c ra = createRejects();
        getInventoryToday.getVariety();
        getInventoryToday.getSpecificDateRecords(string.valueOf(system.today()).removeEnd(' 00:00:00'),ra.Flower_Variety__c);
        getInventoryToday.saveReject(createRejects());
        getInventoryToday.fetchFlowerVariety('Magic Avalanche 40', string.valueOf(System.today()).removeEnd(' 00:00:00'));
        GradingReject.getSObjectDetails();
        GradingReject.getLookupId(filter);
        GradingReject.createGradingRejects(JSON.serialize(new list<Reject_Analysis__c>{createRejects()}));
        system.debug('=======================================================>'+stckIn5[0].Quantity__c);
        
        
        
       
        
    }
    static testMethod Reject_Analysis__c createRejects()
    {
        Inventory__c  inv = createInv();
        Greenhouse__c gh  = createGH() ;
        
        Reject_Analysis__c ra = New Reject_Analysis__c();
        ra.Farm__c = 'Maasai';
        ra.Warehouse__c = inv.Warehouse__c;
        ra.Inventory__c = inv.Id;
        ra.Flower_Variety__c = inv.Flower_Variety__c;
        ra.Market_Rejects__c = 100.00;
        ra.Opens__c = 20.00;
        ra.Greenhouse__c = gh.Id;
       
        //insert ra;
        
        return ra;
        
    }
    static testMethod Inventory__c createInv()
    {
        Flower_Variety__c flower = createFlower();
        Warehouse__c wh = createWH();
        
        Inventory__c inv = New Inventory__c();
        inv.Type__c = 'Rejects';
        inv.Farm__c = 'Maasai';
        inv.Product__c = flower.Product__c;
        inv.Flower_Variety__c = flower.Id;
        inv.Warehouse__c = wh.Id;
        
        
        insert inv;
        return inv;
    }

    static testMethod Flower_Variety__c createFlower()
    {
        Product2 prod = createProd();
        
        Flower_Variety__c fv = new Flower_Variety__c();
        fv.Name = 'Magic Avalanche 40';
        fv.Flower_Code__c = 'RO1020040';
        fv.Is_Active__c = true;
        fv.Farms__c = 'Maasai';
        fv.Family__c = 'ROSES';
        fv.General__c = false;
        fv.Product__c = prod.Id;
        
        insert fv;
        
        return fv;
        
    }

    static testMethod Product2 createProd()
    {
        Product2 prod = New Product2();
        prod.Name = 'Magic Avalanche 40';
        prod.Family = 'ROSES';
        prod.IsActive = true;
        prod.ProductCode = 'RO1020040';
        prod.Farms__c = 'Maasai';
        prod.RecordTypeId = Schema.sObjectType.Product2.getRecordTypeInfosByName().get('Variety').getRecordTypeId();
        
        insert prod;
        
        return prod;
    }
    static testMethod Warehouse__c createWH()
    {
        Warehouse__c wh = New Warehouse__c();
        wh.Name = 'Maasai Reject';
        wh.Farm__c = 'Maasai';
        wh.Farm_Code__c = 'RJ001MA';
        wh.Type__c = 'Rejects';
        
        insert wh;
        
        return wh;
    }
     static testMethod Greenhouse__c createGH() 
    {
        Greenhouse__c gh = New Greenhouse__c();
        gh.Name = '0101';
        gh.SAP_ID__c = 'GHMF0101';
        gh.Farm__c = 'Maasai';
        //gh.Farm_Code__c = 'GHMF0101';
        gh.Warehouse_Code__c = 'GHMF0101';
        gh.Variety_Name__c = 'Magic Avalanche';
        gh.Active__c = true;
        insert gh;
        
        return gh;
    }
    
}