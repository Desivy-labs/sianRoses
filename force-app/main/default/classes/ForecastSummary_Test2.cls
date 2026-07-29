@isTest
public class ForecastSummary_Test2 {  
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
        //List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');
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
        system.debug('==========================================================>'+InsertOrderProd);
        insert InsertOrderProd;
        insert InsertOrderProd2;
        insert InsertOrderProd3;
        
        system.debug('==========================================================>'+[SELECT Id,Product__c,Product__r.Name,Flower_Variety__c,Delivery_Week__c,order__r.Delivery_date__c,Delivery_date__c,Forecast_Delivery_Week__c FROM Order_Product__c]);
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        system.debug('==========================================================>week'+week);
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        
        PageReference myVfPage = Page.ForecastSummaryDetailsPDF;
        Test.setCurrentPage(myVfPage);

        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm',String.valueOf(week));
        ForecastSummary fc = new ForecastSummary();
        
        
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
        //List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');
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
        system.debug('==========================================================>'+InsertOrderProd);
        insert InsertOrderProd;
        //insert InsertOrderProd2;
        //insert InsertOrderProd3;
        
        
        
        integer week2 =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        system.debug('==========================================================>week'+week2);
        ForecastSummary.getForecastDetailsSummary(week2,'Maasai');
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
        //List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');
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
        system.debug('==========================================================>'+InsertOrderProd);
        insert InsertOrderProd;
        //insert InsertOrderProd2;
        //insert InsertOrderProd3;
        
        system.debug('==========================================================>'+[SELECT Id,Product__c,Product__r.Name,Flower_Variety__c,Delivery_Week__c,order__r.Delivery_date__c,Delivery_date__c,Forecast_Delivery_Week__c FROM Order_Product__c]);
		integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        
        integer week2 =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay2).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        system.debug('==========================================================>week'+week2);
        ForecastSummary.getForecastDetailsSummary(week2,'Maasai');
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
        //List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');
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
        system.debug('==========================================================>'+InsertOrderProd);
        insert InsertOrderProd;
        //insert InsertOrderProd2;
        //insert InsertOrderProd3;
        
        system.debug('==========================================================>'+[SELECT Id,Product__c,Product__r.Name,Flower_Variety__c,Delivery_Week__c,order__r.Delivery_date__c,Delivery_date__c,Forecast_Delivery_Week__c FROM Order_Product__c]);
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        system.debug('==========================================================>week'+week);
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        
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
        //List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');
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
        system.debug('==========================================================>'+InsertOrderProd);
        insert InsertOrderProd;
        //insert InsertOrderProd2;
        //insert InsertOrderProd3;
        
        /*system.debug('==========================================================>'+[SELECT Id,Product__c,Product__r.Name,Flower_Variety__c,Delivery_Week__c,order__r.Delivery_date__c,Delivery_date__c,Forecast_Delivery_Week__c FROM Order_Product__c]);
		integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');*/
        
        integer week2 =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay2).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        system.debug('==========================================================>week'+week2);
        ForecastSummary.getForecastDetailsSummary(week2,'Maasai');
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
        //List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');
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
        
        
        system.debug('==========================================================>'+[SELECT Id,Product__c,Product__r.Name,Flower_Variety__c,Delivery_Week__c,order__r.Delivery_date__c,Delivery_date__c,Forecast_Delivery_Week__c FROM Order_Product__c]);
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        
        integer week2 =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay2).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        system.debug('==========================================================>week'+week2);
        ForecastSummary.getForecastDetailsSummary(week2,'Maasai');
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
        //List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');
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
        
        
        system.debug('==========================================================>'+[SELECT Id,Product__c,Product__r.Name,Flower_Variety__c,Delivery_Week__c,order__r.Delivery_date__c,Delivery_date__c,Forecast_Delivery_Week__c FROM Order_Product__c]);
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        
        integer week2 =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay2).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        system.debug('==========================================================>week'+week2);
        ForecastSummary.getForecastDetailsSummary(week2,'Maasai');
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
        //List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');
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
        
        
        system.debug('==========================================================>'+[SELECT Id,Product__c,Product__r.Name,Flower_Variety__c,Delivery_Week__c,order__r.Delivery_date__c,Delivery_date__c,Forecast_Delivery_Week__c FROM Order_Product__c]);
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        
        integer week2 =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay2).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        system.debug('==========================================================>week'+week2);
        ForecastSummary.getForecastDetailsSummary(week2,'Maasai');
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
        //List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');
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
        
        
        system.debug('==========================================================>'+[SELECT Id,Product__c,Product__r.Name,Flower_Variety__c,Delivery_Week__c,order__r.Delivery_date__c,Delivery_date__c,Forecast_Delivery_Week__c FROM Order_Product__c]);
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        
        integer week2 =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay2).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        system.debug('==========================================================>week'+week2);
        ForecastSummary.getForecastDetailsSummary(week2,'Maasai');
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
    static  flower_variety__c boxes()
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
    
   
    static set<String> prodIds  = new Set<String>();
    
    static void testLoadDataOrderProducts(Integer addDays) 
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
        //List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');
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
        
        Integer currentyear = system.today().addDays(addDays).year();
        Integer currentMonth = system.today().addDays(addDays).month();
        Integer currentDay = system.today().addDays(addDays).day()+addDays;
        Integer currentDay2 = system.today().addDays(addDays).day() + addDays;
        
        Forecast_Volume__c forecastVolum = new Forecast_Volume__c();
        forecastVolum.Unique_Identifier__c = String.valueOf(system.today()).replaceAll('-','')+'_'+usr.Farm__c;
        forecastVolum.Observation_Date__c = system.today().addDays(addDays);
        forecastVolum.Farm__c = usr.Farm__c;
        forecastVolum.Week__c = Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'))-1;
        insert forecastVolum;
        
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
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
      
            
            stck.Forecast_Date__c = system.today().addDays(addDays);
            stck.Forecast_Volume__c = forecastVolum.Id;               
            stckIns.add(stck);
            
            
        }
        
        update stckIns;
        
        
        stckIns[0].Farm__c='Maasai';
        stckIns[0].Product__c=prod[0].Id;
        stckIns[0].Forecast_Date__c = system.today().addDays(addDays);
        
        //update stckIns[0];
        
        update stckIns[0];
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
            ordrRec.Delivery_Date__c = system.today().addDays(addDays+2);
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
        ord.Delivery_Date__c = system.today().addDays(addDays+2);
        ord.ownerId = usr.Id;
        update ord;
        Id RecordTypeIdProd = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Variety').getRecordTypeId();
        Id RecordTypeIdConsumable = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Consumables').getRecordTypeId();
        list<Product2> updateProducts =  new list<Product2>();
        list<PriceBookEntry> updatePriceBookEntrys =  new list<PriceBookEntry>();
        
        map<Id,String> mapProductName = new map<Id,String>();
        map<Id,String> mapProductCode = new map<Id,String>();
        
        Set<Id> productIdTocheck = new Set <Id> ();
        Set<Id> pbeIdTocheck = new Set <Id> ();
        
        for(sObject prd:prod)
        {
            
            Product2 product=(Product2)prd;
            productIdTocheck.add(product.Id);
        }
        for (PriceBookEntry pbe  : [select id, product2Id  from PriceBookEntry where product2Id in:productIdTocheck ])
        {
            pbeIdTocheck.add(pbe.product2Id);
        }
        
        System.debug(pbeIdTocheck);
        
        for(sObject prd:prod)
        {
            
            Product2 product=(Product2)prd;
            System.debug('========================== System.debug(prodIds);===');
            System.debug(prodIds);   
            System.debug(product.Id);
            System.debug(!prodIds.contains(product.Id));
            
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
            System.debug(prodIds);
            
            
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
            System.debug('pbe ============='+pbe);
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
            System.debug(oppLnItm);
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
        
        System.debug('OPPORTUNITY PRODUCT ------');
        System.debug(insertOpplnItm);
        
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
        insert InsertOrderProd2;
        insert InsertOrderProd;
        System.debug('OPPORTUNITY PRODUCT ------');
        System.debug(InsertOrigOrd);
        System.debug(InsertOrderProd2);
        System.debug(InsertOrderProd);
        
        system.debug('==========================================================>'+InsertOrderProd);
        
        
        
    }
        
    
     static testmethod void testGetForecastSummaryWithGroup_1()
    {
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(-1).day(); 
         
        prodIds  = new Set<String>();
        Test.startTest();
        ForecastSummary_Test2.testLoadDataOrderProducts(-1);
           
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        system.debug('==========================================================>week'+week); 
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Group');
        ForecastSummary.getForecastDetailsSummary(week,'Group');
        ForecastSummary.getForecastSummary(week,'Group');
        Test.stopTest();
        
    }
    
    
    
    static testmethod void testGetForecastSummaryWithGroup_0()
    {
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().day();
         
        prodIds  = new Set<String>();
        Test.startTest();
        ForecastSummary_Test2.testLoadDataOrderProducts(0);
           
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        system.debug('==========================================================>week'+week); 
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Group');
        ForecastSummary.getForecastDetailsSummary(week,'Group');
        ForecastSummary.getForecastSummary(week,'Group');
        Test.stopTest();
        
    }
    
      
    static testmethod void testGetForecastSummaryWithGroup1()
    {
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(1).day(); 
         
        prodIds  = new Set<String>();
        Test.startTest();
         ForecastSummary_Test2.testLoadDataOrderProducts(1);
        
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        system.debug('==========================================================>week'+week); 
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Group');
        ForecastSummary.getForecastDetailsSummary(week,'Group');
        ForecastSummary.getForecastSummary(week,'Group');
        Test.stopTest();
        
    }
    
    static testmethod void testGetForecastSummaryWithGroup2()
    {
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(2).day(); 
         
        prodIds  = new Set<String>();
        Test.startTest();
        ForecastSummary_Test2.testLoadDataOrderProducts(2);
         
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        system.debug('==========================================================>week'+week); 
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Group');
        ForecastSummary.getForecastDetailsSummary(week,'Group');
        ForecastSummary.getForecastSummary(week,'Group');
        Test.stopTest();
        
    }


  
    static testmethod void testGetForecastSummaryWithGroup3()
    {
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(4).day(); 
         
        prodIds  = new Set<String>();
        Test.startTest();
        ForecastSummary_Test2.testLoadDataOrderProducts(3);
         
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        system.debug('==========================================================>week'+week); 
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Group');
        ForecastSummary.getForecastDetailsSummary(week,'Group');
        ForecastSummary.getForecastSummary(week,'Group');
        Test.stopTest();
        
    }    
    static testmethod void testGetForecastSummaryWithGroup4()
    {
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(4).day(); 
        
        prodIds  = new Set<String>();
        Test.startTest();
         
        ForecastSummary_Test2.testLoadDataOrderProducts(4);
  
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        system.debug('==========================================================>week'+week); 
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Group');
        ForecastSummary.getForecastDetailsSummary(week,'Group');
        ForecastSummary.getForecastSummary(week,'Group');
        Test.stopTest();
        
    }
    
      static testmethod void testGetForecastSummaryWithGroup5()
    {
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(5).day(); 
         
        prodIds  = new Set<String>();
        Test.startTest();
         
        ForecastSummary_Test2.testLoadDataOrderProducts(5);
  
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        system.debug('==========================================================>week'+week); 
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Group');
        ForecastSummary.getForecastDetailsSummary(week,'Group');
        ForecastSummary.getForecastSummary(week,'Group');
        Test.stopTest();
        
    }
    
      static testmethod void testGetForecastSummaryWithGroup6()
    {
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(6).day(); 
         
        prodIds  = new Set<String>();
        Test.startTest();
         
        ForecastSummary_Test2.testLoadDataOrderProducts(6);
  
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        system.debug('==========================================================>week'+week); 
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Group');
        ForecastSummary.getForecastDetailsSummary(week,'Group');
        ForecastSummary.getForecastSummary(week,'Group');
        Test.stopTest();
        
    }
    
    
          static testmethod void testGetForecastSummaryWithGroup7()
    {
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(7).day(); 
         
        prodIds  = new Set<String>();
        Test.startTest();
         
        ForecastSummary_Test2.testLoadDataOrderProducts(7);
  
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        system.debug('==========================================================>week'+week); 
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Group');
        ForecastSummary.getForecastDetailsSummary(week,'Group');
        ForecastSummary.getForecastSummary(week,'Group');
        Test.stopTest();
        
    }
    
              static testmethod void testGetForecastSummaryWithGroup8()
    {
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(8).day(); 
         
        prodIds  = new Set<String>();
        Test.startTest();
         
        ForecastSummary_Test2.testLoadDataOrderProducts(7);
  
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        system.debug('==========================================================>week'+week); 
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Group');
        ForecastSummary.getForecastDetailsSummary(week,'Group');
        ForecastSummary.getForecastSummary(week,'Group');
        Test.stopTest();
        
    }
    
    static testmethod void testGetForecastSummaryWithoutGroup_0()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().day();
        Integer currentDay2 = system.today().day();
        
        prodIds  = new Set<String>();        
        Test.startTest();
        
        ForecastSummary_Test2.testLoadDataOrderProducts(0);
         
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
    }
    
        static testmethod void testGetForecastSummaryWithoutGroup_1()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(1).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
        ForecastSummary_Test2.testLoadDataOrderProducts(1);
         
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
    }
    
    
    static testmethod void testGetForecastSummaryWithoutGroup_2()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(2).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
        
        ForecastSummary_Test2.testLoadDataOrderProducts(2);
         
         
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }


 
    
    static testmethod void testGetForecastSummaryWithoutGroup_3()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(3).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
        
        ForecastSummary_Test2.testLoadDataOrderProducts(3);
         
         
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }
        
    
    static testmethod void testGetForecastSummaryWithoutGroup_4()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(4).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
        
        ForecastSummary_Test2.testLoadDataOrderProducts(4);
 
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }
    
    static testmethod void testGetForecastSummaryWithoutGroup_5()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(5).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
        
         ForecastSummary_Test2.testLoadDataOrderProducts(5);
         
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }
    
    static testmethod void testGetForecastSummaryWithoutGroup_6()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(6).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
 
        ForecastSummary_Test2.testLoadDataOrderProducts(6);
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }
    
      static testmethod void testGetForecastSummaryWithoutGroup_7()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(7).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
 
        ForecastSummary_Test2.testLoadDataOrderProducts(7);
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }
    
    
  static testmethod void testGetForecastSummaryWithoutGroup_8()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(8).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
 
        ForecastSummary_Test2.testLoadDataOrderProducts(8);
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }    
    
    
      static testmethod void testGetForecastSummaryWithoutGroup_9()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(9).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
 
        ForecastSummary_Test2.testLoadDataOrderProducts(9);
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }
      static testmethod void testGetForecastSummaryWithoutGroup_10()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(10).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
 
        ForecastSummary_Test2.testLoadDataOrderProducts(10);
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }
      static testmethod void testGetForecastSummaryWithoutGroup_11()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(11).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
 
        ForecastSummary_Test2.testLoadDataOrderProducts(11);
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }
      static testmethod void testGetForecastSummaryWithoutGroup_12()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(12).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
 
        ForecastSummary_Test2.testLoadDataOrderProducts(12);
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }
      static testmethod void testGetForecastSummaryWithoutGroup_13()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(13).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
 
        ForecastSummary_Test2.testLoadDataOrderProducts(13);
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }
      static testmethod void testGetForecastSummaryWithoutGroup_14()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(14).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
 
        ForecastSummary_Test2.testLoadDataOrderProducts(14);
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }
      static testmethod void testGetForecastSummaryWithoutGroup_15()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(15).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
 
        ForecastSummary_Test2.testLoadDataOrderProducts(15);
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }
    static testmethod void testGetForecastSummaryWithoutGroup_16()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(16).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
 
        ForecastSummary_Test2.testLoadDataOrderProducts(16);
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }
    static testmethod void testGetForecastSummaryWithoutGroup_17()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(17).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
 
        ForecastSummary_Test2.testLoadDataOrderProducts(17);
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }
    
    static testmethod void testGetForecastSummaryWithoutGroup_18()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(18).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
 
        ForecastSummary_Test2.testLoadDataOrderProducts(18);
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }

	static testmethod void testGetForecastSummaryWithoutGroup_19()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(19).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
 
        ForecastSummary_Test2.testLoadDataOrderProducts(19);
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }
	static testmethod void testGetForecastSummaryWithoutGroup_20()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(20).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
 
        ForecastSummary_Test2.testLoadDataOrderProducts(20);
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }


      
    
      static testmethod void testGetForecastSummaryWithoutGroup_9_4()
    {       
        Integer currentyear = system.today().year();
        Integer currentMonth = system.today().month();
        Integer currentDay = system.today().addDays(2).day(); 
         
        prodIds  = new Set<String>();        
        Test.startTest();
        
 
        ForecastSummary_Test2.testLoadDataOrderProducts(4);
        
        
        integer week =Integer.valueOf(DateTime.newInstanceGmt(Date.newInstance(currentyear, currentMonth, currentDay).toStartOfWeek(), Time.NewInstance(12,0,0,0)).format('w'));
        system.debug('==========================================================>week'+week);
        
        ForecastSummary fc = new ForecastSummary();
        ApexPages.currentPage().getParameters().put('selectedWeek',String.valueOf(week));
        ApexPages.currentPage().getParameters().put('selectedFarm','Maasai');
        system.debug('==========================================================>week'+week);   
        ForecastSummary.getForecastSummary(week,'Maasai');
        ForecastSummary.getForecastDetailsSummary(week,'Maasai');
        Test.stopTest();
        
        
        
    }
    
}