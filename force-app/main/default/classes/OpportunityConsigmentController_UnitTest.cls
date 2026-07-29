@isTest
public class OpportunityConsigmentController_UnitTest {
    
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
        oppRecord.Consignment_Number__c = null;
        oppRecord.StageName = 'Ready for order';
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
        list<Opportunity> oppRecs = new list<Opportunity>();
        for(sObject oppObj:opp)
        {
            Opportunity oppRec= (Opportunity)oppObj;
            oppRec.Consignment_Number__c = null;
            oppRecs.add(oppRec);
        }
        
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
        checkRecursion.runOnce();
        Account accRec = (Account)accs[0];
        Opportunity oppRec = new Opportunity();
        oppRec.Name = 'Test';
        oppRec.StageName = 'Ready for order';
        oppRec.CloseDate = system.today();
        oppRec.Order_Status__c = 'Awaiting Farm Confirmation';
        oppRec.Delivery_Date__c = system.today();
        oppRec.AccountId = accRec.Id;
        oppRec.Consignment_Number__c = null;
        insert oppRec;
        
        update oppRecs;

    }
    

}