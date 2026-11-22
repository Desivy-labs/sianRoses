@isTest
public class WeeklySummaryEmailAlert_UnitTest {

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

        Farm_Variety__c farmVariety = new Farm_Variety__c(
            Name = 'Asteae',
            Product__c = product.Id,
            Farm__c = FARM,
            Farm_Name__c = FARM
        );
        insert farmVariety;

        // Harvest is dated today, so it falls in the week containing today
        insert new Harvest__c(
            Variety__c = farmVariety.Id,
            Quantity__c = 200
        );
    }

    @IsTest
    static void testIsoWeek() {
        // Sunday 8 Nov 2026 closes ISO week 45 (2-8 Nov)
        System.assertEquals(45, WeeklySummaryEmailAlert.getIsoWeek(Date.newInstance(2026, 11, 8)));
        System.assertEquals(45, WeeklySummaryEmailAlert.getIsoWeek(Date.newInstance(2026, 11, 2)));
        System.assertEquals(46, WeeklySummaryEmailAlert.getIsoWeek(Date.newInstance(2026, 11, 9)));

        // 1 Jan 2027 (Friday) belongs to week 53 of 2026
        System.assertEquals(53, WeeklySummaryEmailAlert.getIsoWeek(Date.newInstance(2027, 1, 1)));
        System.assertEquals(2026, WeeklySummaryEmailAlert.getIsoWeekYear(Date.newInstance(2027, 1, 1)));

        // 4 Jan 2027 (Monday) starts week 1 of 2027
        System.assertEquals(1, WeeklySummaryEmailAlert.getIsoWeek(Date.newInstance(2027, 1, 4)));
        System.assertEquals(2027, WeeklySummaryEmailAlert.getIsoWeekYear(Date.newInstance(2027, 1, 4)));
    }

    @IsTest
    static void testSendWeeklySummary() {

        Test.startTest();
        WeeklySummaryEmailAlert.sendWeeklySummary(Date.today(), false);
        Integer emailInvocations = Limits.getEmailInvocations();
        Test.stopTest();

        System.assertEquals(1, emailInvocations, 'One Weekly Summary email should be sent');
    }

    @IsTest
    static void testBuildBodyWithRows() {

        Date today = Date.today();
        ForecastSummary.WeeklySummaryResponse summary = ForecastSummary.getWeeklySummary(
            WeeklySummaryEmailAlert.getIsoWeekYear(today),
            WeeklySummaryEmailAlert.getIsoWeek(today),
            'Group',
            null
        );
        System.assertEquals(1, summary.rows.size(), 'Harvest from setup should give one row');

        String body = WeeklySummaryEmailAlert.buildBody(summary, 'Week X', true);

        System.assert(body.contains('final weekly summary'), body);
        System.assert(body.contains('Asteae'), body);
        System.assert(body.contains('<strong>Totals</strong>'), body);
    }

    @IsTest
    static void testBuildBodyWithoutRows() {

        ForecastSummary.WeeklySummaryResponse summary = new ForecastSummary.WeeklySummaryResponse();

        String body = WeeklySummaryEmailAlert.buildBody(summary, 'Week X', false);

        System.assert(body.contains('summary to date'), body);
        System.assert(body.contains('No forecast, harvest or confirmed orders'), body);
    }

    @IsTest
    static void testSchedule() {

        Test.startTest();
        String dailyId = System.schedule('Test Weekly Summary Daily', '0 0 23 ? * MON-SAT', new WeeklySummaryEmailAlert(false));
        String sundayId = System.schedule('Test Weekly Summary Sunday', '0 0 23 ? * SUN', new WeeklySummaryEmailAlert(true));
        Test.stopTest();

        System.assertEquals(2, [SELECT COUNT() FROM CronTrigger WHERE Id IN :new List<String>{ dailyId, sundayId }]);
    }
}
