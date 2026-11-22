/*
* Emails the Forecast Summary "Forecast Daily breakdown by Farm" tab (all farms) for the week
* containing today: forecast still available per day after confirmed orders
* (forecast - confirmed orders; negative = orders exceed forecast).
*
* Scheduled daily at 11pm by scripts/apex/scheduleForecastEmails.apex.
* Recipients come from the WeeklySummaryEmail custom label (comma separated).
*/
public with sharing class ForecastAvailabilityEmailAlert implements Schedulable {

    public void execute(SchedulableContext context) {
        sendForecastAvailability(Date.today());
    }

    public static void sendForecastAvailability(Date referenceDate) {

        List<String> emailAddress = ForecastEmailHelper.recipients();
        if (emailAddress.isEmpty()) {
            return;
        }

        Integer week = ForecastEmailHelper.getIsoWeek(referenceDate);
        ForecastSummary.ForecastResponse forecast = ForecastSummary.getAvailableForecastPerLength(
            ForecastEmailHelper.getIsoWeekYear(referenceDate), week, 'Group', null
        );

        Date weekStart = Date.valueOf(forecast.weekDates[0]);
        String weekLabel = ForecastEmailHelper.weekLabel(week, weekStart);

        ForecastEmailHelper.send(
            emailAddress,
            'Daily Forecast Availability - ' + weekLabel,
            buildBody(forecast, weekLabel)
        );
    }

    @TestVisible
    private static String buildBody(ForecastSummary.ForecastResponse forecast, String weekLabel) {

        String msg = 'Dear Team, <br />' +
            'The following is the forecast available per day for ' + weekLabel +
            ' after confirmed orders (forecast less confirmed orders; a negative figure means orders exceed the forecast).' +
            '<br /><br />';

        if (forecast.classifications.isEmpty()) {
            return msg + 'No forecast was recorded for this week.';
        }

        String header = ForecastEmailHelper.tableStart() + '<thead><tr>' +
            '<th>Farm</th><th>Variety</th><th>Classification</th><th>Color</th>' +
            ForecastEmailHelper.dayHeaders(forecast.weekDates) +
            '<th>Total</th></tr></thead><tbody>';

        Decimal[] grand = new Decimal[]{ 0, 0, 0, 0, 0, 0, 0, 0 };
        for (ForecastSummary.ForecastClassificationGroup grp : ForecastEmailHelper.sortGroups(forecast.classifications)) {

            String title = ForecastEmailHelper.classificationTitle(grp.classification);
            msg += '<strong>' + title + '</strong><br />' + header;

            Decimal[] totals = new Decimal[]{ 0, 0, 0, 0, 0, 0, 0, 0 };
            for (ForecastSummary.WeeklyForecastRow row : ForecastEmailHelper.sortRows(grp.forecastDetails)) {
                // getAvailableForecastPerLength appends its own TOTAL row; totals are built here instead
                if (row.flowerName == 'TOTAL' && String.isBlank(row.farm)) {
                    continue;
                }
                Decimal[] values = ForecastEmailHelper.dailyValues(row);
                Decimal rowTotal = 0;
                for (Decimal value : values) {
                    rowTotal += value;
                }
                values.add(rowTotal);

                msg += '<tr>' + ForecastEmailHelper.labelCells(row);
                for (Integer i = 0; i < values.size(); i++) {
                    msg += ForecastEmailHelper.numberCell(values[i]);
                    totals[i] += values[i];
                    grand[i] += values[i];
                }
                msg += '</tr>';
            }
            msg += ForecastEmailHelper.totalsRow('Total ' + title, totals) + '</tbody></table><br />';
        }

        if (forecast.classifications.size() > 1) {
            msg += ForecastEmailHelper.tableStart() + '<tbody>' +
                ForecastEmailHelper.totalsRow('Grand Total', grand) + '</tbody></table>';
        }
        return msg;
    }
}
