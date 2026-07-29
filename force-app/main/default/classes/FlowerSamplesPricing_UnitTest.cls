@isTest
public class FlowerSamplesPricing_UnitTest {
    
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
        list<Opportunity> updateOpportunity = new list<Opportunity>();
        Integer count  = 0;
        for(sObject oppor:opp)
        {
            opportunity op = (Opportunity)oppor;
            op.Name = 'test'+count;
            updateOpportunity.add(op);
            count++;
        }
        update updateOpportunity;
        Opportunity oppRecord = (Opportunity)opp[0];  
        oppRecord.Pricebook2Id = pricebookIds;
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
        update oppRecord;
        Order__c ordRecor2 =  (Order__c)ords[1];
        Order__c ordRecord =  (Order__c)ords[0];
        map<Id,Id> mapOppOrder = new map<Id,Id>();
        list<Number_Of_Boxes__c> nobs = new list<Number_Of_Boxes__c>();
        list<Order__c> updateorders = new list<Order__c>();
        for(sObject ord:ords)
        {
            Order__c ordrRec = (Order__c)ord;
            ordrRec.Delivery_Date__c = system.today();
            Number_Of_Boxes__c nob = new Number_Of_Boxes__c();
            nob.Boxes__c = 10;
            nob.Opportunity__c = ordrRec.Opportunity__c;
            nob.Order__c = ordrRec.Id;
            nobs.add(nob);
            mapOppOrder.put(ordrRec.Opportunity__c,ordrRec.Id );
            updateorders.add(ordrRec);
        }
        update updateorders;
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
        list<Flower_Samples__c> flowesamples = new list<Flower_Samples__c>();
        for(OpportunityLineItem opplnItm:insertOpplnItm)
        {
            Flower_Samples__c flwsmpl = new Flower_Samples__c();
            flwsmpl.Opportunity__c = opplnItm.OpportunityId;
            flwsmpl.Product__c = opplnItm.Product2Id;
            flwsmpl.Quantity__c = opplnItm.Quantity;
            flwsmpl.Standard_Price__c = opplnItm.UnitPrice;
            flwsmpl.CurrencyIsoCode = opplnItm.CurrencyIsoCode;
            flowesamples.add(flwsmpl);
        }
        insert flowesamples;
       
        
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