@isTest
public class StockAvailabilitySummary_UnitTest {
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
        Flower_Variety__c fvFlowerFood = flowerFood();
        Flower_Variety__c fvsleeve = sleeve();
        Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];
        Inventory__c Forcastinv = (Inventory__c)inventory[7];
        list<Inventory__c> invntList = new list<Inventory__c>();
        map<Id,String> accCustomerCode = new map<Id,String>();
        for(sObject accobj:accs)
        {
            Account acc = (Account)accobj;
            system.debug('===================================>'+acc.A_R_Account__c);
            accCustomerCode.put(acc.Id,acc.A_R_Account__c);
            
        }
        for(sObject invtObj:inventory)
        {
            inventory__c invrec = (Inventory__c)invtObj;
            invrec.Allocated_Qty__c = 100;
            invntList.add(invrec);
        }
        update invntList;
        Warehouse__c wh = new  Warehouse__c();
        wh.Farm__c = 'Maasai';
        wh.Warehouse_Code__c = 'RCS001MA';
        wh.Name = 'Receiving Cold Store';
        wh.Type__c = 'Cold Store';
        
        insert wh;
        
        list<Inventory__c> invents = new list<Inventory__c>();
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.inventory__r.Type__c=='Cold Store')
            {
                stck.Farm__c = 'Maasai';
            }
            Test.setCreatedDate(stck.Id, system.now().addMinutes(-250));
            stckIns.add(stck);
            inventory__c invt = new inventory__c();
            invt.Farm__c = stck.Farm__c;
            invt.Flower_Variety__c = stck.Flower_Variety__c;
            invt.Product__c = stck.Product__c;
            invt.Type__c = 'Cold Store';
            invt.Warehouse__c = wh.id;
            invents.add(invt);
            
          
        }
        update stckIns;
        system.debug('======================>'+stckIns);
        insert invents;
        list<Stock_In__c> stckIn5 = new list<Stock_In__c>();
        for(Stock_in__c stck: stckIns)
        {
            stock_in__c newStck = stck.clone(false, false, false, false);
            newStck.Inventory__c = invents[0].Id;
            newStck.Farm__c = 'Maasai';
            stckIn5.add(newStck);
        }
        //insert stckIn5;
        Opportunity oppRecord = (Opportunity)opp[0];  
        oppRecord.Pricebook2Id = pricebookIds;
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
        update oppRecord;
        Order__c ordRecor2 =  (Order__c)ords[1];
        Order__c ordRecord =  (Order__c)ords[0];
        map<Id,Id> mapOppOrder = new map<Id,Id>();
        list<Number_Of_Boxes__c> nobs = new list<Number_Of_Boxes__c>();
        list<Order__c> ordersinfo = new list<Order__c>();
        for(sObject ord:ords)
        {
            Order__c ordrRec = (Order__c)ord;
            ordrRec.Delivery_Date__c = system.today();
            Number_Of_Boxes__c nob = new Number_Of_Boxes__c();
            nob.Boxes__c = 10;
            nob.Opportunity__c = ordrRec.Opportunity__c;
            nob.Order__c = ordrRec.Id;
            nobs.add(nob);
            ordersinfo.add(ordrRec);
            mapOppOrder.put(ordrRec.Opportunity__c,ordrRec.Id );
        }
        insert nobs;
        update ordersinfo;
        map<Id,Id> mapNumberOfBoxes = new map<Id,Id>(); 
        for(Number_Of_Boxes__c nob:nobs)
        {
            mapNumberOfBoxes.put(nob.Order__c, nob.Id);
        }
        Order__c ord = [SELECT Id,ownerid, owner.Email FROM Order__c where Id =:mapOppOrder.get(oppRecord.Id) ];
        ord.ownerId = usr.Id;
        update ord;
        Id RecordTypeIdProd = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Variety').getRecordTypeId();
        Id RecordTypeIdConsumable = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Consumables').getRecordTypeId();
        list<Product2> updateProducts =  new list<Product2>();
        list<PriceBookEntry> updatePriceBookEntrys =  new list<PriceBookEntry>();
        
        map<Id,String> mapProductName = new map<Id,String>();
        map<Id,String> mapProductCode = new map<Id,String>();
        for(sObject prd:prod)
        {
            Product2 product=(Product2)prd;
            mapProductCode.put(product.Id, product.ProductCode);
            mapProductName.put(product.Id,product.Name);
            product.RecordTypeId = RecordTypeIdProd;
            if (product.Name == 'Flash Night90') {
                product.Head_Size__c = '4.5+';
                product.Cut_Stage__c = '2';
            }
            updateProducts.add(product);
            
            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds; 
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            updatePriceBookEntrys.add(prcbkenty);
        }
        update updateProducts;
        insert updatePriceBookEntrys;
        list<Farm_Variety__c> updateFarmVariety = new list<Farm_Variety__c>();
        for(sObject farmv:farmVariety)
        {
            Farm_Variety__c fv = (Farm_Variety__c)farmv;
            fv.Flower_Code__c = mapProductCode.get(fv.Product__c);

            fv.Consumable_Stock__c = 1000;
            // The controller reads Head Size / Cut Stage / No of Buds from the Farm Variety
            // matching the stock's Product + farm.
            if (mapProductName.get(fv.Product__c) == 'Flash Night90') {
                fv.Farm_Name__c = 'Maasai';
                fv.Is_Active__c = true;
                fv.Head_Size__c = '4.5+';
                fv.Cut_Stage__c = '2';
                fv.No_of_Buds__c = '5';
            }

            updateFarmVariety.add(fv);
        }
        update updateFarmVariety;
        map<Id,Id> mapFlowervarietyId = new map<Id,Id>();
        list<Flower_Variety__c> updateFlowerVarietyCode = new list<Flower_Variety__c>();
        for(sObject fvObj:flowerVariety)
        {
            Flower_Variety__c fv = (Flower_Variety__c)fvObj;
            fv.Flower_Code__c = mapProductCode.get(fv.Product__c);
            updateFlowerVarietyCode.add(fv);
            mapFlowervarietyId.put(fv.Product__c, fv.Id); 
        }
        update updateFlowerVarietyCode;
        
        list<OpportunityLineItem> insertOpplnItm = new list<OpportunityLineItem>();
        list<SAP_Pricelist__c> saplist = new list<SAP_Pricelist__c>();
        for(PriceBookEntry pbe:updatePriceBookEntrys )
        {
            if(oppRecord.Pricebook2Id == pbe.Pricebook2Id)
            {	
                Integer x = 0;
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
                
                SAP_Pricelist__c sapPrice = new SAP_Pricelist__c();
                sapPrice.isActive__c = true;
                sapPrice.ProductCode__c = mapProductCode.get(pbe.Product2Id);
                sapPrice.UnitPrice__c = 1000;
                sapPrice.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId)+'x';
                sapPrice.CurrencyIsoCode = pbe.CurrencyIsoCode;
                saplist.add(sapPrice);
                x++;
                
            }
            
        }
        
        insert insertOpplnItm;
        insert saplist;
        Pricebook2 standardPricebook = new Pricebook2(
            Id = Test.getStandardPricebookId(),
            IsActive = true
        );
        
        Update standardPricebook;
        standardPricebook = [SELECT Id, IsStandard FROM Pricebook2 WHERE Id = :standardPricebook.Id];
        PriceBookEntry  prcbkenty = new PriceBookEntry();
        prcbkenty.IsActive = true;
        prcbkenty.Pricebook2Id = standardPricebook.Id; 
        prcbkenty.Product2Id = updateProducts[0].Id;
        prcbkenty.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty.UnitPrice = 1;
        updatePriceBookEntrys.add(prcbkenty);
        
        
        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;
        
        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;
        
        system.debug('+==================================>'+ord);
        list<original_order__c> InsertOrigOrd = new list<original_order__c>();
        list<Order_Product__c> InsertOrderProd = new list<Order_Product__c>();
        list<Order_Product__c> InsertOrderProd2 = new list<Order_Product__c>();
        list<Order_Product__c> InsertOrderProd3 = new list<Order_Product__c>();
        for(OpportunityLineItem oppln:insertOpplnItm)
        {
            system.debug('=========================================>'+oppln.Name);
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
            if(mapProductName.get(oppln.Product2Id)=='Flash Night90')
            {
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
                ordProd.Allocated_Quantity__c = 4000;
                ordProd.Forecast_Inventory__c = Forcastinv.Id;
                ordProd.Flower_Food__c = fvFlowerFood.Id;
                ordProd.Sleeve_Type__c = fvsleeve.Id;
                ordProd.Box_Type__c = fvboxes.Id;
                ordProd.isRainbow__c = true;
                ordProd.Number_Of_Boxes__c = mapNumberOfBoxes.get(mapOppOrder.get(oppln.OpportunityId));
                InsertOrderProd.add(ordProd);
            }
            else 
            {
                Order_Product__c OrdProd2 = new Order_Product__c();
                OrdProd2.Opportunity__c = oppln.OpportunityId;
                OrdProd2.Opportunity_Product_Id__c = oppln.Id;
                OrdProd2.Order__c = mapOppOrder.get(oppln.OpportunityId);
                OrdProd2.Bunching__c = oppln.Bunching__c;
                OrdProd2.Boxes__c = 3;
                OrdProd2.Farm__c = 'Maasai';
                OrdProd2.Name = mapProductName.get(oppln.Product2Id);
                OrdProd2.Product__c = oppln.Product2Id;
                OrdProd2.Productid__c =  oppln.Product2Id;
                OrdProd2.Length__c = oppln.Length__c;
                OrdProd2.Pack_rates__c = oppln.Pack_rates__c;
                OrdProd2.Quantity__c = 3000;
                OrdProd2.Farm_Quantity__c = 4000;
                OrdProd2.Status__c = 'Partial';
                OrdProd2.Forecast_Inventory__c = Forcastinv.Id;
                OrdProd2.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
                OrdProd2.Flower_Food__c = fvFlowerFood.Id;
                OrdProd2.Sleeve_Type__c = fvsleeve.Id;
                OrdProd2.Box_Type__c = fvboxes.Id;
                OrdProd2.Allocated_Quantity__c = 100;
                OrdProd2.isMixed__c = true;
                
                InsertOrderProd2.add(OrdProd2); 
            }
            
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
            InsertOrderProd3.add(OrdProd3); 
            
            
            
            
            
        }
        
        insert InsertOrigOrd;
        insert InsertOrderProd;
        insert InsertOrderProd2;
        insert InsertOrderProd3;
        
        Test.startTest();
        List<StockAvailabilitySummary.WrapStockAvailabilitySummary> maasaiStocks =
            StockAvailabilitySummary.getStockAvailabilitySummary(
                String.valueOf(Date.today()), 'Maasai', '', '', false
            );
        List<StockAvailabilitySummary.WrapStockAgeing> maasaiAgeing =
            StockAvailabilitySummary.getStockAgeing(
                String.valueOf(Date.today()), 'Maasai', ''
            );
        List<StockAvailabilitySummary.WrapStockClassification> maasaiRemStocks =
            StockAvailabilitySummary.getRemstockAvailabilitySummary(
                String.valueOf(Date.today()), 'Maasai', '', '', false
            );
        List<StockAvailabilitySummary.WrapDisplayDetails> maasaiStocksPerFarm =
            StockAvailabilitySummary.getStocksPerFarm(
                String.valueOf(Date.today()), 'Maasai', '', '', false
            );
        List<StockAvailabilitySummary.WrapStockAvailabilitySummary> groupStocks =
            StockAvailabilitySummary.getStockAvailabilitySummary(
                String.valueOf(Date.today()), 'Group', '', '', false
            );
        List<StockAvailabilitySummary.WrapStockAgeing> groupAgeing =
            StockAvailabilitySummary.getStockAgeing(
                String.valueOf(Date.today()), 'Group', ''
            );
        List<StockAvailabilitySummary.WrapStockClassification> groupRemStocks =
            StockAvailabilitySummary.getRemstockAvailabilitySummary(
                String.valueOf(Date.today()), 'Group', '', '', false
            );
        Test.stopTest();

        System.assertNotEquals(null, maasaiStocks, 'Maasai stock summary should return a list.');
        System.assertNotEquals(null, maasaiAgeing, 'Maasai stock ageing should return a list.');
        System.assertNotEquals(null, maasaiRemStocks, 'Maasai remaining-stock summary should return a list.');
        System.assertNotEquals(null, maasaiStocksPerFarm, 'Maasai per-farm stock summary should return a list.');
        System.assertNotEquals(null, groupStocks, 'Group stock summary should return a list.');
        System.assertNotEquals(null, groupAgeing, 'Group stock ageing should return a list.');
        System.assertNotEquals(null, groupRemStocks, 'Group remaining-stock summary should return a list.');

        Boolean foundFlashNight90 = false;
        for (StockAvailabilitySummary.WrapStockAvailabilitySummary stockRow : maasaiStocks) {
            if (stockRow.FlowerName == 'Flash Night90') {
                foundFlashNight90 = true;
                System.assertEquals('4.5+', stockRow.headSize,
                    'Head Size should come from the Maasai Farm Variety.');
                System.assertEquals('2', stockRow.cutStage,
                    'Cut Stage should come from the Maasai Farm Variety.');
                System.assertEquals('5', stockRow.noOfBuds,
                    'No of Buds should come from the Maasai Farm Variety.');
            }
        }
        System.assert(foundFlashNight90,
            'Expected Flash Night90 in the Maasai stock summary to verify Head Size and Cut Stage.');

        // Group combines all farms: only Maasai has values, so those are the agreed values
        Boolean foundGroupFlashNight90 = false;
        for (StockAvailabilitySummary.WrapStockAvailabilitySummary stockRow : groupStocks) {
            if (stockRow.FlowerName == 'Flash Night90') {
                foundGroupFlashNight90 = true;
                System.assertEquals('4.5+', stockRow.headSize);
                System.assertEquals('2', stockRow.cutStage);
                System.assertEquals('5', stockRow.noOfBuds);
            }
        }
        System.assert(foundGroupFlashNight90,
            'Expected Flash Night90 in the Group stock summary.');
    }
    static testmethod void testLoadData2() {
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
        Flower_Variety__c fvFlowerFood = flowerFood();
        Flower_Variety__c fvsleeve = sleeve();
        Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr = [Select Id, Farm__c, email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c) inventory[0];
        Inventory__c Forcastinv = (Inventory__c) inventory[7];
        list<Inventory__c> invntList = new list<Inventory__c>();
        map<Id, String> accCustomerCode = new map<Id, String>();
        for (sObject accobj : accs) {
            Account acc = (Account) accobj;
            system.debug('===================================>' + acc.A_R_Account__c);
            accCustomerCode.put(acc.Id, acc.A_R_Account__c);

        }
        for (sObject invtObj : inventory) {
            inventory__c invrec = (Inventory__c) invtObj;

            invrec.Allocated_Qty__c = -999999;
            invntList.add(invrec);
        }
        update invntList;
        Warehouse__c wh = new Warehouse__c();
        wh.Farm__c = 'Maasai';
        wh.Warehouse_Code__c = 'RCS001MA';
        wh.Name = 'Receiving Cold Store';
        wh.Type__c = 'Cold Store';

        insert wh;

        list<Inventory__c> invents = new list<Inventory__c>();
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for (sObject stckObj : stockin) {
            Stock_In__c stck = (Stock_In__c) stckObj;
            if (stck.inventory__r.Type__c == 'Cold Store') {
                stck.Farm__c = 'Maasai';
                stck.Quantity__c=-70000;
            }
            Test.setCreatedDate(stck.Id, system.now().addMinutes(-250));
            stckIns.add(stck);
            inventory__c invt = new inventory__c();
            invt.Farm__c = stck.Farm__c;
            invt.Allocated_Qty__c=50000;
            invt.Flower_Variety__c = stck.Flower_Variety__c;
            invt.Product__c = stck.Product__c;
            invt.Type__c = 'Cold Store';
            invt.Warehouse__c = wh.id;
            invents.add(invt);


        }
        update stckIns;
        system.debug('======================>' + stckIns);
        insert invents;
        list<Stock_In__c> stckIn5 = new list<Stock_In__c>();
        for (Stock_in__c stck : stckIns) {
            stock_in__c newStck = stck.clone(false, false, false, false);
            newStck.Inventory__c = invents[0].Id;
            newStck.Farm__c = 'Maasai';
            newStck.Quantity__c=-70000;
            stckIn5.add(newStck);
        }
        insert stckIn5;
       Test.startTest();
        DailyShortFallPerFarm.getStockShortFallsPerFarm();
        Test.stopTest();





    }
    static testmethod void testLoadData2t() 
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
        Flower_Variety__c fvFlowerFood = flowerFood();
        Flower_Variety__c fvsleeve = sleeve();
        Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];
        Inventory__c Forcastinv = (Inventory__c)inventory[7];
        list<Inventory__c> invntList = new list<Inventory__c>();
        map<Id,String> accCustomerCode = new map<Id,String>();
        for(sObject accobj:accs)
        {
            Account acc = (Account)accobj;
            system.debug('===================================>'+acc.A_R_Account__c);
            accCustomerCode.put(acc.Id,acc.A_R_Account__c);
            
        }
        for(sObject invtObj:inventory)
        {
            inventory__c invrec = (Inventory__c)invtObj;
            invrec.Allocated_Qty__c = 100;
            invntList.add(invrec);
        }
        update invntList;
        Warehouse__c wh = new  Warehouse__c();
        wh.Farm__c = 'Maasai';
        wh.Warehouse_Code__c = 'RCS001MA';
        wh.Name = 'Receiving Cold Store';
        wh.Type__c = 'Cold Store';
        
        insert wh;
        
        list<Inventory__c> invents = new list<Inventory__c>();
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.inventory__r.Type__c=='Cold Store')
            {
                stck.Farm__c = 'Maasai';
            }
            Test.setCreatedDate(stck.Id, system.now().addMinutes(-250));
            stckIns.add(stck);
            inventory__c invt = new inventory__c();
            invt.Farm__c = stck.Farm__c;
            invt.Flower_Variety__c = stck.Flower_Variety__c;
            invt.Product__c = stck.Product__c;
            invt.Type__c = 'Cold Store';
            invt.Warehouse__c = wh.id;
            invents.add(invt);
            
          
        }
        update stckIns;
        system.debug('======================>'+stckIns);
        insert invents;
        list<Stock_In__c> stckIn5 = new list<Stock_In__c>();
        for(Stock_in__c stck: stckIns)
        {
            stock_in__c newStck = stck.clone(false, false, false, false);
            newStck.Inventory__c = invents[0].Id;
            newStck.Farm__c = 'Maasai';
            stckIn5.add(newStck);
        }
        //insert stckIn5;
        Opportunity oppRecord = (Opportunity)opp[0];  
        oppRecord.Pricebook2Id = pricebookIds;
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
        update oppRecord;
        Order__c ordRecor2 =  (Order__c)ords[1];
        Order__c ordRecord =  (Order__c)ords[0];
        map<Id,Id> mapOppOrder = new map<Id,Id>();
        list<Number_Of_Boxes__c> nobs = new list<Number_Of_Boxes__c>();
        list<Order__c> ordersinfo = new list<Order__c>();
        for(sObject ord:ords)
        {
            Order__c ordrRec = (Order__c)ord;
            ordrRec.Delivery_Date__c = system.today();
            Number_Of_Boxes__c nob = new Number_Of_Boxes__c();
            nob.Boxes__c = 10;
            nob.Opportunity__c = ordrRec.Opportunity__c;
            nob.Order__c = ordrRec.Id;
            nobs.add(nob);
            ordersinfo.add(ordrRec);
            mapOppOrder.put(ordrRec.Opportunity__c,ordrRec.Id );
        }
        insert nobs;
        update ordersinfo;
        map<Id,Id> mapNumberOfBoxes = new map<Id,Id>(); 
        for(Number_Of_Boxes__c nob:nobs)
        {
            mapNumberOfBoxes.put(nob.Order__c, nob.Id);
        }
        Order__c ord = [SELECT Id,ownerid, owner.Email FROM Order__c where Id =:mapOppOrder.get(oppRecord.Id) ];
        ord.ownerId = usr.Id;
        update ord;
        Id RecordTypeIdProd = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Variety').getRecordTypeId();
        Id RecordTypeIdConsumable = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Consumables').getRecordTypeId();
        list<Product2> updateProducts =  new list<Product2>();
        list<PriceBookEntry> updatePriceBookEntrys =  new list<PriceBookEntry>();
        
        map<Id,String> mapProductName = new map<Id,String>();
        map<Id,String> mapProductCode = new map<Id,String>();
        for(sObject prd:prod)
        {
            Product2 product=(Product2)prd;
            mapProductCode.put(product.Id, product.ProductCode);
            mapProductName.put(product.Id,product.Name);
            product.RecordTypeId = RecordTypeIdProd;
            if (product.Name == 'Flash Night90') {
                product.Head_Size__c = '4.5+';
                product.Cut_Stage__c = '2';
            }
            updateProducts.add(product);
            
            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds; 
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            updatePriceBookEntrys.add(prcbkenty);
        }
        update updateProducts;
        insert updatePriceBookEntrys;
        list<Farm_Variety__c> updateFarmVariety = new list<Farm_Variety__c>();
        for(sObject farmv:farmVariety)
        {
            Farm_Variety__c fv = (Farm_Variety__c)farmv;
            fv.Flower_Code__c = mapProductCode.get(fv.Product__c);

            fv.Consumable_Stock__c = 1000;
            // The controller reads Head Size / Cut Stage / No of Buds from the Farm Variety
            // matching the stock's Product + farm.
            if (mapProductName.get(fv.Product__c) == 'Flash Night90') {
                fv.Farm_Name__c = 'Maasai';
                fv.Is_Active__c = true;
                fv.Head_Size__c = '4.5+';
                fv.Cut_Stage__c = '2';
                fv.No_of_Buds__c = '5';
            }

            updateFarmVariety.add(fv);
        }
        update updateFarmVariety;
        map<Id,Id> mapFlowervarietyId = new map<Id,Id>();
        list<Flower_Variety__c> updateFlowerVarietyCode = new list<Flower_Variety__c>();
        for(sObject fvObj:flowerVariety)
        {
            Flower_Variety__c fv = (Flower_Variety__c)fvObj;
            fv.Flower_Code__c = mapProductCode.get(fv.Product__c);
            updateFlowerVarietyCode.add(fv);
            mapFlowervarietyId.put(fv.Product__c, fv.Id); 
        }
        update updateFlowerVarietyCode;
        
        list<OpportunityLineItem> insertOpplnItm = new list<OpportunityLineItem>();
        list<SAP_Pricelist__c> saplist = new list<SAP_Pricelist__c>();
        for(PriceBookEntry pbe:updatePriceBookEntrys )
        {
            if(oppRecord.Pricebook2Id == pbe.Pricebook2Id)
            {	
                Integer x = 0;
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
                
                SAP_Pricelist__c sapPrice = new SAP_Pricelist__c();
                sapPrice.isActive__c = true;
                sapPrice.ProductCode__c = mapProductCode.get(pbe.Product2Id);
                sapPrice.UnitPrice__c = 1000;
                sapPrice.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId)+'x';
                sapPrice.CurrencyIsoCode = pbe.CurrencyIsoCode;
                saplist.add(sapPrice);
                x++;
                
            }
            
        }
        
        insert insertOpplnItm;
        insert saplist;
        Pricebook2 standardPricebook = new Pricebook2(
            Id = Test.getStandardPricebookId(),
            IsActive = true
        );
        
        Update standardPricebook;
        standardPricebook = [SELECT Id, IsStandard FROM Pricebook2 WHERE Id = :standardPricebook.Id];
        PriceBookEntry  prcbkenty = new PriceBookEntry();
        prcbkenty.IsActive = true;
        prcbkenty.Pricebook2Id = standardPricebook.Id; 
        prcbkenty.Product2Id = updateProducts[0].Id;
        prcbkenty.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty.UnitPrice = 1;
        updatePriceBookEntrys.add(prcbkenty);
        
        
        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;
        
        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;
        
            
        
        StockAvailabilitySummary.getStockAvailabilitySummary(string.valueOf(system.today()),'Maasai','Chrysal AVB 1L','',false);
        StockAvailabilitySummary.getStockAgeing(string.valueOf(system.today()),'Maasai','Chrysal AVB 1L');
         StockAvailabilityPerFarmEmailAlert.getStockAvailabiltyPerFarm();
        StockAvailabilitySummary stcks = new StockAvailabilitySummary();
        StockAvailabilitySummary.getRemstockAvailabilitySummary(string.valueOf(system.today()),'Maasai','Chrysal AVB 1L','', false);
        StockAvailabilitySummary.getRemstockAvailabilitySummary(string.valueOf(system.today()),'Group','Chrysal AVB 1L','', false);
    }
     private static Flower_Variety__c flowerFood()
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
    private static Flower_Variety__c sleeve()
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
    private static Flower_Variety__c boxes()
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
}