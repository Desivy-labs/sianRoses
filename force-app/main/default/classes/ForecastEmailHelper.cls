/*
* Shared helpers for the scheduled Forecast Summary emails
* (WeeklyOrdersEmailAlert, ForecastAvailabilityEmailAlert).
*/
public with sharing class ForecastEmailHelper {

    private static final List<String> CLASSIFICATION_ORDER = new List<String>{ 'STD', 'SPR', 'SUMMER', 'SUM' };

    // Recipients from the WeeklySummaryEmail custom label (comma or semicolon separated)
    public static List<String> recipients() {
        List<String> emailAddress = new List<String>();
        for (String address : System.Label.WeeklySummaryEmail.split('[,;]')) {
            if (String.isNotBlank(address)) {
                emailAddress.add(address.trim());
            }
        }
        return emailAddress;
    }

    public static void send(List<String> toAddresses, String subject, String htmlBody) {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setSubject(subject);
        mail.setToAddresses(toAddresses);
        mail.setHtmlBody(htmlBody);
        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ mail }, true);
    }

    /*
    * ISO 8601 week: weeks start Monday, week 1 contains the year's first Thursday.
    * DateTime.format('w') is locale based (US weeks start Sunday), so it is not used here.
    */
    public static Integer getIsoWeek(Date d) {
        Date thursday = isoThursday(d);
        return Date.newInstance(thursday.year(), 1, 1).daysBetween(thursday) / 7 + 1;
    }

    public static Integer getIsoWeekYear(Date d) {
        return isoThursday(d).year();
    }

    private static Date isoThursday(Date d) {
        Integer isoDayOfWeek = Integer.valueOf(
            DateTime.newInstance(d, Time.newInstance(0, 0, 0, 0)).format('u')
        );
        return d.addDays(4 - isoDayOfWeek);
    }

    public static String weekLabel(Integer week, Date weekStart) {
        return 'Week ' + week + ' (' + weekStart.format() + ' - ' + weekStart.addDays(6).format() + ')';
    }

    // "Mon 23/11" column headings for the 7 days of a ForecastResponse
    public static String dayHeaders(List<String> weekDates) {
        String html = '';
        for (String day : weekDates) {
            html += '<th>' + DateTime.newInstance(Date.valueOf(day), Time.newInstance(0, 0, 0, 0)).format('EEE dd/MM') + '</th>';
        }
        return html;
    }

    // Same headings as the Forecast Summary screen
    public static String classificationTitle(String classification) {
        if (classification == 'STD') return 'STANDARD';
        if (classification == 'SPR') return 'SPRAY';
        if (classification == 'SUMMER' || classification == 'SUM') return 'SUMMER';
        return 'None';
    }

    // STANDARD, SPRAY, SUMMER, then anything else
    public static List<ForecastSummary.ForecastClassificationGroup> sortGroups(
        List<ForecastSummary.ForecastClassificationGroup> groups
    ) {
        Map<String, ForecastSummary.ForecastClassificationGroup> bySortKey =
            new Map<String, ForecastSummary.ForecastClassificationGroup>();
        for (ForecastSummary.ForecastClassificationGroup grp : groups) {
            Integer rank = CLASSIFICATION_ORDER.indexOf(grp.classification);
            bySortKey.put((rank < 0 ? 9 : rank) + '|' + grp.classification, grp);
        }
        List<String> keys = new List<String>(bySortKey.keySet());
        keys.sort();
        List<ForecastSummary.ForecastClassificationGroup> sorted = new List<ForecastSummary.ForecastClassificationGroup>();
        for (String key : keys) {
            sorted.add(bySortKey.get(key));
        }
        return sorted;
    }

    // By farm then variety
    public static List<ForecastSummary.WeeklyForecastRow> sortRows(List<ForecastSummary.WeeklyForecastRow> rows) {
        Map<String, ForecastSummary.WeeklyForecastRow> bySortKey = new Map<String, ForecastSummary.WeeklyForecastRow>();
        Integer i = 0;
        for (ForecastSummary.WeeklyForecastRow row : rows) {
            bySortKey.put(row.farm + '|' + row.flowerName + '|' + (i++), row);
        }
        List<String> keys = new List<String>(bySortKey.keySet());
        keys.sort();
        List<ForecastSummary.WeeklyForecastRow> sorted = new List<ForecastSummary.WeeklyForecastRow>();
        for (String key : keys) {
            sorted.add(bySortKey.get(key));
        }
        return sorted;
    }

    // Monday..Sunday quantities of a row
    public static Decimal[] dailyValues(ForecastSummary.WeeklyForecastRow row) {
        return new Decimal[]{
            nz(row.mondayQty), nz(row.tuesdayQty), nz(row.wednesdayQty), nz(row.thursdayQty),
            nz(row.fridayQty), nz(row.saturdayQty), nz(row.sundayQty)
        };
    }

    public static String labelCells(ForecastSummary.WeeklyForecastRow row) {
        return '<td>' + text(row.farm) + '</td><td>' + text(row.flowerName) + '</td><td>' +
            text(row.classification) + '</td><td>' + text(row.color) + '</td>';
    }

    public static String totalsRow(String label, Decimal[] values) {
        String html = '<tr><td colspan="4"><strong>' + label + '</strong></td>';
        for (Decimal value : values) {
            html += '<td align="right"><strong>' + value.format() + '</strong></td>';
        }
        return html + '</tr>';
    }

    public static String tableStart() {
        return '<table border="1" cellpadding="4" style="border-collapse:collapse">';
    }

    public static Decimal nz(Decimal value) {
        return value != null ? value : 0;
    }

    public static String text(String value) {
        return value != null ? value.escapeHtml4() : '';
    }

    public static String numberCell(Decimal value) {
        return '<td align="right">' + nz(value).format() + '</td>';
    }
}
