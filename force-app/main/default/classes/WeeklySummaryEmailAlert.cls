/*
* Emails the Forecast Summary "Weekly Summary" tab (all farms) for the week containing today.
*
* Scheduled twice (see scripts/apex/scheduleWeeklySummaryEmail.apex):
*   - Mon-Sat 11pm : week to date        -> new WeeklySummaryEmailAlert(false)
*   - Sunday 11pm  : final, week just ending -> new WeeklySummaryEmailAlert(true)
* Recipients come from the WeeklySummaryEmail custom label (comma separated).
*/
public with sharing class WeeklySummaryEmailAlert implements Schedulable {

    private Boolean isWeekEnd;

    public WeeklySummaryEmailAlert(Boolean isWeekEnd) {
        this.isWeekEnd = isWeekEnd == true;
    }

    public void execute(SchedulableContext context) {
        sendWeeklySummary(Date.today(), isWeekEnd);
    }

    public static void sendWeeklySummary(Date referenceDate, Boolean isWeekEnd) {

        Integer isoYear = getIsoWeekYear(referenceDate);
        Integer week = getIsoWeek(referenceDate);

        ForecastSummary.WeeklySummaryResponse summary =
            ForecastSummary.getWeeklySummary(isoYear, week, 'Group', null);

        List<String> emailAddress = new List<String>();
        for (String address : System.Label.WeeklySummaryEmail.split('[,;]')) {
            if (String.isNotBlank(address)) {
                emailAddress.add(address.trim());
            }
        }
        if (emailAddress.isEmpty()) {
            return;
        }

        String weekLabel = 'Week ' + week + ' (' + summary.weekStartDate.format() + ' - ' + summary.weekEndDate.format() + ')';
        String subject = isWeekEnd
            ? 'Weekly Summary - ' + weekLabel + ' - Final'
            : 'Weekly Summary - ' + weekLabel + ' - Week to date';

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setSubject(subject);
        mail.setToAddresses(emailAddress);
        mail.setHtmlBody(buildBody(summary, weekLabel, isWeekEnd));
        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ mail }, true);
    }

    @TestVisible
    private static String buildBody(ForecastSummary.WeeklySummaryResponse summary, String weekLabel, Boolean isWeekEnd) {

        String msg = 'Dear Team, <br />' +
            (isWeekEnd
                ? 'The following is the final weekly summary for ' + weekLabel + '.'
                : 'The following is the weekly summary to date for ' + weekLabel + '.') +
            '<br /><br />';

        if (summary.rows.isEmpty()) {
            return msg + 'No forecast, harvest or confirmed orders were recorded for this week.';
        }

        msg += '<table border="1" cellpadding="4" style="border-collapse:collapse"><thead><tr>' +
            '<th>Farm</th><th>Variety</th><th>Classification</th><th>Color</th>' +
            '<th>Total Forecast</th><th>Harvest Total</th><th>Total Orders</th>' +
            '<th>Forecast - Harvest</th><th>Harvest - Orders</th>' +
            '<th>Forecast Accuracy %</th><th>Sales %</th><th>Unsold %</th>' +
            '</tr></thead><tbody>';

        Decimal totalForecast = 0;
        Decimal totalHarvest = 0;
        Decimal totalOrders = 0;
        for (ForecastSummary.WeeklyForecastRow row : summary.rows) {
            msg += '<tr><td>' + text(row.farm) + '</td><td>' + text(row.flowerName) + '</td><td>' +
                text(row.classification) + '</td><td>' + text(row.color) + '</td>' +
                numberCell(row.totalForecast) + numberCell(row.harvestTotal) + numberCell(row.totalOrders) +
                numberCell(row.forecastLessHarvest) + numberCell(row.harvestLessOrders) +
                percentCell(row.forecastAccuracy) + percentCell(row.salesPercent) + percentCell(row.unsoldPercent) +
                '</tr>';
            totalForecast += row.totalForecast;
            totalHarvest += row.harvestTotal;
            totalOrders += row.totalOrders;
        }

        // Totals row uses the same formulas as ForecastSummary.getWeeklySummary
        msg += '<tr><td colspan="4"><strong>Totals</strong></td>' +
            numberCell(totalForecast) + numberCell(totalHarvest) + numberCell(totalOrders) +
            numberCell(totalForecast - totalHarvest) + numberCell(totalHarvest - totalOrders) +
            percentCell(percentOf(totalHarvest, totalForecast)) +
            percentCell(percentOf(totalOrders, totalHarvest)) +
            percentCell(percentOf(totalHarvest - totalOrders, totalHarvest)) +
            '</tr></tbody></table>';

        return msg;
    }

    /*
    * ISO 8601 week: weeks start Monday, week 1 contains the year's first Thursday.
    * DateTime.format('w') is locale based (US weeks start Sunday), so it is not used here.
    */
    @TestVisible
    private static Integer getIsoWeek(Date d) {
        Date thursday = isoThursday(d);
        return Date.newInstance(thursday.year(), 1, 1).daysBetween(thursday) / 7 + 1;
    }

    @TestVisible
    private static Integer getIsoWeekYear(Date d) {
        return isoThursday(d).year();
    }

    private static Date isoThursday(Date d) {
        Integer isoDayOfWeek = Integer.valueOf(
            DateTime.newInstance(d, Time.newInstance(0, 0, 0, 0)).format('u')
        );
        return d.addDays(4 - isoDayOfWeek);
    }

    private static Decimal percentOf(Decimal part, Decimal whole) {
        return whole > 0 ? (part * 100 / whole).setScale(0, RoundingMode.HALF_UP) : 0;
    }

    private static String text(String value) {
        return value != null ? value.escapeHtml4() : '';
    }

    private static String numberCell(Decimal value) {
        return '<td align="right">' + (value != null ? value.format() : '0') + '</td>';
    }

    private static String percentCell(Decimal value) {
        return '<td align="right">' + (value != null ? value.format() : '0') + '%</td>';
    }
}
