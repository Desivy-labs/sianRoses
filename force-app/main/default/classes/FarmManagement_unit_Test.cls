@isTest
public class FarmManagement_unit_Test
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
                stckIns.add(stck);
            }
        }
        update stckIns;
        Opportunity oppRecord = (Opportunity)opp[0];
        oppRecord.Pricebook2Id = pricebookIds;
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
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
            updateProducts.add(product);

            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds;
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            prcbkenty.Unique_Identifier__c = product.ProductCode+'_'+pricebookIds+'_'+product.CurrencyIsoCode;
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
            system.debug('==========================>'+fv);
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


        Pricebook2 pricebk = new Pricebook2();
        pricebk.IsActive = true;
        pricebk.Name = accCustomerCode.get(oppRecord.AccountId);
        pricebk.Unique_Identifier__c = accCustomerCode.get(oppRecord.AccountId);
        insert pricebk;

        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;


        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;

        PriceBookEntry  prcbkenty2 = new PriceBookEntry();
        prcbkenty2.IsActive = true;
        prcbkenty2.Pricebook2Id = pricebk.Id;
        prcbkenty2.Product2Id = updateProducts[0].Id;
        prcbkenty2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty2.UnitPrice = 1;
        prcbkenty2.Unique_Identifier__c = updateProducts[0].ProductCode+'_'+accCustomerCode.get(oppRecord.AccountId)+'_'+updateProducts[0].CurrencyIsoCode;
        insert prcbkenty2;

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
                if(mapFlowervarietyId.containsKey(oppln.Product2Id))
                {
                    OrdProd.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
                }

                OrdProd.Productid__c =  oppln.Product2Id;
                OrdProd.Length__c = oppln.Length__c;
                ordProd.Pack_rates__c = oppln.Pack_rates__c;
                ordProd.Quantity__c = 3000;
                ordProd.Farm_Quantity__c = 3000;
                ordProd.Status__c = 'Confirmed';
                ordProd.Processing_Status__c='Packed';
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
                ordProd2.Processing_Status__c='Packed';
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


        system.runAs(usr)
        {
            Test.startTest();


            //Farm management


            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Confirmed', mapOppOrder.get(oppRecord.Id ), 'APH SVENKA AB TOP-FS','');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Partial', mapOppOrder.get(oppRecord.Id ), 'APH SVENKA AB TOP-FS','');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Partial', mapOppOrder.get(oppRecord.Id ), null,'');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,null, mapOppOrder.get(oppRecord.Id ), null,'');


            //farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()), null,'Partial', mapOppOrder.get(oppRecord.Id ), null,'');
            //farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()), null,null, mapOppOrder.get(oppRecord.Id ), null,'');

            /*farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),null, null, 'APH SVENKA AB TOP-FS');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),'Confirmed', null, 'APH SVENKA AB TOP-FS');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),'Partial', null, 'APH SVENKA AB TOP-FS');
            
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),null, null, null);
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),'Confirmed', null,null);
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),'Partial', null,null);*/


            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,null, null, 'APH SVENKA AB TOP-FS');
            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Confirmed', null, 'APH SVENKA AB TOP-FS');
            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Partial', null, 'APH SVENKA AB TOP-FS');

            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,null, null, null);
            // farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Confirmed', null, null);
            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Partial', null, null);
            //farmOrderManagment.getOrderProductPerFarm('', '','Confirmed', mapOppOrder.get(oppRecord.Id ), '');
            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),  String.valueOf(system.today()),'', null, '');
            //
            farmOrderManagment.updateOrderProducts(InsertOrderProd,String.valueOf(system.today()),String.valueOf(system.today()),'Confirmed','Confirmed');
            list<Order_Product__c> emptyOrderProduct = new list<Order_Product__c>();


            //farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd[0],String.valueOf(system.today()),jsonString(InsertOrderProd),10,'Mixed');
            //farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd[0],String.valueOf(system.today()),jsonRainbowString(InsertOrderProd),10,'Rainbow');

            //farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd2[0],String.valueOf(system.today()),jsonString(),10,'Mixed');
            farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd2[0],String.valueOf(system.today()),jsonRainbowString(InsertOrderProd2),10,'Rainbow');
            farmOrderManagment.fetchOtherFarmOrders(String.valueOf(system.today()),mapOppOrder.get(oppRecord.Id ),'Florida40');
            farmOrderManagment.updateOrderProductComment(InsertOrderProd[0]);
            Order_Product__c emptyOrdProd = new Order_Product__c();
            farmOrderManagment.updateOrderProductComment(emptyOrdProd);
            farmOrderManagment.fetchInventory('');
            farmOrderManagment.fetchFlowerVariety(null, null,'Marina Locals',string.valueOf(system.today()));
            farmOrderManagment.fetchFlowerVariety(100, null,'Marina Locals',string.valueOf(system.today()));
            farmOrderManagment.populateLookupField(farmOrderManagment.fetchFlowerVariety(100, null,'Marina Locals',string.valueOf(system.today())),String.valueOf(system.today()));
            farmOrderManagment.fetchMixedRainbowRecords(mapOppOrder.get(insertOpplnItm[0].OpportunityId), insertOpplnItm[0].OpportunityId,'3', String.valueOf(system.today()));
            farmOrderManagment.createOrderOppProduct(invntList,InsertOrderProd[0]);
            farmOrderManagment.userInfo();
            farmOrderManagment.getforecastedStock(Forcastinv.Id,String.valueOf(system.today()));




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
    static testmethod void testLoadData12()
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
                stckIns.add(stck);
            }
        }
        update stckIns;
        Opportunity oppRecord = (Opportunity)opp[0];
        oppRecord.Pricebook2Id = pricebookIds;
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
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
            updateProducts.add(product);

            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds;
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            prcbkenty.Unique_Identifier__c = product.ProductCode+'_'+pricebookIds+'_'+product.CurrencyIsoCode;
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
            system.debug('==========================>'+fv);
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


        Pricebook2 pricebk = new Pricebook2();
        pricebk.IsActive = true;
        pricebk.Name = accCustomerCode.get(oppRecord.AccountId);
        pricebk.Unique_Identifier__c = accCustomerCode.get(oppRecord.AccountId);
        insert pricebk;

        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;


        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;

        PriceBookEntry  prcbkenty2 = new PriceBookEntry();
        prcbkenty2.IsActive = true;
        prcbkenty2.Pricebook2Id = pricebk.Id;
        prcbkenty2.Product2Id = updateProducts[0].Id;
        prcbkenty2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty2.UnitPrice = 1;
        prcbkenty2.Unique_Identifier__c = updateProducts[0].ProductCode+'_'+accCustomerCode.get(oppRecord.AccountId)+'_'+updateProducts[0].CurrencyIsoCode;
        insert prcbkenty2;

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
                if(mapFlowervarietyId.containsKey(oppln.Product2Id))
                {
                    OrdProd.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
                }

                OrdProd.Productid__c =  oppln.Product2Id;
                OrdProd.Length__c = oppln.Length__c;
                ordProd.Pack_rates__c = oppln.Pack_rates__c;
                ordProd.Quantity__c = 3000;
                ordProd.Farm_Quantity__c = 3000;
                ordProd.Status__c = 'Confirmed';
                ordProd.Processing_Status__c='Awaiting Delivery';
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
                OrdProd2.Status__c = '';
                OrdProd2.Processing_Status__c='Awaiting Delivery';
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


        system.runAs(usr)
        {
            Test.startTest();


            //Farm management


            Decimal sumBoxes=farmOrderManagment.getFulfilledBoxesPerFarm('Maasai');
            //System.assertEquals(0,sumBoxes);
            sumBoxes=farmOrderManagment.getFulfilledBoxesPerFarm('Group');

            ConfirmedAndFullfilledBoxesEmailAlert.dailyConfirmedAndFullfilledBoxesPerFarm();
            //System.assertEquals(0,sumBoxes);
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'', mapOppOrder.get(oppRecord.Id ), 'APH SVENKA AB TOP-FS','Group');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'', mapOppOrder.get(oppRecord.Id ), 'APH SVENKA AB TOP-FS','Maasai');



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
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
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
            updateProducts.add(product);

            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds;
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            prcbkenty.Unique_Identifier__c = product.ProductCode+'_'+pricebookIds+'_'+product.CurrencyIsoCode;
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
            system.debug('==========================>'+fv);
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


        Pricebook2 pricebk = new Pricebook2();
        pricebk.IsActive = true;
        pricebk.Name = accCustomerCode.get(oppRecord.AccountId);
        pricebk.Unique_Identifier__c = accCustomerCode.get(oppRecord.AccountId);
        insert pricebk;

        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;


        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;

        PriceBookEntry  prcbkenty2 = new PriceBookEntry();
        prcbkenty2.IsActive = true;
        prcbkenty2.Pricebook2Id = pricebk.Id;
        prcbkenty2.Product2Id = updateProducts[0].Id;
        prcbkenty2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty2.UnitPrice = 1;
        prcbkenty2.Unique_Identifier__c = updateProducts[0].ProductCode+'_'+accCustomerCode.get(oppRecord.AccountId)+'_'+updateProducts[0].CurrencyIsoCode;
        insert prcbkenty2;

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
                if(mapFlowervarietyId.containsKey(oppln.Product2Id))
                {
                    OrdProd.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
                }

                OrdProd.Productid__c =  oppln.Product2Id;
                OrdProd.Length__c = oppln.Length__c;
                ordProd.Pack_rates__c = oppln.Pack_rates__c;
                ordProd.Quantity__c = 3000;
                ordProd.Farm_Quantity__c = 3000;
                ordProd.Status__c = 'Confirmed';
                ordProd.Processing_Status__c='Packed';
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
                ordProd2.Processing_Status__c='Packed';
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


        system.runAs(usr)
        {
            Test.startTest();


            //Farm management
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Confirmed', mapOppOrder.get(oppRecord.Id ), 'APH SVENKA AB TOP-FS','Group');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Partial', mapOppOrder.get(oppRecord.Id ), null,'');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,null, mapOppOrder.get(oppRecord.Id ), null,'');



            //farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()), null,'Partial', mapOppOrder.get(oppRecord.Id ), null,'');
            //farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()), null,null, mapOppOrder.get(oppRecord.Id ), null,'');

            /*farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),null, null, 'APH SVENKA AB TOP-FS');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),'Confirmed', null, 'APH SVENKA AB TOP-FS');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),'Partial', null, 'APH SVENKA AB TOP-FS');

            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),null, null, null);
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),'Confirmed', null,null);
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),'Partial', null,null);*/


            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,null, null, 'APH SVENKA AB TOP-FS');
            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Confirmed', null, 'APH SVENKA AB TOP-FS');
            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Partial', null, 'APH SVENKA AB TOP-FS');

            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,null, null, null);
            // farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Confirmed', null, null);
            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Partial', null, null);
            //farmOrderManagment.getOrderProductPerFarm('', '','Confirmed', mapOppOrder.get(oppRecord.Id ), '');
            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),  String.valueOf(system.today()),'', null, '');
            //
            farmOrderManagment.updateOrderProducts(InsertOrderProd,String.valueOf(system.today()),String.valueOf(system.today()),'Confirmed','Confirmed');
            list<Order_Product__c> emptyOrderProduct = new list<Order_Product__c>();


            //farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd[0],String.valueOf(system.today()),jsonString(InsertOrderProd),10,'Mixed');
            //farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd[0],String.valueOf(system.today()),jsonRainbowString(InsertOrderProd),10,'Rainbow');

            //farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd2[0],String.valueOf(system.today()),jsonString(),10,'Mixed');
            farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd2[0],String.valueOf(system.today()),jsonRainbowString(InsertOrderProd2),10,'Rainbow');
            farmOrderManagment.fetchOtherFarmOrders(String.valueOf(system.today()),mapOppOrder.get(oppRecord.Id ),'Florida40');
            farmOrderManagment.updateOrderProductComment(InsertOrderProd[0]);
            Order_Product__c emptyOrdProd = new Order_Product__c();
            farmOrderManagment.updateOrderProductComment(emptyOrdProd);
            farmOrderManagment.fetchInventory('');
            farmOrderManagment.fetchFlowerVariety(null, null,'Marina Locals',string.valueOf(system.today()));
            farmOrderManagment.fetchFlowerVariety(100, null,'Marina Locals',string.valueOf(system.today()));
            farmOrderManagment.populateLookupField(farmOrderManagment.fetchFlowerVariety(100, null,'Marina Locals',string.valueOf(system.today())),String.valueOf(system.today()));
            farmOrderManagment.fetchMixedRainbowRecords(mapOppOrder.get(insertOpplnItm[0].OpportunityId), insertOpplnItm[0].OpportunityId,'3', String.valueOf(system.today()));
            farmOrderManagment.createOrderOppProduct(invntList,InsertOrderProd[0]);
            farmOrderManagment.userInfo();
            farmOrderManagment.getforecastedStock(Forcastinv.Id,String.valueOf(system.today()));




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

    static testmethod void testLoadData30()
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
                stckIns.add(stck);
            }
        }
        update stckIns;
        Opportunity oppRecord = (Opportunity)opp[0];
        oppRecord.Pricebook2Id = pricebookIds;
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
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
            updateProducts.add(product);

            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds;
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            prcbkenty.Unique_Identifier__c = product.ProductCode+'_'+pricebookIds+'_'+product.CurrencyIsoCode;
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
            system.debug('==========================>'+fv);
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


        Pricebook2 pricebk = new Pricebook2();
        pricebk.IsActive = true;
        pricebk.Name = accCustomerCode.get(oppRecord.AccountId);
        pricebk.Unique_Identifier__c = accCustomerCode.get(oppRecord.AccountId);
        insert pricebk;

        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;


        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;

        PriceBookEntry  prcbkenty2 = new PriceBookEntry();
        prcbkenty2.IsActive = true;
        prcbkenty2.Pricebook2Id = pricebk.Id;
        prcbkenty2.Product2Id = updateProducts[0].Id;
        prcbkenty2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty2.UnitPrice = 1;
        prcbkenty2.Unique_Identifier__c = updateProducts[0].ProductCode+'_'+accCustomerCode.get(oppRecord.AccountId)+'_'+updateProducts[0].CurrencyIsoCode;
        insert prcbkenty2;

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
                if(mapFlowervarietyId.containsKey(oppln.Product2Id))
                {
                    OrdProd.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
                }

                OrdProd.Productid__c =  oppln.Product2Id;
                OrdProd.Length__c = oppln.Length__c;
                ordProd.Pack_rates__c = oppln.Pack_rates__c;
                ordProd.Quantity__c = 3000;
                ordProd.Farm_Quantity__c = 3000;
                ordProd.Status__c = 'Confirmed';
                ordProd.Processing_Status__c='Packed';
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
                ordProd2.Processing_Status__c='Packed';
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


        system.runAs(usr)
        {
            Test.startTest();


            //Farm management
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Confirmed', mapOppOrder.get(oppRecord.Id ), 'APH SVENKA AB TOP-FS','Group');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Partial', mapOppOrder.get(oppRecord.Id ), null,'');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,null, mapOppOrder.get(oppRecord.Id ), null,'');



            //farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()), null,'Partial', mapOppOrder.get(oppRecord.Id ), null,'');
            //farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()), null,null, mapOppOrder.get(oppRecord.Id ), null,'');

            /*farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),null, null, 'APH SVENKA AB TOP-FS');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),'Confirmed', null, 'APH SVENKA AB TOP-FS');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),'Partial', null, 'APH SVENKA AB TOP-FS');

            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),null, null, null);
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),'Confirmed', null,null);
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), String.valueOf(system.today()),'Partial', null,null);*/


            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,null, null, 'APH SVENKA AB TOP-FS');
            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Confirmed', null, 'APH SVENKA AB TOP-FS');
            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Partial', null, 'APH SVENKA AB TOP-FS');

            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,null, null, null);
            // farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Confirmed', null, null);
            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()), null,'Partial', null, null);
            //farmOrderManagment.getOrderProductPerFarm('', '','Confirmed', mapOppOrder.get(oppRecord.Id ), '');
            //farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),  String.valueOf(system.today()),'', null, '');
            //
            farmOrderManagment.updateOrderProducts(InsertOrderProd,String.valueOf(system.today()),String.valueOf(system.today()),'Confirmed','Confirmed');
            list<Order_Product__c> emptyOrderProduct = new list<Order_Product__c>();


            //farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd[0],String.valueOf(system.today()),jsonString(InsertOrderProd),10,'Mixed');
            //farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd[0],String.valueOf(system.today()),jsonRainbowString(InsertOrderProd),10,'Rainbow');

            //farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd2[0],String.valueOf(system.today()),jsonString(),10,'Mixed');
            farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd2[0],String.valueOf(system.today()),jsonRainbowString(InsertOrderProd2),10,'Rainbow');
            farmOrderManagment.fetchOtherFarmOrders(String.valueOf(system.today()),mapOppOrder.get(oppRecord.Id ),'Florida40');
            farmOrderManagment.updateOrderProductComment(InsertOrderProd[0]);
            Order_Product__c emptyOrdProd = new Order_Product__c();
            farmOrderManagment.updateOrderProductComment(emptyOrdProd);
            farmOrderManagment.fetchInventory('');
            farmOrderManagment.fetchFlowerVariety(null, null,'Marina Locals',string.valueOf(system.today()));
            farmOrderManagment.fetchFlowerVariety(100, null,'Marina Locals',string.valueOf(system.today()));
            farmOrderManagment.populateLookupField(farmOrderManagment.fetchFlowerVariety(100, null,'Marina Locals',string.valueOf(system.today())),String.valueOf(system.today()));
            farmOrderManagment.fetchMixedRainbowRecords(mapOppOrder.get(insertOpplnItm[0].OpportunityId), insertOpplnItm[0].OpportunityId,'3', String.valueOf(system.today()));
            farmOrderManagment.createOrderOppProduct(invntList,InsertOrderProd[0]);
            farmOrderManagment.userInfo();
            farmOrderManagment.getforecastedStock(Forcastinv.Id,String.valueOf(system.today()));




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
        Flower_Variety__c fvFlowerFood = flowerFood();
        Flower_Variety__c fvsleeve = sleeve();
        Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];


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
            invrec.Farm__c = 'Maasai';
            invrec.Type__c = 'Forecasting';
            invntList.add(invrec);
        }
        update invntList;
        Inventory__c Forcastinv = invntList[7];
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
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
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
            updateProducts.add(product);

            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds;
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            prcbkenty.Unique_Identifier__c = product.ProductCode+'_'+pricebookIds+'_'+product.CurrencyIsoCode;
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


        Pricebook2 pricebk = new Pricebook2();
        pricebk.IsActive = true;
        pricebk.Name = accCustomerCode.get(oppRecord.AccountId);
        pricebk.Unique_Identifier__c = accCustomerCode.get(oppRecord.AccountId);
        insert pricebk;

        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;


        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;

        PriceBookEntry  prcbkenty2 = new PriceBookEntry();
        prcbkenty2.IsActive = true;
        prcbkenty2.Pricebook2Id = pricebk.Id;
        prcbkenty2.Product2Id = updateProducts[0].Id;
        prcbkenty2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty2.UnitPrice = 1;
        prcbkenty2.Unique_Identifier__c = updateProducts[0].ProductCode+'_'+accCustomerCode.get(oppRecord.AccountId)+'_'+updateProducts[0].CurrencyIsoCode;
        insert prcbkenty2;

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
                OrdProd.Processing_Status__c='Packed';
                OrdProd.Name = mapProductName.get(oppln.Product2Id);
                OrdProd.Product__c = oppln.Product2Id;
                OrdProd.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
                OrdProd.Productid__c =  oppln.Product2Id;
                OrdProd.Length__c = oppln.Length__c;
                ordProd.Pack_rates__c = oppln.Pack_rates__c;
                ordProd.Quantity__c = 3000;
                ordProd.Farm_Quantity__c = 3000;
                OrdProd.Processing_Status__c='Awaiting Delivery';
                ordProd.Status__c = 'Confirmed';
                ordProd.Allocated_Quantity__c = 4000;
                ordProd.Forecast_Inventory__c = Forcastinv.Id;
                ordProd.Flower_Food__c = fvFlowerFood.Id;
                ordProd.Sleeve_Type__c = fvsleeve.Id;
                ordProd.Box_Type__c = fvboxes.Id;
                ordProd.isRainbow__c = true;
                ordProd.isMixedRainbow__c =  true;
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
                OrdProd2.Processing_Status__c='Awaiting Delivery';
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
                OrdProd2.isMixedRainbow__c =  true;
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
            OrdProd3.isMixedRainbow__c =  true;
            InsertOrderProd3.add(OrdProd3);





        }

        insert InsertOrigOrd;
        insert InsertOrderProd;
        insert InsertOrderProd2;
        insert InsertOrderProd3;


        system.runAs(usr)
        {
            Test.startTest();

            Date today = Date.today();

            // Add 10 days to the current date
            Date futureDate = today.addDays(10);

            // Convert the future date to a string
            String futureDateString = futureDate.format();

            system.debug('=========================>'+InsertOrderProd);
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Confirmed', mapOppOrder.get(oppRecord.Id ), 'APH SVENKA AB TOP-FS','Group');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Partial', mapOppOrder.get(oppRecord.Id ), 'APH SVENKA AB TOP-FS','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'', mapOppOrder.get(oppRecord.Id ), 'APH SVENKA AB TOP-FS','Group');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),null, mapOppOrder.get(oppRecord.Id ), 'APH SVENKA AB TOP-FS','Maasai');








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
        Flower_Variety__c fvFlowerFood = flowerFood();
        Flower_Variety__c fvsleeve = sleeve();
        Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];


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
            invrec.Farm__c = 'Maasai';
            invrec.Type__c = 'Forecasting';
            invntList.add(invrec);
        }
        update invntList;
        Inventory__c Forcastinv = invntList[7];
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
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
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
            updateProducts.add(product);

            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds;
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            prcbkenty.Unique_Identifier__c = product.ProductCode+'_'+pricebookIds+'_'+product.CurrencyIsoCode;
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


        Pricebook2 pricebk = new Pricebook2();
        pricebk.IsActive = true;
        pricebk.Name = accCustomerCode.get(oppRecord.AccountId);
        pricebk.Unique_Identifier__c = accCustomerCode.get(oppRecord.AccountId);
        insert pricebk;

        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;


        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;

        PriceBookEntry  prcbkenty2 = new PriceBookEntry();
        prcbkenty2.IsActive = true;
        prcbkenty2.Pricebook2Id = pricebk.Id;
        prcbkenty2.Product2Id = updateProducts[0].Id;
        prcbkenty2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty2.UnitPrice = 1;
        prcbkenty2.Unique_Identifier__c = updateProducts[0].ProductCode+'_'+accCustomerCode.get(oppRecord.AccountId)+'_'+updateProducts[0].CurrencyIsoCode;
        insert prcbkenty2;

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
                OrdProd.Processing_Status__c='Awaiting Delivery';
                ordProd.Status__c = 'Confirmed';
                ordProd.Allocated_Quantity__c = 4000;
                ordProd.Forecast_Inventory__c = Forcastinv.Id;
                ordProd.Flower_Food__c = fvFlowerFood.Id;
                ordProd.Sleeve_Type__c = fvsleeve.Id;
                ordProd.Box_Type__c = fvboxes.Id;
                ordProd.isRainbow__c = true;
                ordProd.isMixedRainbow__c =  true;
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
                OrdProd2.Processing_Status__c='Awaiting Delivery';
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
                OrdProd2.isMixedRainbow__c =  true;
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
            OrdProd3.isMixedRainbow__c =  true;
            InsertOrderProd3.add(OrdProd3);





        }

        insert InsertOrigOrd;
        insert InsertOrderProd;
        insert InsertOrderProd2;
        insert InsertOrderProd3;


        system.runAs(usr)
        {
            Test.startTest();

            Date today = Date.today();

            // Add 10 days to the current date
            Date futureDate = today.addDays(10);

            // Convert the future date to a string
            String futureDateString = futureDate.format();

            system.debug('=========================>'+InsertOrderProd);
            farmOrderManagment.getConfirmedBoxes('Maasai',String.valueOf(Date.today().addDays(1)));
            farmOrderManagment.getConfirmedBoxes('Group',String.valueOf(Date.today().addDays(1)));
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Confirmed', mapOppOrder.get(oppRecord.Id ), 'APH SVENKA AB TOP-FS','Group');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Partial', mapOppOrder.get(oppRecord.Id ), 'APH SVENKA AB TOP-FS','Maasai');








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
    static testmethod void testLoadData9()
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
            invrec.Farm__c = 'Maasai';
            invrec.Type__c = 'Forecasting';
            invntList.add(invrec);
        }
        update invntList;
        Inventory__c Forcastinv = invntList[7];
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
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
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
            updateProducts.add(product);

            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds;
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            prcbkenty.Unique_Identifier__c = product.ProductCode+'_'+pricebookIds+'_'+product.CurrencyIsoCode;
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


        Pricebook2 pricebk = new Pricebook2();
        pricebk.IsActive = true;
        pricebk.Name = accCustomerCode.get(oppRecord.AccountId);
        pricebk.Unique_Identifier__c = accCustomerCode.get(oppRecord.AccountId);
        insert pricebk;

        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;


        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;

        PriceBookEntry  prcbkenty2 = new PriceBookEntry();
        prcbkenty2.IsActive = true;
        prcbkenty2.Pricebook2Id = pricebk.Id;
        prcbkenty2.Product2Id = updateProducts[0].Id;
        prcbkenty2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty2.UnitPrice = 1;
        prcbkenty2.Unique_Identifier__c = updateProducts[0].ProductCode+'_'+accCustomerCode.get(oppRecord.AccountId)+'_'+updateProducts[0].CurrencyIsoCode;
        insert prcbkenty2;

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
                OrdProd.Processing_Status__c='Packed';
                OrdProd.Name = mapProductName.get(oppln.Product2Id);
                OrdProd.Product__c = oppln.Product2Id;
                OrdProd.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
                OrdProd.Productid__c =  oppln.Product2Id;
                OrdProd.Length__c = oppln.Length__c;
                ordProd.Pack_rates__c = oppln.Pack_rates__c;
                ordProd.Quantity__c = 3000;
                ordProd.Farm_Quantity__c = 3000;
                OrdProd.Processing_Status__c='Packed';
                ordProd.Status__c = 'Confirmed';
                ordProd.Allocated_Quantity__c = 4000;
                ordProd.Forecast_Inventory__c = Forcastinv.Id;
                ordProd.Flower_Food__c = fvFlowerFood.Id;
                ordProd.Sleeve_Type__c = fvsleeve.Id;
                ordProd.Box_Type__c = fvboxes.Id;
                ordProd.isRainbow__c = true;
                ordProd.isMixedRainbow__c =  true;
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
                OrdProd2.Processing_Status__c='Packed';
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
                OrdProd2.isMixedRainbow__c =  true;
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
            OrdProd3.isMixedRainbow__c =  true;
            InsertOrderProd3.add(OrdProd3);





        }

        insert InsertOrigOrd;
        insert InsertOrderProd;
        insert InsertOrderProd2;
        insert InsertOrderProd3;


        system.runAs(usr)
        {
            Test.startTest();

            Date today = Date.today();

            // Add 10 days to the current date
            Date futureDate = today.addDays(10);

            // Convert the future date to a string
            String futureDateString = futureDate.format();

            system.debug('=========================>'+InsertOrderProd);

            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Confirmed', mapOppOrder.get(oppRecord.Id ), 'APH SVENKA AB TOP-FS','Group');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Partial', mapOppOrder.get(oppRecord.Id ), 'APH SVENKA AB TOP-FS','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Confirmed', null, 'APH SVENKA AB TOP-FS','Maasai');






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
    static testmethod void testLoadData11()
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
            invrec.Farm__c = 'Maasai';
            invrec.Type__c = 'Forecasting';
            invntList.add(invrec);
        }
        update invntList;
        Inventory__c Forcastinv = invntList[7];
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
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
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
            updateProducts.add(product);

            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds;
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            prcbkenty.Unique_Identifier__c = product.ProductCode+'_'+pricebookIds+'_'+product.CurrencyIsoCode;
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


        Pricebook2 pricebk = new Pricebook2();
        pricebk.IsActive = true;
        pricebk.Name = accCustomerCode.get(oppRecord.AccountId);
        pricebk.Unique_Identifier__c = accCustomerCode.get(oppRecord.AccountId);
        insert pricebk;

        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;


        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;

        PriceBookEntry  prcbkenty2 = new PriceBookEntry();
        prcbkenty2.IsActive = true;
        prcbkenty2.Pricebook2Id = pricebk.Id;
        prcbkenty2.Product2Id = updateProducts[0].Id;
        prcbkenty2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty2.UnitPrice = 1;
        prcbkenty2.Unique_Identifier__c = updateProducts[0].ProductCode+'_'+accCustomerCode.get(oppRecord.AccountId)+'_'+updateProducts[0].CurrencyIsoCode;
        insert prcbkenty2;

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
                OrdProd.Processing_Status__c='Awaiting Delivery';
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
                ordProd.isMixedRainbow__c =  true;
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
                OrdProd2.Processing_Status__c='Awaiting Delivery';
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
                OrdProd2.isMixedRainbow__c =  true;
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
            OrdProd3.isMixedRainbow__c =  true;
            InsertOrderProd3.add(OrdProd3);





        }

        insert InsertOrigOrd;
        insert InsertOrderProd;
        insert InsertOrderProd2;
        insert InsertOrderProd3;


        system.runAs(usr)
        {
            Test.startTest();

            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),'','Confirmed', null, '','');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),'','Partial',null, '','');

            test.stopTest();
        }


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
        Flower_Variety__c fvFlowerFood = flowerFood();
        Flower_Variety__c fvsleeve = sleeve();
        Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];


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
            invrec.Farm__c = 'Maasai';
            invrec.Type__c = 'Forecasting';
            invntList.add(invrec);
        }
        update invntList;
        Inventory__c Forcastinv = invntList[7];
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
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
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
            updateProducts.add(product);

            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds;
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            prcbkenty.Unique_Identifier__c = product.ProductCode+'_'+pricebookIds+'_'+product.CurrencyIsoCode;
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


        Pricebook2 pricebk = new Pricebook2();
        pricebk.IsActive = true;
        pricebk.Name = accCustomerCode.get(oppRecord.AccountId);
        pricebk.Unique_Identifier__c = accCustomerCode.get(oppRecord.AccountId);
        insert pricebk;

        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;


        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;

        PriceBookEntry  prcbkenty2 = new PriceBookEntry();
        prcbkenty2.IsActive = true;
        prcbkenty2.Pricebook2Id = pricebk.Id;
        prcbkenty2.Product2Id = updateProducts[0].Id;
        prcbkenty2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty2.UnitPrice = 1;
        prcbkenty2.Unique_Identifier__c = updateProducts[0].ProductCode+'_'+accCustomerCode.get(oppRecord.AccountId)+'_'+updateProducts[0].CurrencyIsoCode;
        insert prcbkenty2;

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
                OrdProd.Processing_Status__c='Packed';
                OrdProd.Name = mapProductName.get(oppln.Product2Id);
                OrdProd.Product__c = oppln.Product2Id;
                OrdProd.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
                OrdProd.Productid__c =  oppln.Product2Id;
                OrdProd.Length__c = oppln.Length__c;
                ordProd.Pack_rates__c = oppln.Pack_rates__c;
                ordProd.Quantity__c = 3000;
                ordProd.Farm_Quantity__c = 3000;
                OrdProd.Processing_Status__c='Packed';
                ordProd.Status__c = 'Confirmed';
                ordProd.Allocated_Quantity__c = 4000;
                ordProd.Forecast_Inventory__c = Forcastinv.Id;
                ordProd.Flower_Food__c = fvFlowerFood.Id;
                ordProd.Sleeve_Type__c = fvsleeve.Id;
                ordProd.Box_Type__c = fvboxes.Id;
                ordProd.isRainbow__c = true;
                ordProd.isMixedRainbow__c =  true;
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
                OrdProd2.Processing_Status__c='Packed';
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
                OrdProd2.isMixedRainbow__c =  true;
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
            OrdProd3.isMixedRainbow__c =  true;
            InsertOrderProd3.add(OrdProd3);





        }

        insert InsertOrigOrd;
        insert InsertOrderProd;
        insert InsertOrderProd2;
        insert InsertOrderProd3;


        system.runAs(usr)
        {
            Test.startTest();

            Date today = Date.today();

            // Add 10 days to the current date
            Date futureDate = today.addDays(10);

            // Convert the future date to a string
            String futureDateString = futureDate.format();


            farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd[0],String.valueOf(system.today()),jsonString(InsertOrderProd),10,'Mixed');
            farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd[0],String.valueOf(system.today()),jsonRainbowString(InsertOrderProd),10,'Rainbow');
            farmOrderManagment.fetchMixedRainbowRecords(InsertOrderProd[0].Order__c, InsertOrderProd[0].Opportunity__c,InsertOrderProd[0].Number_Of_Boxes__c, String.valueOf(system.today()));
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Partial', null, 'APH SVENKA AB TOP-FS','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'', null, 'APH SVENKA AB TOP-FS','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),null, null, 'APH SVENKA AB TOP-FS','Maasai');

            test.stopTest();
        }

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
            invrec.Farm__c = 'Maasai';
            invrec.Type__c = 'Forecasting';
            invntList.add(invrec);
        }
        update invntList;
        Inventory__c Forcastinv = invntList[7];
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
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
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
            updateProducts.add(product);

            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds;
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            prcbkenty.Unique_Identifier__c = product.ProductCode+'_'+pricebookIds+'_'+product.CurrencyIsoCode;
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


        Pricebook2 pricebk = new Pricebook2();
        pricebk.IsActive = true;
        pricebk.Name = accCustomerCode.get(oppRecord.AccountId);
        pricebk.Unique_Identifier__c = accCustomerCode.get(oppRecord.AccountId);
        insert pricebk;

        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;


        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;

        PriceBookEntry  prcbkenty2 = new PriceBookEntry();
        prcbkenty2.IsActive = true;
        prcbkenty2.Pricebook2Id = pricebk.Id;
        prcbkenty2.Product2Id = updateProducts[0].Id;
        prcbkenty2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty2.UnitPrice = 1;
        prcbkenty2.Unique_Identifier__c = updateProducts[0].ProductCode+'_'+accCustomerCode.get(oppRecord.AccountId)+'_'+updateProducts[0].CurrencyIsoCode;
        insert prcbkenty2;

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
                OrdProd.Processing_Status__c='Packed';
                OrdProd.Name = mapProductName.get(oppln.Product2Id);
                OrdProd.Product__c = oppln.Product2Id;
                OrdProd.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
                OrdProd.Productid__c =  oppln.Product2Id;
                OrdProd.Length__c = oppln.Length__c;
                ordProd.Pack_rates__c = oppln.Pack_rates__c;
                ordProd.Quantity__c = 3000;
                ordProd.Farm_Quantity__c = 3000;
                OrdProd.Processing_Status__c='Packed';
                ordProd.Status__c = 'Confirmed';
                ordProd.Allocated_Quantity__c = 4000;
                ordProd.Forecast_Inventory__c = Forcastinv.Id;
                ordProd.Flower_Food__c = fvFlowerFood.Id;
                ordProd.Sleeve_Type__c = fvsleeve.Id;
                ordProd.Box_Type__c = fvboxes.Id;
                ordProd.isRainbow__c = true;
                ordProd.isMixedRainbow__c =  true;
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
                OrdProd2.Processing_Status__c='Packed';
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
                OrdProd2.isMixedRainbow__c =  true;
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
            OrdProd3.isMixedRainbow__c =  true;
            InsertOrderProd3.add(OrdProd3);





        }

        insert InsertOrigOrd;
        insert InsertOrderProd;
        insert InsertOrderProd2;
        insert InsertOrderProd3;


        system.runAs(usr)
        {
            Test.startTest();

            Date today = Date.today();

            // Add 10 days to the current date
            Date futureDate = today.addDays(10);

            // Convert the future date to a string
            String futureDateString = futureDate.format();

            system.debug('=========================>'+InsertOrderProd);
            farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd[0],String.valueOf(system.today()),jsonString(InsertOrderProd),10,'Mixed');
            farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd[0],String.valueOf(system.today()),jsonRainbowString(InsertOrderProd),10,'Rainbow');
            farmOrderManagment.fetchMixedRainbowRecords(InsertOrderProd[0].Order__c, InsertOrderProd[0].Opportunity__c,InsertOrderProd[0].Number_Of_Boxes__c, String.valueOf(system.today()));

            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Partial', null, '','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Confirmed', null, '','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'', null, '','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),null, null, '','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),null,'Partial', null, '','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),null,'Confirmed', null, '','Maasai');

            test.stopTest();
        }


    }
    static testmethod void testLoadData13()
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

        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];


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
            invrec.Farm__c = 'Maasai';
            invrec.Type__c = 'Forecasting';
            invntList.add(invrec);
        }
        update invntList;
        Inventory__c Forcastinv = invntList[7];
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
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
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
            updateProducts.add(product);

            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds;
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            prcbkenty.Unique_Identifier__c = product.ProductCode+'_'+pricebookIds+'_'+product.CurrencyIsoCode;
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


        Pricebook2 pricebk = new Pricebook2();
        pricebk.IsActive = true;
        pricebk.Name = accCustomerCode.get(oppRecord.AccountId);
        pricebk.Unique_Identifier__c = accCustomerCode.get(oppRecord.AccountId);
        insert pricebk;

        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;


        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;

        PriceBookEntry  prcbkenty2 = new PriceBookEntry();
        prcbkenty2.IsActive = true;
        prcbkenty2.Pricebook2Id = pricebk.Id;
        prcbkenty2.Product2Id = updateProducts[0].Id;
        prcbkenty2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty2.UnitPrice = 1;
        prcbkenty2.Unique_Identifier__c = updateProducts[0].ProductCode+'_'+accCustomerCode.get(oppRecord.AccountId)+'_'+updateProducts[0].CurrencyIsoCode;
        insert prcbkenty2;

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
                OrdProd.Processing_Status__c='Packed';
                OrdProd.Name = mapProductName.get(oppln.Product2Id);
                OrdProd.Product__c = oppln.Product2Id;
                OrdProd.Flower_Variety__c = mapFlowervarietyId.get(oppln.Product2Id);
                OrdProd.Productid__c =  oppln.Product2Id;
                OrdProd.Length__c = oppln.Length__c;
                ordProd.Pack_rates__c = oppln.Pack_rates__c;
                ordProd.Quantity__c = 3000;
                ordProd.Farm_Quantity__c = 3000;
                OrdProd.Processing_Status__c='Packed';
                ordProd.Status__c = 'Confirmed';
                ordProd.Allocated_Quantity__c = 4000;
                ordProd.Forecast_Inventory__c = Forcastinv.Id;
                ordProd.Flower_Food__c = fvFlowerFood.Id;
                ordProd.Sleeve_Type__c = fvsleeve.Id;
                ordProd.Box_Type__c = fvboxes.Id;
                ordProd.isRainbow__c = true;
                ordProd.isMixedRainbow__c =  true;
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
                OrdProd2.Processing_Status__c='Packed';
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
                OrdProd2.isMixedRainbow__c =  true;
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
            OrdProd3.isMixedRainbow__c =  true;
            InsertOrderProd3.add(OrdProd3);





        }

        insert InsertOrigOrd;
        insert InsertOrderProd;
        insert InsertOrderProd2;
        insert InsertOrderProd3;


        system.runAs(usr)
        {
            Test.startTest();

            Date today = Date.today();

            // Add 10 days to the current date
            Date futureDate = today.addDays(10);

            // Convert the future date to a string
            String futureDateString = futureDate.format();

            system.debug('=========================>'+InsertOrderProd);
            farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd[0],String.valueOf(system.today()),jsonString(InsertOrderProd),10,'Mixed');
            farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd[0],String.valueOf(system.today()),jsonRainbowString(InsertOrderProd),10,'Rainbow');
            farmOrderManagment.fetchMixedRainbowRecords(InsertOrderProd[0].Order__c, InsertOrderProd[0].Opportunity__c,InsertOrderProd[0].Number_Of_Boxes__c, String.valueOf(system.today()));

            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),null,'Partial', null, '','Group');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),null,'Confirmed', null, '','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),null,'Partial', null, '','Group');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),null,'Confirmed', null, '','Maasai');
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
        Flower_Variety__c fvFlowerFood = flowerFood();
        Flower_Variety__c fvsleeve = sleeve();
        Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];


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
            invrec.Farm__c = 'Maasai';
            invrec.Type__c = 'Forecasting';
            invntList.add(invrec);
        }
        update invntList;
        Inventory__c Forcastinv = invntList[7];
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
        //oppRecord.Name = 'APH SVENKA AB TOP-FS';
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
            updateProducts.add(product);

            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds;
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            prcbkenty.Unique_Identifier__c = product.ProductCode+'_'+pricebookIds+'_'+product.CurrencyIsoCode;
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


        Pricebook2 pricebk = new Pricebook2();
        pricebk.IsActive = true;
        pricebk.Name = accCustomerCode.get(oppRecord.AccountId);
        pricebk.Unique_Identifier__c = accCustomerCode.get(oppRecord.AccountId);
        insert pricebk;

        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;


        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;

        PriceBookEntry  prcbkenty2 = new PriceBookEntry();
        prcbkenty2.IsActive = true;
        prcbkenty2.Pricebook2Id = pricebk.Id;
        prcbkenty2.Product2Id = updateProducts[0].Id;
        prcbkenty2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty2.UnitPrice = 1;
        prcbkenty2.Unique_Identifier__c = updateProducts[0].ProductCode+'_'+accCustomerCode.get(oppRecord.AccountId)+'_'+updateProducts[0].CurrencyIsoCode;
        insert prcbkenty2;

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
                ordProd.isMixedRainbow__c =  true;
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
                OrdProd2.isMixedRainbow__c =  true;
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
            OrdProd3.Forecast_Inventory__c = Forcastinv.Id;
            OrdProd3.Flower_Food__c = fvFlowerFood.Id;
            OrdProd3.Sleeve_Type__c = fvsleeve.Id;
            OrdProd3.Box_Type__c = fvboxes.Id;
            OrdProd3.isMixedRainbow__c =  true;
            InsertOrderProd3.add(OrdProd3);





        }

        insert InsertOrigOrd;
        insert InsertOrderProd;
        insert InsertOrderProd2;
        insert InsertOrderProd3;


        system.runAs(usr)
        {
            Test.startTest();

            Date today = Date.today();

            // Add 10 days to the current date
            Date futureDate = today.addDays(10);

            // Convert the future date to a string
            String futureDateString = futureDate.format();

            system.debug('=========================>'+InsertOrderProd);
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),'',null, null, 'APH SVENKA AB TOP-FS','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),'','Partial', null, 'APH SVENKA AB TOP-FS','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),'','Confirmed', null, 'APH SVENKA AB TOP-FS','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),'','', null, 'APH SVENKA AB TOP-FS','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),'',null, null, '','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),'','Partial', null, '','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),'','Confirmed', null, '','Maasai');
            farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),'','', null, '','Maasai');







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
        Flower_Variety__c fvFlowerFood = flowerFood();
        Flower_Variety__c fvsleeve = sleeve();
        Flower_Variety__c fvboxes = boxes();
        //List<sObject> prcbkEntry = Test.loadData(PricebookEntry.sObjectType, 'testPricebookEntry');
        //
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = (Inventory__c)inventory[0];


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
            invrec.Farm__c = 'Maasai';
            invrec.Type__c = 'Forecasting';
            invntList.add(invrec);
        }
        update invntList;
        Inventory__c Forcastinv = invntList[7];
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
        //oppRecord.Name = 'APH SVENKA AB TOP-FS';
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
            updateProducts.add(product);

            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds;
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            prcbkenty.Unique_Identifier__c = product.ProductCode+'_'+pricebookIds+'_'+product.CurrencyIsoCode;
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


        Pricebook2 pricebk = new Pricebook2();
        pricebk.IsActive = true;
        pricebk.Name = accCustomerCode.get(oppRecord.AccountId);
        pricebk.Unique_Identifier__c = accCustomerCode.get(oppRecord.AccountId);
        insert pricebk;

        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;


        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;

        PriceBookEntry  prcbkenty2 = new PriceBookEntry();
        prcbkenty2.IsActive = true;
        prcbkenty2.Pricebook2Id = pricebk.Id;
        prcbkenty2.Product2Id = updateProducts[0].Id;
        prcbkenty2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty2.UnitPrice = 1;
        prcbkenty2.Unique_Identifier__c = updateProducts[0].ProductCode+'_'+accCustomerCode.get(oppRecord.AccountId)+'_'+updateProducts[0].CurrencyIsoCode;
        insert prcbkenty2;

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
                ordProd.isMixedRainbow__c =  true;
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
                OrdProd2.isMixedRainbow__c =  true;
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
            OrdProd3.Forecast_Inventory__c = Forcastinv.Id;
            OrdProd3.Flower_Food__c = fvFlowerFood.Id;
            OrdProd3.Sleeve_Type__c = fvsleeve.Id;
            OrdProd3.Box_Type__c = fvboxes.Id;
            OrdProd3.isMixedRainbow__c =  true;
            InsertOrderProd3.add(OrdProd3);





        }

        insert InsertOrigOrd;
        insert InsertOrderProd;
        insert InsertOrderProd2;
        insert InsertOrderProd3;


        system.runAs(usr)
        {
            Test.startTest();

            Date today = Date.today();

            // Add 10 days to the current date
            Date futureDate = today.addDays(10);

            // Convert the future date to a string
            String futureDateString = futureDate.format();

            system.debug('=========================>'+InsertOrderProd);
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),'',null, null, 'APH SVENKA AB TOP-FS','Maasai');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),'','Partial', null, 'APH SVENKA AB TOP-FS','Maasai');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),'','Confirmed', null, 'APH SVENKA AB TOP-FS','Maasai');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),'','', null, 'APH SVENKA AB TOP-FS','Maasai');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),'',null, null, '','Maasai');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),'','Partial', null, '','Maasai');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),'','Confirmed', null, '','Maasai');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),'','', null, '','Maasai');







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

    static testmethod void testLoadData16()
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
            invrec.Farm__c = 'Maasai';
            invrec.Type__c = 'Forecasting';
            invntList.add(invrec);
        }
        update invntList;
        Inventory__c Forcastinv = invntList[7];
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
        //oppRecord.Name = 'APH SVENKA AB TOP-FS';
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
            updateProducts.add(product);

            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds;
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            prcbkenty.Unique_Identifier__c = product.ProductCode+'_'+pricebookIds+'_'+product.CurrencyIsoCode;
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


        Pricebook2 pricebk = new Pricebook2();
        pricebk.IsActive = true;
        pricebk.Name = accCustomerCode.get(oppRecord.AccountId);
        pricebk.Unique_Identifier__c = accCustomerCode.get(oppRecord.AccountId);
        insert pricebk;

        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;


        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;

        PriceBookEntry  prcbkenty2 = new PriceBookEntry();
        prcbkenty2.IsActive = true;
        prcbkenty2.Pricebook2Id = pricebk.Id;
        prcbkenty2.Product2Id = updateProducts[0].Id;
        prcbkenty2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty2.UnitPrice = 1;
        prcbkenty2.Unique_Identifier__c = updateProducts[0].ProductCode+'_'+accCustomerCode.get(oppRecord.AccountId)+'_'+updateProducts[0].CurrencyIsoCode;
        insert prcbkenty2;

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
                ordProd.isMixedRainbow__c =  true;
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
                OrdProd2.isMixedRainbow__c =  true;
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
            OrdProd3.Forecast_Inventory__c = Forcastinv.Id;
            OrdProd3.Flower_Food__c = fvFlowerFood.Id;
            OrdProd3.Sleeve_Type__c = fvsleeve.Id;
            OrdProd3.Box_Type__c = fvboxes.Id;
            OrdProd3.isMixedRainbow__c =  true;
            InsertOrderProd3.add(OrdProd3);





        }

        insert InsertOrigOrd;
        insert InsertOrderProd;
        insert InsertOrderProd2;
        insert InsertOrderProd3;


        system.runAs(usr)
        {
            Test.startTest();

            Date today = Date.today();

            // Add 10 days to the current date
            Date futureDate = today.addDays(10);

            // Convert the future date to a string
            String futureDateString = futureDate.format();

            system.debug('=========================>'+InsertOrderProd);
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),null, null, 'APH SVENKA AB TOP-FS','');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Partial', null, 'APH SVENKA AB TOP-FS','');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Confirmed', null, 'APH SVENKA AB TOP-FS','');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'', null, 'APH SVENKA AB TOP-FS','');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),null, null, '','Group');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Partial', null, '','');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Confirmed', null, '','');
            farmOrderManagment.getOrderProductPerFarm(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'', null, '','');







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
    static testmethod void testRecords()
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
        list<Inventory__c> invntList = new list<Inventory__c>();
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
                stckIns.add(stck);
            }
        }
        update stckIns;
        Opportunity oppRecord = (Opportunity)opp[0];
        oppRecord.Pricebook2Id = pricebookIds;
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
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

        updateFarmVariety[0].Name = 'Eyeliner 35';

        update updateFarmVariety;
        map<Id,Id> mapFlowervarietyId = new map<Id,Id>();
        for(sObject fvObj:flowerVariety)
        {
            Flower_Variety__c fv = (Flower_Variety__c)fvObj;
            mapFlowervarietyId.put(fv.Product__c, fv.Id);
        }

        list<Greenhouse__c> grns = new list<Greenhouse__c>();
        for(sObject grnObj:greenhouse)
        {
            Greenhouse__c grn = (Greenhouse__c)grnObj;
            grn.Active__c = true;
            grns.add(grn);
        }
        update grns;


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

        ContentVersion contentVersion = new ContentVersion(
                Title = 'Penguins',
                PathOnClient = 'Penguins.jpg',
                VersionData = Blob.valueOf('Test Content'),
                IsMajorVersion = true
        );
        insert contentVersion;
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument limit 1];

        //create ContentDocumentLink  record 
        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = ord.Id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.shareType = 'V';
        insert cdl;

        farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Confirmed', mapOppOrder.get(oppRecord.Id ), 'APH SVENKA AB TOP-FS','Group');
        farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Partial', mapOppOrder.get(oppRecord.Id ), 'APH SVENKA AB TOP-FS','Maasai');

        //farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),null, null, 'APH SVENKA AB TOP-FS','');
        //farmOrderManagment.getOrderProductPerFarmProcessed(String.valueOf(system.today()),String.valueOf(Date.today().addDays(10)),'Partial',null, 'APH SVENKA AB TOP-FS','Group');

        farmOrderManagment.fetchUploadOrderFiles(ord.Id);
        farmOrderManagment.weekOfMonth(system.today());
        farmOrderManagment.fetchConsumables('50*35*10 Sleeve Paperline Blue(ND)','Sleeves',null,new list<Id>());
        farmOrderManagment.updateOrderProductConsumables(InsertOrderProd2);

    }
    static testmethod void testRecords19()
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
        list<Inventory__c> invntList = new list<Inventory__c>();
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
                stckIns.add(stck);
            }
        }
        update stckIns;
        Opportunity oppRecord = (Opportunity)opp[0];
        oppRecord.Pricebook2Id = pricebookIds;
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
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

        updateFarmVariety[0].Name = 'Eyeliner 35';

        update updateFarmVariety;
        map<Id,Id> mapFlowervarietyId = new map<Id,Id>();
        for(sObject fvObj:flowerVariety)
        {
            Flower_Variety__c fv = (Flower_Variety__c)fvObj;
            mapFlowervarietyId.put(fv.Product__c, fv.Id);
        }

        list<Greenhouse__c> grns = new list<Greenhouse__c>();
        for(sObject grnObj:greenhouse)
        {
            Greenhouse__c grn = (Greenhouse__c)grnObj;
            grn.Active__c = true; 
            grns.add(grn);
        }
        update grns;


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

        ContentVersion contentVersion = new ContentVersion(
                Title = 'Penguins',
                PathOnClient = 'Penguins.jpg',
                VersionData = Blob.valueOf('Test Content'),
                IsMajorVersion = true
        );
        insert contentVersion;
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument limit 1];

        //create ContentDocumentLink  record
        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = ord.Id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.shareType = 'V';
        insert cdl;

        farmOrderManagment.fetchUploadOrderFiles(ord.Id);
        farmOrderManagment.weekOfMonth(system.today());
        farmOrderManagment.fetchConsumables('50*35*10 Sleeve Paperline Blue(ND)','Sleeves',null,new list<Id>());
        farmOrderManagment.updateOrderProductConsumables(InsertOrderProd2);

    }
    static testmethod void testLoadData20()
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
            invrec.Farm__c = 'Maasai';
            invrec.Type__c = 'Forecasting';
            invntList.add(invrec);
        }
        update invntList;
        Inventory__c Forcastinv = invntList[7];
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
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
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
            updateProducts.add(product);

            PriceBookEntry  prcbkenty = new PriceBookEntry();
            prcbkenty.IsActive = true;
            prcbkenty.Pricebook2Id = pricebookIds;
            prcbkenty.Product2Id = product.Id;
            prcbkenty.CurrencyIsoCode = product.CurrencyIsoCode;
            prcbkenty.UnitPrice = 1;
            prcbkenty.Unique_Identifier__c = product.ProductCode+'_'+pricebookIds+'_'+product.CurrencyIsoCode;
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


        Pricebook2 pricebk = new Pricebook2();
        pricebk.IsActive = true;
        pricebk.Name = accCustomerCode.get(oppRecord.AccountId);
        pricebk.Unique_Identifier__c = accCustomerCode.get(oppRecord.AccountId);
        insert pricebk;

        SAP_Pricelist__c sapPrice2 = new SAP_Pricelist__c();
        sapPrice2.isActive__c = true;
        sapPrice2.ProductCode__c = updateProducts[0].ProductCode;
        sapPrice2.UnitPrice__c = 1000;
        sapPrice2.CustomerCode__c = accCustomerCode.get(oppRecord.AccountId);
        sapPrice2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        insert sapPrice2;


        sapPrice2.UnitPrice__c = 13000;
        update sapPrice2;

        PriceBookEntry  prcbkenty2 = new PriceBookEntry();
        prcbkenty2.IsActive = true;
        prcbkenty2.Pricebook2Id = pricebk.Id;
        prcbkenty2.Product2Id = updateProducts[0].Id;
        prcbkenty2.CurrencyIsoCode = updateProducts[0].CurrencyIsoCode;
        prcbkenty2.UnitPrice = 1;
        prcbkenty2.Unique_Identifier__c = updateProducts[0].ProductCode+'_'+accCustomerCode.get(oppRecord.AccountId)+'_'+updateProducts[0].CurrencyIsoCode;
        insert prcbkenty2;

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
                ordProd.isMixedRainbow__c =  true;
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
                OrdProd2.isMixedRainbow__c =  true;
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
            OrdProd3.isMixedRainbow__c =  true;
            InsertOrderProd3.add(OrdProd3);





        }

        insert InsertOrigOrd;
        insert InsertOrderProd;
        insert InsertOrderProd2;
        insert InsertOrderProd3;


        system.runAs(usr)
        {
            Test.startTest();

            system.debug('=========================>'+InsertOrderProd);
            farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd[0],String.valueOf(system.today()),jsonString(InsertOrderProd),10,'Mixed');
            farmOrderManagment.upsertMixedRainbowRecords(InsertOrderProd[0],String.valueOf(system.today()),jsonRainbowString(InsertOrderProd),10,'Rainbow');
            farmOrderManagment.fetchMixedRainbowRecords(InsertOrderProd[0].Order__c, InsertOrderProd[0].Opportunity__c,InsertOrderProd[0].Number_Of_Boxes__c, String.valueOf(system.today()));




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
    static  string jsonString(list<Order_Product__c> ordProd)
    {
        String json = '[{"availableQuantity":0,"flowerVrty":{"Id":"'+ordProd[0].Flower_Variety__c+'","Color__c":"NULL","Flower_Code__c":"RO350035","Name":"Marina35","Product__c":"01t0E000003csjsQAA","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":300,"Bunching__c":10,"Pack_rates__c":300},"inventory":"'+ordProd[0].Forecast_Inventory__c+'","numberofboxes":4},{"availableQuantity":0,"flowerVrty":{"Id":"'+ordProd[0].Flower_Variety__c+'","Color__c":"NULL","Flower_Code__c":"RO350040","Name":"Marina40","Product__c":"01t0E000003csjtQAA","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":200,"Bunching__c":10,"Pack_rates__c":200},"inventory":"'+ordProd[0].Forecast_Inventory__c+'","numberofboxes":4},{"availableQuantity":0,"flowerVrty":{"Id":"'+ordProd[0].Flower_Variety__c+'","Color__c":"NULL","Flower_Code__c":"RO350050","Name":"Marina50","Product__c":"01t0E000003csjuQAA","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":300,"Bunching__c":10,"Pack_rates__c":300},"inventory":"'+ordProd[0].Forecast_Inventory__c+'","numberofboxes":4},{"availableQuantity":0,"flowerVrty":{"Id":"'+ordProd[0].Flower_Variety__c+'","Color__c":"NULL","Flower_Code__c":"RO350060","Name":"Marina60","Product__c":"01t0E000003csjvQAA","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":400,"Bunching__c":10,"Pack_rates__c":400},"inventory":"'+ordProd[0].Forecast_Inventory__c+'","numberofboxes":4}]';
        return json;
    }
    static  string jsonRainbowString(list<Order_Product__c> ordProd)
    {
        string json = '[{"numberofboxes":1,"BunchNumber":10,"bunchVariety":[{"availableQuantity":0,"flowerVrty":{"Id":"'+ordProd[0].Flower_Variety__c+'","Color__c":"NULL","Flower_Code__c":"RO960035","Name":"Madam Red 35","Product__c":"01t0E000003pJJFQA2","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":1,"Bunching__c":1,"Pack_rates__c":1},"inventory":"'+ordProd[0].Forecast_Inventory__c+'"},{"availableQuantity":0,"flowerVrty":{"Id":"'+ordProd[0].Flower_Variety__c+'","Color__c":"NULL","Flower_Code__c":"RO960040","Name":"Madam Red 40","Product__c":"01t0E000003pJJGQA2","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":1,"Bunching__c":1,"Pack_rates__c":1},"inventory":"'+ordProd[0].Forecast_Inventory__c+'"},{"availableQuantity":0,"flowerVrty":{"Id":"'+ordProd[0].Flower_Variety__c+'","Color__c":"NULL","Flower_Code__c":"RO960050","Name":"Madam Red 50","Product__c":"01t0E000003pJJHQA2","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":1,"Bunching__c":1,"Pack_rates__c":1},"inventory":"'+ordProd[0].Forecast_Inventory__c+'"},{"availableQuantity":0,"flowerVrty":{"Id":"'+ordProd[0].Flower_Variety__c+'","Color__c":"NULL","Flower_Code__c":"RO960060","Name":"Madam Red 60","Product__c":"01t0E000003pJJIQA2","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":1,"Bunching__c":1,"Pack_rates__c":1},"inventory":"'+ordProd[0].Forecast_Inventory__c+'"},{"availableQuantity":0,"flowerVrty":{"Id":"'+ordProd[0].Flower_Variety__c+'","Color__c":"NULL","Flower_Code__c":"RO960070","Name":"Madam Red 70","Product__c":"01t0E000003pJJJQA2","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":1,"Bunching__c":1,"Pack_rates__c":1},"inventory":"'+ordProd[0].Forecast_Inventory__c+'"}]}]';
        return json;
    }

}