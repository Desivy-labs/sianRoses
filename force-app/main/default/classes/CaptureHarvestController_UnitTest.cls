@isTest
public class CaptureHarvestController_UnitTest {
    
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
        list<Greenhouse__c> greens = new list<Greenhouse__c>();
        for(sObject gnObj:greenhouse)
        {
            Greenhouse__C gn = (Greenhouse__C)gnObj;
            if(gn.SAP_ID__C == 'GHMF0602' && gn.Warehouse_Code__c == 'GHMF0602')
            {
                gn.SAP_ID__C = 'GHMF2900';
                gn.Warehouse_Code__c = 'GHMF2900';
                greens.add(gn);
            }
        }
        list<Harvest__c> harvsts = new list<Harvest__c>();
        for(sObject hvObj:harvest)
        {
            Harvest__c hv = (Harvest__C)hvObj;
            system.debug('harvest Records================================>'+hv.Bucket_ID__c);
           
            harvsts.add(hv);
           
        }
        list<Farm_Variety__c> fvs = new list<Farm_Variety__c>();
        for(sObject fvObj:farmVariety)
        {
            Farm_Variety__c fv = (Farm_Variety__c)fvObj;
            fvs.add(fv);
        }
        fvs[0].Greenhouses__c = 'GHMF3208';
        update  fvs[0];
        list<Stock_in__c> stocks = new list<Stock_in__c>();
        for(sObject skObj:stockin)
        {
            Stock_In__c  sckIn = (Stock_In__c)skObj;
            if(sckIn.BUCKET_ID__C == 'BKT-MFL-01942')
            {
                sckIn.BUCKET_ID__C = 'BKT-MFL-06334';
                stocks.add(sckIn);
            }
        }
        update stocks;
        system.debug('=====================================>'+farmVariety);
        update greens;
        ApexPages.StandardController sc = new ApexPages.StandardController(harvsts[0]);
        CaptureHarvestController ch = new CaptureHarvestController(sc);
        ch.fetchVariety_HW();
        ch.harvestsummary();
        ch.newScan_HW();
        ch.scanQR();
        ch.scanQR_HW();
        ch.anotherScan_HW();
        
        
        ApexPages.StandardController sc2 = new ApexPages.StandardController(harvsts[1]);
        CaptureHarvestController ch2 = new CaptureHarvestController(sc2);
        ch2.fetchVariety_HW();
        ch2.harvestsummary();
        ch2.newScan_HW();
        ch2.scanQR();
        ch2.scanQR_HW();
        ch2.anotherScan_HW();
        
        harvsts[2].Bucket_ID__c =  null;
        ApexPages.StandardController sc3 = new ApexPages.StandardController(harvsts[2]);
        CaptureHarvestController ch3 = new CaptureHarvestController(sc3);
        ch3.anotherScan_HW();
        ch3.captureHarvestDetails();
        ch3.newScan();
        
        harvsts[3].Variety__c =  null;
        ApexPages.StandardController sc4 = new ApexPages.StandardController(harvsts[3]);
        CaptureHarvestController ch4 = new CaptureHarvestController(sc4);
        ch4.anotherScan_HW();
        
        harvsts[5].Quantity__c =  null;
        ApexPages.StandardController sc5 = new ApexPages.StandardController(harvsts[5]);
        CaptureHarvestController ch5 = new CaptureHarvestController(sc5);
        ch5.anotherScan_HW();
     
        
        
        
                /* newAccountPlan testAccPlan = new newAccountPlan(sc);
        
        PageReference pageRef = Page.AccountPlan;
        pageRef.getParameters().put('id', String.valueOf(testAccountPlanInsert.Id));
        Test.setCurrentPage(pageRef);*/
    }
   

}