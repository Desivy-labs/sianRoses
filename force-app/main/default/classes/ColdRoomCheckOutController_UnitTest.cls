@isTest
public class ColdRoomCheckOutController_UnitTest {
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
        list<Stock_Out__c> stckouts =  new list<Stock_Out__c>();
        
        Warehouse__c wh = new  Warehouse__c();
        wh.Farm__c = 'Maasai';
        wh.Warehouse_Code__c = 'RCS001MA';
        wh.Name = 'Receiving Cold Store';
        wh.Type__c = 'Cold Store';
        //wh.Type__c  ='Warm Room';
        insert wh;
        
        Warehouse__c wh2 = new  Warehouse__c();
        wh2.Farm__c = 'Maasai';
        wh2.Warehouse_Code__c = 'PHS001MA';
        wh2.Name = 'Pack House';
        wh2.Type__c = 'Pack House';
        // wh2.Type__c  ='Warm Room';
        insert wh2;
        
        Warehouse__c wh3 = new  Warehouse__c();
        wh3.Farm__c = 'Maasai';
        wh3.Warehouse_Code__c = 'RJ001MA';
        wh3.Name = 'Rejects';
        wh3.Type__c = 'Rejects';
        // wh3.Type__c  ='Warm Room';
        insert wh3;
        
        list<Inventory__c> invents = new list<Inventory__c>();
        list<Inventory__c> inventRecords = new list<Inventory__c>();
        list<Stock_in__c> stocks4 = new list<Stock_in__c>();
        for(sObject invt:inventory)
        {
            Inventory__c inv = (inventory__c)invt;
            inv.Farm__c = 'Maasai';
            inventRecords.add(inv);
            system.debug('===========================================>'+inv.Farm__c);
        }
        update inventRecords;
        for(sObject skObj:stockin)
        {
            Stock_In__c  sckIn = (Stock_In__c)skObj;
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
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-00348')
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
        }
        insert invents;
        
        list<Stock_In__c> stckIn5 = new list<Stock_In__c>();
        for(Stock_in__c stck: stocks4)
        {
            stock_in__c newStck = stck.clone(false, false, false, false);
            newStck.Inventory__c = invents[1].Id;
            newStck.Quantity__c = 1000;
            stckIn5.add(newStck);
        }
        Insert stckIn5;
        list<Stock_Out__c> insertStockOut = new list<Stock_Out__c>();
        list<Inventory__c> packhouseInvent = new  list<Inventory__c>();
        list<Inventory__c> rejectInvent = new  list<Inventory__c>();
        list<Stock_In__c> stockInPackHouse = new  list<Stock_In__c>();
        list<Stock_In__c> stockInRejects = new  list<Stock_In__c>();
        for(Stock_in__c stckIn:stckIn5)
        {
            Stock_Out__c stckOut = new Stock_Out__c();
            stckOut.Bucket_ID__c = stckIn.Bucket_Id__c;
            stckOut.Farm__c = stckIn.Farm__c;
            stckOut.Flower_Variety__c = stckIn.Flower_Variety__c;
            stckOut.Greenhouse__c = stckIn.Greenhouse__c;
            stckOut.Inventory__c = stckIn.Inventory__c;
            stckOut.Product__c = stckIn.Product__c;
            stckOut.Quantity__c = 100;
            stckOut.Stock_In__c =  stckIn.id;
            insertStockOut.add(stckOut);
            if(stckIn.Bucket_ID__c == 'BKT-MFL-00348')
            {
                inventory__c invt = new inventory__c();
                invt.Farm__c = stckOut.Farm__c;
                invt.Flower_Variety__c = stckOut.Flower_Variety__c;
                invt.Product__c = stckOut.Product__c;
                invt.Type__c = 'Pack House';
                invt.Warehouse__c = wh2.id;
                packhouseInvent.add(invt);
                
                stockInPackHouse.add(stckIn);
                
            }
            if(stckIn.BUCKET_ID__C == 'BKT-MFL-01602')
            {
                inventory__c invt2 = new inventory__c();
                invt2.Farm__c = stckOut.Farm__c;
                invt2.Flower_Variety__c = stckOut.Flower_Variety__c;
                invt2.Product__c = stckOut.Product__c;
                invt2.Type__c = 'Rejects';
                invt2.Warehouse__c = wh3.id;
                rejectInvent.add(invt2);
                stockInRejects.add(stckIn);
            }
            
        }
        insert insertStockOut;
        insert packhouseInvent;
        insert rejectInvent;
        list<Stock_In__c> insertpackhouseStockIn =  new list<Stock_In__c>();
        list<Stock_In__c> insertrejectStockin = new list<Stock_In__c>();
        for(Stock_In__c sckIn:stockInPackHouse)
        {
            Stock_In__C newStck = sckIn.clone(false, false, false, false);
            newStck.Inventory__c = packhouseInvent[0].Id;
            insertpackhouseStockIn.add(newStck);
            
            
        }
        for(Stock_In__c sckIn:stockInRejects)
        {
            Stock_In__C newStck2 = sckIn.clone(false, false, false, false);
            newStck2.Inventory__c = rejectInvent[0].Id;
            insertrejectStockin.add(newStck2);
        }
        
        insert insertpackhouseStockIn;
        insert insertrejectStockin;
        list<Stock_Out__c> packOutStockout = new list<Stock_Out__c>();
        for(Stock_In__c stckin:insertpackhouseStockIn)
        {
            Stock_Out__c stckOut = new Stock_Out__c();
            stckOut.Bucket_ID__c = stckin.Bucket_Id__c;
            stckOut.Farm__c = stckin.Farm__c;
            stckOut.Flower_Variety__c = stckin.Flower_Variety__c;
            stckOut.Greenhouse__c = stckin.Greenhouse__c;
            stckOut.Inventory__c = stckin.Inventory__c;
            stckOut.Product__c = stckin.Product__c;
            stckOut.Quantity__c = 100;
            stckOut.Stock_In__c =  stckin.id;
            packOutStockout.add(stckOut);
        }
        insert packOutStockout;
        list<Stock_Out__c> rejectOutStockoutx = new list<Stock_Out__c>();
        
        for(Stock_In__c stckin:insertrejectStockin)
        {
            Stock_Out__c stckOut = new Stock_Out__c();
            stckOut.Bucket_ID__c = stckin.Bucket_Id__c;
            stckOut.Farm__c = stckin.Farm__c;
            stckOut.Flower_Variety__c = stckin.Flower_Variety__c;
            stckOut.Greenhouse__c = stckin.Greenhouse__c;
            stckOut.Inventory__c = stckin.Inventory__c;
            stckOut.Product__c = stckin.Product__c;
            stckOut.Quantity__c = 100;
            stckOut.Stock_In__c =  stckin.id;
            stckOut.isStocked_Out__c = false;
            rejectOutStockoutx.add(stckOut);
        }
        //insert rejectOutStockout;
        
        for(sObject skObj:stockout)
        {
            Stock_Out__c  sckIn = (Stock_Out__c)skObj;
            stckouts.add(sckIn);
        }
        Flower_Variety__c fvFlowerFood = flowerFood();
        Flower_Variety__c fvsleeve = sleeve();
        Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];
        Inventory__c Forcastinv = (Inventory__c)inventory[7];
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today();
                stckIns.add(stck);
            }
        }
        update stckIns;
        Opportunity oppRecord = (Opportunity)opp[0];  
        oppRecord.Pricebook2Id = pricebookIds;
        update oppRecord;
        Order__c ordRecor2 =  (Order__c)ords[1];
        Order__c ordRecord =  (Order__c)ords[0];
        map<Id,Id> mapOppOrder = new map<Id,Id>();
        map<Id,Date> mapOppOrderDate = new map<Id,Date>();
        map<id,Id> mapAccount =  new map<id,Id>();
        list<Number_Of_Boxes__c> nobs = new list<Number_Of_Boxes__c>();
        for(sObject ord:ords)
        {
            Order__c ordrRec = (Order__c)ord;
            //ordrRec.Delivery_Date__c = system.today();
            Number_Of_Boxes__c nob = new Number_Of_Boxes__c();
            nob.Boxes__c = 10;
            nob.Opportunity__c = ordrRec.Opportunity__c;
            nob.Order__c = ordrRec.Id;
            nobs.add(nob);
            mapOppOrder.put(ordrRec.Opportunity__c,ordrRec.Id );
            mapOppOrderDate.put(ordrRec.Opportunity__c,ordrRec.Delivery_Date__c);
            mapAccount.put(ordrRec.Opportunity__c,ordrRec.Account__c);
        }
        insert nobs;
        map<Id,Id> mapNumberOfBoxes = new map<Id,Id>(); 
        for(Number_Of_Boxes__c nob:nobs)
        {
            mapNumberOfBoxes.put(nob.Order__c, nob.Id);
        }
        Order__c ord = [SELECT Id,ownerid, owner.Email,Account__c,Delivery_Date__c FROM Order__c where Id =:mapOppOrder.get(oppRecord.Id) ];
        ord.ownerId = usr.Id;
        update ord;
        Id RecordTypeIdProd = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Variety').getRecordTypeId();
        Id RecordTypeIdConsumable = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Consumables').getRecordTypeId();
        list<Product2> updateProducts =  new list<Product2>();
        list<PriceBookEntry> updatePriceBookEntrys =  new list<PriceBookEntry>();
        list<Farm_Variety__c> updateFarmVariety = new list<Farm_Variety__c>();
        for(sObject farmv:farmVariety)
        {
            Farm_Variety__c fv = (Farm_Variety__c)farmv;
            fv.Consumable_Stock__c = 1000;
            updateFarmVariety.add(fv);
        }
        update updateFarmVariety;
        map<Id,String> mapProductName = new map<Id,String>();
        for(sObject prd:prod)
        {
            Product2 product=(Product2)prd;
            mapProductName.put(product.id,product.Name);
            product.RecordTypeId = RecordTypeIdProd;
            updateProducts.add(product);
            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds; 
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            updatePriceBookEntrys.add(prcbkenty);
        }
        map<Id,Id> mapFlowervarietyId = new map<Id,Id>();
        map<Id,Flower_Variety__c> mapFlowervarietyRecord = new map<Id,Flower_Variety__c>();
        for(sObject fvObj:flowerVariety)
        {
            Flower_Variety__c fv = (Flower_Variety__c)fvObj;
            mapFlowervarietyId.put(fv.Product__c, fv.Id); 
            mapFlowervarietyRecord.put(fv.Product__c, fv);
        }
        update updateProducts;
        insert updatePriceBookEntrys; 
        
        list<OpportunityLineItem> insertOpplnItm = new list<OpportunityLineItem>();
        for(PriceBookEntry pbe:updatePriceBookEntrys )
        {
            if(oppRecord.Pricebook2Id == pbe.Pricebook2Id)
            {
                OpportunityLineItem oppLnItm =  new OpportunityLineItem();
                oppLnItm.OpportunityId = oppRecord.Id;
                oppLnItm.Bunching__c = 10;
                oppLnItm.Length__c = 40;
                oppLnItm.PricebookEntryId =pbe.Id;
                oppLnItm.Product2Id = pbe.Product2Id;
                oppLnItm.Quantity = 3000;
                oppLnItm.UnitPrice = 0.23;
                oppLnItm.Pack_rates__c = 300;
                insertOpplnItm.add(oppLnItm);
            }
            
        }
        
        insert insertOpplnItm;
        list<original_order__c> InsertOrigOrd = new list<original_order__c>();
        list<Order_Product__c> InsertOrderProd = new list<Order_Product__c>();
        list<Order_Product__c> InsertOrderProd2 = new list<Order_Product__c>();
        list<Order_Product__c> InsertOrderProd3 = new list<Order_Product__c>();
        for(OpportunityLineItem oppln:insertOpplnItm)
        {
            
            original_order__c orgOrd = new original_order__c();
            orgOrd.Opportunity__c = oppln.OpportunityId;
            orgOrd.Length__c = oppln.Length__c;
            orgOrd.Product__c = oppln.Product2Id;
            orgOrd.Productid__c = oppln.Product2Id;
            orgOrd.OpportunityId__c = oppln.OpportunityId;
            orgOrd.Opportunity_Product_Id__c = oppln.Id;
            orgOrd.Pack_rates__c = oppln.Pack_rates__c;
            orgOrd.Bunching__c = oppln.Bunching__c;
            orgOrd.Boxes__c = 3;
            orgOrd.Name = mapProductName.get(oppln.Product2Id);
            orgOrd.Quantity__c = 3000;
            orgOrd.Farm__c = 'Maasai';
            orgOrd.Flower_Food__c = fvFlowerFood.Id;
            orgOrd.Sleeve_Type__c = fvsleeve.Id;
            orgOrd.Box_Type__c = fvboxes.Id;
            InsertOrigOrd.add(orgOrd); 
            
            Order_Product__c OrdProd = new Order_Product__c();
            OrdProd.Opportunity__c = oppln.OpportunityId;
            OrdProd.Opportunity_Product_Id__c = oppln.Id;
            OrdProd.Order__c = mapOppOrder.get(oppln.OpportunityId);
            OrdProd.Bunching__c = oppln.Bunching__c;
            OrdProd.Boxes__c = 3;
            OrdProd.Farm__c = 'Maasai';
            OrdProd.Name = mapProductName.get(oppln.Product2Id);
            OrdProd.Product__c = oppln.Product2Id;
            OrdProd.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
            OrdProd.Productid__c =  oppln.Product2Id;
            OrdProd.Length__c = oppln.Length__c;
            ordProd.Pack_rates__c = oppln.Pack_rates__c;
            ordProd.Quantity__c = 3000;
            ordProd.Farm_Quantity__c = 3000;
            ordProd.Status__c = 'Confirmed';
            ordProd.Forecast_Inventory__c = Forcastinv.Id;
            ordProd.Flower_Food__c = fvFlowerFood.Id;
            ordProd.Sleeve_Type__c = fvsleeve.Id;
            ordProd.Box_Type__c = fvboxes.Id;
            ordProd.isRainbow__c = true;
            ordprod.Allocated_Quantity__c = 1000;
            ordProd.Scanned_Allocated_Quantity__c = 100;
            ordProd.Variety_To_Cutback__c = mapFlowervarietyId.get(oppln.Product2Id)+'FVNM#'+mapFlowervarietyRecord.get(oppln.Product2Id).Name+'##10';
            ordProd.Number_Of_Boxes__c = mapNumberOfBoxes.get(mapOppOrder.get(oppln.OpportunityId));
            InsertOrderProd.add(ordProd);
            
            
            Order_Product__c OrdProd2 = new Order_Product__c();
            OrdProd2.Opportunity__c = oppln.OpportunityId;
            OrdProd2.Opportunity_Product_Id__c = oppln.Id;
            OrdProd2.Order__c = mapOppOrder.get(oppln.OpportunityId);
            OrdProd2.Bunching__c = oppln.Bunching__c;
            OrdProd2.Boxes__c = 3;
            OrdProd2.Farm__c = 'Equator';
            OrdProd2.Name = mapProductName.get(oppln.Product2Id);
            OrdProd2.Product__c = oppln.Product2Id;
            OrdProd2.Productid__c =  oppln.Product2Id;
            OrdProd2.Length__c = oppln.Length__c;
            OrdProd2.Pack_rates__c = oppln.Pack_rates__c;
            OrdProd2.Quantity__c = 3000;
            OrdProd2.Farm_Quantity__c = 3000;
            OrdProd2.Status__c = 'Partial';
            OrdProd2.Forecast_Inventory__c = Forcastinv.Id;
            OrdProd2.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
            OrdProd2.Flower_Food__c = fvFlowerFood.Id;
            OrdProd2.Sleeve_Type__c = fvsleeve.Id;
            OrdProd2.Box_Type__c = fvboxes.Id;
            OrdProd2.isMixed__c = true;
            ordprod2.Allocated_Quantity__c = 1000;
            ordProd2.Scanned_Allocated_Quantity__c = 100;
            ordProd2.Number_Of_Boxes__c = mapNumberOfBoxes.get(mapOppOrder.get(oppln.OpportunityId));
            InsertOrderProd2.add(OrdProd2); 
            
            Order_Product__c OrdProd3 = new Order_Product__c();
            OrdProd3.Opportunity__c = oppln.OpportunityId;
            OrdProd3.Opportunity_Product_Id__c = oppln.Id;
            OrdProd3.Order__c = mapOppOrder.get(oppln.OpportunityId);
            OrdProd3.Bunching__c = oppln.Bunching__c;
            OrdProd3.Boxes__c = 3;
            OrdProd3.Farm__c = 'Agriflora';
            OrdProd3.Name = mapProductName.get(oppln.Product2Id);
            OrdProd3.Product__c = oppln.Product2Id;
            OrdProd3.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
            OrdProd3.Productid__c =  oppln.Product2Id;
            OrdProd3.Length__c = oppln.Length__c;
            OrdProd3.Pack_rates__c = oppln.Pack_rates__c;
            OrdProd3.Quantity__c = 3000;
            OrdProd3.Farm_Quantity__c = 3000;
            OrdProd3.Status__c = 'Awaiting Confirmation';
            OrdProd3.Forecast_Inventory__c = Forcastinv.Id;
            OrdProd3.Flower_Food__c = fvFlowerFood.Id;
            OrdProd3.Sleeve_Type__c = fvsleeve.Id;
            OrdProd3.Box_Type__c = fvboxes.Id;
            ordprod3.Allocated_Quantity__c = 1000;
            //ordProd3.Scanned_Allocated_Quantity__c = 100;
            InsertOrderProd3.add(OrdProd3);
        }
        
        insert InsertOrigOrd;
        insert InsertOrderProd;
        insert InsertOrderProd2;
        insert InsertOrderProd3;
        
        
        for(Order_Product__c ordPrd:InsertOrderProd)
        {
            system.debug('Order product ====================================================>'+ordPrd.Allocated_Quantity__c);
            system.debug('Order product ====================================================>'+ordPrd);
        }
        system.debug('Order product ====================================================>'+rejectOutStockoutx[0].Inventory__c);
        
        ApexPages.StandardController sc = new ApexPages.StandardController(stckouts[1]);
        ColdRoomCheckOutController crchout = new ColdRoomCheckOutController(sc);
        PageReference pageRef = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef);
        
        crchout.selectedDate = mapOppOrderDate.get(oppRecord.Id);
        crchout.selectedAccountId = mapAccount.get(oppRecord.Id);
        crchout.selectOrderProducts();
        
        crchout.selectAccount();
        crchout.selectActivity();
        crchout.selectOrder();
        crchout.packHouseScan();
        crchout.captureScan_PackHouse_express();
        crchout.scanToPackHouse();
        crchout.saveStockOutToPackHouse();
        crchout.newScan_HW();
        crchout.captureScan_Rejects_express();
        crchout.captureScan_Rejects_normal();
        crchout.saveStockOut_Rejects();
        crchout.newScan();
        crchout.captureScan();
        crchout.saveStockOut();
        crchout.selectBucket();
        
        ApexPages.StandardController sc1 = new ApexPages.StandardController(stckouts[1]);
        ColdRoomCheckOutController crchout1 = new ColdRoomCheckOutController(sc1);
        PageReference pageRef1 = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef1);
        crchout1.selectedWarehouse = 'Rejects_NORMAL';
        crchout1.selectActivity(); 
        
        ApexPages.StandardController sc2 = new ApexPages.StandardController(stckouts[1]);
        ColdRoomCheckOutController crchout2 = new ColdRoomCheckOutController(sc2);
        PageReference pageRef2 = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef2);
        crchout2.selectedWarehouse = 'Rejects_EXPRESS';
        crchout2.selectActivity(); 
        
        
        ApexPages.StandardController sc3 = new ApexPages.StandardController(stckouts[1]);
        ColdRoomCheckOutController crchout3 = new ColdRoomCheckOutController(sc2);
        PageReference pageRef3 = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef3);
        crchout3.orderProduct = new Order_Product__c();
        crchout3.selectedOrderProduct = InsertOrderProd[0].Id;
        crchout3.packHouseScan(); 
        crchout3.scanToPackHouse();
        
        ApexPages.StandardController sc4 = new ApexPages.StandardController(stckouts[1]);
        ColdRoomCheckOutController crchout4 = new ColdRoomCheckOutController(sc4);
        PageReference pageRef4 = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef4);
        crchout4.selectedWarehouse = 'PackHouse_EXPRESS';
        crchout4.orderProduct = new Order_Product__c();
        crchout4.selectedOrderProduct = InsertOrderProd[0].Id;
        crchout4.packHouseScan();   
        
        ApexPages.StandardController sc5 = new ApexPages.StandardController(insertStockOut[0]);
        ColdRoomCheckOutController crchout5 = new ColdRoomCheckOutController(sc5);
        PageReference pageRef5 = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef5);
        crchout5.orderProduct = new Order_Product__c();
        crchout5.selectedOrderProduct = InsertOrderProd[0].Id;
        crchout5.bucketId = 'BKT-MFL-01602';
        crchout5.packHouseScan(); 
        crchout5.scanToPackHouse();
        crchout5.captureScan_Rejects();
        
        ApexPages.StandardController sc6 = new ApexPages.StandardController(insertStockOut[1]);
        ColdRoomCheckOutController crchout6 = new ColdRoomCheckOutController(sc6);
        PageReference pageRef6 = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef6);
        crchout6.orderProduct = new Order_Product__c();
        crchout6.selectedOrderProduct = InsertOrderProd[0].Id;
        crchout6.bucketId = 'BKT-MFL-00348';
        crchout6.packHouseScan(); 
        crchout6.scanToPackHouse();
        crchout6.saveStockOutToPackHouse() ;
        //crchout6.captureScan_Rejects(); 
        //crchout6.saveStockOut_Rejects();
        
        
        ApexPages.StandardController sc7 = new ApexPages.StandardController(packOutStockout[0]);
        ColdRoomCheckOutController crchout7 = new ColdRoomCheckOutController(sc7);
        PageReference pageRef7 = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef7);
        crchout7.orderProduct = new Order_Product__c();
        crchout7.selectedOrderProduct = InsertOrderProd[0].Id;
        crchout7.bucketId = 'BKT-MFL-00348';
        crchout7.packHouseScan(); 
        crchout7.scanToPackHouse();
        crchout7.saveStockOutToPackHouse() ;
        //crchout7.captureScan_Rejects();
        //crchout7.saveStockOut_Rejects();
        
        
        ApexPages.StandardController sc8 = new ApexPages.StandardController(rejectOutStockoutx[0]);
        ColdRoomCheckOutController crchout8 = new ColdRoomCheckOutController(sc8);
        PageReference pageRef8 = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef8);
        crchout8.orderProduct = new Order_Product__c();
        crchout8.selectedOrderProduct = InsertOrderProd[0].Id;
        crchout8.bucketId = 'BKT-MFL-01602';
        //crchout8.packHouseScan(); 
        //crchout8.scanToPackHouse();
        //crchout8.saveStockOutToPackHouse() ;
        crchout8.captureScan_Rejects();
        crchout8.saveStockOut_Rejects();
        
        //ColdStoreRejects.fetchStockReject('BKT-MFL-06334',String.valueOf(system.today()),String.valueOf(system.today()));
        //ColdStoreRejects.fetchStockReject('',String.valueOf(system.today()),String.valueOf(system.today()));
        //ColdStoreRejects.rejectRecords(insertrejectStockin);
        system.debug('==============================>'+harvest);        
        
        
    }
    
    static testmethod void testLoadDataWarmRoom() 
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
        list<Stock_Out__c> stckouts =  new list<Stock_Out__c>();
        
        Warehouse__c wh = new  Warehouse__c();
        wh.Farm__c = 'Maasai';
        wh.Warehouse_Code__c = 'RCS001MA';
        wh.Name = 'Receiving Cold Store';
        wh.Type__c = 'Cold Store';
        wh.Type__c  ='Warm Room';
        insert wh;
        
        Warehouse__c wh2 = new  Warehouse__c();
        wh2.Farm__c = 'Maasai';
        wh2.Warehouse_Code__c = 'PHS001MA';
        wh2.Name = 'Pack House';
        wh2.Type__c = 'Pack House';
        wh2.Type__c  ='Warm Room';
        insert wh2;
        
        Warehouse__c wh3 = new  Warehouse__c();
        wh3.Farm__c = 'Maasai';
        wh3.Warehouse_Code__c = 'RJ001MA';
        wh3.Name = 'Rejects';
        wh3.Type__c = 'Rejects';
        wh3.Type__c  ='Warm Room';
        insert wh3;
        
        list<Inventory__c> invents = new list<Inventory__c>();
        list<Inventory__c> inventRecords = new list<Inventory__c>();
        list<Stock_in__c> stocks4 = new list<Stock_in__c>();
        for(sObject invt:inventory)
        {
            Inventory__c inv = (inventory__c)invt;
            inv.Farm__c = 'Maasai';
            inventRecords.add(inv);
            system.debug('===========================================>'+inv.Farm__c);
        }
        update inventRecords;
        for(sObject skObj:stockin)
        {
            Stock_In__c  sckIn = (Stock_In__c)skObj;
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01602')
            {
                inventory__c invt = new inventory__c();
                invt.Farm__c = sckin.Farm__c;
                invt.Flower_Variety__c = sckIn.Flower_Variety__c;
                invt.Product__c = sckIn.Product__c;
                invt.Type__c = 'Warm Room';
                invt.Warehouse__c = wh.id;
                invents.add(invt);
                stocks4.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-00348')
            {
                inventory__c invt = new inventory__c();
                invt.Farm__c = sckin.Farm__c;
                invt.Flower_Variety__c = sckIn.Flower_Variety__c;
                invt.Product__c = sckIn.Product__c;
                invt.Type__c = 'Warm Room';
                invt.Warehouse__c = wh.id;
                invents.add(invt);
                stocks4.add(sckIn);
            }
        }
        insert invents;
        
        list<Stock_In__c> stckIn5 = new list<Stock_In__c>();
        for(Stock_in__c stck: stocks4)
        {
            stock_in__c newStck = stck.clone(false, false, false, false);
            newStck.Inventory__c = invents[1].Id;
            newStck.Quantity__c = 1000;
            stckIn5.add(newStck);
        }
        Insert stckIn5;
        list<Stock_Out__c> insertStockOut = new list<Stock_Out__c>();
        list<Inventory__c> packhouseInvent = new  list<Inventory__c>();
        list<Inventory__c> rejectInvent = new  list<Inventory__c>();
        list<Stock_In__c> stockInPackHouse = new  list<Stock_In__c>();
        list<Stock_In__c> stockInRejects = new  list<Stock_In__c>();
        for(Stock_in__c stckIn:stckIn5)
        {
            Stock_Out__c stckOut = new Stock_Out__c();
            stckOut.Bucket_ID__c = stckIn.Bucket_Id__c;
            stckOut.Farm__c = stckIn.Farm__c;
            stckOut.Flower_Variety__c = stckIn.Flower_Variety__c;
            stckOut.Greenhouse__c = stckIn.Greenhouse__c;
            stckOut.Inventory__c = stckIn.Inventory__c;
            stckOut.Product__c = stckIn.Product__c;
            stckOut.Quantity__c = 100;
            stckOut.Stock_In__c =  stckIn.id;
            insertStockOut.add(stckOut);
            if(stckIn.Bucket_ID__c == 'BKT-MFL-00348')
            {
                inventory__c invt = new inventory__c();
                invt.Farm__c = stckOut.Farm__c;
                invt.Flower_Variety__c = stckOut.Flower_Variety__c;
                invt.Product__c = stckOut.Product__c;
                invt.Type__c = 'Pack House';
                invt.Warehouse__c = wh2.id;
                packhouseInvent.add(invt);
                
                stockInPackHouse.add(stckIn);
                
            }
            if(stckIn.BUCKET_ID__C == 'BKT-MFL-01602')
            {
                inventory__c invt2 = new inventory__c();
                invt2.Farm__c = stckOut.Farm__c;
                invt2.Flower_Variety__c = stckOut.Flower_Variety__c;
                invt2.Product__c = stckOut.Product__c;
                invt2.Type__c = 'Rejects';
                invt2.Warehouse__c = wh3.id;
                rejectInvent.add(invt2);
                stockInRejects.add(stckIn);
            }
            
        }
        insert insertStockOut;
        insert packhouseInvent;
        insert rejectInvent;
        list<Stock_In__c> insertpackhouseStockIn =  new list<Stock_In__c>();
        list<Stock_In__c> insertrejectStockin = new list<Stock_In__c>();
        for(Stock_In__c sckIn:stockInPackHouse)
        {
            Stock_In__C newStck = sckIn.clone(false, false, false, false);
            newStck.Inventory__c = packhouseInvent[0].Id;
            insertpackhouseStockIn.add(newStck);
            
            
        }
        for(Stock_In__c sckIn:stockInRejects)
        {
            Stock_In__C newStck2 = sckIn.clone(false, false, false, false);
            newStck2.Inventory__c = rejectInvent[0].Id;
            insertrejectStockin.add(newStck2);
        }
        
        insert insertpackhouseStockIn;
        insert insertrejectStockin;
        list<Stock_Out__c> packOutStockout = new list<Stock_Out__c>();
        for(Stock_In__c stckin:insertpackhouseStockIn)
        {
            Stock_Out__c stckOut = new Stock_Out__c();
            stckOut.Bucket_ID__c = stckin.Bucket_Id__c;
            stckOut.Farm__c = stckin.Farm__c;
            stckOut.Flower_Variety__c = stckin.Flower_Variety__c;
            stckOut.Greenhouse__c = stckin.Greenhouse__c;
            stckOut.Inventory__c = stckin.Inventory__c;
            stckOut.Product__c = stckin.Product__c;
            stckOut.Quantity__c = 100;
            stckOut.Stock_In__c =  stckin.id;
            packOutStockout.add(stckOut);
        }
        insert packOutStockout;
        list<Stock_Out__c> rejectOutStockoutx = new list<Stock_Out__c>();
        
        for(Stock_In__c stckin:insertrejectStockin)
        {
            Stock_Out__c stckOut = new Stock_Out__c();
            stckOut.Bucket_ID__c = stckin.Bucket_Id__c;
            stckOut.Farm__c = stckin.Farm__c;
            stckOut.Flower_Variety__c = stckin.Flower_Variety__c;
            stckOut.Greenhouse__c = stckin.Greenhouse__c;
            stckOut.Inventory__c = stckin.Inventory__c;
            stckOut.Product__c = stckin.Product__c;
            stckOut.Quantity__c = 100;
            stckOut.Stock_In__c =  stckin.id;
            stckOut.isStocked_Out__c = false;
            rejectOutStockoutx.add(stckOut);
        }
        //insert rejectOutStockout;
        
        for(sObject skObj:stockout)
        {
            Stock_Out__c  sckIn = (Stock_Out__c)skObj;
            stckouts.add(sckIn);
        }
        Flower_Variety__c fvFlowerFood = flowerFood();
        Flower_Variety__c fvsleeve = sleeve();
        Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];
        Inventory__c Forcastinv = (Inventory__c)inventory[7];
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today();
                stckIns.add(stck);
            }
        }
        update stckIns;
        Opportunity oppRecord = (Opportunity)opp[0];  
        oppRecord.Pricebook2Id = pricebookIds;
        update oppRecord;
        Order__c ordRecor2 =  (Order__c)ords[1];
        Order__c ordRecord =  (Order__c)ords[0];
        map<Id,Id> mapOppOrder = new map<Id,Id>();
        map<Id,Date> mapOppOrderDate = new map<Id,Date>();
        map<id,Id> mapAccount =  new map<id,Id>();
        list<Number_Of_Boxes__c> nobs = new list<Number_Of_Boxes__c>();
        for(sObject ord:ords)
        {
            Order__c ordrRec = (Order__c)ord;
            //ordrRec.Delivery_Date__c = system.today();
            Number_Of_Boxes__c nob = new Number_Of_Boxes__c();
            nob.Boxes__c = 10;
            nob.Opportunity__c = ordrRec.Opportunity__c;
            nob.Order__c = ordrRec.Id;
            nobs.add(nob);
            mapOppOrder.put(ordrRec.Opportunity__c,ordrRec.Id );
            mapOppOrderDate.put(ordrRec.Opportunity__c,ordrRec.Delivery_Date__c);
            mapAccount.put(ordrRec.Opportunity__c,ordrRec.Account__c);
        }
        insert nobs;
        map<Id,Id> mapNumberOfBoxes = new map<Id,Id>(); 
        for(Number_Of_Boxes__c nob:nobs)
        {
            mapNumberOfBoxes.put(nob.Order__c, nob.Id);
        }
        Order__c ord = [SELECT Id,ownerid, owner.Email,Account__c,Delivery_Date__c FROM Order__c where Id =:mapOppOrder.get(oppRecord.Id) ];
        ord.ownerId = usr.Id;
        update ord;
        Id RecordTypeIdProd = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Variety').getRecordTypeId();
        Id RecordTypeIdConsumable = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Consumables').getRecordTypeId();
        list<Product2> updateProducts =  new list<Product2>();
        list<PriceBookEntry> updatePriceBookEntrys =  new list<PriceBookEntry>();
        list<Farm_Variety__c> updateFarmVariety = new list<Farm_Variety__c>();
        for(sObject farmv:farmVariety)
        {
            Farm_Variety__c fv = (Farm_Variety__c)farmv;
            fv.Consumable_Stock__c = 1000;
            updateFarmVariety.add(fv);
        }
        update updateFarmVariety;
        map<Id,String> mapProductName = new map<Id,String>();
        for(sObject prd:prod)
        {
            Product2 product=(Product2)prd;
            mapProductName.put(product.id,product.Name);
            product.RecordTypeId = RecordTypeIdProd;
            updateProducts.add(product);
            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds; 
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            updatePriceBookEntrys.add(prcbkenty);
        }
        map<Id,Id> mapFlowervarietyId = new map<Id,Id>();
        map<Id,Flower_Variety__c> mapFlowervarietyRecord = new map<Id,Flower_Variety__c>();
        for(sObject fvObj:flowerVariety)
        {
            Flower_Variety__c fv = (Flower_Variety__c)fvObj;
            mapFlowervarietyId.put(fv.Product__c, fv.Id); 
            mapFlowervarietyRecord.put(fv.Product__c, fv);
        }
        update updateProducts;
        insert updatePriceBookEntrys; 
        
        list<OpportunityLineItem> insertOpplnItm = new list<OpportunityLineItem>();
        for(PriceBookEntry pbe:updatePriceBookEntrys )
        {
            if(oppRecord.Pricebook2Id == pbe.Pricebook2Id)
            {
                OpportunityLineItem oppLnItm =  new OpportunityLineItem();
                oppLnItm.OpportunityId = oppRecord.Id;
                oppLnItm.Bunching__c = 10;
                oppLnItm.Length__c = 40;
                oppLnItm.PricebookEntryId =pbe.Id;
                oppLnItm.Product2Id = pbe.Product2Id;
                oppLnItm.Quantity = 3000;
                oppLnItm.UnitPrice = 0.23;
                oppLnItm.Pack_rates__c = 300;
                insertOpplnItm.add(oppLnItm);
            }
            
        }
        
        insert insertOpplnItm;
        list<original_order__c> InsertOrigOrd = new list<original_order__c>();
        list<Order_Product__c> InsertOrderProd = new list<Order_Product__c>();
        list<Order_Product__c> InsertOrderProd2 = new list<Order_Product__c>();
        list<Order_Product__c> InsertOrderProd3 = new list<Order_Product__c>();
        for(OpportunityLineItem oppln:insertOpplnItm)
        {
            
            original_order__c orgOrd = new original_order__c();
            orgOrd.Opportunity__c = oppln.OpportunityId;
            orgOrd.Length__c = oppln.Length__c;
            orgOrd.Product__c = oppln.Product2Id;
            orgOrd.Productid__c = oppln.Product2Id;
            orgOrd.OpportunityId__c = oppln.OpportunityId;
            orgOrd.Opportunity_Product_Id__c = oppln.Id;
            orgOrd.Pack_rates__c = oppln.Pack_rates__c;
            orgOrd.Bunching__c = oppln.Bunching__c;
            orgOrd.Boxes__c = 3;
            orgOrd.Name = mapProductName.get(oppln.Product2Id);
            orgOrd.Quantity__c = 3000;
            orgOrd.Farm__c = 'Maasai';
            orgOrd.Flower_Food__c = fvFlowerFood.Id;
            orgOrd.Sleeve_Type__c = fvsleeve.Id;
            orgOrd.Box_Type__c = fvboxes.Id;
            InsertOrigOrd.add(orgOrd); 
            
            Order_Product__c OrdProd = new Order_Product__c();
            OrdProd.Opportunity__c = oppln.OpportunityId;
            OrdProd.Opportunity_Product_Id__c = oppln.Id;
            OrdProd.Order__c = mapOppOrder.get(oppln.OpportunityId);
            OrdProd.Bunching__c = oppln.Bunching__c;
            OrdProd.Boxes__c = 3;
            OrdProd.Farm__c = 'Maasai';
            OrdProd.Name = mapProductName.get(oppln.Product2Id);
            OrdProd.Product__c = oppln.Product2Id;
            OrdProd.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
            OrdProd.Productid__c =  oppln.Product2Id;
            OrdProd.Length__c = oppln.Length__c;
            ordProd.Pack_rates__c = oppln.Pack_rates__c;
            ordProd.Quantity__c = 3000;
            ordProd.Farm_Quantity__c = 3000;
            ordProd.Status__c = 'Confirmed';
            ordProd.Forecast_Inventory__c = Forcastinv.Id;
            ordProd.Flower_Food__c = fvFlowerFood.Id;
            ordProd.Sleeve_Type__c = fvsleeve.Id;
            ordProd.Box_Type__c = fvboxes.Id;
            ordProd.isRainbow__c = true;
            ordprod.Allocated_Quantity__c = 1000;
            ordProd.Scanned_Allocated_Quantity__c = 100;
            ordProd.Variety_To_Cutback__c = mapFlowervarietyId.get(oppln.Product2Id)+'FVNM#'+mapFlowervarietyRecord.get(oppln.Product2Id).Name+'##10';
            ordProd.Number_Of_Boxes__c = mapNumberOfBoxes.get(mapOppOrder.get(oppln.OpportunityId));
            InsertOrderProd.add(ordProd);
            
            
            Order_Product__c OrdProd2 = new Order_Product__c();
            OrdProd2.Opportunity__c = oppln.OpportunityId;
            OrdProd2.Opportunity_Product_Id__c = oppln.Id;
            OrdProd2.Order__c = mapOppOrder.get(oppln.OpportunityId);
            OrdProd2.Bunching__c = oppln.Bunching__c;
            OrdProd2.Boxes__c = 3;
            OrdProd2.Farm__c = 'Equator';
            OrdProd2.Name = mapProductName.get(oppln.Product2Id);
            OrdProd2.Product__c = oppln.Product2Id;
            OrdProd2.Productid__c =  oppln.Product2Id;
            OrdProd2.Length__c = oppln.Length__c;
            OrdProd2.Pack_rates__c = oppln.Pack_rates__c;
            OrdProd2.Quantity__c = 3000;
            OrdProd2.Farm_Quantity__c = 3000;
            OrdProd2.Status__c = 'Partial';
            OrdProd2.Forecast_Inventory__c = Forcastinv.Id;
            OrdProd2.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
            OrdProd2.Flower_Food__c = fvFlowerFood.Id;
            OrdProd2.Sleeve_Type__c = fvsleeve.Id;
            OrdProd2.Box_Type__c = fvboxes.Id;
            OrdProd2.isMixed__c = true;
            ordprod2.Allocated_Quantity__c = 1000;
            ordProd2.Scanned_Allocated_Quantity__c = 100;
            ordProd2.Number_Of_Boxes__c = mapNumberOfBoxes.get(mapOppOrder.get(oppln.OpportunityId));
            InsertOrderProd2.add(OrdProd2); 
            
            Order_Product__c OrdProd3 = new Order_Product__c();
            OrdProd3.Opportunity__c = oppln.OpportunityId;
            OrdProd3.Opportunity_Product_Id__c = oppln.Id;
            OrdProd3.Order__c = mapOppOrder.get(oppln.OpportunityId);
            OrdProd3.Bunching__c = oppln.Bunching__c;
            OrdProd3.Boxes__c = 3;
            OrdProd3.Farm__c = 'Agriflora';
            OrdProd3.Name = mapProductName.get(oppln.Product2Id);
            OrdProd3.Product__c = oppln.Product2Id;
            OrdProd3.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
            OrdProd3.Productid__c =  oppln.Product2Id;
            OrdProd3.Length__c = oppln.Length__c;
            OrdProd3.Pack_rates__c = oppln.Pack_rates__c;
            OrdProd3.Quantity__c = 3000;
            OrdProd3.Farm_Quantity__c = 3000;
            OrdProd3.Status__c = 'Awaiting Confirmation';
            OrdProd3.Forecast_Inventory__c = Forcastinv.Id;
            OrdProd3.Flower_Food__c = fvFlowerFood.Id;
            OrdProd3.Sleeve_Type__c = fvsleeve.Id;
            OrdProd3.Box_Type__c = fvboxes.Id;
            ordprod3.Allocated_Quantity__c = 1000;
            //ordProd3.Scanned_Allocated_Quantity__c = 100;
            InsertOrderProd3.add(OrdProd3);
        }
        
        insert InsertOrigOrd;
        insert InsertOrderProd;
        insert InsertOrderProd2;
        insert InsertOrderProd3;
        
        
        for(Order_Product__c ordPrd:InsertOrderProd)
        {
            system.debug('Order product ====================================================>'+ordPrd.Allocated_Quantity__c);
            system.debug('Order product ====================================================>'+ordPrd);
        }
        system.debug('Order product ====================================================>'+rejectOutStockoutx[0].Inventory__c);
        
        ApexPages.StandardController sc = new ApexPages.StandardController(stckouts[1]);
        ColdRoomCheckOutController crchout = new ColdRoomCheckOutController(sc);
        PageReference pageRef = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef);
        
        crchout.selectedDate = mapOppOrderDate.get(oppRecord.Id);
        crchout.selectedAccountId = mapAccount.get(oppRecord.Id);
        crchout.selectOrderProducts();
        
        crchout.selectAccount();
        crchout.selectActivity();
        crchout.selectOrder();
        crchout.packHouseScan();
        crchout.captureScan_PackHouse_express();
        crchout.scanToPackHouse();
        crchout.saveStockOutToPackHouse();
        crchout.newScan_HW();
        crchout.captureScan_Rejects_express();
        crchout.saveStockOut_Rejects();
        crchout.newScan();
        crchout.captureScan();
        crchout.saveStockOut();
        crchout.selectBucket();
        
        ApexPages.StandardController sc1 = new ApexPages.StandardController(stckouts[1]);
        ColdRoomCheckOutController crchout1 = new ColdRoomCheckOutController(sc1);
        PageReference pageRef1 = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef1);
        crchout1.selectedWarehouse = 'Rejects_NORMAL';
        crchout1.selectActivity(); 
        
        ApexPages.StandardController sc2 = new ApexPages.StandardController(stckouts[1]);
        ColdRoomCheckOutController crchout2 = new ColdRoomCheckOutController(sc2);
        PageReference pageRef2 = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef2);
        crchout2.selectedWarehouse = 'Rejects_EXPRESS';
        crchout2.selectActivity(); 
        
        
        ApexPages.StandardController sc3 = new ApexPages.StandardController(stckouts[1]);
        ColdRoomCheckOutController crchout3 = new ColdRoomCheckOutController(sc2);
        PageReference pageRef3 = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef3);
        crchout3.orderProduct = new Order_Product__c();
        crchout3.selectedOrderProduct = InsertOrderProd[0].Id;
        crchout3.packHouseScan(); 
        crchout3.scanToPackHouse();
        
        ApexPages.StandardController sc4 = new ApexPages.StandardController(stckouts[1]);
        ColdRoomCheckOutController crchout4 = new ColdRoomCheckOutController(sc4);
        PageReference pageRef4 = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef4);
        crchout4.selectedWarehouse = 'PackHouse_EXPRESS';
        crchout4.orderProduct = new Order_Product__c();
        crchout4.selectedOrderProduct = InsertOrderProd[0].Id;
        crchout4.packHouseScan();   
        
        ApexPages.StandardController sc5 = new ApexPages.StandardController(insertStockOut[0]);
        ColdRoomCheckOutController crchout5 = new ColdRoomCheckOutController(sc5);
        PageReference pageRef5 = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef5);
        crchout5.orderProduct = new Order_Product__c();
        crchout5.selectedOrderProduct = InsertOrderProd[0].Id;
        crchout5.bucketId = 'BKT-MFL-01602';
        crchout5.packHouseScan(); 
        crchout5.scanToPackHouse();
        crchout5.captureScan_Rejects();
        
        ApexPages.StandardController sc6 = new ApexPages.StandardController(insertStockOut[1]);
        ColdRoomCheckOutController crchout6 = new ColdRoomCheckOutController(sc6);
        PageReference pageRef6 = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef6);
        crchout6.orderProduct = new Order_Product__c();
        crchout6.selectedOrderProduct = InsertOrderProd[0].Id;
        crchout6.bucketId = 'BKT-MFL-00348';
        crchout6.packHouseScan(); 
        crchout6.scanToPackHouse();
        crchout6.saveStockOutToPackHouse() ;
        //crchout6.captureScan_Rejects(); 
        //crchout6.saveStockOut_Rejects();
        
        
        ApexPages.StandardController sc7 = new ApexPages.StandardController(packOutStockout[0]);
        ColdRoomCheckOutController crchout7 = new ColdRoomCheckOutController(sc7);
        PageReference pageRef7 = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef7);
        crchout7.orderProduct = new Order_Product__c();
        crchout7.selectedOrderProduct = InsertOrderProd[0].Id;
        crchout7.bucketId = 'BKT-MFL-00348';
        crchout7.packHouseScan(); 
        crchout7.scanToPackHouse();
        crchout7.saveStockOutToPackHouse() ;
        //crchout7.captureScan_Rejects();
        //crchout7.saveStockOut_Rejects();
        
        
        ApexPages.StandardController sc8 = new ApexPages.StandardController(rejectOutStockoutx[0]);
        ColdRoomCheckOutController crchout8 = new ColdRoomCheckOutController(sc8);
        PageReference pageRef8 = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef8);
        crchout8.orderProduct = new Order_Product__c();
        crchout8.selectedOrderProduct = InsertOrderProd[0].Id;
        crchout8.bucketId = 'BKT-MFL-01602';
        //crchout8.packHouseScan(); 
        //crchout8.scanToPackHouse();
        //crchout8.saveStockOutToPackHouse() ;
        crchout8.warmroomScantoRejects();
        // crchout8.saveStockOut_Rejects();
        
        //ColdStoreRejects.fetchStockReject('BKT-MFL-06334',String.valueOf(system.today()),String.valueOf(system.today()));
        //ColdStoreRejects.fetchStockReject('',String.valueOf(system.today()),String.valueOf(system.today()));
        //ColdStoreRejects.rejectRecords(insertrejectStockin);
        system.debug('==============================>'+harvest);        
        crchout.warmRoomselectOrderProducts();
        crchout.gotoWarmroomToColdRoom();
        crchout.warmRoomselectOrder();
        crchout.warmroompackHouseScan();
        crchout.warmroom_captureScan_PackHouse_express();
        crchout.warmroomScantoColdRoom();
        crchout.warmRoomnewScan_HW();
        
        crchout.gotoWarmroomrejects();
        
    }
    static testmethod void testLoadDataWarmRoom2() 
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
        list<Stock_Out__c> stckouts =  new list<Stock_Out__c>();
        
        Warehouse__c wh = new  Warehouse__c();
        wh.Farm__c = 'Maasai';
        wh.Warehouse_Code__c = 'RCS001MA';
        wh.Name = 'Receiving Cold Store';
        wh.Type__c = 'Cold Store';
        wh.Type__c  ='Warm Room';
        insert wh;
        
        Warehouse__c wh2 = new  Warehouse__c();
        wh2.Farm__c = 'Maasai';
        wh2.Warehouse_Code__c = 'PHS001MA';
        wh2.Name = 'Pack House';
        wh2.Type__c = 'Pack House';
        wh2.Type__c  ='Warm Room';
        insert wh2;
        
        Warehouse__c wh3 = new  Warehouse__c();
        wh3.Farm__c = 'Maasai';
        wh3.Warehouse_Code__c = 'RJ001MA';
        wh3.Name = 'Rejects';
        wh3.Type__c = 'Rejects';
        wh3.Type__c  ='Warm Room';
        insert wh3;
        
        list<Inventory__c> invents = new list<Inventory__c>();
        list<Inventory__c> inventRecords = new list<Inventory__c>();
        list<Stock_in__c> stocks4 = new list<Stock_in__c>();
        for(sObject invt:inventory)
        {
            Inventory__c inv = (inventory__c)invt;
            inv.Farm__c = 'Maasai';
            inventRecords.add(inv);
            system.debug('===========================================>'+inv.Farm__c);
        }
         update inventRecords;
        list<Flower_Variety__c> flwrVarieties = new list<Flower_Variety__c>();
        for(SObject flwVrty:flowerVariety)
        {
            Flower_Variety__c flwv = (Flower_Variety__c)flwVrty;
            flwv.Warm_Room__c = 'Yes';
            flwrVarieties.add(flwv);
        }
        update flwrVarieties;
        for(sObject skObj:stockin)
        {
            Stock_In__c  sckIn = (Stock_In__c)skObj;
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01602')
            {
                inventory__c invt = new inventory__c();
                invt.Farm__c = sckin.Farm__c;
                invt.Flower_Variety__c = sckIn.Flower_Variety__c;
                invt.Product__c = sckIn.Product__c;
                invt.Type__c = 'Warm Room';
                invt.Warehouse__c = wh.id;
                invents.add(invt);
                stocks4.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-00348')
            {
                inventory__c invt = new inventory__c();
                invt.Farm__c = sckin.Farm__c;
                invt.Flower_Variety__c = sckIn.Flower_Variety__c;
                invt.Product__c = sckIn.Product__c;
                invt.Type__c = 'Warm Room';
                invt.Warehouse__c = wh.id;
                invents.add(invt);
                stocks4.add(sckIn);
            }
        }
        insert invents;
        
        list<Stock_In__c> stckIn5 = new list<Stock_In__c>();
        for(Stock_in__c stck: stocks4)
        {
            stock_in__c newStck = stck.clone(false, false, false, false);
            newStck.Inventory__c = invents[1].Id;
            newStck.Quantity__c = 1000;
            stckIn5.add(newStck);
        }
        Insert stckIn5;
        list<Stock_Out__c> insertStockOut = new list<Stock_Out__c>();
        list<Inventory__c> packhouseInvent = new  list<Inventory__c>();
        list<Inventory__c> rejectInvent = new  list<Inventory__c>();
        list<Stock_In__c> stockInPackHouse = new  list<Stock_In__c>();
        list<Stock_In__c> stockInRejects = new  list<Stock_In__c>();
        for(Stock_in__c stckIn:stckIn5)
        {
            Stock_Out__c stckOut = new Stock_Out__c();
            stckOut.Bucket_ID__c = stckIn.Bucket_Id__c;
            stckOut.Farm__c = stckIn.Farm__c;
            stckOut.Flower_Variety__c = stckIn.Flower_Variety__c;
            stckOut.Greenhouse__c = stckIn.Greenhouse__c;
            stckOut.Inventory__c = stckIn.Inventory__c;
            stckOut.Product__c = stckIn.Product__c;
            stckOut.Quantity__c = 100;
            stckOut.Stock_In__c =  stckIn.id;
            insertStockOut.add(stckOut);
            if(stckIn.Bucket_ID__c == 'BKT-MFL-00348')
            {
                inventory__c invt = new inventory__c();
                invt.Farm__c = stckOut.Farm__c;
                invt.Flower_Variety__c = stckOut.Flower_Variety__c;
                invt.Product__c = stckOut.Product__c;
                invt.Type__c = 'Pack House';
                invt.Warehouse__c = wh2.id;
                packhouseInvent.add(invt);
                
                stockInPackHouse.add(stckIn);
                
            }
            if(stckIn.BUCKET_ID__C == 'BKT-MFL-01602')
            {
                inventory__c invt2 = new inventory__c();
                invt2.Farm__c = stckOut.Farm__c;
                invt2.Flower_Variety__c = stckOut.Flower_Variety__c;
                invt2.Product__c = stckOut.Product__c;
                invt2.Type__c = 'Rejects';
                invt2.Warehouse__c = wh3.id;
                rejectInvent.add(invt2);
                stockInRejects.add(stckIn);
            }
            
        }
        insert insertStockOut;
        insert packhouseInvent;
        insert rejectInvent;
        list<Stock_In__c> insertpackhouseStockIn =  new list<Stock_In__c>();
        list<Stock_In__c> insertrejectStockin = new list<Stock_In__c>();
        for(Stock_In__c sckIn:stockInPackHouse)
        {
            Stock_In__C newStck = sckIn.clone(false, false, false, false);
            newStck.Inventory__c = packhouseInvent[0].Id;
            insertpackhouseStockIn.add(newStck);
            
            
        }
        for(Stock_In__c sckIn:stockInRejects)
        {
            Stock_In__C newStck2 = sckIn.clone(false, false, false, false);
            newStck2.Inventory__c = rejectInvent[0].Id;
            insertrejectStockin.add(newStck2);
        }
        
        insert insertpackhouseStockIn;
        insert insertrejectStockin;
        list<Stock_Out__c> packOutStockout = new list<Stock_Out__c>();
        for(Stock_In__c stckin:insertpackhouseStockIn)
        {
            Stock_Out__c stckOut = new Stock_Out__c();
            stckOut.Bucket_ID__c = stckin.Bucket_Id__c;
            stckOut.Farm__c = stckin.Farm__c;
            stckOut.Flower_Variety__c = stckin.Flower_Variety__c;
            stckOut.Greenhouse__c = stckin.Greenhouse__c;
            stckOut.Inventory__c = stckin.Inventory__c;
            stckOut.Product__c = stckin.Product__c;
            stckOut.Quantity__c = 100;
            stckOut.Stock_In__c =  stckin.id;
            packOutStockout.add(stckOut);
        }
        insert packOutStockout;
        list<Stock_Out__c> rejectOutStockoutx = new list<Stock_Out__c>();
        
        for(Stock_In__c stckin:insertrejectStockin)
        {
            Stock_Out__c stckOut = new Stock_Out__c();
            stckOut.Bucket_ID__c = stckin.Bucket_Id__c;
            stckOut.Farm__c = stckin.Farm__c;
            stckOut.Flower_Variety__c = stckin.Flower_Variety__c;
            stckOut.Greenhouse__c = stckin.Greenhouse__c;
            stckOut.Inventory__c = stckin.Inventory__c;
            stckOut.Product__c = stckin.Product__c;
            stckOut.Quantity__c = 100;
            stckOut.Stock_In__c =  stckin.id;
            stckOut.isStocked_Out__c = false;
            rejectOutStockoutx.add(stckOut);
        }
        //insert rejectOutStockout;
        
        for(sObject skObj:stockout)
        {
            Stock_Out__c  sckIn = (Stock_Out__c)skObj;
            stckouts.add(sckIn);
        }
        Flower_Variety__c fvFlowerFood = flowerFood();
        Flower_Variety__c fvsleeve = sleeve();
        Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];
        Inventory__c Forcastinv = (Inventory__c)inventory[7];
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today();
                stckIns.add(stck);
            }
        }
        update stckIns;
        Opportunity oppRecord = (Opportunity)opp[0];  
        oppRecord.Pricebook2Id = pricebookIds;
        update oppRecord;
        Order__c ordRecor2 =  (Order__c)ords[1];
        Order__c ordRecord =  (Order__c)ords[0];
        map<Id,Id> mapOppOrder = new map<Id,Id>();
        map<Id,Date> mapOppOrderDate = new map<Id,Date>();
        map<id,Id> mapAccount =  new map<id,Id>();
        list<Number_Of_Boxes__c> nobs = new list<Number_Of_Boxes__c>();
        list<Order__c> orderRcrds = new list<Order__c>();
        for(sObject ord:ords)
        {
            Order__c ordrRec = (Order__c)ord;
            ordrRec.Delivery_Date__c = system.today();
            orderRcrds.add(ordrRec);
            Number_Of_Boxes__c nob = new Number_Of_Boxes__c();
            nob.Boxes__c = 10;
            nob.Opportunity__c = ordrRec.Opportunity__c;
            nob.Order__c = ordrRec.Id;
            nobs.add(nob);
            mapOppOrder.put(ordrRec.Opportunity__c,ordrRec.Id );
            mapOppOrderDate.put(ordrRec.Opportunity__c,ordrRec.Delivery_Date__c);
            mapAccount.put(ordrRec.Opportunity__c,ordrRec.Account__c);
            
        }
        insert nobs;
        update orderRcrds;
        map<Id,Id> mapNumberOfBoxes = new map<Id,Id>(); 
        for(Number_Of_Boxes__c nob:nobs)
        {
            mapNumberOfBoxes.put(nob.Order__c, nob.Id);
        }
        Order__c ord = [SELECT Id,ownerid, owner.Email,Account__c,Delivery_Date__c FROM Order__c where Id =:mapOppOrder.get(oppRecord.Id) ];
        ord.ownerId = usr.Id;
        update ord;
        Id RecordTypeIdProd = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Variety').getRecordTypeId();
        Id RecordTypeIdConsumable = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Consumables').getRecordTypeId();
        list<Product2> updateProducts =  new list<Product2>();
        list<PriceBookEntry> updatePriceBookEntrys =  new list<PriceBookEntry>();
        list<Farm_Variety__c> updateFarmVariety = new list<Farm_Variety__c>();
        for(sObject farmv:farmVariety)
        {
            Farm_Variety__c fv = (Farm_Variety__c)farmv;
            fv.Consumable_Stock__c = 1000;
            updateFarmVariety.add(fv);
        }
        
        update updateFarmVariety;
        map<Id,String> mapProductName = new map<Id,String>();
        for(sObject prd:prod)
        {
            Product2 product=(Product2)prd;
            mapProductName.put(product.id,product.Name);
            product.RecordTypeId = RecordTypeIdProd;
            updateProducts.add(product);
            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds; 
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            updatePriceBookEntrys.add(prcbkenty);
        }
        map<Id,Id> mapFlowervarietyId = new map<Id,Id>();
        map<Id,Flower_Variety__c> mapFlowervarietyRecord = new map<Id,Flower_Variety__c>();
        for(sObject fvObj:flowerVariety)
        {
            Flower_Variety__c fv = (Flower_Variety__c)fvObj;
            mapFlowervarietyId.put(fv.Product__c, fv.Id); 
            mapFlowervarietyRecord.put(fv.Product__c, fv);
        }
        update updateProducts;
        insert updatePriceBookEntrys; 
        
        list<OpportunityLineItem> insertOpplnItm = new list<OpportunityLineItem>();
        for(PriceBookEntry pbe:updatePriceBookEntrys )
        {
            if(oppRecord.Pricebook2Id == pbe.Pricebook2Id)
            {
                OpportunityLineItem oppLnItm =  new OpportunityLineItem();
                oppLnItm.OpportunityId = oppRecord.Id;
                oppLnItm.Bunching__c = 10;
                oppLnItm.Length__c = 40;
                oppLnItm.PricebookEntryId =pbe.Id;
                oppLnItm.Product2Id = pbe.Product2Id;
                oppLnItm.Quantity = 3000;
                oppLnItm.UnitPrice = 0.23;
                oppLnItm.Pack_rates__c = 300;
                insertOpplnItm.add(oppLnItm);
            }
            
        }
        
        insert insertOpplnItm;
        list<original_order__c> InsertOrigOrd = new list<original_order__c>();
        list<Order_Product__c> InsertOrderProd = new list<Order_Product__c>();
        list<Order_Product__c> InsertOrderProd2 = new list<Order_Product__c>();
        list<Order_Product__c> InsertOrderProd3 = new list<Order_Product__c>();
        for(OpportunityLineItem oppln:insertOpplnItm)
        {
            
            original_order__c orgOrd = new original_order__c();
            orgOrd.Opportunity__c = oppln.OpportunityId;
            orgOrd.Length__c = oppln.Length__c;
            orgOrd.Product__c = oppln.Product2Id;
            orgOrd.Productid__c = oppln.Product2Id;
            orgOrd.OpportunityId__c = oppln.OpportunityId;
            orgOrd.Opportunity_Product_Id__c = oppln.Id;
            orgOrd.Pack_rates__c = oppln.Pack_rates__c;
            orgOrd.Bunching__c = oppln.Bunching__c;
            orgOrd.Boxes__c = 3;
            orgOrd.Name = mapProductName.get(oppln.Product2Id);
            orgOrd.Quantity__c = 3000;
            orgOrd.Farm__c = 'Maasai';
            orgOrd.Flower_Food__c = fvFlowerFood.Id;
            orgOrd.Sleeve_Type__c = fvsleeve.Id;
            orgOrd.Box_Type__c = fvboxes.Id;
            InsertOrigOrd.add(orgOrd); 
            
            Order_Product__c OrdProd = new Order_Product__c();
            OrdProd.Opportunity__c = oppln.OpportunityId;
            OrdProd.Opportunity_Product_Id__c = oppln.Id;
            OrdProd.Order__c = mapOppOrder.get(oppln.OpportunityId);
            OrdProd.Bunching__c = oppln.Bunching__c;
            OrdProd.Boxes__c = 3;
            OrdProd.Farm__c = 'Maasai';
            OrdProd.Name = mapProductName.get(oppln.Product2Id);
            OrdProd.Product__c = oppln.Product2Id;
            OrdProd.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
            OrdProd.Productid__c =  oppln.Product2Id;
            OrdProd.Length__c = oppln.Length__c;
            ordProd.Pack_rates__c = oppln.Pack_rates__c;
            ordProd.Quantity__c = 3000;
            ordProd.Farm_Quantity__c = 3000;
            ordProd.Status__c = 'Confirmed';
            ordProd.Forecast_Inventory__c = Forcastinv.Id;
            ordProd.Flower_Food__c = fvFlowerFood.Id;
            ordProd.Sleeve_Type__c = fvsleeve.Id;
            ordProd.Box_Type__c = fvboxes.Id;
            ordProd.isRainbow__c = true;
            ordprod.Allocated_Quantity__c = 1000;
            ordProd.Scanned_Allocated_Quantity__c = 100;
            ordProd.Variety_To_Cutback__c = mapFlowervarietyId.get(oppln.Product2Id)+'FVNM#'+mapFlowervarietyRecord.get(oppln.Product2Id).Name+'##10';
            ordProd.Number_Of_Boxes__c = mapNumberOfBoxes.get(mapOppOrder.get(oppln.OpportunityId));
            InsertOrderProd.add(ordProd);
            
            
            Order_Product__c OrdProd2 = new Order_Product__c();
            OrdProd2.Opportunity__c = oppln.OpportunityId;
            OrdProd2.Opportunity_Product_Id__c = oppln.Id;
            OrdProd2.Order__c = mapOppOrder.get(oppln.OpportunityId);
            OrdProd2.Bunching__c = oppln.Bunching__c;
            OrdProd2.Boxes__c = 3;
            OrdProd2.Farm__c = 'Equator';
            OrdProd2.Name = mapProductName.get(oppln.Product2Id);
            OrdProd2.Product__c = oppln.Product2Id;
            OrdProd2.Productid__c =  oppln.Product2Id;
            OrdProd2.Length__c = oppln.Length__c;
            OrdProd2.Pack_rates__c = oppln.Pack_rates__c;
            OrdProd2.Quantity__c = 3000;
            OrdProd2.Farm_Quantity__c = 3000;
            OrdProd2.Status__c = 'Partial';
            OrdProd2.Forecast_Inventory__c = Forcastinv.Id;
            OrdProd2.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
            OrdProd2.Flower_Food__c = fvFlowerFood.Id;
            OrdProd2.Sleeve_Type__c = fvsleeve.Id;
            OrdProd2.Box_Type__c = fvboxes.Id;
            OrdProd2.isMixed__c = true;
            ordprod2.Allocated_Quantity__c = 1000;
            ordProd2.Scanned_Allocated_Quantity__c = 100;
            ordProd2.Number_Of_Boxes__c = mapNumberOfBoxes.get(mapOppOrder.get(oppln.OpportunityId));
            InsertOrderProd2.add(OrdProd2); 
            
            Order_Product__c OrdProd3 = new Order_Product__c();
            OrdProd3.Opportunity__c = oppln.OpportunityId;
            OrdProd3.Opportunity_Product_Id__c = oppln.Id;
            OrdProd3.Order__c = mapOppOrder.get(oppln.OpportunityId);
            OrdProd3.Bunching__c = oppln.Bunching__c;
            OrdProd3.Boxes__c = 3;
            OrdProd3.Farm__c = 'Agriflora';
            OrdProd3.Name = mapProductName.get(oppln.Product2Id);
            OrdProd3.Product__c = oppln.Product2Id;
            OrdProd3.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
            OrdProd3.Productid__c =  oppln.Product2Id;
            OrdProd3.Length__c = oppln.Length__c;
            OrdProd3.Pack_rates__c = oppln.Pack_rates__c;
            OrdProd3.Quantity__c = 3000;
            OrdProd3.Farm_Quantity__c = 3000;
            OrdProd3.Status__c = 'Awaiting Confirmation';
            OrdProd3.Forecast_Inventory__c = Forcastinv.Id;
            OrdProd3.Flower_Food__c = fvFlowerFood.Id;
            OrdProd3.Sleeve_Type__c = fvsleeve.Id;
            OrdProd3.Box_Type__c = fvboxes.Id;
            ordprod3.Allocated_Quantity__c = 1000;
            //ordProd3.Scanned_Allocated_Quantity__c = 100;
            InsertOrderProd3.add(OrdProd3);
        }
        
        insert InsertOrigOrd;
        insert InsertOrderProd;
        insert InsertOrderProd2;
        insert InsertOrderProd3;
        
        
        for(Order_Product__c ordPrd:InsertOrderProd)
        {
            system.debug('Order product ====================================================>'+ordPrd.Allocated_Quantity__c);
            system.debug('Order product ====================================================>'+ordPrd);
        }
        system.debug('Order product ====================================================>'+rejectOutStockoutx[0].Inventory__c);
        
        ApexPages.StandardController sc = new ApexPages.StandardController(stckouts[1]);
        ColdRoomCheckOutController crchout = new ColdRoomCheckOutController(sc);
        PageReference pageRef = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef);
        crchout.selectedAccountId = oppRecord.AccountId;
        crchout.selectedOrderProduct = InsertOrderProd[0].Id;
        crchout.selectedDate = system.today();
        crchout.warmroompackHouseScan();
        crchout.warmRoomselectOrderProducts();
        
    }
        
    static testmethod void testLoadDataReject()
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
        List<sObject> stockout = Test.loadData(Stock_out__c.sObjectType, 'testStockout');
        list<Stock_Out__c> stckouts =  new list<Stock_Out__c>();
        Warehouse__c wh3 = new  Warehouse__c();
        wh3.Farm__c = 'Maasai';
        wh3.Warehouse_Code__c = 'RJ001MA';
        wh3.Name = 'Rejects';
        wh3.Type__c = 'Rejects';
        insert wh3;
        list<Flower_Variety__c> flwrVarieties = new list<Flower_Variety__c>();
        for(SObject flwVrty:flowerVariety)
        {
            Flower_Variety__c flwv = (Flower_Variety__c)flwVrty;
            flwv.Farms__c = 'Maasai';
            flwrVarieties.add(flwv);
        }
        update flwrVarieties;
        list<Inventory__c> inventRecords = new list<Inventory__c>();
        for(sObject invt:inventory)
        {
            Inventory__c inv = (inventory__c)invt;
            inv.Farm__c = 'Maasai';
            inv.Type__c = 'Rejects';
            inv.Warehouse__c = wh3.Id;
            inventRecords.add(inv);
            system.debug('===========================================>'+inv.Farm__c);
        }
         update inventRecords;
        list<Stock_In__c> stockIns = new list<Stock_In__c>();
        list<Inventory__c> invents = new list<Inventory__c>();
        for(sObject skinObj:stockin)
        {
            Stock_In__c  sckIn = (Stock_In__c)skinObj;
            inventory__c invt = new inventory__c();
            invt.Farm__c = 'Maasai';
            invt.Flower_Variety__c = sckIn.Flower_Variety__c;
            invt.Product__c = sckIn.Product__c;
            invt.Type__c = 'Rejects';
            invt.Warehouse__c = wh3.id;
                invents.add(invt);
            sckIn.Farm__c = 'Maasai';
            stockIns.add(sckIn);
        }
        insert invents;
        update stockIns;
         for(sObject skObj:stockout)
        {
            Stock_Out__c  sckIn = (Stock_Out__c)skObj;
            stckouts.add(sckIn);
        }
         ApexPages.StandardController sc = new ApexPages.StandardController(stckouts[1]);
        ColdRoomCheckOutController crchout = new ColdRoomCheckOutController(sc);
        PageReference pageRef = Page.ColdRoomCheckOut_scan_HW;
        Test.setCurrentPage(pageRef);
        
        crchout.saveStockOut_Rejects();
         
    }
    
    
	static testmethod void testLoadDataWarmToCld()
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
        List<sObject> stockout = Test.loadData(Stock_out__c.sObjectType, 'testStockout');
        list<Stock_Out__c> stckouts =  new list<Stock_Out__c>();
        Warehouse__c wh3 = new  Warehouse__c();
        wh3.Farm__c = 'Maasai';
        wh3.Warehouse_Code__c = 'RJ001MA';
        wh3.Name = 'Warm Room';
        wh3.Type__c = 'Warm Room';
        insert wh3;
        list<Flower_Variety__c> flwrVarieties = new list<Flower_Variety__c>();
        for(SObject flwVrty:flowerVariety)
        {
            Flower_Variety__c flwv = (Flower_Variety__c)flwVrty;
            flwv.Farms__c = 'Maasai';
            flwv.Warm_Room__c = 'Yes';
            flwrVarieties.add(flwv);
        }
        update flwrVarieties;
        list<Inventory__c> inventRecords = new list<Inventory__c>();
        for(sObject invt:inventory)
        {
            Inventory__c inv = (inventory__c)invt;
            inv.Farm__c = 'Maasai';
            inv.Type__c = 'Warm Room';
            inv.Warehouse__c = wh3.Id;
            inventRecords.add(inv);
            system.debug('===========================================>'+inv.Farm__c);
        }
         update inventRecords;
        list<Stock_In__c> stockIns = new list<Stock_In__c>();
        list<Inventory__c> invents = new list<Inventory__c>();
        for(sObject skinObj:stockin)
        {
            Stock_In__c  sckIn = (Stock_In__c)skinObj;
            sckIn.Has_been_to_Warm_Room__c = true;
            sckIn.Farm__c = 'Maasai';
            stockIns.add(sckIn);
        }
        update stockIns;
         for(sObject skObj:stockout)
        {
            Stock_Out__c  sckIn = (Stock_Out__c)skObj;
            sckIn.Quantity__c = 0;
            stckouts.add(sckIn);
        }
        update stckouts;
         ApexPages.StandardController sc = new ApexPages.StandardController(stckouts[1]);
        ColdRoomCheckOutController crchout = new ColdRoomCheckOutController(sc);
        PageReference pageRef = Page.WarmRoomBackColdRoom_HW;
        Test.setCurrentPage(pageRef);
        crchout.bucketId = 'BKT-MFL-00348';
        crchout.warmroomScantoColdRoom();
         
    }    
    static testmethod flower_variety__c flowerFood()
    {
        Id RecordTypeIdConsumable = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Consumables').getRecordTypeId();
        Id pricebookIds = Test.getStandardPricebookId();
        Product2 Prod = new Product2();
        Prod.Name = 'Chrysal AVB 1L';
        Prod.ProductCode = 'PC00154';
        Prod.Family = 'Flower Food';
        Prod.RecordTypeId = RecordTypeIdConsumable;
        Prod.IsActive = true;
        Prod.CurrencyIsoCode = 'KES';
        insert Prod;
        
        PriceBookEntry prcbk = new PriceBookEntry();
        prcbk.IsActive = true;
        prcbk.Pricebook2Id = pricebookIds;
        prcbk.Product2Id = Prod.Id;
        prcbk.CurrencyIsoCode = 'KES';
        prcbk.UnitPrice = 0.23;
        
        insert prcbk;
        
        Flower_Variety__c fv = new Flower_Variety__c();
        fv.name =  'Chrysal AVB 1L';
        fv.Product__c = Prod.Id;
        fv.Family__c = 'Flower Food';
        fv.Flower_Code__c = 'PC00154';
        
        insert fv;
        return fv;
    }
    static testmethod flower_variety__c sleeve()
    {
        Id RecordTypeIdConsumable = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Consumables').getRecordTypeId();
        Id pricebookIds = Test.getStandardPricebookId();
        Product2 Prod = new Product2();
        Prod.Name = '50*35*10 Sleeve Paperline Blue(ND)';
        Prod.ProductCode = 'PC00151';
        Prod.Family = 'Sleeves';
        Prod.RecordTypeId = RecordTypeIdConsumable;
        Prod.isActive = true;
        Prod.CurrencyIsoCode = 'KES';
        insert Prod;
        
        PriceBookEntry prcbk = new PriceBookEntry();
        prcbk.IsActive = true;
        prcbk.Pricebook2Id = pricebookIds;
        prcbk.Product2Id = Prod.Id;
        prcbk.CurrencyIsoCode = 'KES';
        prcbk.UnitPrice = 0.23;
        
        insert prcbk;
        
        Flower_Variety__c fv = new Flower_Variety__c();
        fv.name =  '50*35*10 Sleeve Paperline Blue(ND)';
        fv.Product__c = Prod.Id;
        fv.Family__c = 'Sleeves';
        fv.Flower_Code__c = 'PC00151';
        
        insert fv;
        return fv;
    }
    static testmethod flower_variety__c boxes()
    {
        Id RecordTypeIdConsumable = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Consumables').getRecordTypeId();
        Id pricebookIds = Test.getStandardPricebookId();
        Product2 Prod = new Product2();
        Prod.Name = 'Jumbo boxes';
        Prod.ProductCode = 'PC00011';
        Prod.Family = 'Boxes Roses';
        Prod.CurrencyIsoCode = 'KES';
        Prod.RecordTypeId = RecordTypeIdConsumable;
        
        insert Prod;
        
        
        PriceBookEntry prcbk = new PriceBookEntry();
        prcbk.IsActive = true;
        prcbk.Pricebook2Id = pricebookIds;
        prcbk.Product2Id = Prod.Id;
        prcbk.CurrencyIsoCode = 'KES';
        prcbk.UnitPrice = 0.23;
        
        insert prcbk;        
        Flower_Variety__c fv = new Flower_Variety__c();
        fv.name =  'Jumbo boxes';
        fv.Product__c = Prod.Id;
        fv.Family__c = 'Boxes Roses';
        fv.Flower_Code__c = 'PC00011';
        
        insert fv;
        return fv;
    }
    static testmethod  string jsonString()
    {
        String json = '[{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G89TUAS","Color__c":"NULL","Flower_Code__c":"RO350035","Name":"Marina35","Product__c":"01t0E000003csjsQAA","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":300,"Bunching__c":10,"Pack_rates__c":300},"inventory":"a010E000004ADVxQAO","numberofboxes":4},{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G89UUAS","Color__c":"NULL","Flower_Code__c":"RO350040","Name":"Marina40","Product__c":"01t0E000003csjtQAA","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":200,"Bunching__c":10,"Pack_rates__c":200},"inventory":"a010E000004ADW0QAO","numberofboxes":4},{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G89VUAS","Color__c":"NULL","Flower_Code__c":"RO350050","Name":"Marina50","Product__c":"01t0E000003csjuQAA","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":300,"Bunching__c":10,"Pack_rates__c":300},"inventory":"a010E000004ADW3QAO","numberofboxes":4},{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G89WUAS","Color__c":"NULL","Flower_Code__c":"RO350060","Name":"Marina60","Product__c":"01t0E000003csjvQAA","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":400,"Bunching__c":10,"Pack_rates__c":400},"inventory":"a010E000004ADW6QAO","numberofboxes":4}]';
        return json;
    }
    
    
}