@isTest
public class OrderManagementController_Unit_Test 
{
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
       /*List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');*/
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
        list<Number_Of_Boxes__c> nobs = new list<Number_Of_Boxes__c>();
        for(sObject ord:ords)
        {
            Order__c ordrRec = (Order__c)ord;
            
            Number_Of_Boxes__c nob = new Number_Of_Boxes__c();
            nob.Boxes__c = 10;
            nob.Opportunity__c = ordrRec.Opportunity__c;
            nob.Order__c = ordrRec.Id;
            nobs.add(nob);
            mapOppOrder.put(ordrRec.Opportunity__c,ordrRec.Id );
        }
        insert nobs;
        map<Id,Id> mapNumberOfBoxes = new map<Id,Id>(); 
        for(Number_Of_Boxes__c nob:nobs)
        {
            mapNumberOfBoxes.put(nob.Order__c, nob.Id);
        }
        Order__c ord = [SELECT Id,ownerid, owner.Email FROM Order__c where Id =:mapOppOrder.get(oppRecord.Id) ];
        ord.ownerId = usr.Id;
        //ord.Auction__c = true;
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
        for(sObject prd:prod)
        {
            Product2 product=(Product2)prd;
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
        for(sObject fvObj:flowerVariety)
        {
            Flower_Variety__c fv = (Flower_Variety__c)fvObj;
            mapFlowervarietyId.put(fv.Product__c, fv.Id); 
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
         system.debug('+==================================>'+ord);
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
            orgOrd.Name = oppln.Name;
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
            OrdProd.Name = oppln.Name;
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
            ordProd.Number_Of_Boxes__c = mapNumberOfBoxes.get(mapOppOrder.get(oppln.OpportunityId));
            InsertOrderProd.add(ordProd);
            
            
            Order_Product__c OrdProd2 = new Order_Product__c();
            OrdProd2.Opportunity__c = oppln.OpportunityId;
            OrdProd2.Opportunity_Product_Id__c = oppln.Id;
            OrdProd2.Order__c = mapOppOrder.get(oppln.OpportunityId);
            OrdProd2.Bunching__c = oppln.Bunching__c;
            OrdProd2.Boxes__c = 3;
            OrdProd2.Farm__c = 'Equator';
            OrdProd2.Name = oppln.Name;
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
            ordProd2.Number_Of_Boxes__c = mapNumberOfBoxes.get(mapOppOrder.get(oppln.OpportunityId));
            InsertOrderProd2.add(OrdProd2); 
            
            Order_Product__c OrdProd3 = new Order_Product__c();
            OrdProd3.Opportunity__c = oppln.OpportunityId;
            OrdProd3.Opportunity_Product_Id__c = oppln.Id;
            OrdProd3.Order__c = mapOppOrder.get(oppln.OpportunityId);
            OrdProd3.Bunching__c = oppln.Bunching__c;
            OrdProd3.Boxes__c = 3;
            OrdProd3.Farm__c = 'Agriflora';
            OrdProd3.Name = oppln.Name;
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
        
         for(Order_Product__C ordprd:InsertOrderProd)
         {
             ordprd.Farm_Quantity__c = 300;
         }
        
       	update InsertOrderProd;
         
        system.runAs(usr)
        {
            Test.startTest();
            //Ordermanagement
            orderManagementController.getOpportunity(oppRecord.Id);
            orderManagementController.getOpportunityProduct(oppRecord.Id);
            orderManagementController.updateOpportunity(oppRecord);
            orderManagementController.createOriginalOrder(InsertOrigOrd,'General');
            
            orderManagementController.updateOrder(ordRecord);
            orderManagementController.createOrder(ordRecord);
            orderManagementController.updateOrderProducts(InsertOrderProd, mapOppOrder.get(oppRecord.Id ));
            orderManagementController.createOrderProducts(InsertOrderProd, ord.Id,String.valueOf(system.today()));
            orderManagementController.getOriginalOrderProduct(oppRecord.Id);
            orderManagementController.getOrderProduct(mapOppOrder.get(oppRecord.Id ),'', oppRecord.Id, String.valueOf(system.today()));
            orderManagementController.getOrderProdFarm();
            orderManagementController.getOriginalOrderProdPerFarm('',oppRecord.Id,'',String.valueOf(system.today()));
            orderManagementController.getOrder( mapOppOrder.get(oppRecord.Id ), '');
            //orderManagementController.getOrder( '', oppRecord.Id );
            orderManagementController.fetchAccount('APH SVENKA AB TOP-FS');
            orderManagementController.fetchFreightAgent('Morgan Freight','');
            orderManagementController.getCurrentStockInColdRoom(inv.Id,inv.Product__c);
            orderManagementController.getCurrentStockInForecast(inv.Id,String.valueOf(system.today()));
            orderManagementController.weekOfMonth(system.today());
            orderManagementController.getNamespacePrefix();
            orderManagementController.getOrganizationDetails();
            
            //Clone Opportunity 
            system.debug('Opportunity===========================================>'+oppRecord);
            ApexPages.StandardController sc = new ApexPages.StandardController(oppRecord);
        	CloneOpportunityWithProducts ch = new CloneOpportunityWithProducts(sc);
            PageReference pageRef = Page.CloneOpportunityWithProducts;
            pageRef.getParameters().put('id', oppRecord.Id);
			Test.setCurrentPage(pageRef);
            ch.CloneOpportunity();
            
            //Order Status Class
            OrderClass.getAllOrders('HQ confirmation','');
           
            //order Analysis
            //
            OrderAnalytics.getOrdersList();
            
            orderManagementController.fetchFarmVarietyDetails('Marisa','Maasai', '',pricebookIds,'EURO');
            test.stopTest();
        }
      
        
        
        //system.debug('PriceBook============================>'+freight);
        //system.debug('Opportunity============================>'+opp);
        //Verify that all test data were created
        //System.assert(accs.size() == 8);
        //System.assert(conts.size() == 10);
        //System.assert(priceBook.size() == 10);
        // System.assert(freight.size() == 10);
        
    }
    static testmethod void testFlowerVarietyLoadData() 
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
       /*List<sObject> harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest');*/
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
        list<Number_Of_Boxes__c> nobs = new list<Number_Of_Boxes__c>();
        list<Order__c> orders = new list<Order__c>();
        for(sObject ord:ords)
        {
            Order__c ordrRec = (Order__c)ord;
            ordrRec.Status__c = 'Fully Confirmed';
            ordrRec.Delivery_Date__c = system.today();
            orders.add(ordrRec);
            Number_Of_Boxes__c nob = new Number_Of_Boxes__c();
            nob.Boxes__c = 10;
            nob.Opportunity__c = ordrRec.Opportunity__c;
            nob.Order__c = ordrRec.Id;
            nobs.add(nob);
            //mapOppOrder.put(ordrRec.Opportunity__c,ordrRec.Id );
        }
        update orders;
        insert nobs;
        for(Order__c ord:orders)
        {
            mapOppOrder.put(ord.Opportunity__c,ord.Id );
        }
        map<Id,Id> mapNumberOfBoxes = new map<Id,Id>(); 
        for(Number_Of_Boxes__c nob:nobs)
        {
            mapNumberOfBoxes.put(nob.Order__c, nob.Id);
        }
        Order__c ord = [SELECT Id,ownerid, owner.Email FROM Order__c where Id =:mapOppOrder.get(oppRecord.Id) ];
        ord.ownerId = usr.Id;
        //ord.Auction__c = true;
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
        for(sObject prd:prod)
        {
            Product2 product=(Product2)prd;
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
        for(sObject fvObj:flowerVariety)
        {
            Flower_Variety__c fv = (Flower_Variety__c)fvObj;
            mapFlowervarietyId.put(fv.Product__c, fv.Id); 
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
         system.debug('+==================================>'+ord);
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
            orgOrd.Name = oppln.Name;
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
            OrdProd.Name = oppln.Name;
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
            ordProd.Number_Of_Boxes__c = mapNumberOfBoxes.get(mapOppOrder.get(oppln.OpportunityId));
            InsertOrderProd.add(ordProd);
            
            
            Order_Product__c OrdProd2 = new Order_Product__c();
            OrdProd2.Opportunity__c = oppln.OpportunityId;
            OrdProd2.Opportunity_Product_Id__c = oppln.Id;
            OrdProd2.Order__c = mapOppOrder.get(oppln.OpportunityId);
            OrdProd2.Bunching__c = oppln.Bunching__c;
            OrdProd2.Boxes__c = 3;
            OrdProd2.Farm__c = 'Equator';
            OrdProd2.Name = oppln.Name;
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
            ordProd2.Number_Of_Boxes__c = mapNumberOfBoxes.get(mapOppOrder.get(oppln.OpportunityId));
            InsertOrderProd2.add(OrdProd2); 
            
            Order_Product__c OrdProd3 = new Order_Product__c();
            OrdProd3.Opportunity__c = oppln.OpportunityId;
            OrdProd3.Opportunity_Product_Id__c = oppln.Id;
            OrdProd3.Order__c = mapOppOrder.get(oppln.OpportunityId);
            OrdProd3.Bunching__c = oppln.Bunching__c;
            OrdProd3.Boxes__c = 3;
            OrdProd3.Farm__c = 'Agriflora';
            OrdProd3.Name = oppln.Name;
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
        
         for(Order_Product__C ordprd:InsertOrderProd)
         {
             ordprd.Farm_Quantity__c = 300;
         }
        
       	update InsertOrderProd;
         
        system.runAs(usr)
        {
            Test.startTest();
            //Ordermanagement
           
            
            orderManagementController.fetchFarmVarietyDetails('Shivani 35','Maasai', '',pricebookIds,'EUR');
            orderManagementController.fetchPickValue('Family__c','Farm_variety__c');
            orderManagementController.fetchPricebooks('', oppRecord.Id);
            orderManagementController.fetchOpportunityProdOrderProd(oppRecord.Id);
            orderManagementController.createOpportunityProduct(jsonstring2(InsertOrderProd,InsertOrderProd2,InsertOrderProd3),jsonstring3(InsertOrderProd,InsertOrigOrd),ord.Id, oppRecord.Id, oppRecord);
            String OrdJson = jsonstring2(InsertOrderProd,InsertOrderProd2,InsertOrderProd3);
            list<orderManagementController.WrapCustomerOrder> customerOrderDetails = (list<orderManagementController.WrapCustomerOrder>)JSON.deserialize(jsonstring2(InsertOrderProd,InsertOrderProd2,InsertOrderProd3), list<orderManagementController.WrapCustomerOrder>.class);
            orderManagementController.populateLookupDetails(customerOrderDetails);
            OrderClass.getAllOrders('Fully Confirmed','Maasai');
            test.stopTest();
        }
      
        
        
        //system.debug('PriceBook============================>'+freight);
        //system.debug('Opportunity============================>'+opp);
        //Verify that all test data were created
        //System.assert(accs.size() == 8);
        //System.assert(conts.size() == 10);
        //System.assert(priceBook.size() == 10);
        // System.assert(freight.size() == 10);
        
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
    static  string jsonstring2(list<Order_Product__c> OrderProd,list<Order_Product__c> OrderProd2,list<Order_Product__c> OrderProd3)
    {
        string json = '[{"Boxes":1,"Bunching":10,"FarmName":"Agriflora","Name":"Madam Red 35","OpportunityProductId":"'+OrderProd[0].Opportunity_Product_Id__c+'","OrderProductId":"'+OrderProd[0].Id+'","PackRate":240,"SalesPrices":0,"TotalStems":0,"ProductId":"'+OrderProd[0].Product__c+'","FarmVarietyId":"a0B0E000002IJnkUAG","FlowerId":"'+OrderProd[0].Flower_Variety__c+'"},'+
        '{"Boxes":1,"Bunching":10,"FarmName":"Equator","Name":"Madam Red 35","OpportunityProductId":"'+OrderProd2[0].Opportunity_Product_Id__c+'","OrderProductId":"'+OrderProd2[0].Id+'","PackRate":240,"SalesPrices":0,"TotalStems":0,"ProductId":"'+OrderProd2[0].Product__c+'","FarmVarietyId":"a0B0E000002IJYQUA4","FlowerId":"'+OrderProd2[0].Flower_Variety__c+'"},'+
        '{"Boxes":1,"Bunching":10,"FarmName":"Maasai","Name":"Madam Red 35","OpportunityProductId":"'+OrderProd3[0].Opportunity_Product_Id__c+'","OrderProductId":"'+OrderProd3[0].Id+'","PackRate":240,"SalesPrices":0,"TotalStems":200,"ProductId":"'+OrderProd3[0].Product__c+'","FarmVarietyId":"a0B0E000002IKAhUAO","FlowerId":"'+OrderProd3[0].Flower_Variety__c+'"}]';
        return json;
    }
    static  string jsonstring3(list<Order_Product__c> OrderProd,list<Original_Order__c> originalOrder) 
    {
        String json = '[{"oppProd":{"Id":"'+OrderProd[0].Opportunity_Product_Id__c+'","PricebookEntryId":"01u0E00000DToBiQAL","UnitPrice":0,"Product2Id":"'+OrderProd[0].Product__c+'","Quantity":200,"Bunching__c":10,"OpportunityId":"0060E00000Yj1ZKQAZ","ProductCode":"RO960035"},'+
            '"orderProds":[{"Boxes":1,"Bunching":10,"FarmName":"Agriflora","Name":"Madam Red 35","OpportunityProductId":"'+OrderProd[0].Opportunity_Product_Id__c+'","OrderProductId":"'+OrderProd[0].Id+'","PackRate":240,"SalesPrices":0,"TotalStems":0,"ProductId":"'+OrderProd[0].Product__c+'","FarmVarietyId":"a0B0E000002IJnkUAG","FlowerId":"'+OrderProd[0].Flower_Variety__c+'"},'+
        '{"Boxes":1,"Bunching":10,"FarmName":"Equator","Name":"Madam Red 35","OpportunityProductId":"'+OrderProd[0].Opportunity_Product_Id__c+'","OrderProductId":"a070E00000D1FsPQAV","PackRate":240,"SalesPrices":0,"TotalStems":0,"ProductId":"'+OrderProd[0].Product__c+'","FarmVarietyId":"a0B0E000002IJYQUA4","FlowerId":"'+OrderProd[0].Flower_Variety__c+'"},'+
        '{"Boxes":1,"Bunching":10,"FarmName":"Maasai","Name":"Madam Red 35","OpportunityProductId":"'+OrderProd[0].Opportunity_Product_Id__c+'","OrderProductId":"a070E00000D1FsRQAV","PackRate":240,"SalesPrices":0,"TotalStems":200,"ProductId":"'+OrderProd[0].Product__c+'","FarmVarietyId":"a0B0E000002IKAhUAO","FlowerId":"'+OrderProd[0].Flower_Variety__c+'"}],'+
            '"originalOrder":{"Id":"'+originalOrder[0].Id+'","Name":"Madam Red 35","Bunching__c":10,"Flower_Variety__c":"'+OrderProd[0].Flower_Variety__c+'","Opportunity__c":"0060E00000Yj1ZKQAZ","Opportunity_Product_Id__c":"00k0E000005gbLpQAI","OpportunityId__c":"0060E00000Yj1ZKQAZ","Pack_rates__c":240,"Product__c":"'+OrderProd[0].Product__c+'","Productid__c":"'+OrderProd[0].Product__c+'","Quantity__c":200,"UnitPrice__c":0}}]';
    	return json;
    }
}