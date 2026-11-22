@isTest
public class ForecastAvailabilityEmailAlert_UnitTest {

    private static ForecastSummary.WeeklyForecastRow row(String farm, String variety, String classification, Decimal monday, Decimal tuesday) {
        ForecastSummary.WeeklyForecastRow r = new ForecastSummary.WeeklyForecastRow();
        r.farm = farm;
        r.flowerName = variety;
        r.classification = classification;
        r.color = 'White';
        r.mondayQty = monday;
        r.tuesdayQty = tuesday;
        return r;
    }

    private static ForecastSummary.ForecastResponse sampleForecast() {
        ForecastSummary.ForecastResponse forecast = new ForecastSummary.ForecastResponse();
        Date weekStart = Date.newInstance(2026, 11, 23);
        for (Integer i = 0; i < 7; i++) {
            forecast.weekDates.add(String.valueOf(weekStart.addDays(i)));
        }

        ForecastSummary.ForecastClassificationGroup spray = new ForecastSummary.ForecastClassificationGroup();
        spray.classification = 'SPR';
        spray.forecastDetails.add(row('Sololo', 'Asteae', 'SPR', 50, 25));
        // TOTAL row as appended by getAvailableForecastPerLength: must not be shown or counted
        spray.forecastDetails.add(row(null, 'TOTAL', 'SPR', 50, 25));

        ForecastSummary.ForecastClassificationGroup standard = new ForecastSummary.ForecastClassificationGroup();
        standard.classification = 'STD';
        standard.forecastDetails.add(row('Maasai', 'Athena', 'STD', 100, -20));

        // Deliberately out of order: email lists STANDARD before SPRAY
        forecast.classifications.add(spray);
        forecast.classifications.add(standard);
        return forecast;
    }

    @IsTest
    static void testBuildBodyWithRows() {

        String body = ForecastAvailabilityEmailAlert.buildBody(sampleForecast(), 'Week 48');

        System.assert(body.indexOf('STANDARD') < body.indexOf('SPRAY'), 'STANDARD should be listed before SPRAY');
        System.assert(body.contains('Athena'), body);
        System.assert(body.contains('Asteae'), body);
        System.assert(body.contains('Total SPRAY'), body);
        System.assert(body.contains('Grand Total'), body);
        System.assert(!body.contains('<td>TOTAL</td>'), 'The screen TOTAL row should not be repeated');
        // Grand total of available: 100 - 20 + 50 + 25 = 155
        System.assert(body.contains('<strong>155</strong>'), body);
    }

    @IsTest
    static void testBuildBodyWithoutRows() {

        String body = ForecastAvailabilityEmailAlert.buildBody(new ForecastSummary.ForecastResponse(), 'Week 48');

        System.assert(body.contains('No forecast was recorded'), body);
    }

    @IsTest
    static void testSendForecastAvailability() {

        Test.startTest();
        ForecastAvailabilityEmailAlert.sendForecastAvailability(System.today());
        Integer emailInvocations = Limits.getEmailInvocations();
        Test.stopTest();

        System.assertEquals(1, emailInvocations, 'One Daily Forecast Availability email should be sent');
    }

    @IsTest
    static void testSchedule() {

        Test.startTest();
        String jobId = System.schedule('Test Forecast Availability Daily', '0 0 23 * * ?', new ForecastAvailabilityEmailAlert());
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM CronTrigger WHERE Id = :jobId]);
    }
}
