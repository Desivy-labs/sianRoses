@isTest
public class WeeklyOrdersEmailAlert_UnitTest {

    private static final String FARM = 'Maasai';

    @TestSetup
    static void setupData() {

        Id varietyRtId =
            Schema.SObjectType.Product2
            .getRecordTypeInfosByDeveloperName()
            .get('Variety')
            .getRecordTypeId();

        Product2 product = new Product2(
            Name = 'Asteae',
            ProductCode = 'RO001',
            Classification__c = 'SPR',
            Color__c = 'White',
            IsActive = true,
            General__c = true,
            RecordTypeId = varietyRtId
        );
        insert product;

        Flower_Variety__c flowerVariety = new Flower_Variety__c(Name = 'Asteae', Product__c = product.Id);
        insert flowerVariety;

        Farm_Variety__c farmVariety = new Farm_Variety__c(
            Name = 'Asteae',
            Product__c = product.Id,
            Farm__c = FARM,
            Farm_Name__c = FARM
        );
        insert farmVariety;

        Account acc = new Account(Name = 'Test Account', Active__c = true);
        insert acc;

        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            AccountId = acc.Id,
            StageName = 'Closed Won',
            CloseDate = System.today()
        );
        insert opp;

        // Confirmed order delivered today, so it falls in this week
        Order__c ord = new Order__c(Opportunity__c = opp.Id, Delivery_Date__c = System.today());
        insert ord;

        insert new Order_Product__c(
            Opportunity__c = opp.Id,
            Product__c = product.Id,
            Order__c = ord.Id,
            Flower_Variety__c = flowerVariety.Id,
            Farm__c = FARM,
            Status__c = 'Confirmed',
            Quantity__c = 100,
            Farm_Quantity__c = 100,
            Name = 'Asteae'
        );

        // 140 harvested exactly one week ago (last week) and 70 today (this week)
        Harvest__c lastWeekHarvest = new Harvest__c(Variety__c = farmVariety.Id, Quantity__c = 140);
        Harvest__c thisWeekHarvest = new Harvest__c(Variety__c = farmVariety.Id, Quantity__c = 70);
        insert new List<Harvest__c>{ lastWeekHarvest, thisWeekHarvest };
        Test.setCreatedDate(lastWeekHarvest.Id, DateTime.newInstanceGmt(System.today().addDays(-7), Time.newInstance(12, 0, 0, 0)));
    }

    private static ForecastSummary.ForecastResponse confirmedOrders(Boolean useLastWeekHarvest) {
        Date today = System.today();
        return ForecastSummary.getConfirmedOrders(
            ForecastEmailHelper.getIsoWeekYear(today),
            ForecastEmailHelper.getIsoWeek(today),
            'Group', null, null, useLastWeekHarvest
        );
    }

    @IsTest
    static void testLastWeekHarvest() {

        ForecastSummary.ForecastResponse orders = confirmedOrders(true);

        System.assertEquals(1, orders.classifications.size());
        ForecastSummary.WeeklyForecastRow row = orders.classifications[0].forecastDetails[0];
        System.assertEquals('Asteae', row.flowerName);
        System.assertEquals(140, row.harvestTotal, 'Only last week\'s harvest should be counted');
        System.assertEquals(20, row.harvestDailyAverage);
        System.assertEquals(100, row.totalOrders);
    }

    @IsTest
    static void testThisWeekHarvest() {

        ForecastSummary.ForecastResponse orders = confirmedOrders(false);

        ForecastSummary.WeeklyForecastRow row = orders.classifications[0].forecastDetails[0];
        System.assertEquals(70, row.harvestTotal, 'Only this week\'s harvest should be counted');
        System.assertEquals(10, row.harvestDailyAverage);
        System.assertEquals(100, row.totalOrders);
    }

    @IsTest
    static void testSendBothModes() {

        Test.startTest();
        WeeklyOrdersEmailAlert.sendWeeklyOrders(System.today(), true);
        WeeklyOrdersEmailAlert.sendWeeklyOrders(System.today(), false);
        Integer emailInvocations = Limits.getEmailInvocations();
        Test.stopTest();

        System.assertEquals(2, emailInvocations, 'One email per mode should be sent');
    }

    @IsTest
    static void testBuildBodyWithRows() {

        ForecastSummary.ForecastResponse orders = confirmedOrders(true);
        Date weekStart = Date.valueOf(orders.weekDates[0]);

        String lastWeekBody = WeeklyOrdersEmailAlert.buildBody(orders, 'Week X', weekStart, true);
        System.assert(lastWeekBody.contains('SPRAY'), lastWeekBody);
        System.assert(lastWeekBody.contains('Asteae'), lastWeekBody);
        System.assert(lastWeekBody.contains('Harvest Total (Last Week)'), lastWeekBody);
        System.assert(lastWeekBody.contains('Total SPRAY'), lastWeekBody);

        String thisWeekBody = WeeklyOrdersEmailAlert.buildBody(orders, 'Week X', weekStart, false);
        System.assert(thisWeekBody.contains('Harvest Total (This Week)'), thisWeekBody);
    }

    @IsTest
    static void testBuildBodyWithoutRows() {

        String body = WeeklyOrdersEmailAlert.buildBody(
            new ForecastSummary.ForecastResponse(), 'Week X', Date.newInstance(2026, 11, 16), true
        );

        System.assert(body.contains('No confirmed orders or harvest'), body);
    }

    @IsTest
    static void testSchedule() {

        Test.startTest();
        String dailyId = System.schedule('Test Confirmed Orders Daily', '0 0 23 * * ?', new WeeklyOrdersEmailAlert(false));
        String mondayId = System.schedule('Test Confirmed Orders Monday', '0 0 4 ? * MON', new WeeklyOrdersEmailAlert());
        Test.stopTest();

        System.assertEquals(2, [SELECT COUNT() FROM CronTrigger WHERE Id IN :new List<String>{ dailyId, mondayId }]);
    }
}
