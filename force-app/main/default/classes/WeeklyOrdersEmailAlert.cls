/*
* Emails the Forecast Summary "Confirmed Orders per Variety" tab (all farms) for the week
* containing today: this week's confirmed orders per day against a harvest total and
* daily average production.
*
*   new WeeklyOrdersEmailAlert(false) : harvest from this week   (daily 11pm)
*   new WeeklyOrdersEmailAlert(true)  : harvest from last week   (Monday 4am,
*                                       "Select Last Week Average" ticked on the screen)
*
* Scheduled by scripts/apex/scheduleForecastEmails.apex.
* Recipients come from the WeeklySummaryEmail custom label (comma separated).
*/
public with sharing class WeeklyOrdersEmailAlert implements Schedulable {

    private Boolean useLastWeekHarvest;

    public WeeklyOrdersEmailAlert() {
        this(true);
    }

    public WeeklyOrdersEmailAlert(Boolean useLastWeekHarvest) {
        this.useLastWeekHarvest = useLastWeekHarvest == true;
    }

    public void execute(SchedulableContext context) {
        sendWeeklyOrders(Date.today(), useLastWeekHarvest);
    }

    public static void sendWeeklyOrders(Date referenceDate, Boolean useLastWeekHarvest) {

        List<String> emailAddress = ForecastEmailHelper.recipients();
        if (emailAddress.isEmpty()) {
            return;
        }

        Integer week = ForecastEmailHelper.getIsoWeek(referenceDate);
        ForecastSummary.ForecastResponse orders = ForecastSummary.getConfirmedOrders(
            ForecastEmailHelper.getIsoWeekYear(referenceDate), week, 'Group', null, null, useLastWeekHarvest == true
        );

        Date weekStart = Date.valueOf(orders.weekDates[0]);
        String weekLabel = ForecastEmailHelper.weekLabel(week, weekStart);
        String subject = 'Weekly Confirmed Orders - ' + weekLabel +
            (useLastWeekHarvest == true ? ' - Last Week Harvest' : ' - This Week Harvest');

        ForecastEmailHelper.send(emailAddress, subject, buildBody(orders, weekLabel, weekStart, useLastWeekHarvest == true));
    }

    @TestVisible
    private static String buildBody(
        ForecastSummary.ForecastResponse orders,
        String weekLabel,
        Date weekStart,
        Boolean useLastWeekHarvest
    ) {

        Date harvestStart = useLastWeekHarvest ? weekStart.addDays(-7) : weekStart;
        String harvestWeek = useLastWeekHarvest ? 'last week\'s' : 'this week\'s';
        String msg = 'Dear Team, <br />' +
            'The following are the confirmed orders per variety for ' + weekLabel +
            ', against ' + harvestWeek + ' harvest (' + harvestStart.format() + ' - ' + harvestStart.addDays(6).format() + ').' +
            '<br /><br />';

        if (orders.classifications.isEmpty()) {
            return msg + 'No confirmed orders or harvest were recorded for these weeks.';
        }

        String header = ForecastEmailHelper.tableStart() + '<thead><tr>' +
            '<th>Farm</th><th>Variety</th><th>Classification</th><th>Color</th>' +
            '<th>Harvest Total (' + (useLastWeekHarvest ? 'Last Week' : 'This Week') + ')</th>' +
            '<th>Daily Average Production</th>' +
            ForecastEmailHelper.dayHeaders(orders.weekDates) +
            '<th>Confirmed Orders</th></tr></thead><tbody>';

        Decimal[] grand = new Decimal[]{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
        for (ForecastSummary.ForecastClassificationGroup grp : ForecastEmailHelper.sortGroups(orders.classifications)) {

            String title = ForecastEmailHelper.classificationTitle(grp.classification);
            msg += '<strong>' + title + '</strong><br />' + header;

            Decimal[] totals = new Decimal[]{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
            for (ForecastSummary.WeeklyForecastRow row : ForecastEmailHelper.sortRows(grp.forecastDetails)) {
                Decimal[] values = rowValues(row);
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

        if (orders.classifications.size() > 1) {
            msg += ForecastEmailHelper.tableStart() + '<tbody>' +
                ForecastEmailHelper.totalsRow('Grand Total', grand) + '</tbody></table>';
        }
        return msg;
    }

    // Harvest total, daily average, Monday..Sunday orders, confirmed orders
    private static Decimal[] rowValues(ForecastSummary.WeeklyForecastRow row) {
        Decimal[] values = new Decimal[]{ ForecastEmailHelper.nz(row.harvestTotal), ForecastEmailHelper.nz(row.harvestDailyAverage) };
        values.addAll(ForecastEmailHelper.dailyValues(row));
        values.add(ForecastEmailHelper.nz(row.totalOrders));
        return values;
    }
}
