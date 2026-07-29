@isTest
public class ColdRoomCheckInController_UnitTest {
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



        //update emptyBucket;
        //update updateBucket;


        /*ApexPages.StandardController sc1 = new ApexPages.StandardController(stckIns[1]);
        ColdRoomCheckInController crchin1 = new ColdRoomCheckInController(sc1);
        //PageReference pageRef1 = Page.ColdRoomCheckIn_Scan_HW;
        //Test.setCurrentPage(pageRef1);
        crchin1.bucketId = 'BKT-MFL-00885';
        crchin1.newScan();
        crchin1.saveStockIn();
        crchin1.captureStockIn();
        crchin1.newStockIn();
        crchin1.QRCodeTracker_HW();
        crchin1.scanAnother();
        crchin1.stockinSummary();*/


        ApexPages.StandardController sc = new ApexPages.StandardController(stckIns[1]);
        ColdRoomCheckInController crchin = new ColdRoomCheckInController(sc);
        PageReference pageRef = Page.ColdRoomCheckIn_Scan_HW;
        Test.setCurrentPage(pageRef);
        crchin.bucketId = 'BKT-MFL-05964';
        crchin.newScan();
        crchin.saveStockIn();
        crchin.captureStockIn();

        ApexPages.StandardController sc2 = new ApexPages.StandardController(stckIns[0]);
        ColdRoomCheckInController crchin2 = new ColdRoomCheckInController(sc2);
        PageReference pageRef2 = Page.ColdRoomCheckIn_Scan_HW;
        Test.setCurrentPage(pageRef2);
        crchin2.bucketId = 'BKT-MFL-06334';
        crchin2.newScan();
        crchin2.saveStockIn();
        crchin2.captureStockIn();
        crchin2.newStockIn();
        crchin2.QRCodeTracker_HW();
        crchin2.scanAnother();
        crchin2.stockinSummary();


        ApexPages.StandardController sc3 = new ApexPages.StandardController(stckIns[2]);
        ColdRoomCheckInController crchin3 = new ColdRoomCheckInController(sc3);
        PageReference pageRef3 = Page.ColdRoomCheckIn_Scan_HW;
        Test.setCurrentPage(pageRef3);
        crchin3.bucketId = '';
        crchin3.newScan();
        crchin3.saveStockIn();
        crchin3.captureStockIn();


        ApexPages.StandardController sc4 = new ApexPages.StandardController(stocks[0]);
        ColdRoomCheckInController crchin4 = new ColdRoomCheckInController(sc4);
        crchin4.saveNewStock();

        ApexPages.StandardController sc5 = new ApexPages.StandardController(stocks1[0]);
        ColdRoomCheckInController crchin5 = new ColdRoomCheckInController(sc5);
        crchin5.saveNewStock();

        ApexPages.StandardController sc6 = new ApexPages.StandardController(stocks2[0]);
        ColdRoomCheckInController crchin6 = new ColdRoomCheckInController(sc6);
        crchin6.saveNewStock();

        ApexPages.StandardController sc7 = new ApexPages.StandardController(stocks3[0]);
        ColdRoomCheckInController crchin7 = new ColdRoomCheckInController(sc7);
        crchin7.saveNewStock();

        ApexPages.StandardController sc8 = new ApexPages.StandardController(stckIn5[0]);
        ColdRoomCheckInController crchin8 = new ColdRoomCheckInController(sc8);
        crchin8.saveNewStock();

        ApexPages.StandardController sc9 = new ApexPages.StandardController(stocks6[0]);
        ColdRoomCheckInController crchin9 = new ColdRoomCheckInController(sc9);
        crchin9.saveNewStock();
        crchin9.savePregradinganotherScan_HW();
        crchin9.fetchgypsophylaVarieties();


        system.debug('=======================================================>'+stckIn5[0].Quantity__c);


        ColdStoreRejects.fetchStockReject('BKT-MFL-06334',String.valueOf(system.today()),String.valueOf(system.today()));
        ColdStoreRejects.fetchStockReject('',String.valueOf(system.today()),String.valueOf(system.today()));
        ColdStoreRejects.rejectRecords(stocks);



    }
    static testmethod void testLoadDataPreGrade()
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
        wh.Name = 'Pre-Order Grading';
        wh.Type__c = 'Pre-Order Grading';

        insert wh;

        Warehouse__c wh2 = new  Warehouse__c();
        wh2.Farm__c = 'Maasai';
        wh2.Warehouse_Code__c = 'RCS001MA';
        wh2.Name = 'Receiving Cold Store';
        wh2.Type__c = 'Cold Store';

        insert wh2;
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        list<Stock_in__c> stocks = new list<Stock_in__c>();
        list<Stock_in__c> stocks1 = new list<Stock_in__c>();
        list<Stock_in__c> stocks2 = new list<Stock_in__c>();
        list<Stock_in__c> stocks3 = new list<Stock_in__c>();
        list<Stock_in__c> stocks4 = new list<Stock_in__c>();
        list<Stock_in__c> stocks6 = new list<Stock_in__c>();
        list<Inventory__c> invents = new list<Inventory__c>();
        list<Inventory__c> inventies = new list<Inventory__c>();
        list<Flower_Variety__c> flwrVrtys = new list<Flower_Variety__c>();
        map<Id,Flower_Variety__c> mapFlowerVariety = new map<Id,Flower_Variety__c>();
        for(sObject flwObj:flowerVariety)
        {
            Flower_Variety__c  flwr = (Flower_Variety__c)flwObj;
            flwr.Name = 'Gypsophyla Xcellence 70';
            mapFlowerVariety.put(flwr.Id,flwr);
            flwrVrtys.add(flwr);
        }
        update flwrVrtys;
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
                invt.Type__c = 'Pre-Order Grading';
                invt.Warehouse__c = wh.id;
                invents.add(invt);

                Inventory__c invntry = new Inventory__c();
                invntry.Farm__c = sckin.Farm__c;
                invntry.Flower_Variety__c = sckin.Flower_Variety__c;
                invntry.Product__c = sckin.Product__c;
                invntry.Type__c = 'Cold Store';
                invntry.Warehouse__c = wh2.Id;
                inventies.add(invntry);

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
        insert inventies;
        list<Stock_In__c> stckIn5 = new list<Stock_In__c>();
        for(Stock_in__c stck: stocks4)
        {
            stck.Farm__c = 'Maasai';
            stock_in__c newStck = stck.clone(false, false, false, false);
            newStck.Inventory__c = invents[0].Id;
            newStck.Farm__c = 'Maasai';
            stckIn5.add(newStck);
        }
        update stocks4;
        insert stckIn5;
        system.debug('=======================================>');
        //insert flwrVrtys;
        map<Id,id> mapFlowerVarietyid = new map<Id,id>();
        map<Id,id> mapProductid = new map<Id,id>();
        map<Id,id> mapFarmVarietyId = new map<Id,id>();
        list<Farm_Variety__c> farmVarieties = new list<Farm_Variety__c>();
        for(sObject objFarmVariety: farmVariety)
        {
            Farm_Variety__c fv = (Farm_Variety__c)objFarmVariety;
            fv.Name = 'Gypsophyla Xcellence 70';
            if(mapFlowerVariety.containsKey(fv.Flower_Variety__c))
            {
                fv.Flower_Variety__c = mapFlowerVariety.get(fv.Flower_Variety__c).Id;
            }

            mapProductid.put(fv.id,fv.Product__c);
            mapFlowerVarietyid.put(fv.Id,fv.Flower_Variety__c);
            mapFarmVarietyId.put(fv.Id,fv.Id);
            farmVarieties.add(fv);

        }
        update farmVarieties;
        list<Harvest__c> harvests =  new list<Harvest__c>();
        list<Harvest__c> emptyBucket =  new list<Harvest__c>();
        list<Harvest__c> updateStock =  new list<Harvest__c>();
        list<Harvest__c> updateStocks =  new list<Harvest__c>();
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

            hv.Variety__c = mapFarmVarietyId.get(hv.Variety__c);
            updateStocks.add(hv);



        }
        update harvests;
        update updateStock;
        update updateStocks;
        insert inventories;




        ApexPages.StandardController scPre = new ApexPages.StandardController(stckIns[1]);
        ColdRoomCheckInController crPrechin = new ColdRoomCheckInController(scPre);
        PageReference pagePreRef = Page.ColdRoomCheckIn_Scan_HW;
        Test.setCurrentPage(pagePreRef);
        crPrechin.bucketId = 'BKT-MFL-01602';
        crPrechin.pregradingTowarmroomStockIn();
        crPrechin.captureStockIn();
        crPrechin.flowerVariety = '';
        crPrechin.grader = '';

        ApexPages.StandardController scPre2 = new ApexPages.StandardController(stckIns[1]);
        ColdRoomCheckInController crPrechin2 = new ColdRoomCheckInController(scPre2);
        PageReference pagePreRef2 = Page.ColdRoomCheckIn_Scan_HW;
        Test.setCurrentPage(pagePreRef2);
        crPrechin2.bucketId = 'BKT-MFL-01602';
        crPrechin2.pregradingTocoldroomStockIn();
        crPrechin2.capturePreGradingRoomStockIn();
        crPrechin2.pregradingStockin();
        crPrechin2.captureStockIn();
        crPrechin2.coldroomStockIn();
        list<Stock_out__c> stockouts = new list<Stock_out__c>();
        for(Stock_in__c stck:stckIn5)
        {
            Stock_out__c stckOut = new Stock_Out__c();
            stckOut.Bucket_Id__c = stck.Bucket_Id__c;
            stckOut.Flower_Variety__c = stck.Flower_Variety__c;
            stckOut.Product__c = stck.Product__c;
            stckOut.Quantity__c = stck.Quantity__c;
            stckOut.Inventory__c = stck.Inventory__c;
            stckOut.Quantity__c = 10;
            stckOut.Stock_In__c = stck.Id;
            stockouts.add(stckOut);
        }
        //insert stockouts;
        crPrechin2.pregradingStockout.Bucket_Id__c = 'BKT-MFL-01602';
        crPrechin2.pregradingStockout.Flower_Variety__c = stockouts[0].Flower_Variety__c;
        crPrechin2.savePregradinganotherScan_HW();

    }

    static testmethod void testLoadDataPreGrad()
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
        list<Flower_Variety__c> flwrVrtys = new list<Flower_Variety__c>();
        for(sObject flwObj:flowerVariety)
        {
            Flower_Variety__c  flwr = (Flower_Variety__c)flwObj;
            flwr.Name = 'Gypsophyla Xcellence 70';
        }
        update flwrVrtys;

        list<Farm_Variety__c> farmVarieties = new list<Farm_Variety__c>();
        for(sObject objFarmVariety: farmVariety)
        {
            Farm_Variety__c fv = (Farm_Variety__c)objFarmVariety;
            fv.Name = 'Gypsophyla Xcellence 70';
            farmVarieties.add(fv);
        }
        update farmVarieties;
        list<Harvest__c> harvests = new list<Harvest__c>();
        for(sObject hrvst:harvest)
        {
            Harvest__c hv = (Harvest__c)hrvst;
            hv.Stock_In__c = null;
            harvests.add(hv);
            system.debug('================>'+hv.Bucket_ID__c);
        }
        update harvests;
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject skObj:stockin)
        {
            Stock_In__c  sckIn = (Stock_In__c)skObj;

            stckIns.add(sckIn);

        }

        ApexPages.StandardController scPre = new ApexPages.StandardController(stckIns[1]);
        ColdRoomCheckInController crPrechin = new ColdRoomCheckInController(scPre);
        PageReference pagePreRef = Page.ColdRoomCheckIn_Scan_HW;
        Test.setCurrentPage(pagePreRef);
        crPrechin.bucketId = 'BKT-MFL-06334';
        crPrechin.captureStockIn();

    }

}