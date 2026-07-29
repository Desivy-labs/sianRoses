@isTest
public class MixedRainbowOrder_UnitTest {

    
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
        
        Warehouse__c wh = new  Warehouse__c();
        wh.Farm__c = 'Maasai';
        wh.Warehouse_Code__c = 'RCS001MA';
        wh.Name = 'Receiving Cold Store';
        wh.Type__c = 'Cold Store';
        
        insert wh;
        
        list<Stock_In__c> stckIns = new list<Stock_In__c>();
        list<Stock_in__c> stocks = new list<Stock_in__c>();
        list<Stock_in__c> stocks1 = new list<Stock_in__c>();
        list<Stock_in__c> stocks2 = new list<Stock_in__c>();
        list<Stock_in__c> stocks3 = new list<Stock_in__c>();
        list<Stock_in__c> stocks4 = new list<Stock_in__c>();
        list<Stock_in__c> stocks6 = new list<Stock_in__c>();
        list<Inventory__c> invents = new list<Inventory__c>();
        list<Flower_Variety__c> flwrVrtys = new list<Flower_Variety__c>();
        for(sObject skObj:stockin)
        {
            Stock_In__c  sckIn = (Stock_In__c)skObj;
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01942')
            {
                sckIn.BUCKET_ID__C = 'BKT-MFL-05964';
                stocks.add(sckIn);
            }
           
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01670')
            {
                sckIn.BUCKET_ID__C = null;
                stocks1.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-05395')
            {
                sckIn.Quantity__c = null;
                stocks2.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01894')
            {
                sckIn.Flower_Variety__c = null;
                stocks3.add(sckIn);
            }
			if(sckIn.BUCKET_ID__C == 'BKT-MFL-01602')
            {
                inventory__c invt = new inventory__c();
                invt.Farm__c = sckin.Farm__c;
                invt.Flower_Variety__c = sckIn.Flower_Variety__c;
                invt.Product__c = sckIn.Product__c;
                invt.Type__c = 'Cold Store';
                invt.Warehouse__c = wh.id;
                invents.add(invt);
                
                
                /*Flower_Variety__c fv = new Flower_Variety__c();
                fv.Name = sckIn.Flower_Name__c;
                fv.Product__c = sckIn.Product__c;
                flwrVrtys.add(fv);*/
                stocks4.add(sckIn);
            }
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-02655')
            {
                sckIn.BUCKET_ID__C = 'BKT-MFL-02538';
                
                stocks6.add(sckIn);
            }
            
            stckIns.add(sckIn);
            
        }
        update stocks;
        update stocks1;
        insert invents;
        list<Stock_In__c> stckIn5 = new list<Stock_In__c>();
        for(Stock_in__c stck: stocks4)
        {
            stock_in__c newStck = stck.clone(false, false, false, false);
            newStck.Inventory__c = invents[0].Id;
            stckIn5.add(newStck);
        }
        update stocks4;
        //insert flwrVrtys;
        map<Id,id> mapFlowerVarietyid = new map<Id,id>();
        map<Id,id> mapProductid = new map<Id,id>();
        for(sObject objFarmVariety: farmVariety)
        {
            Farm_Variety__c fv = (Farm_Variety__c)objFarmVariety;
            mapProductid.put(fv.id,fv.Product__c);
            mapFlowerVarietyid.put(fv.Id,fv.Flower_Variety__c);
            
        }
        list<Harvest__c> harvests =  new list<Harvest__c>();
        list<Harvest__c> emptyBucket =  new list<Harvest__c>();
        list<Harvest__c> updateStock =  new list<Harvest__c>();
        list<Inventory__c> inventories =  new list<Inventory__c>();
       
        
        for(sObject hrvst:harvest)
        {
             Harvest__c hv = (Harvest__c)hrvst;
            if(hv.Bucket_ID__c == 'BKT-MFL-06334')
            {
                hv.Stock_In__c = null;
                harvests.add(hv);
                inventory__c invt = new inventory__c();
                invt.Farm__c = 'Maasai';
                invt.Flower_Variety__c = mapFlowerVarietyid.get(hv.Variety__c);
                invt.Product__c = mapProductid.get(hv.Variety__c);
                invt.Type__c = 'Cold Store';
                invt.Warehouse__c = wh.id;
                inventories.add(invt); 
        
            }
            if(hv.Bucket_ID__c == 'BKT-MFL-02538')
            {
                hv.Stock_In__c = null;
                updateStock.add(hv);
            }
        }
        update harvests;
        update updateStock;
        insert inventories;
        
        Opportunity oppRecord = (Opportunity)opp[0];  
        oppRecord.Pricebook2Id = pricebookIds;
        oppRecord.Name = 'APH SVENKA AB TOP-FS';
        oppRecord.Consignment_Number__c = '';
		oppRecord.StageName='Ready for order';
        oppRecord.Account_Freight__c = null;
        update oppRecord;
       
        Account_Freight__c af = new Account_Freight__c();
        af.Account__c = oppRecord.AccountId;
        insert af;
        
        Mixed_Rainbow__c mxdRainbow =  new Mixed_Rainbow__c();
        mxdRainbow.Classification__c = 'Spray';
        mxdRainbow.Cut_Stage__c = 3.5;
        mxdRainbow.Headsize__c = '2.5';
        mxdRainbow.Length__c = 50;
        mxdRainbow.Mixed__c ='Mixed'; 
        mxdRainbow.Number_of_Bunch__c =20;
        mxdRainbow.Opportunity__c = oppRecord.Id;
        mxdRainbow.Quantity__c = 1000;
        mxdRainbow.Type__c = 'Mixed';
        insert mxdRainbow;
        
	    mxdRainbow.Color__c ='Red';   
        
        update mxdRainbow;
        
        
        system.debug('=======================================================>'+stckIn5[0].Quantity__c);
        
        
        
       
        
    }
   
}