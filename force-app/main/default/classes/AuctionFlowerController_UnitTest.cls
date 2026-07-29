@isTest
public class AuctionFlowerController_UnitTest {
    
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
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        
        list<Inventory__c> inventories =  new list<Inventory__c>();
        for(sObject invObj:inventory)
        {
            Inventory__c inv = (Inventory__c)invObj;
            inv.Type__c = 'Cold Store';
           	inventories.add(inv);
        }
        update inventories;
        Opportunity oppRecord = (Opportunity)opp[0];  
        oppRecord.Pricebook2Id = pricebookIds;
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
        update oppRecord;
        
        for(sObject stckObj:stockin)
        {
            Stock_in__c stck = (Stock_in__c)stckObj;
           	stckIns.add(stck);
            system.debug('================>'+stck.Farm__c);
        }
        list<Account> accounts = new list<Account>();
        for(sObject acc:accs)
        {
            Account accRcrd = (Account)acc;
           accounts.add(accRcrd);
        }
        list<Flower_Variety__c> fvs = new list<Flower_Variety__c>();
        map<Id,Flower_Variety__c> mapFlowerVariety = new map<Id,Flower_Variety__c>();
        for(sObject fv:flowerVariety)
        {
           Flower_Variety__c fvRcrd = (Flower_Variety__c)fv;
           mapFlowerVariety.put(fvRcrd.Id,fvRcrd);
           fvs.add(fvRcrd);
        }
        
        fvs[0].name = 'SSB KE ( 97.8cmx36.8cmx24.4cm)';
        update fvs[0];
        list<Order__c> ordrs = new list<Order__c>();
        for(sObject ord:ords)
        {
           Order__c ordRcrd = (Order__c)ord;
           ordrs.add(ordRcrd);
        }
		ordrs[0].Name = ordrs[0].Account_Name__c+' '+String.valueOf(system.today()).replaceAll('-','');
        //ordrs[0].Account__c = accounts[0].Id;
        update ordrs[0];
        Test.getStandardPricebookId();
        AuctionFlowerController.fetchAvailableStockIn(mapFlowerVariety.get(stckIns[2].Flower_Variety__c).Name);
        AuctionFlowerController.fetchAvailableStockIn('');
        AuctionFlowerController.createAuctionOrderRecords(jsonString(stckIns[0]),String.valueOf(system.today()),ordrs[0].Account__c, ordrs[0].Account_Name__c);  
        AuctionFlowerController.createAuctionOrderRecords(jsonString(stckIns[0]),String.valueOf(system.today()),accounts[0].Id, accounts[0].Name);
        AuctionFlowerController.fetchAccount('APH SVENKA AB TOP-FS');
    }
    static string jsonString(Stock_In__c stck)
    {
        String json = '[{"Auctionstock":{"Id":"'+stck.Id+'","Flower_Age__c":"43 days 1 hours 15 mins","Flower_Variety__c":"'+stck.Flower_Variety__c+'","Product__c":"'+stck.Product__c+'","Greenhouse__c":"'+stck.Greenhouse__c+'","Remaining_Allocated_Quantity__c":100,"Inventory__c":"'+stck.Inventory__c+'","Bucket_Id__c":"BKT-MFL-10106","Flower_Variety__r":{"Name":"Admission 40","Id":"'+stck.Flower_Variety__c+'"},"Greenhouse__r":{"Name":"3403","Id":"'+stck.Greenhouse__c+'"}},"QuantityAllocation":100,"stockId":"'+stck.Id+'"}]';
		return json;
    }
    
}