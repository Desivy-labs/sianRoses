@isTest
public class ForecastEmailHelper_UnitTest {

    @IsTest
    static void testIsoWeek() {
        System.assertEquals(47, ForecastEmailHelper.getIsoWeek(Date.newInstance(2026, 11, 22)));
        System.assertEquals(48, ForecastEmailHelper.getIsoWeek(Date.newInstance(2026, 11, 23)));

        // 1 Jan 2027 (Friday) belongs to week 53 of 2026
        System.assertEquals(53, ForecastEmailHelper.getIsoWeek(Date.newInstance(2027, 1, 1)));
        System.assertEquals(2026, ForecastEmailHelper.getIsoWeekYear(Date.newInstance(2027, 1, 1)));

        // 4 Jan 2027 (Monday) starts week 1 of 2027
        System.assertEquals(1, ForecastEmailHelper.getIsoWeek(Date.newInstance(2027, 1, 4)));
        System.assertEquals(2027, ForecastEmailHelper.getIsoWeekYear(Date.newInstance(2027, 1, 4)));
    }

    @IsTest
    static void testFormatting() {
        System.assertEquals('STANDARD', ForecastEmailHelper.classificationTitle('STD'));
        System.assertEquals('SPRAY', ForecastEmailHelper.classificationTitle('SPR'));
        System.assertEquals('SUMMER', ForecastEmailHelper.classificationTitle('SUM'));
        System.assertEquals('None', ForecastEmailHelper.classificationTitle(null));
        System.assertEquals('&lt;b&gt;', ForecastEmailHelper.text('<b>'));
        System.assertEquals('', ForecastEmailHelper.text(null));
        System.assertEquals('<td align="right">0</td>', ForecastEmailHelper.numberCell(null));
        System.assert(!ForecastEmailHelper.recipients().isEmpty(), 'WeeklySummaryEmail label should hold recipients');
    }
}
