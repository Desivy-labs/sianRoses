@isTest
public class batchStockoutforecast_unitTestt {
    
    public static testMethod void testschedule() {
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
        list<Stock_In__c> stockinupdate =  new list<Stock_In__c>();
        for(sObject sckObj:stockin)
        {
            Stock_In__c stockInRecord = (Stock_In__c)sckObj;
			stockInRecord.Forecast_Date__c = system.today().addDays(-2);
            stockinupdate.add(stockInRecord);            
        }
        update stockinupdate;
        Test.startTest();
            batchStockoutForecastStock_Schedule m1 = new batchStockoutForecastStock_Schedule();
            String sch = '0 0 1 * * ?';
            system.schedule('Batch Schedule for Stock out of forecast stock', sch, m1);
        Test.stopTest();
    }

}