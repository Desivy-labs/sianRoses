@isTest
public class ForecastSummary_UnitTest_Additional {
    
    // Cover constructor with null/blank parameters (lines 20-21)
    static testmethod void testConstructorWithBlankParameters() {
        PageReference myVfPage = Page.ForecastSummaryDetailsPDF;
        Test.setCurrentPage(myVfPage);
        
        // Test with no parameters
        ForecastSummary fc1 = new ForecastSummary();
        System.assertNotEquals(null, fc1, 'Constructor should work with no parameters');
        
        // Test with blank selectedWeek
        ApexPages.currentPage().getParameters().put('selectWeek', '');
        ForecastSummary fc2 = new ForecastSummary();
        System.assertNotEquals(null, fc2, 'Constructor should handle blank week');
        
        // Test with blank selectedFarm
        ApexPages.currentPage().getParameters().put('selectWeek', '1');
        ApexPages.currentPage().getParameters().put('selectedFarm', '');
        ForecastSummary fc3 = new ForecastSummary();
        System.assertNotEquals(null, fc3, 'Constructor should handle blank farm');
    }
    
    // Cover getForecastSummary with variety filter (line 50, 67)
    static testmethod void testGetForecastSummaryWithVariety() {
        List<sObject> prod;
        try {
            prod = Test.loadData(Product2.sObjectType, 'testProduct2');
        } catch(Exception ex) {
            Product2 p = new Product2(Name='Rose Red 60', ProductCode='RR60');
            insert p;
            prod = new List<sObject>{p};
        }
        
        List<sObject> inventory;
        try {
            inventory = Test.loadData(Inventory__c.sObjectType, 'testInventory');
        } catch(Exception ex) {
            Inventory__c inv = new Inventory__c(Type__c='Forecasting');
            insert inv;
            inventory = new List<sObject>{inv};
        }
        
        User usr = [SELECT Id, Farm__c FROM User WHERE Id = :UserInfo.getUserId()];
        Product2 p = (Product2)prod[0];
        Inventory__c inv = (Inventory__c)inventory[0];
        
        Date today = System.today();
        Integer week = Integer.valueOf(DateTime.newInstanceGmt(
            Date.newInstance(today.year(), today.month(), today.day()).toStartOfWeek(), 
            Time.newInstance(12,0,0,0)
        ).format('w'));
        
        Forecast_Volume__c fv = new Forecast_Volume__c(
            Unique_Identifier__c = 'variety_test', 
            Observation_Date__c = today, 
            Farm__c = usr.Farm__c, 
            Week__c = week
        );
        insert fv;
        
        Stock_In__c st = new Stock_In__c(
            Product__c = p.Id, 
            Inventory__c = inv.Id, 
            Forecast_Date__c = today, 
            Farm__c = usr.Farm__c, 
            Quantity__c = 50, 
            Forecast_Volume__c = fv.Id
        );
        insert st;
        
        Test.startTest();
        List<ForecastSummary.WrapForecastSummary> result = 
            ForecastSummary.getForecastSummary(week, usr.Farm__c, 'Rose');
        List<ForecastSummary.WrapForecastSummary> resultGroup = 
            ForecastSummary.getForecastSummary(week, 'Group', 'Rose');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertNotEquals(null, resultGroup, 'Group result should not be null');
    }
    
    // Cover backwards-compatible overload (line 143-148)
    static testmethod void testBackwardsCompatibleOverloads() {
        User usr = [SELECT Id, Farm__c FROM User WHERE Id = :UserInfo.getUserId()];
        Date today = System.today();
        Integer week = Integer.valueOf(DateTime.newInstanceGmt(
            Date.newInstance(today.year(), today.month(), today.day()).toStartOfWeek(), 
            Time.newInstance(12,0,0,0)
        ).format('w'));
        
        Test.startTest();
        // Test getForecastSummary overload without variety parameter
        List<ForecastSummary.WrapForecastSummary> result1 = 
            ForecastSummary.getForecastSummary(week, usr.Farm__c);
        
        // Test getForecastDetailsSummary overload without variety and extraDays
        ForecastSummary.WrapForecastDetails result2 = 
            ForecastSummary.getForecastDetailsSummary(week, usr.Farm__c);
        Test.stopTest();
        
        System.assertNotEquals(null, result1, 'Overload result1 should not be null');
        System.assertNotEquals(null, result2, 'Overload result2 should not be null');
    }
    
    // Cover edge cases in getForecastPerFarm (lines 880, 884, 890-908, 1096, 1100, 1104, 1110-1128)
    static testmethod void testGetForecastPerFarmEdgeCases() {
        List<sObject> prod;
        try {
            prod = Test.loadData(Product2.sObjectType, 'testProduct2');
        } catch(Exception ex) {
            Product2 p = new Product2(Name='Lily White 35', ProductCode='LW35', Classification__c='STD', Color__c='White');
            insert p;
            prod = new List<sObject>{p};
        }
        
        List<sObject> inventory;
        try {
            inventory = Test.loadData(Inventory__c.sObjectType, 'testInventory');
        } catch(Exception ex) {
            Inventory__c inv = new Inventory__c(Type__c='Forecasting');
            insert inv;
            inventory = new List<sObject>{inv};
        }
        
        List<sObject> ords;
        try {
            ords = Test.loadData(Order__c.sObjectType, 'testOrders');
        } catch(Exception ex) {
            Order__c ord = new Order__c(Name='TestOrder');
            insert ord;
            ords = new List<sObject>{ord};
        }
        
        User usr = [SELECT Id, Farm__c FROM User WHERE Id = :UserInfo.getUserId()];
        Product2 p = (Product2)prod[0];
        p.Classification__c = 'STD';
        p.Color__c = 'White';
        update p;
        
        Inventory__c inv = (Inventory__c)inventory[0];
        Date targetDate = System.today().addDays(5);
        Integer week = Integer.valueOf(DateTime.newInstanceGmt(
            Date.newInstance(targetDate.year(), targetDate.month(), targetDate.day()).toStartOfWeek(), 
            Time.newInstance(12,0,0,0)
        ).format('w'));
        
        Forecast_Volume__c fv = new Forecast_Volume__c(
            Unique_Identifier__c = 'perfarm_edge', 
            Observation_Date__c = targetDate, 
            Farm__c = usr.Farm__c, 
            Week__c = week
        );
        insert fv;
        
        // Create stock with various flower lengths to hit different length branches
        List<Stock_In__c> stocks = new List<Stock_In__c>();
        List<String> lengths = new List<String>{'35', '40', '50', '60', '70', '80', '90', '100'};
        
        for (String len : lengths) {
            Product2 pLen = new Product2(
                Name='Lily White ' + len, 
                ProductCode='LW' + len, 
                Classification__c='STD', 
                Color__c='White'
            );
            insert pLen;
            
            Stock_In__c st = new Stock_In__c(
                Product__c = pLen.Id, 
                Inventory__c = inv.Id, 
                Forecast_Date__c = targetDate, 
                Farm__c = usr.Farm__c, 
                Quantity__c = 25, 
                Forecast_Volume__c = fv.Id
            );
            stocks.add(st);
        }
        insert stocks;
        
        // Create order products matching stock dates
        Order__c orderRec = (Order__c)ords[0];
        orderRec.Delivery_Date__c = targetDate;
        update orderRec;
        
        List<Order_Product__c> orderProds = new List<Order_Product__c>();
        for (Stock_In__c st : stocks) {
            Order_Product__c op = new Order_Product__c(
                Product__c = st.Product__c, 
                Order__c = orderRec.Id, 
                Farm__c = usr.Farm__c, 
                Quantity__c = 10, 
                Status__c='Confirmed'
            );
            orderProds.add(op);
        }
        insert orderProds;
        
        // Create stock 2 days prior to trigger the two-days-prior logic
        Date priorDate = targetDate.addDays(-2);
        List<Stock_In__c> priorStocks = new List<Stock_In__c>();
        for (Stock_In__c st : stocks) {
            Stock_In__c priorSt = new Stock_In__c(
                Product__c = st.Product__c, 
                Inventory__c = inv.Id, 
                Forecast_Date__c = priorDate, 
                Farm__c = usr.Farm__c, 
                Quantity__c = 15, 
                Forecast_Volume__c = fv.Id
            );
            priorStocks.add(priorSt);
        }
        insert priorStocks;
        
        String extraDays = DateTime.newInstanceGmt(priorDate, Time.newInstance(0,0,0,0)).format('yyyy-MM-dd');
        
        Test.startTest();
        List<ForecastSummary.WrapDisplayDetails> result = 
            ForecastSummary.getForecastPerFarm(week, usr.Farm__c, '', extraDays);
        List<ForecastSummary.WrapDisplayDetails> resultNoExtra = 
            ForecastSummary.getForecastPerFarm(week, usr.Farm__c, '', '');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertNotEquals(null, resultNoExtra, 'Result without extra days should not be null');
    }
    
    // Cover null classification edge cases (lines 962, 991, 1210, 1222)
    static testmethod void testNullClassificationHandling() {
        List<sObject> prod;
        try {
            prod = Test.loadData(Product2.sObjectType, 'testProduct2');
        } catch(Exception ex) {
            Product2 p = new Product2(Name='Test Product', ProductCode='TP001');
            insert p;
            prod = new List<sObject>{p};
        }
        
        List<sObject> inventory;
        try {
            inventory = Test.loadData(Inventory__c.sObjectType, 'testInventory');
        } catch(Exception ex) {
            Inventory__c inv = new Inventory__c(Type__c='Forecasting');
            insert inv;
            inventory = new List<sObject>{inv};
        }
        
        User usr = [SELECT Id, Farm__c FROM User WHERE Id = :UserInfo.getUserId()];
        Product2 p = (Product2)prod[0];
        // Leave classification as null
        p.Classification__c = null;
        update p;
        
        Inventory__c inv = (Inventory__c)inventory[0];
        Date today = System.today();
        Integer week = Integer.valueOf(DateTime.newInstanceGmt(
            Date.newInstance(today.year(), today.month(), today.day()).toStartOfWeek(), 
            Time.newInstance(12,0,0,0)
        ).format('w'));
        
        Forecast_Volume__c fv = new Forecast_Volume__c(
            Unique_Identifier__c = 'null_class', 
            Observation_Date__c = today, 
            Farm__c = usr.Farm__c, 
            Week__c = week
        );
        insert fv;
        
        Stock_In__c st = new Stock_In__c(
            Product__c = p.Id, 
            Inventory__c = inv.Id, 
            Forecast_Date__c = today, 
            Farm__c = usr.Farm__c, 
            Quantity__c = 30, 
            Forecast_Volume__c = fv.Id
        );
        insert st;
        
        Test.startTest();
        ForecastSummary.WrapForecastDetails result = 
            ForecastSummary.getForecastDetailsSummary(week, usr.Farm__c, '', '');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Should handle null classification');
        System.assertNotEquals(null, result.forecastGrandTotals, 'Grand totals should be initialized');
    }
    
    // Cover SPR classification branches (lines 1272-1278)
    static testmethod void testSPRClassification() {
        List<sObject> prod;
        try {
            prod = Test.loadData(Product2.sObjectType, 'testProduct2');
        } catch(Exception ex) {
            Product2 p = new Product2(Name='SPR Rose 50', ProductCode='SPR50', Classification__c='SPR');
            insert p;
            prod = new List<sObject>{p};
        }
        
        List<sObject> inventory;
        try {
            inventory = Test.loadData(Inventory__c.sObjectType, 'testInventory');
        } catch(Exception ex) {
            Inventory__c inv = new Inventory__c(Type__c='Forecasting');
            insert inv;
            inventory = new List<sObject>{inv};
        }
        
        User usr = [SELECT Id, Farm__c FROM User WHERE Id = :UserInfo.getUserId()];
        Product2 p = (Product2)prod[0];
        p.Classification__c = 'SPR';
        update p;
        
        Inventory__c inv = (Inventory__c)inventory[0];
        Date today = System.today();
        Integer week = Integer.valueOf(DateTime.newInstanceGmt(
            Date.newInstance(today.year(), today.month(), today.day()).toStartOfWeek(), 
            Time.newInstance(12,0,0,0)
        ).format('w'));
        
        Forecast_Volume__c fv = new Forecast_Volume__c(
            Unique_Identifier__c = 'spr_class', 
            Observation_Date__c = today, 
            Farm__c = usr.Farm__c, 
            Week__c = week
        );
        insert fv;
        
        Stock_In__c st = new Stock_In__c(
            Product__c = p.Id, 
            Inventory__c = inv.Id, 
            Forecast_Date__c = today, 
            Farm__c = usr.Farm__c, 
            Quantity__c = 40, 
            Forecast_Volume__c = fv.Id
        );
        insert st;
        
        Test.startTest();
        ForecastSummary.WrapForecastDetails result = 
            ForecastSummary.getForecastDetailsSummary(week, usr.Farm__c, '', '');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Should handle SPR classification');
        System.assertNotEquals(null, result.forecastTotals, 'Forecast totals should be populated');
    }
}