@isTest
public class ExportStoreStockUpdate_UnitTest {
    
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
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        
        Warehouse__c warehs = (Warehouse__c)warehouse[0];
        warehs.Type__c = 'Export Store';
        warehs.Farm__c = usr.Farm__c;
        update warehs;
        
        Account acc =(Account)accs[0];
       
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
        list<Stock_In__c> stckInRecords = new list<Stock_In__c>();
        Order__c ordRecor2 =  (Order__c)ords[1];
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            stckInRecords.add(stck);
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today();
                stck.Type__c = 'Export Box';
                stck.Order__c = ordRecor2.Id;
                stck.Box_Details__c = 'Customer Name:  APH SVENKA AB-SIS \n'+
                    'Shipping Address: BLOMSTTERHALLEN, 230 03 OXIE,BLOMSTTERHALLEN,SE\n'+
                    'Delivery Date:  30-01-2019\n'+
                    'Consignment Number:  SR-17\n'+
                    'Box Number:  1 of 1 \n'+
                    'Order Type:  NoValue \n'+
                    'BOX DETAILS:\n'+
                    'Reference: a070E000003NlTcQAK \n'+
                    'Order Reference Code:  a060E000002ILp6QAG \n'+
                    'Variety: Moonwalk 40 \n'+
                    'Bunching: 10\n'+
                    'Pack Rate:  600\n';

                stckIns.add(stck);
            }
        }
        update stckIns;
        list<Stock_Out__c> stckouts = new list<Stock_Out__c>();
        for(sObject stckoutObj:stockout)
        {
            Stock_Out__c stckout= (Stock_Out__c)stckoutObj;
            if(stckout.Inventory__c == Forcastinv.Id )
            {
                stckout.Type__c = 'Export Box';
                stckout.Box_Details__c = 'Customer Name:  APH SVENKA AB-SIS \n'+
                    'Shipping Address: BLOMSTTERHALLEN, 230 03 OXIE,BLOMSTTERHALLEN,SE\n'+
                    'Delivery Date:  30-01-2019\n'+
                    'Consignment Number:  SR-17\n'+
                    'Box Number:  1 of 1 \n'+
                    'Order Type:  NoValue \n'+
                    'BOX DETAILS:\n'+
                    'Pack Rate:'+600.00+'\n';
                    
                    
                stckouts.add(stckout);
            }
        }
        update stckouts;
        Opportunity oppRecord = (Opportunity)opp[0];  
        oppRecord.Pricebook2Id = pricebookIds;
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
        update oppRecord;
        
        Order__c ordRecord =  (Order__c)ords[0];
        map<Id,Id> mapOppOrder = new map<Id,Id>();
        list<Number_Of_Boxes__c> nobs = new list<Number_Of_Boxes__c>();
        list<Order__c> orders = new list<Order__c>();
        for(sObject ord:ords)
        {
            Order__c ordrRec = (Order__c)ord;
            ordrRec.Delivery_Date__c = system.today();
            orders.add(ordrRec);
            Number_Of_Boxes__c nob = new Number_Of_Boxes__c();
            nob.Boxes__c = 10;
            nob.Opportunity__c = ordrRec.Opportunity__c;
            nob.Order__c = ordrRec.Id;
            nobs.add(nob);
            mapOppOrder.put(ordrRec.Opportunity__c,ordrRec.Id );
        }
        insert nobs;
        update orders;
        map<Id,Id> mapNumberOfBoxes = new map<Id,Id>(); 
        for(Number_Of_Boxes__c nob:nobs)
        {
            mapNumberOfBoxes.put(nob.Order__c, nob.Id);
        }
        Order__c ord = [SELECT Id,ownerid, owner.Email,Account__c FROM Order__c where Id =:mapOppOrder.get(oppRecord.Id) ];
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
        map<Id,Id> mapFlowervarietyId = new map<Id,Id>();
        for(sObject fvObj:flowerVariety)
        {
            Flower_Variety__c fv = (Flower_Variety__c)fvObj;
            mapFlowervarietyId.put(fv.Product__c, fv.Id); 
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
                OrdProd3.Status__c = 'Confirmed';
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
        //PageReference pageRef = new PageReference('partialURL');
        PageReference pageRef = Page.ExportBoxLabel;
        Test.setCurrentPageReference(pageRef);
       
        String decodeStr='CN=SR-032&OP='+InsertOrderProd[0].Id+'5P00S6'+InsertOrderProd2[0].Id+'5P00S6'+InsertOrderProd3[0].Id+'&BNO=1&TB=1'; 
        string qrcode = EncodingUtil.base64Encode(Blob.valueof(decodeStr));
        ApexPages.currentPage().getParameters().put('qurl','component');
        ApexPages.currentPage().getParameters().put('qrcode',qrcode);
       
        stckInRecords[0].Export_QR__c = qrcode;
        stckInRecords[0].Quantity__c = 10000;
		update stckInRecords[0];
        
        Inventory__c stockinv=[SELECT Id,Type__c,Farm__c FROM Inventory__c WHERE Id =:stckInRecords[0].Inventory__c limit 1];
        stockinv.Type__c = 'Pack House';
        stockinv.Farm__c = usr.Farm__c;
        update stockinv;
        
        InsertOrderProd[0].ProductId__c = stckInRecords[0].Product__c;
        
        update InsertOrderProd[0];
        
        
        stckInRecords[0].Order_Product__c = InsertOrderProd[0].Id;
		update stckInRecords[0];
        
        ApexPages.StandardController sc = new ApexPages.StandardController(stckInRecords[0]);
        ExportStoreController esc = new ExportStoreController(sc);
        esc.qrCode = ApexPages.currentPage().getParameters().get('qrcode');
        esc.displayQRCodeCheckIn_HW();
        esc.generatePDF();
        esc.newScanCheckIn_HW();
        esc.newScanCheckOut_HW();
        esc.newScanCheckOut();
        esc.newScanCheckIn();
        esc.displayQRCodeCheckIn();
        esc.displayQRCodeCheckOut();
        esc.boxToQRCode.put(null,null);
        //esc.saveStockIn_HW();
        //esc.saveStockOut_HW();
        //esc.saveStockIn();
        
        //stckInRecords[1].Export_QR__c = qrcode;
		//update stckInRecords[1];
		list<Stock_Out__c> stockouts = new list<Stock_Out__c>();
		for(Stock_Out__c sckout:[SELECT Id, Export_QR__c FROM Stock_Out__c WHERE Stock_In__c =:stckInRecords[1].Id])
        {
            sckout.Export_QR__c = qrcode;
            stockouts.add(sckout);
        }
        update stockouts;
        ApexPages.StandardController sc2 = new ApexPages.StandardController(stckInRecords[1]);
        ExportStoreController esc2 = new ExportStoreController(sc2);
        esc2.qrCode = ApexPages.currentPage().getParameters().get('qrcode');
        esc2.displayQRCodeCheckOut_HW();
        //esc.qrImageUrl = 'https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=';
        //esc.displayQRCodeCheckIn_HW();
        ////esc.qrCode
        //
        
        //esc.shortQRCode = String.valueOf(EncodingUtil.base64Decode(decodeStr));
        
        
        //Test.setCurrentPage(pageRef);
       
        
        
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
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        
        Warehouse__c warehs = (Warehouse__c)warehouse[0];
        warehs.Type__c = 'Export Store';
        warehs.Farm__c = usr.Farm__c;
        update warehs;
        
        Account acc =(Account)accs[0];
       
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
        list<Stock_In__c> stckInRecords = new list<Stock_In__c>();
        Order__c ordRecor2 =  (Order__c)ords[1];
        Stock_in__c stockRec = (Stock_in__c)stockin[1];
        Stock_in__c stckCloneCopy  = stockRec.clone(false, false, false, false);
        stckCloneCopy.Order__c = ordRecor2.Id;
        insert stckCloneCopy;
        
        for(sObject stckObj:stockin)
        {
            Stock_In__c stck= (Stock_In__c)stckObj;
            stckInRecords.add(stck);
            if(stck.Inventory__c == Forcastinv.Id )
            {
                stck.Forecast_Date__c = system.today();
                stck.Type__c = 'Export Box';
                stck.Order__c = ordRecor2.Id;
                stck.Box_Details__c = 'Customer Name:  APH SVENKA AB-SIS \n'+
                    'Shipping Address: BLOMSTTERHALLEN, 230 03 OXIE,BLOMSTTERHALLEN,SE\n'+
                    'Delivery Date:  30-01-2019\n'+
                    'Consignment Number:  SR-17\n'+
                    'Box Number:  1 of 1 \n'+
                    'Order Type:  NoValue \n'+
                    'BOX DETAILS:\n'+
                    'Reference: a070E000003NlTcQAK \n'+
                    'Order Reference Code:  a060E000002ILp6QAG \n'+
                    'Variety: Moonwalk 40 \n'+
                    'Bunching: 10\n'+
                    'Pack Rate:  600\n';

                stckIns.add(stck);
            }
        }
        update stckIns;
        list<Stock_Out__c> stckouts = new list<Stock_Out__c>();
        for(sObject stckoutObj:stockout)
        {
            Stock_Out__c stckout= (Stock_Out__c)stckoutObj;
            if(stckout.Inventory__c == Forcastinv.Id )
            {
                stckout.Type__c = 'Export Box';
                stckout.Box_Details__c = 'Customer Name:  APH SVENKA AB-SIS \n'+
                    'Shipping Address: BLOMSTTERHALLEN, 230 03 OXIE,BLOMSTTERHALLEN,SE\n'+
                    'Delivery Date:  30-01-2019\n'+
                    'Consignment Number:  SR-17\n'+
                    'Box Number:  1 of 1 \n'+
                    'Order Type:  NoValue \n'+
                    'BOX DETAILS:\n'+
                    'Pack Rate:'+600.00+'\n';
                    
                    
                stckouts.add(stckout);
            }
        }
        update stckouts;
        Opportunity oppRecord = (Opportunity)opp[0];  
        oppRecord.Pricebook2Id = pricebookIds;
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
        update oppRecord;
        
        Order__c ordRecord =  (Order__c)ords[0];
        map<Id,Id> mapOppOrder = new map<Id,Id>();
        list<Number_Of_Boxes__c> nobs = new list<Number_Of_Boxes__c>();
        list<Order__c> orders = new list<Order__c>();
        for(sObject ord:ords)
        {
            Order__c ordrRec = (Order__c)ord;
            ordrRec.Delivery_Date__c = system.today();
            orders.add(ordrRec);
            Number_Of_Boxes__c nob = new Number_Of_Boxes__c();
            nob.Boxes__c = 10;
            nob.Opportunity__c = ordrRec.Opportunity__c;
            nob.Order__c = ordrRec.Id;
            nobs.add(nob);
            mapOppOrder.put(ordrRec.Opportunity__c,ordrRec.Id );
        }
        insert nobs;
        update orders;
        map<Id,Id> mapNumberOfBoxes = new map<Id,Id>(); 
        for(Number_Of_Boxes__c nob:nobs)
        {
            mapNumberOfBoxes.put(nob.Order__c, nob.Id);
        }
        Order__c ord = [SELECT Id,ownerid, owner.Email,Account__c FROM Order__c where Id =:mapOppOrder.get(oppRecord.Id) ];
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
        map<Id,Id> mapFlowervarietyId = new map<Id,Id>();
        for(sObject fvObj:flowerVariety)
        {
            Flower_Variety__c fv = (Flower_Variety__c)fvObj;
            mapFlowervarietyId.put(fv.Product__c, fv.Id); 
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
                OrdProd3.Status__c = 'Confirmed';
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
        //PageReference pageRef = new PageReference('partialURL');
        PageReference pageRef = Page.ExportBoxLabel;
        Test.setCurrentPageReference(pageRef);
       
        String decodeStr='CN=SR-032&OP='+InsertOrderProd[0].Id+'5P00S6'+InsertOrderProd2[0].Id+'5P00S6'+InsertOrderProd3[0].Id+'&BNO=1&TB=1'; 
        string qrcode = EncodingUtil.base64Encode(Blob.valueof(decodeStr));
        ApexPages.currentPage().getParameters().put('qurl','component');
        ApexPages.currentPage().getParameters().put('qrcode',qrcode);
       
        stckInRecords[0].Export_QR__c = qrcode;
        stckInRecords[0].Quantity__c = 10000;
		update stckInRecords[0];
        
        Inventory__c stockinv=[SELECT Id,Type__c,Farm__c FROM Inventory__c WHERE Id =:stckInRecords[0].Inventory__c limit 1];
        stockinv.Type__c = 'Pack House';
        stockinv.Farm__c = usr.Farm__c;
        update stockinv;
        
        InsertOrderProd[0].ProductId__c = stckInRecords[0].Product__c;
        
        update InsertOrderProd[0];
        
        
        stckInRecords[0].Order_Product__c = InsertOrderProd[0].Id;
		update stckInRecords[0];
        
        ApexPages.StandardController sc = new ApexPages.StandardController(stckInRecords[0]);
        ExportStoreController esc = new ExportStoreController(sc);
        esc.qrCode = ApexPages.currentPage().getParameters().get('qrcode');
        esc.displayQRCodeCheckIn_HW();
        esc.generatePDF();
        esc.newScanCheckIn_HW();
        esc.newScanCheckOut_HW();
        esc.newScanCheckOut();
        esc.newScanCheckIn();
        esc.displayQRCodeCheckIn();
        esc.displayQRCodeCheckOut();
        esc.boxToQRCode.put(null,null);
        //esc.saveStockIn_HW();
        //esc.saveStockOut_HW();
        //esc.saveStockIn();
        
        //stckInRecords[1].Export_QR__c = qrcode;
		//update stckInRecords[1];
		list<Stock_Out__c> stockouts = new list<Stock_Out__c>();
		for(Stock_Out__c sckout:[SELECT Id, Export_QR__c FROM Stock_Out__c WHERE Stock_In__c =:stckInRecords[1].Id])
        {
            sckout.Export_QR__c = qrcode;
            stockouts.add(sckout);
        }
        update stockouts;
        ApexPages.StandardController sc2 = new ApexPages.StandardController(stckInRecords[1]);
        ExportStoreController esc2 = new ExportStoreController(sc2);
        esc2.qrCode = ApexPages.currentPage().getParameters().get('qrcode');
        esc2.displayQRCodeCheckOut_HW();
        //esc.qrImageUrl = 'https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=';
        //esc.displayQRCodeCheckIn_HW();
        ////esc.qrCode
        //
        
        //esc.shortQRCode = String.valueOf(EncodingUtil.base64Decode(decodeStr));
        
        
        //Test.setCurrentPage(pageRef);
       
        
        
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
    static testmethod string jsonRainbowString()
    {
        string json = '[{"numberofboxes":1,"BunchNumber":10,"bunchVariety":[{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G8E0UAK","Color__c":"NULL","Flower_Code__c":"RO960035","Name":"Madam Red 35","Product__c":"01t0E000003pJJFQA2","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":1,"Bunching__c":1,"Pack_rates__c":1},"inventory":"a010E000004AEiXQAW"},{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G8E1UAK","Color__c":"NULL","Flower_Code__c":"RO960040","Name":"Madam Red 40","Product__c":"01t0E000003pJJGQA2","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":1,"Bunching__c":1,"Pack_rates__c":1},"inventory":"a010E000004AEiaQAG"},{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G8E2UAK","Color__c":"NULL","Flower_Code__c":"RO960050","Name":"Madam Red 50","Product__c":"01t0E000003pJJHQA2","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":1,"Bunching__c":1,"Pack_rates__c":1},"inventory":"a010E000004AEidQAG"},{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G8E3UAK","Color__c":"NULL","Flower_Code__c":"RO960060","Name":"Madam Red 60","Product__c":"01t0E000003pJJIQA2","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":1,"Bunching__c":1,"Pack_rates__c":1},"inventory":"a010E000004AEigQAG"},{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G8E4UAK","Color__c":"NULL","Flower_Code__c":"RO960070","Name":"Madam Red 70","Product__c":"01t0E000003pJJJQA2","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":1,"Bunching__c":1,"Pack_rates__c":1},"inventory":"a010E000004AEijQAG"}]}]';
    	return json;
    }

}