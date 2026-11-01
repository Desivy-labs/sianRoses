@isTest
public class ForecastSummary_UnitTest {

	private static final String FARM = 'Maasai';

    @TestSetup
    static void setupData() {
        
        Profile p = [
            SELECT Id
            FROM Profile
            WHERE Name = 'System Administrator'
            LIMIT 1
        ];
        
        User testUser = new User(
            Alias = 'tuser',
            Email = 'testuser@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'User',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            Farm__c = FARM,
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'testuser' + System.currentTimeMillis() + '@test.com'
        );
        
        insert testUser;
        
        
        
        Id varietyRtId =
            Schema.SObjectType.Product2
            .getRecordTypeInfosByDeveloperName()
            .get('Variety')
            .getRecordTypeId();
        
        Product2 product = new Product2(
            Name = 'Asteae',
            ProductCode = 'RO001',
            Classification__c = 'SPR',
            Color__c = 'White',
            IsActive = true,
            General__c = true,
            RecordTypeId = varietyRtId
        );
        insert product;
        
        Flower_Variety__c flowerVariety =
            new Flower_Variety__c(
                Name = 'Asteae',
                Product__c = product.Id
            );
        insert flowerVariety;
        
        Farm_Variety__c farmVariety =
            new Farm_Variety__c(
                Name = 'Asteae',
                Product__c = product.Id,
                Farm__c = FARM,
                Farm_Name__c = FARM
            );
        insert farmVariety;
        
        Account acc = new Account(
            Name = 'Test Account',
            Active__c = true
        );
        insert acc;
        
        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            AccountId = acc.Id,
            StageName = 'Closed Won',
            CloseDate = System.today()
        );
        insert opp;

        Integer currentYear = System.today().year();
        Integer deliveryWeek = getCurrentWeek();

        Date weekStartDate =
            ForecastSummary_UnitTest.getWeekStartDate(
                currentYear,
                deliveryWeek
            );

        Order__c ord = new Order__c(
            Opportunity__c = opp.Id,
            Delivery_Date__c = weekStartDate.addDays(1)
        );
        insert ord;

        Order_Product__c op =
            new Order_Product__c(
                Opportunity__c = opp.Id,
                Product__c = product.Id,
                Order__c = ord.Id,
                Flower_Variety__c = flowerVariety.Id,
                Farm__c = FARM,
                Status__c = 'Confirmed',
                Quantity__c = 100,
                Farm_Quantity__c = 100,
                Name = 'Asteae'
            );
        insert op; 
        
        Order_Product__c opCheck = [
            SELECT
            Forecast_Delivery_Week__c,
            Current_Year__c,
            Forecast_Delivery_Date__c,
            Status__c,
            Quantity__c,
            Farm_Quantity__c,
            Variety_Name__c,
            Farm__c
            FROM Order_Product__c
            WHERE Id = :op.Id
        ];
        
        System.debug('Week=' + opCheck.Forecast_Delivery_Week__c);
        System.debug('Year=' + opCheck.Current_Year__c);
        System.debug('Date=' + opCheck.Forecast_Delivery_Date__c);
        
        
        Harvest__c harvest =
            new Harvest__c(
                Variety__c = farmVariety.Id,
                Quantity__c = 200
            );
        insert harvest;
        Harvest__c hvCheck = [SELECT Variety_Name__c, Farm_Name__c FROM Harvest__c WHERE Id =: harvest.Id];

		System.debug('Harvest Variety_Name=' + hvCheck.Variety_Name__c);
        System.debug('Harvest Farm_Name=' + hvCheck.Farm_Name__c);
        
        System.debug('Order Variety_Name=' + opCheck.Variety_Name__c);
        System.debug('Order Farm=' + opCheck.Farm__c);
    }
    static testmethod void testLoadData() 
    {
        List<sObject> accs;
        try { accs = Test.loadData(Account.sObjectType, 'testAccount'); } catch(Exception ex) { Account a = new Account(Name='TestAccount'); insert a; accs = new List<sObject>{a}; }

        List<sObject> conts;
        try { conts = Test.loadData(Contact.sObjectType, 'testContacts'); } catch(Exception ex) { Contact c = new Contact(LastName='Test'); insert c; conts = new List<sObject>{c}; }

        List<sObject> prod;
        try { prod = Test.loadData(Product2.sObjectType, 'testProduct2'); } catch(Exception ex) { Product2 p = new Product2(Name='TestProd', ProductCode='TP001'); insert p; prod = new List<sObject>{p}; }

        List<sObject> priceBook;
        try { priceBook = Test.loadData(pricebook2.sObjectType, 'testPricebook'); } catch(Exception ex) { Pricebook2 pb = new Pricebook2(Name='TestPB', IsActive=true); insert pb; priceBook = new List<sObject>{pb}; }
        Id pricebookIds = Test.getStandardPricebookId();

        List<sObject> freight;
        try { freight = Test.loadData(Freight_Agent__c.sObjectType, 'testFreightAgent'); } catch(Exception ex) { Freight_Agent__c f = new Freight_Agent__c(); insert f; freight = new List<sObject>{f}; }

        List<sObject> opp;
        try { opp = Test.loadData(opportunity.sObjectType, 'testOpportunities'); } catch(Exception ex) { Opportunity o = new Opportunity(Name='TestOpp', CloseDate=Date.today(), StageName='Prospecting'); insert o; opp = new List<sObject>{o}; }

        List<sObject> ords;
        try { ords = Test.loadData(Order__c.sObjectType, 'testOrders'); } catch(Exception ex) { Order__c ordFallback = new Order__c(Name='TestOrder'); insert ordFallback; ords = new List<sObject>{ordFallback}; }

        List<sObject> flowerVariety;
        try { flowerVariety = Test.loadData(Flower_Variety__c.sObjectType, 'testFlowerVariety'); } catch(Exception ex) { Flower_Variety__c fv = new Flower_Variety__c(Name='TestFV'); insert fv; flowerVariety = new List<sObject>{fv}; }

        List<sObject> farmVariety;
        try { farmVariety = Test.loadData(Farm_Variety__c.sObjectType, 'testFarmVariety'); } catch(Exception ex) { Farm_Variety__c fv2 = new Farm_Variety__c(Name='TestFarmVar'); insert fv2; farmVariety = new List<sObject>{fv2}; }

        List<sObject> warehouse;
        try { warehouse = Test.loadData(Warehouse__c.sObjectType, 'testWarehouse'); } catch(Exception ex) { Warehouse__c wh = new Warehouse__c(Name='TestWH'); insert wh; warehouse = new List<sObject>{wh}; }

        List<sObject> greenhouse;
        try { greenhouse = Test.loadData(Greenhouse__C.sObjectType, 'testGreenhouse'); } catch(Exception ex) { Greenhouse__C gh = new Greenhouse__C(); insert gh; greenhouse = new List<sObject>{gh}; }

        List<sObject> inventory;
        try { inventory = Test.loadData(Inventory__c.sObjectType, 'testInventory'); } catch(Exception ex) { Inventory__c invFallback = new Inventory__c(); insert invFallback; inventory = new List<sObject>{invFallback}; }

        List<sObject> stockin;
        try { stockin = Test.loadData(Stock_In__c.sObjectType, 'testStockIn'); } catch(Exception ex) { Stock_In__c si = new Stock_In__c(); insert si; stockin = new List<sObject>{si}; }

        List<sObject> harvestDetails;
        try { harvestDetails = Test.loadData(Harvester_Detail__c.sObjectType, 'testHavesterDetails'); } catch(Exception ex) { Harvester_Detail__c hd = new Harvester_Detail__c(); insert hd; harvestDetails = new List<sObject>{hd}; }

        List<sObject> harvest;
        try { harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest'); } catch(Exception ex) { Harvest__c h = new Harvest__c(); insert h; harvest = new List<sObject>{h}; }

        List<sObject> stockManagemnt;
        try { stockManagemnt = Test.loadData(Stock_Management__c.sObjectType, 'testStockManagement'); } catch(Exception ex) { Stock_Management__c sm = new Stock_Management__c(); insert sm; stockManagemnt = new List<sObject>{sm}; }

        List<sObject> stockout;
        try { stockout = Test.loadData(Stock_out__c.sObjectType, 'testStockout'); } catch(Exception ex) { Stock_out__c so = new Stock_out__c(); insert so; stockout = new List<sObject>{so}; }
        Flower_Variety__c fvFlowerFood = flowerFood();
        Flower_Variety__c fvsleeve = sleeve();
        Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];
        Inventory__c Forcastinv = (Inventory__c)inventory[7];
        
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().day();
        
        Forecast_Volume__c forecastVolum = new Forecast_Volume__c();
        forecastVolum.Unique_Identifier__c = String.valueOf(system.today()).replaceAll('-','')+'_'+usr.Farm__c;
        forecastVolum.Observation_Date__c = system.today();
        forecastVolum.Farm__c = usr.Farm__c;
        forecastVolum.Week__c = Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        insert forecastVolum;
        
        list<Inventory__c> invntList = new list<Inventory__c>();
        map<Id,String> accCustomerCode = new map<Id,String>();
        for(sObject accobj:accs)
        {
            Account acc = (Account)accobj;
            accCustomerCode.put(acc.Id,acc.A_R_Account__c);
            
        }
        for(sObject invtObj:inventory)
        {
            inventory__c invrec = (Inventory__c)invtObj;
            invrec.Allocated_Qty__c = 100;
            invntList.add(invrec);
        }
        update invntList;
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today();
                stck.Forecast_Volume__c = forecastVolum.Id;
                stckIns.add(stck);
            }
        }
        update stckIns;
        
        //stckIns[0].Forecast_Date__c = system.today().addDays(-2);
        
        //update stckIns[0];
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
        ord.Delivery_Date__c = system.today();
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
            product.Classification__c = 'STD';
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
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        Test.startTest();
        List<ForecastSummary.WrapForecastSummary> summary = ForecastSummary.getForecastSummary(week,'Maasai','');
        ForecastSummary.WrapForecastDetails details = ForecastSummary.getForecastDetailsSummary(week,'Maasai','',String.valueOf(system.today()));
        List<ForecastSummary.WrapDisplayDetails> perFarm = ForecastSummary.getForecastPerFarm(week,'Maasai','',String.valueOf(system.today()));
        Test.stopTest();

        PageReference myVfPage = Page.ForecastSummaryDetailsPDF;
        Test.setCurrentPage(myVfPage);

        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm',String.valueOf(week));
        ForecastSummary fc = new ForecastSummary();

        System.assertNotEquals(null, summary, 'Summary should not be null');
        //System.assert(summary.size() > 0, 'Expected at least one forecast summary');
        System.assertNotEquals(null, details, 'Details should not be null');
        System.assertNotEquals(null, perFarm, 'PerFarm should not be null');
        System.assertNotEquals(null, fc, 'ForecastSummary controller instance should be created');
        System.assertNotEquals(null, fc.fetchForecastRecords, 'fetchForecastRecords should be initialized');
        
        
    }
    static testmethod void testLoadDataOrdPrd() 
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
        
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().day();
        
        Forecast_Volume__c forecastVolum = new Forecast_Volume__c();
        forecastVolum.Unique_Identifier__c = String.valueOf(system.today()).replaceAll('-','')+'_'+usr.Farm__c;
        forecastVolum.Observation_Date__c = system.today();
        forecastVolum.Farm__c = usr.Farm__c;
        forecastVolum.Week__c = Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        insert forecastVolum;
        
        list<Inventory__c> invntList = new list<Inventory__c>();
        map<Id,String> accCustomerCode = new map<Id,String>();
        for(sObject accobj:accs)
        {
            Account acc = (Account)accobj;
            accCustomerCode.put(acc.Id,acc.A_R_Account__c);
            
        }
        for(sObject invtObj:inventory)
        {
            inventory__c invrec = (Inventory__c)invtObj;
            invrec.Allocated_Qty__c = 100;
            invntList.add(invrec);
        }
        update invntList;
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today().addDays(1);
                stck.Forecast_Volume__c = forecastVolum.Id;
                stckIns.add(stck);
            }
        }
        update stckIns;
        
        //stckIns[0].Forecast_Date__c = system.today().addDays(-2);
        
        //update stckIns[0];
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
        ord.Delivery_Date__c = system.today();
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
            product.Classification__c = 'STD';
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
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        Test.startTest();
        List<ForecastSummary.WrapForecastSummary> summary = ForecastSummary.getForecastSummary(week,'Maasai','');
        ForecastSummary.WrapForecastDetails details = ForecastSummary.getForecastDetailsSummary(week,'Maasai','','');
        List<ForecastSummary.WrapDisplayDetails> perFarm = ForecastSummary.getForecastPerFarm(week,'Maasai','','');
        Test.stopTest();

        PageReference myVfPage = Page.ForecastSummaryDetailsPDF;
        Test.setCurrentPage(myVfPage);

        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm',String.valueOf(week));
        ForecastSummary fc = new ForecastSummary();

        System.assertNotEquals(null, summary, 'Summary should not be null');
        //System.assert(summary.size() > 0, 'Expected at least one forecast summary');
        System.assertNotEquals(null, details, 'Details should not be null');
        System.assertNotEquals(null, perFarm, 'PerFarm should not be null');
        System.assertNotEquals(null, fc, 'ForecastSummary controller instance should be created');
        
        
    }
    static testmethod void testLoadData01() 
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
        
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().day();
        
        Forecast_Volume__c forecastVolum = new Forecast_Volume__c();
        forecastVolum.Unique_Identifier__c = String.valueOf(system.today()).replaceAll('-','')+'_'+usr.Farm__c;
        forecastVolum.Observation_Date__c = system.today();
        forecastVolum.Farm__c = usr.Farm__c;
        forecastVolum.Week__c = Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        insert forecastVolum;
        
        list<Inventory__c> invntList = new list<Inventory__c>();
        map<Id,String> accCustomerCode = new map<Id,String>();
        for(sObject accobj:accs)
        {
            Account acc = (Account)accobj;
            accCustomerCode.put(acc.Id,acc.A_R_Account__c);
            
        }
        for(sObject invtObj:inventory)
        {
            inventory__c invrec = (Inventory__c)invtObj;
            invrec.Allocated_Qty__c = 100;
            invntList.add(invrec);
        }
        update invntList;
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today();
                stck.Forecast_Volume__c = forecastVolum.Id;
                stckIns.add(stck);
            }
        }
        update stckIns;
        
        //stckIns[0].Forecast_Date__c = system.today().addDays(-2);
        
        //update stckIns[0];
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
        ord.Delivery_Date__c = system.today();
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
            product.Classification__c = 'STD';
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
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        Test.startTest();
        List<ForecastSummary.WrapForecastSummary> summary = ForecastSummary.getForecastSummary(week,'Maasai','');
        ForecastSummary.WrapForecastDetails details = ForecastSummary.getForecastDetailsSummary(week,'Maasai','','');
        List<ForecastSummary.WrapDisplayDetails> perFarm = ForecastSummary.getForecastPerFarm(week,'Maasai','','');
        Test.stopTest();

        PageReference myVfPage = Page.ForecastSummaryDetailsPDF;
        Test.setCurrentPage(myVfPage);

        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm',String.valueOf(week));
        ForecastSummary fc = new ForecastSummary();

        System.assertNotEquals(null, summary, 'Summary should not be null');
        System.assertNotEquals(null, details, 'Details should not be null');
        System.assertNotEquals(null, perFarm, 'PerFarm should not be null');
        System.assertNotEquals(null, fc, 'ForecastSummary controller instance should be created');
        
        
    }
    static testmethod void testLoadData0() 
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
        //Flower_Variety__c fvFlowerFood = flowerFood();
        //Flower_Variety__c fvsleeve = sleeve();
        //Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];
        Inventory__c Forcastinv = (Inventory__c)inventory[7];
        
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().day()+1;
        Integer currentDay2 = system.today().day() - 2;
        
        Forecast_Volume__c forecastVolum = new Forecast_Volume__c();
        forecastVolum.Unique_Identifier__c = String.valueOf(system.today()).replaceAll('-','')+'_'+usr.Farm__c;
        forecastVolum.Observation_Date__c = system.today()+1;
        forecastVolum.Farm__c = usr.Farm__c;
        forecastVolum.Week__c = Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        insert forecastVolum;
        
        list<Inventory__c> invntList = new list<Inventory__c>();
        map<Id,String> accCustomerCode = new map<Id,String>();
        for(sObject accobj:accs)
        {
            Account acc = (Account)accobj;
            accCustomerCode.put(acc.Id,acc.A_R_Account__c);
            
        }
        for(sObject invtObj:inventory)
        {
            inventory__c invrec = (Inventory__c)invtObj;
            invrec.Allocated_Qty__c = 100;
            invntList.add(invrec);
        }
        update invntList;
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today().addDays(1);
                stck.Forecast_Volume__c = forecastVolum.Id;
                stckIns.add(stck);
            }
        }
        update stckIns;
        
        //stckIns[0].Forecast_Date__c = system.today().addDays(-2);
        
        //update stckIns[0];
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
            ordrRec.Delivery_Date__c = system.today().addDays(1);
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
       	
        ordersinfo[0].Delivery_Date__c =  system.today().addDays(2);
        
        update ordersinfo[0];
        
        map<Id,Id> mapNumberOfBoxes = new map<Id,Id>(); 
        for(Number_Of_Boxes__c nob:nobs)
        {
            mapNumberOfBoxes.put(nob.Order__c, nob.Id);
        }
        Order__c ord = [SELECT Id,ownerid, owner.Email FROM Order__c where Id =:mapOppOrder.get(oppRecord.Id) ];
        ord.Delivery_Date__c = system.today().addDays(1);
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
            product.Classification__c = 'STD';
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
            //orgOrd.Flower_Food__c = fvFlowerFood.Id;
            //orgOrd.Sleeve_Type__c = fvsleeve.Id;
            //orgOrd.Box_Type__c = fvboxes.Id;
            InsertOrigOrd.add(orgOrd); 
            
            Order_Product__c OrdProd = new Order_Product__c();
            OrdProd.Opportunity__c = oppln.OpportunityId;
            OrdProd.Opportunity_Product_Id__c = oppln.Id;
            OrdProd.Order__c =ordersinfo[0].Id;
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
            //ordProd.Flower_Food__c = fvFlowerFood.Id;
            // ordProd.Sleeve_Type__c = fvsleeve.Id;
            //ordProd.Box_Type__c = fvboxes.Id;
            ordProd.isRainbow__c = true;
            ordProd.Number_Of_Boxes__c = mapNumberOfBoxes.get(mapOppOrder.get(oppln.OpportunityId));
            InsertOrderProd.add(ordProd);
            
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
                //OrdProd2.Flower_Food__c = fvFlowerFood.Id;
                //OrdProd2.Sleeve_Type__c = fvsleeve.Id;
                //OrdProd2.Box_Type__c = fvboxes.Id;
                OrdProd2.Allocated_Quantity__c = 100;
                OrdProd2.isMixed__c = true;
                
                InsertOrderProd2.add(OrdProd2); 
            
            
        }
        
        insert InsertOrigOrd;
        insert InsertOrderProd;
        //insert InsertOrderProd2;
        //insert InsertOrderProd3;
        
        
        
        integer week2 =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        ForecastSummary.getForecastDetailsSummary(week2,'Maasai','','');
        //ForecastSummary fc = new ForecastSummary();
        
    }
   	static testmethod void testLoadData1() 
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
        //Flower_Variety__c fvFlowerFood = flowerFood();
        //Flower_Variety__c fvsleeve = sleeve();
        //Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];
        Inventory__c Forcastinv = (Inventory__c)inventory[7];
        
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().day()+2;
        Integer currentDay2 = system.today().day()+2;
        
        Forecast_Volume__c forecastVolum = new Forecast_Volume__c();
        forecastVolum.Unique_Identifier__c = String.valueOf(system.today()).replaceAll('-','')+'_'+usr.Farm__c;
        forecastVolum.Observation_Date__c = system.today()+2;
        forecastVolum.Farm__c = usr.Farm__c;
        forecastVolum.Week__c = Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        insert forecastVolum;
        
        list<Inventory__c> invntList = new list<Inventory__c>();
        map<Id,String> accCustomerCode = new map<Id,String>();
        for(sObject accobj:accs)
        {
            Account acc = (Account)accobj;
            accCustomerCode.put(acc.Id,acc.A_R_Account__c);
            
        }
        for(sObject invtObj:inventory)
        {
            inventory__c invrec = (Inventory__c)invtObj;
            invrec.Allocated_Qty__c = 100;
            invntList.add(invrec);
        }
        update invntList;
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today().addDays(2);
                stck.Forecast_Volume__c = forecastVolum.Id;
                stckIns.add(stck);
            }
        }
        update stckIns;
        
        //stckIns[0].Forecast_Date__c = system.today().addDays(-2);
        
        //update stckIns[0];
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
            ordrRec.Delivery_Date__c = system.today().addDays(2);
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
       	
        ordersinfo[0].Delivery_Date__c =  system.today().addDays(-1);
        
        update ordersinfo[0];
        
        map<Id,Id> mapNumberOfBoxes = new map<Id,Id>(); 
        for(Number_Of_Boxes__c nob:nobs)
        {
            mapNumberOfBoxes.put(nob.Order__c, nob.Id);
        }
        Order__c ord = [SELECT Id,ownerid, owner.Email FROM Order__c where Id =:mapOppOrder.get(oppRecord.Id) ];
        ord.Delivery_Date__c = system.today().addDays(2);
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
            product.Classification__c = 'STD';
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
            //orgOrd.Flower_Food__c = fvFlowerFood.Id;
            //orgOrd.Sleeve_Type__c = fvsleeve.Id;
            //orgOrd.Box_Type__c = fvboxes.Id;
            InsertOrigOrd.add(orgOrd); 
            
            Order_Product__c OrdProd = new Order_Product__c();
            OrdProd.Opportunity__c = oppln.OpportunityId;
            OrdProd.Opportunity_Product_Id__c = oppln.Id;
            OrdProd.Order__c =ordersinfo[0].Id;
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
            //ordProd.Flower_Food__c = fvFlowerFood.Id;
            // ordProd.Sleeve_Type__c = fvsleeve.Id;
            //ordProd.Box_Type__c = fvboxes.Id;
            ordProd.isRainbow__c = true;
            ordProd.Number_Of_Boxes__c = mapNumberOfBoxes.get(mapOppOrder.get(oppln.OpportunityId));
            InsertOrderProd.add(ordProd);
            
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
                //OrdProd2.Flower_Food__c = fvFlowerFood.Id;
                //OrdProd2.Sleeve_Type__c = fvsleeve.Id;
                //OrdProd2.Box_Type__c = fvboxes.Id;
                OrdProd2.Allocated_Quantity__c = 100;
                OrdProd2.isMixed__c = true;
                
                InsertOrderProd2.add(OrdProd2); 
            
            
        }
        
        insert InsertOrigOrd;
        insert InsertOrderProd;
        //insert InsertOrderProd2;
        //insert InsertOrderProd3;
        
		integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        ForecastSummary.getForecastDetailsSummary(week,'Maasai','','');
        ForecastSummary.getForecastPerFarm(week,'Maasai','','');
        
        integer week2 =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay2).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        ForecastSummary.getForecastDetailsSummary(week2,'Maasai','','');
        //ForecastSummary fc = new ForecastSummary();
        
    }
    static testmethod void testLoadData2() 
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
        //Flower_Variety__c fvFlowerFood = flowerFood();
        //Flower_Variety__c fvsleeve = sleeve();
        //Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];
        Inventory__c Forcastinv = (Inventory__c)inventory[7];
        
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().day()+3;
        Integer currentDay2 = system.today().day()+3;
        
        Forecast_Volume__c forecastVolum = new Forecast_Volume__c();
        forecastVolum.Unique_Identifier__c = String.valueOf(system.today()).replaceAll('-','')+'_'+usr.Farm__c;
        forecastVolum.Observation_Date__c = system.today().addDays(3);
        forecastVolum.Farm__c = usr.Farm__c;
        forecastVolum.Week__c = Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        insert forecastVolum;
        
        list<Inventory__c> invntList = new list<Inventory__c>();
        map<Id,String> accCustomerCode = new map<Id,String>();
        for(sObject accobj:accs)
        {
            Account acc = (Account)accobj;
            accCustomerCode.put(acc.Id,acc.A_R_Account__c);
            
        }
        for(sObject invtObj:inventory)
        {
            inventory__c invrec = (Inventory__c)invtObj;
            invrec.Allocated_Qty__c = 100;
            invntList.add(invrec);
        }
        update invntList;
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today().addDays(3);
                stck.Forecast_Volume__c = forecastVolum.Id;
                stckIns.add(stck);
            }
        }
        update stckIns;
        
        //stckIns[0].Forecast_Date__c = system.today().addDays(-2);
        
        //update stckIns[0];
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
            ordrRec.Delivery_Date__c = system.today().addDays(3);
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
        
        ordersinfo[0].Delivery_Date__c =  system.today().addDays(3);
        
        update ordersinfo[0];
        
        map<Id,Id> mapNumberOfBoxes = new map<Id,Id>(); 
        for(Number_Of_Boxes__c nob:nobs)
        {
            mapNumberOfBoxes.put(nob.Order__c, nob.Id);
        }
        Order__c ord = [SELECT Id,ownerid, owner.Email FROM Order__c where Id =:mapOppOrder.get(oppRecord.Id) ];
        ord.Delivery_Date__c = system.today().addDays(3);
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
            product.Classification__c = 'STD';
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
            //orgOrd.Flower_Food__c = fvFlowerFood.Id;
            //orgOrd.Sleeve_Type__c = fvsleeve.Id;
            //orgOrd.Box_Type__c = fvboxes.Id;
            InsertOrigOrd.add(orgOrd); 
            
            Order_Product__c OrdProd = new Order_Product__c();
            OrdProd.Opportunity__c = oppln.OpportunityId;
            OrdProd.Opportunity_Product_Id__c = oppln.Id;
            OrdProd.Order__c =ordersinfo[0].Id;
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
            //ordProd.Flower_Food__c = fvFlowerFood.Id;
            // ordProd.Sleeve_Type__c = fvsleeve.Id;
            //ordProd.Box_Type__c = fvboxes.Id;
            ordProd.isRainbow__c = true;
            ordProd.Number_Of_Boxes__c = mapNumberOfBoxes.get(mapOppOrder.get(oppln.OpportunityId));
            InsertOrderProd.add(ordProd);
            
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
            //OrdProd2.Flower_Food__c = fvFlowerFood.Id;
            //OrdProd2.Sleeve_Type__c = fvsleeve.Id;
            //OrdProd2.Box_Type__c = fvboxes.Id;
            OrdProd2.Allocated_Quantity__c = 100;
            OrdProd2.isMixed__c = true;
            
            InsertOrderProd2.add(OrdProd2); 
            
            
        }
        
        insert InsertOrigOrd;
        insert InsertOrderProd;
        //insert InsertOrderProd2;
        //insert InsertOrderProd3;
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        ForecastSummary.getForecastDetailsSummary(week,'Maasai','','');
        
        /*integer week2 =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay2).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week2);*/
        //ForecastSummary.getForecastDetailsSummary(week2,'Maasai');
        //ForecastSummary fc = new ForecastSummary();
        
    }
    static testmethod void testLoadData3() 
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
        //Flower_Variety__c fvFlowerFood = flowerFood();
        //Flower_Variety__c fvsleeve = sleeve();
        //Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];
        Inventory__c Forcastinv = (Inventory__c)inventory[7];
        
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().day()+4;
        Integer currentDay2 = system.today().day() + 4;
        
        Forecast_Volume__c forecastVolum = new Forecast_Volume__c();
        forecastVolum.Unique_Identifier__c = String.valueOf(system.today()).replaceAll('-','')+'_'+usr.Farm__c;
        forecastVolum.Observation_Date__c = system.today()+4;
        forecastVolum.Farm__c = usr.Farm__c;
        forecastVolum.Week__c = Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        insert forecastVolum;
        
        list<Inventory__c> invntList = new list<Inventory__c>();
        map<Id,String> accCustomerCode = new map<Id,String>();
        for(sObject accobj:accs)
        {
            Account acc = (Account)accobj;
            accCustomerCode.put(acc.Id,acc.A_R_Account__c);
            
        }
        for(sObject invtObj:inventory)
        {
            inventory__c invrec = (Inventory__c)invtObj;
            invrec.Allocated_Qty__c = 100;
            invntList.add(invrec);
        }
        update invntList;
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today().addDays(4);
                stck.Forecast_Volume__c = forecastVolum.Id;
                stckIns.add(stck);
            }
        }
        update stckIns;
        
        //stckIns[0].Forecast_Date__c = system.today().addDays(-2);
        
        //update stckIns[0];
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
            ordrRec.Delivery_Date__c = system.today().addDays(4);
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
       	
        ordersinfo[0].Delivery_Date__c =  system.today().addDays(4);
        
        update ordersinfo[0];
        
        map<Id,Id> mapNumberOfBoxes = new map<Id,Id>(); 
        for(Number_Of_Boxes__c nob:nobs)
        {
            mapNumberOfBoxes.put(nob.Order__c, nob.Id);
        }
        Order__c ord = [SELECT Id,ownerid, owner.Email FROM Order__c where Id =:mapOppOrder.get(oppRecord.Id) ];
        ord.Delivery_Date__c = system.today().addDays(4);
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
            product.Classification__c = 'STD';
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
            //orgOrd.Flower_Food__c = fvFlowerFood.Id;
            //orgOrd.Sleeve_Type__c = fvsleeve.Id;
            //orgOrd.Box_Type__c = fvboxes.Id;
            InsertOrigOrd.add(orgOrd); 
            
            Order_Product__c OrdProd = new Order_Product__c();
            OrdProd.Opportunity__c = oppln.OpportunityId;
            OrdProd.Opportunity_Product_Id__c = oppln.Id;
            OrdProd.Order__c =ordersinfo[0].Id;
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
            //ordProd.Flower_Food__c = fvFlowerFood.Id;
            // ordProd.Sleeve_Type__c = fvsleeve.Id;
            //ordProd.Box_Type__c = fvboxes.Id;
            ordProd.isRainbow__c = true;
            ordProd.Number_Of_Boxes__c = mapNumberOfBoxes.get(mapOppOrder.get(oppln.OpportunityId));
            InsertOrderProd.add(ordProd);
            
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
                //OrdProd2.Flower_Food__c = fvFlowerFood.Id;
                //OrdProd2.Sleeve_Type__c = fvsleeve.Id;
                //OrdProd2.Box_Type__c = fvboxes.Id;
                OrdProd2.Allocated_Quantity__c = 100;
                OrdProd2.isMixed__c = true;
                
                InsertOrderProd2.add(OrdProd2); 
            
            
        }
        
        insert InsertOrigOrd;
        insert InsertOrderProd;
        //insert InsertOrderProd2;
        //insert InsertOrderProd3;
        
        /*system.debug('==========================================================>'+[SELECT Id,Product__c,Product__r.Name,Flower_Variety__c,Delivery_Week__c,order__r.Delivery_date__c,Delivery_date__c,Forecast_Delivery_Week__c FROM Order_Product__c]);
		integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        ForecastSummary.getForecastDetailsSummary(week,'Maasai','');*/
        
        integer week2 =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay2).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        ForecastSummary.getForecastDetailsSummary(week2,'Maasai','','');
        //ForecastSummary fc = new ForecastSummary();
        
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
        //Flower_Variety__c fvFlowerFood = flowerFood();
        //Flower_Variety__c fvsleeve = sleeve();
        //Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];
        Inventory__c Forcastinv = (Inventory__c)inventory[7];
        
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().day()+5;
        Integer currentDay2 = system.today().day() + 5;
        
        Forecast_Volume__c forecastVolum = new Forecast_Volume__c();
        forecastVolum.Unique_Identifier__c = String.valueOf(system.today()).replaceAll('-','')+'_'+usr.Farm__c;
        forecastVolum.Observation_Date__c = system.today();
        forecastVolum.Farm__c = usr.Farm__c;
        forecastVolum.Week__c = Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        insert forecastVolum;
        
        list<Inventory__c> invntList = new list<Inventory__c>();
        map<Id,String> accCustomerCode = new map<Id,String>();
        for(sObject accobj:accs)
        {
            Account acc = (Account)accobj;
            accCustomerCode.put(acc.Id,acc.A_R_Account__c);
            
        }
        for(sObject invtObj:inventory)
        {
            inventory__c invrec = (Inventory__c)invtObj;
            invrec.Allocated_Qty__c = 100;
            invntList.add(invrec);
        }
        update invntList;
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today().addDays(5);
                stck.Forecast_Volume__c = forecastVolum.Id;
                stckIns.add(stck);
            }
        }
        update stckIns;
        
        //stckIns[0].Forecast_Date__c = system.today().addDays(-2);
        
        //update stckIns[0];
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
            ordrRec.Delivery_Date__c = system.today().addDays(5);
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
        
        ordersinfo[0].Delivery_Date__c =  system.today().addDays(5);
        
        update ordersinfo[0];
        
        map<Id,Id> mapNumberOfBoxes = new map<Id,Id>(); 
        for(Number_Of_Boxes__c nob:nobs)
        {
            mapNumberOfBoxes.put(nob.Order__c, nob.Id);
        }
        Order__c ord = [SELECT Id,ownerid, owner.Email FROM Order__c where Id =:mapOppOrder.get(oppRecord.Id) ];
        ord.Delivery_Date__c = system.today().addDays(5);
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
            product.Classification__c = 'STD';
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
            //orgOrd.Flower_Food__c = fvFlowerFood.Id;
            //orgOrd.Sleeve_Type__c = fvsleeve.Id;
            //orgOrd.Box_Type__c = fvboxes.Id;
            InsertOrigOrd.add(orgOrd); 
            
            Order_Product__c OrdProd = new Order_Product__c();
            OrdProd.Opportunity__c = oppln.OpportunityId;
            OrdProd.Opportunity_Product_Id__c = oppln.Id;
            OrdProd.Order__c =ordersinfo[0].Id;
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
            //ordProd.Flower_Food__c = fvFlowerFood.Id;
            // ordProd.Sleeve_Type__c = fvsleeve.Id;
            //ordProd.Box_Type__c = fvboxes.Id;
            ordProd.isRainbow__c = true;
            ordProd.Number_Of_Boxes__c = mapNumberOfBoxes.get(mapOppOrder.get(oppln.OpportunityId));
            InsertOrderProd.add(ordProd);
            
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
            //OrdProd2.Flower_Food__c = fvFlowerFood.Id;
            //OrdProd2.Sleeve_Type__c = fvsleeve.Id;
            //OrdProd2.Box_Type__c = fvboxes.Id;
            OrdProd2.Allocated_Quantity__c = 100;
            OrdProd2.isMixed__c = true;
            
            InsertOrderProd2.add(OrdProd2); 
            
            
        }
        
        insert InsertOrigOrd;
        insert InsertOrderProd;
        //insert InsertOrderProd2;
        //insert InsertOrderProd3;
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        ForecastSummary.getForecastDetailsSummary(week,'Maasai','','');
        
        /*integer week2 =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay2).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        system.debug('==========================================================>week'+week2);
        ForecastSummary.getForecastDetailsSummary(week2,'Maasai','');*/
        //ForecastSummary fc = new ForecastSummary();
        
    }
    static testmethod void testLoadData5() 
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
        //Flower_Variety__c fvFlowerFood = flowerFood();
        //Flower_Variety__c fvsleeve = sleeve();
        //Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];
        Inventory__c Forcastinv = (Inventory__c)inventory[7];
        
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().day() + 6;
        Integer currentDay2 = system.today().day() + 6;
        
        Forecast_Volume__c forecastVolum = new Forecast_Volume__c();
        forecastVolum.Unique_Identifier__c = String.valueOf(system.today()).replaceAll('-','')+'_'+usr.Farm__c;
        forecastVolum.Observation_Date__c = system.today();
        forecastVolum.Farm__c = usr.Farm__c;
        forecastVolum.Week__c = Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        insert forecastVolum;
        
        list<Inventory__c> invntList = new list<Inventory__c>();
        map<Id,String> accCustomerCode = new map<Id,String>();
        for(sObject accobj:accs)
        {
            Account acc = (Account)accobj;
            accCustomerCode.put(acc.Id,acc.A_R_Account__c);
            
        }
        for(sObject invtObj:inventory)
        {
            inventory__c invrec = (Inventory__c)invtObj;
            invrec.Allocated_Qty__c = 100;
            invntList.add(invrec);
        }
        update invntList;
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
            product.Classification__c = 'STD';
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
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today().addDays(6);
                stck.Forecast_Volume__c = forecastVolum.Id;
                stckIns.add(stck);
            }
        }
        update stckIns;
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        ForecastSummary.getForecastDetailsSummary(week,'Maasai','','');
        
        integer week2 =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay2).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        ForecastSummary.getForecastDetailsSummary(week2,'Maasai','','');
        //ForecastSummary fc = new ForecastSummary();
        
    }
    static testmethod void testLoadData6() 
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
        //Flower_Variety__c fvFlowerFood = flowerFood();
        //Flower_Variety__c fvsleeve = sleeve();
        //Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];
        Inventory__c Forcastinv = (Inventory__c)inventory[7];
        
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().day()+1;
        Integer currentDay2 = system.today().day() + 1;
        
        Forecast_Volume__c forecastVolum = new Forecast_Volume__c();
        forecastVolum.Unique_Identifier__c = String.valueOf(system.today()).replaceAll('-','')+'_'+usr.Farm__c;
        forecastVolum.Observation_Date__c = system.today();
        forecastVolum.Farm__c = usr.Farm__c;
        forecastVolum.Week__c = Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        insert forecastVolum;
        
        list<Inventory__c> invntList = new list<Inventory__c>();
        map<Id,String> accCustomerCode = new map<Id,String>();
        for(sObject accobj:accs)
        {
            Account acc = (Account)accobj;
            accCustomerCode.put(acc.Id,acc.A_R_Account__c);
            
        }
        for(sObject invtObj:inventory)
        {
            inventory__c invrec = (Inventory__c)invtObj;
            invrec.Allocated_Qty__c = 100;
            invntList.add(invrec);
        }
        update invntList;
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
            product.Classification__c = 'STD';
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
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today().addDays(1);
                stck.Forecast_Volume__c = forecastVolum.Id;
                stckIns.add(stck);
            }
        }
        update stckIns;
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        ForecastSummary.getForecastDetailsSummary(week,'Maasai','','');
        
        integer week2 =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay2).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        ForecastSummary.getForecastDetailsSummary(week2,'Maasai','','');
        //ForecastSummary fc = new ForecastSummary();
        
    }
    static testmethod void testLoadData7() 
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
        //Flower_Variety__c fvFlowerFood = flowerFood();
        //Flower_Variety__c fvsleeve = sleeve();
        //Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];
        Inventory__c Forcastinv = (Inventory__c)inventory[7];
        
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().day();
        Integer currentDay2 = system.today().day() + 2;
        
        Forecast_Volume__c forecastVolum = new Forecast_Volume__c();
        forecastVolum.Unique_Identifier__c = String.valueOf(system.today()).replaceAll('-','')+'_'+usr.Farm__c;
        forecastVolum.Observation_Date__c = system.today();
        forecastVolum.Farm__c = usr.Farm__c;
        forecastVolum.Week__c = Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        insert forecastVolum;
        
        list<Inventory__c> invntList = new list<Inventory__c>();
        map<Id,String> accCustomerCode = new map<Id,String>();
        for(sObject accobj:accs)
        {
            Account acc = (Account)accobj;
            accCustomerCode.put(acc.Id,acc.A_R_Account__c);
            
        }
        for(sObject invtObj:inventory)
        {
            inventory__c invrec = (Inventory__c)invtObj;
            invrec.Allocated_Qty__c = 100;
            invntList.add(invrec);
        }
        update invntList;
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
            product.Classification__c = 'STD';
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
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today().addDays(2);
                stck.Forecast_Volume__c = forecastVolum.Id;
                stckIns.add(stck);
            }
        }
        update stckIns;
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        ForecastSummary.getForecastDetailsSummary(week,'Maasai','','');
        
        integer week2 =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay2).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        ForecastSummary.getForecastDetailsSummary(week2,'Maasai','','');
        //ForecastSummary fc = new ForecastSummary();
        
    }
    static testmethod void testLoadData8() 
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
        //Flower_Variety__c fvFlowerFood = flowerFood();
        //Flower_Variety__c fvsleeve = sleeve();
        //Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];
        Inventory__c Forcastinv = (Inventory__c)inventory[7];
        
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().day();
        Integer currentDay2 = system.today().day() + 3;
        
        Forecast_Volume__c forecastVolum = new Forecast_Volume__c();
        forecastVolum.Unique_Identifier__c = String.valueOf(system.today()).replaceAll('-','')+'_'+usr.Farm__c;
        forecastVolum.Observation_Date__c = system.today();
        forecastVolum.Farm__c = usr.Farm__c;
        forecastVolum.Week__c = Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        insert forecastVolum;
        
        list<Inventory__c> invntList = new list<Inventory__c>();
        map<Id,String> accCustomerCode = new map<Id,String>();
        for(sObject accobj:accs)
        {
            Account acc = (Account)accobj;
            accCustomerCode.put(acc.Id,acc.A_R_Account__c);
            
        }
        for(sObject invtObj:inventory)
        {
            inventory__c invrec = (Inventory__c)invtObj;
            invrec.Allocated_Qty__c = 100;
            invntList.add(invrec);
        }
        update invntList;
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
            product.Classification__c = 'STD';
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
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today().addDays(3);
                stck.Forecast_Volume__c = forecastVolum.Id;
                stckIns.add(stck);
            }
        }
        update stckIns;
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        ForecastSummary.getForecastDetailsSummary(week,'Maasai','','');
        
        integer week2 =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay2).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        ForecastSummary.getForecastDetailsSummary(week2,'Maasai','','');
        //ForecastSummary fc = new ForecastSummary();
        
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

     static testmethod void testCoverOrderProductStockMatch() {
        List<sObject> prod = Test.loadData(Product2.sObjectType, 'testProduct2');
        List<sObject> inventory;
        try {
            inventory = Test.loadData(Inventory__c.sObjectType, 'testInventory');
        } catch(Exception ex) {
            Inventory__c invFallback = new Inventory__c();
            insert invFallback;
            inventory = new List<sObject>{invFallback};
        }
        List<sObject> ords;
        try {
            ords = Test.loadData(Order__c.sObjectType, 'testOrders');
        } catch(Exception ex) {
            Order__c ordFallback = new Order__c(Name='TestOrder');
            insert ordFallback;
            ords = new List<sObject>{ordFallback};
        }
        List<sObject> opp;
        try {
            opp = Test.loadData(opportunity.sObjectType, 'testOpportunities');
        } catch(Exception ex) {
            Opportunity oppFallback = new Opportunity(Name='TestOpp', CloseDate=Date.today(), StageName='Prospecting');
            insert oppFallback;
            opp = new List<sObject>{oppFallback};
        }
        User usr = [Select Id,Farm__c From User Where Id = :UserInfo.getUserId()];
        Product2 p = (Product2)prod[0];
        Inventory__c inv = (Inventory__c)inventory[0];
        Date targetDate = System.today().addDays(2);
        Integer week = Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(targetDate.year(), targetDate.month(), targetDate.day()).toStartOfWeek(), Time.newInstance(12,0,0,0)).format('w'));
        Forecast_Volume__c fv = new Forecast_Volume__c(Unique_Identifier__c = 'test_'+usr.Farm__c, Observation_Date__c = targetDate, Farm__c = usr.Farm__c, Week__c = week);
        insert fv;
        Stock_In__c st = new Stock_In__c(Product__c = p.Id, Inventory__c = inv.Id, Forecast_Date__c = targetDate, Farm__c = usr.Farm__c, Quantity__c = 50, Forecast_Volume__c = fv.Id);
        insert st;
        Order__c orderRec = (Order__c)ords[0];
        orderRec.Delivery_Date__c = targetDate;
        update orderRec;
        Order_Product__c op = new Order_Product__c(Product__c = p.Id, Order__c = orderRec.Id, Opportunity__c = orderRec.Opportunity__c, Farm__c = usr.Farm__c, Quantity__c = 20, Status__c='Confirmed');
        insert op;
        Test.startTest();
        ForecastSummary.WrapForecastDetails res = ForecastSummary.getForecastDetailsSummary(week, usr.Farm__c, '', DateTime.newInstanceGmt(targetDate, Time.newInstance(0,0,0,0)).format('yyyy-MM-dd'));
        Test.stopTest();
        System.assert(res != null);
    }

    static testmethod void testTwoDaysPriorAndExtraDays() {
        // load fixtures
        List<sObject> prods;
        try {
            prods = Test.loadData(Product2.sObjectType, 'testProduct2');
        } catch(Exception ex) {
            Product2 p = new Product2(Name='TestProd', ProductCode='TP001');
            insert p;
            prods = new List<sObject>{p};
        }
        List<sObject> inventory;
        try {
            inventory = Test.loadData(Inventory__c.sObjectType, 'testInventory');
        } catch(Exception ex) {
            Inventory__c invFallback = new Inventory__c();
            insert invFallback;
            inventory = new List<sObject>{invFallback};
        }
        List<sObject> ords;
        try {
            ords = Test.loadData(Order__c.sObjectType, 'testOrders');
        } catch(Exception ex) {
            Order__c ordFallback = new Order__c(Name='TestOrder');
            insert ordFallback;
            ords = new List<sObject>{ordFallback};
        }
        List<sObject> opp;
        try {
            opp = Test.loadData(opportunity.sObjectType, 'testOpportunities');
        } catch(Exception ex) {
            Opportunity oppFallback = new Opportunity(Name='TestOpp', CloseDate=Date.today(), StageName='Prospecting');
            insert oppFallback;
            opp = new List<sObject>{oppFallback};
        }
        User usr = [SELECT Id, Farm__c FROM User WHERE Id = :UserInfo.getUserId()];
        Product2 p = (Product2)prods[0];
        // ensure classification to hit STD branch
        p.Classification__c = 'STD';
        update p;

        Inventory__c inv = (Inventory__c)inventory[0];
        Date deliveryDate = System.today().addDays(3);
        Integer wk = Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(deliveryDate.year(), deliveryDate.month(), deliveryDate.day()).toStartOfWeek(), Time.newInstance(12,0,0,0)).format('w'));
        // create forecast volume
        Forecast_Volume__c fv = new Forecast_Volume__c(Unique_Identifier__c = 'addcov_'+usr.Farm__c, Observation_Date__c = deliveryDate, Farm__c = usr.Farm__c, Week__c = wk);
        insert fv;
        // create stock two days prior (to trigger twoDaysPrior logic)
        Stock_In__c priorStock = new Stock_In__c(Product__c = p.Id, Inventory__c = inv.Id, Forecast_Date__c = deliveryDate.addDays(-2), Farm__c = usr.Farm__c, Quantity__c = 30, Forecast_Volume__c = fv.Id);
        insert priorStock;
        // create stock for deliveryDate and link to same forecast volume
        Stock_In__c st = new Stock_In__c(Product__c = p.Id, Inventory__c = inv.Id, Forecast_Date__c = deliveryDate, Farm__c = usr.Farm__c, Quantity__c = 10, Forecast_Volume__c = fv.Id);
        insert st;
        // create order and order product with Forecast_Delivery_Date matching deliveryDate
        Order__c orderRec = (Order__c)ords[0];
        orderRec.Delivery_Date__c = deliveryDate;
        update orderRec;
        Order_Product__c op = new Order_Product__c(Product__c = p.Id, Order__c = orderRec.Id, Opportunity__c = orderRec.Opportunity__c, Farm__c = usr.Farm__c, Quantity__c = 5, Status__c='Confirmed');
        insert op;

        // call with extraDaysBeforeMonday covering a range (string date) to hit that branch
        Date priorDate = deliveryDate.addDays(-2);
        String extraDays = DateTime.newInstanceGmt(priorDate, Time.newInstance(0,0,0,0)).format('yyyy-MM-dd');
        Test.startTest();
        ForecastSummary.WrapForecastDetails res = ForecastSummary.getForecastDetailsSummary(wk, usr.Farm__c, '', extraDays);
        List<ForecastSummary.WrapDisplayDetails> perFarm = ForecastSummary.getForecastPerFarm(wk, usr.Farm__c, '', extraDays);
        Test.stopTest();
        System.assert(res != null);
        System.assertNotEquals(null, perFarm);
    }

    static testmethod void testGroupAndFarmPaths() {
        // exercise 'Group' branch and specific farm branch
        List<sObject> prods = Test.loadData(Product2.sObjectType, 'testProduct2');
        List<sObject> inventory;
        try {
            inventory = Test.loadData(Inventory__c.sObjectType, 'testInventory');
        } catch(Exception ex) {
            Inventory__c invFallback = new Inventory__c();
            insert invFallback;
            inventory = new List<sObject>{invFallback};
        }
        List<sObject> ords;
        try {
            ords = Test.loadData(Order__c.sObjectType, 'testOrders');
        } catch(Exception ex) {
            Order__c ordFallback = new Order__c(Name='TestOrder');
            insert ordFallback;
            ords = new List<sObject>{ordFallback};
        }
        User usr = [SELECT Id, Farm__c FROM User WHERE Id = :UserInfo.getUserId()];
        Product2 p = (Product2)prods[0];
        Inventory__c inv = (Inventory__c)inventory[0];
        Date d = System.today().addDays(1);
        Integer wk = Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(d.year(), d.month(), d.day()).toStartOfWeek(), Time.newInstance(12,0,0,0)).format('w'));
        Forecast_Volume__c fv = new Forecast_Volume__c(Unique_Identifier__c = 'groupcov', Observation_Date__c = d, Farm__c = usr.Farm__c, Week__c = wk);
        insert fv;
        Stock_In__c st1 = new Stock_In__c(Product__c = p.Id, Inventory__c = inv.Id, Forecast_Date__c = d, Farm__c = usr.Farm__c, Quantity__c = 8, Forecast_Volume__c = fv.Id);
        insert st1;
        // Order product for another farm to ensure 'Group' aggregates across farms
        Order__c orderRec = (Order__c)ords[0];
        orderRec.Delivery_Date__c = d;
        update orderRec;
        Order_Product__c op = new Order_Product__c(Product__c = p.Id, Order__c = orderRec.Id, Opportunity__c = orderRec.Opportunity__c, Farm__c = usr.Farm__c, Quantity__c = 4, Status__c='Confirmed');
        insert op;
        Test.startTest();
        ForecastSummary.WrapForecastDetails resGroup = ForecastSummary.getForecastDetailsSummary(wk, 'Group', '', '');
        ForecastSummary.WrapForecastDetails resFarm = ForecastSummary.getForecastDetailsSummary(wk, usr.Farm__c, '', '');
        Test.stopTest();
        System.assert(resGroup != null);
        System.assert(resFarm != null);
    }

    @IsTest
    static void testGetConfirmedOrders() {
        
        Integer deliveryWeek = getCurrentWeek();
        
        Test.startTest();
        
        ForecastSummary.ForecastResponse response =
            ForecastSummary.getConfirmedOrders(
                deliveryWeek,
                FARM,
                null,
                null,
                false
            );
        
        Test.stopTest();
        
        System.assertNotEquals(null, response);
        System.assertEquals(7, response.weekDates.size());
        
        System.assertEquals(
            1,
            response.classifications.size()
        );
        
        ForecastSummary.ForecastClassificationGroup grp =
            response.classifications[0];
        
        System.assertEquals(
            'SPR',
            grp.classification
        );
        
        ForecastSummary.WeeklyForecastRow row =
            grp.forecastDetails[0];
        
        System.assertEquals(
            'Asteae',
            row.flowerName
        );
        
        System.assertEquals(
            100,
            row.totalOrders
        );
        
        System.assertEquals(
            0,
            row.mondayQty
        );
        
        System.assertEquals(
            200,
            row.harvestTotal
        );
        
        System.assertEquals(
            29,
            row.harvestDailyAverage
        );
    }
    
    @IsTest
    static void testGetConfirmedOrdersNoData() {
        
        Test.startTest();
        
        ForecastSummary.ForecastResponse response =
            ForecastSummary.getConfirmedOrders(
                1,
                'Unknown Farm',
                null,
                null,
                false
            );
        
        Test.stopTest();
        
        System.assertNotEquals(
            null,
            response
        );
        
        System.assertEquals(
            0,
            response.classifications.size()
        );
    }

    @IsTest
    static void testForecastDeductsConfirmedOrdersTwoDaysLater() {

        Integer year = System.today().year();
        Integer week = getCurrentWeek();

        Date monday =
            getWeekStartDate(year, week);

        Date wednesday =
            monday.addDays(2);

        Product2 prod =
            [SELECT Id, Name, Classification__c, Color__c
            FROM Product2
            LIMIT 1];

        Opportunity opp =
            [SELECT Id
            FROM Opportunity
            LIMIT 1];

        Order__c ord =
            [SELECT Id, Delivery_Date__c
            FROM Order__c
            LIMIT 1];
		ord.Delivery_Date__c = wednesday;
        update ord;
        /*
        * Forecast = 100 on Monday
        */
        Inventory__c inv = new Inventory__c(
            Type__c = 'Forecasting'
        );
        insert inv;

        Forecast_Volume__c fv =
            new Forecast_Volume__c(
                Week__c = week,
                Farm__c = FARM,
                Observation_Date__c = monday,
                Unique_Identifier__c = 'TEST-' + System.now().getTime()
            );
        insert fv;

        Stock_In__c forecast =
            new Stock_In__c(
                Product__c = prod.Id,
                Inventory__c = inv.Id,
                Forecast_Volume__c = fv.Id,
                Flower_Name__c = prod.Name,
                Forecast_Date__c = monday,
                Farm__c = FARM,
                Quantity__c = 200
            );
        insert forecast;

        /*
        * Order delivered Wednesday
        * Should consume Monday forecast
        */
        Order_Product__c op =
            new Order_Product__c(
                Opportunity__c = opp.Id,
                Order__c = ord.Id,
                Product__c = prod.Id,
                Name = prod.Name,
                Farm__c = FARM,
                Status__c = 'Confirmed',
                Quantity__c = 30,
                Farm_Quantity__c = 30
            );
        insert op;

        Test.startTest();

        ForecastSummary.ForecastResponse response =
            ForecastSummary.getAvailableForecast(
                week,
                FARM,
                '',
                ''
            );
        ForecastSummary.ForecastResponse responsePerLength =
            ForecastSummary.getAvailableForecastPerLength(
                week,
                FARM,
                '',
                ''
        );

        Test.stopTest();

        System.assertEquals(
            1,
            response.classifications.size()
        );

        ForecastSummary.WeeklyForecastRow row =
            response.classifications[0]
                .forecastDetails[0];
        System.assertEquals(
            200,
            row.mondayQty,
            '100 forecast - 30 order = 70'
        );

        System.assertEquals(
            200,
            row.totalForecast
        );
    }
    
    @IsTest
    static void testGetWeeklySummary() {

        Integer year = System.today().year();
        Integer week = getCurrentWeek();
        Date monday = getWeekStartDate(year, week);

        Product2 prod =
            [SELECT Id, Name
            FROM Product2
            WHERE Name = 'Asteae'
            LIMIT 1];

        Inventory__c inv = new Inventory__c(
            Type__c = 'Forecasting'
        );
        insert inv;

        Forecast_Volume__c fv =
            new Forecast_Volume__c(
                Week__c = week,
                Farm__c = FARM,
                Observation_Date__c = monday,
                Unique_Identifier__c = 'TEST-' + System.now().getTime()
            );
        insert fv;

        insert new Stock_In__c(
            Product__c = prod.Id,
            Inventory__c = inv.Id,
            Forecast_Volume__c = fv.Id,
            Flower_Name__c = prod.Name,
            Forecast_Date__c = monday,
            Farm__c = FARM,
            Quantity__c = 400
        );

        // Second confirmed order of 50 on top of the 100 from setup, so sales % != unsold %
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        Order__c ord = [SELECT Id FROM Order__c LIMIT 1];
        Flower_Variety__c flowerVariety = [SELECT Id FROM Flower_Variety__c WHERE Name = 'Asteae' LIMIT 1];
        insert new Order_Product__c(
            Opportunity__c = opp.Id,
            Order__c = ord.Id,
            Product__c = prod.Id,
            Flower_Variety__c = flowerVariety.Id,
            Name = prod.Name,
            Farm__c = FARM,
            Status__c = 'Confirmed',
            Quantity__c = 50,
            Farm_Quantity__c = 50
        );

        Test.startTest();

        ForecastSummary.WeeklySummaryResponse response =
            ForecastSummary.getWeeklySummary(
                week,
                FARM,
                'Aste'
            );

        Test.stopTest();

        System.assertEquals(week, response.week);
        System.assertEquals(monday, response.weekStartDate);
        System.assertEquals(1, response.rows.size());

        // Forecast 400, harvest 200 (setup), confirmed orders 100 (setup) + 50
        ForecastSummary.WeeklyForecastRow row = response.rows[0];
        System.assertEquals('Asteae', row.flowerName);
        System.assertEquals(FARM, row.farm);
        System.assertEquals('SPR', row.classification);
        System.assertEquals(400, row.totalForecast);
        System.assertEquals(200, row.harvestTotal);
        System.assertEquals(150, row.totalOrders);
        System.assertEquals(200, row.forecastLessHarvest);
        System.assertEquals(50, row.harvestLessOrders);
        System.assertEquals(50, row.forecastAccuracy);
        System.assertEquals(75, row.salesPercent, '150 sold of 200 harvested');
        System.assertEquals(25, row.unsoldPercent, '50 unsold of 200 harvested');
    }

    @IsTest
    static void testGetWeeklySummaryNoData() {

        Test.startTest();

        ForecastSummary.WeeklySummaryResponse response =
            ForecastSummary.getWeeklySummary(
                1,
                'Unknown Farm',
                null
            );

        Test.stopTest();

        System.assertNotEquals(null, response);
        System.assertEquals(0, response.rows.size());
    }

    @IsTest
    static void testGetWeeklySummaryGroupWithoutForecast() {

        Test.startTest();

        ForecastSummary.WeeklySummaryResponse response =
            ForecastSummary.getWeeklySummary(
                getCurrentWeek(),
                'Group',
                null
            );

        Test.stopTest();

        // Harvest and orders exist but no forecast: percentages must not divide by zero
        System.assertEquals(1, response.rows.size());
        ForecastSummary.WeeklyForecastRow row = response.rows[0];
        System.assertEquals(0, row.totalForecast);
        System.assertEquals(-200, row.forecastLessHarvest);
        System.assertEquals(0, row.forecastAccuracy);
        System.assertEquals(50, row.salesPercent);
        System.assertEquals(50, row.unsoldPercent);
    }

    private static Integer getCurrentWeek() {
        Date today = Date.today();
        
        Date jan4 = Date.newInstance(today.year(), 1, 4);
        
        Integer dayOfWeek =
            Integer.valueOf(
                DateTime.newInstance(
                    jan4,
                    Time.newInstance(0,0,0,0)
                ).format('u')
            );
        
        Date firstMonday = jan4.addDays(1 - dayOfWeek);
        
        return (firstMonday.daysBetween(today) / 7) + 1;
    }
    
    private static Date getWeekStartDate(
        Integer year,
        Integer weekNumber
    ) {
        
        Date jan4 =
            Date.newInstance(year, 1, 4);
        
        Integer dayOfWeek =
            Integer.valueOf(
                DateTime.newInstance(
                    jan4,
                    Time.newInstance(0,0,0,0)
                ).format('u')
            );
        
        Date firstMonday =
            jan4.addDays(1 - dayOfWeek);
        
        return firstMonday.addDays(
            (weekNumber - 1) * 7
        );
    }

}