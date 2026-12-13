// Schedules the Confirmed Orders and Forecast Availability emails.
// The Weekly Summary emails are scheduled separately by scheduleWeeklySummaryEmail.apex.
//
//   Confirmed Orders - Daily       (this week's orders vs last week's harvest)  Daily  23:00
//   Confirmed Orders - Last Week   (this week's orders vs last week's harvest)  Monday 04:00
//   Forecast Availability          (daily forecast)                             Daily  23:00
//
// Run once after deploying WeeklyOrdersEmailAlert and ForecastAvailabilityEmailAlert:
//   sf apex run -o sianroses -f scripts/apex/scheduleForecastEmails.apex
// Times are in the time zone of the user who runs this script (Africa/Nairobi for the Sian admin user).
// Re-running is safe: existing jobs with these names are removed first.

Map<String, Schedulable> jobs = new Map<String, Schedulable>{
    'Confirmed Orders Email - Daily, Last Week Harvest (Daily 11pm)' => new WeeklyOrdersEmailAlert(true),
    'Confirmed Orders Email - Last Week (Mon 4am)'                   => new WeeklyOrdersEmailAlert(true),
    'Forecast Availability Email - Daily (Daily 11pm)'               => new ForecastAvailabilityEmailAlert()
};
Map<String, String> cronByJob = new Map<String, String>{
    'Confirmed Orders Email - Daily, Last Week Harvest (Daily 11pm)' => '0 0 23 * * ?',
    'Confirmed Orders Email - Last Week (Mon 4am)'                   => '0 0 4 ? * MON',
    'Forecast Availability Email - Daily (Daily 11pm)'               => '0 0 23 * * ?'
};

// Also removes the daily job under its old name (it used this week's harvest until 2026-12-13)
Set<String> jobsToRemove = new Set<String>(jobs.keySet());
jobsToRemove.add('Confirmed Orders Email - This Week (Daily 11pm)');
for (CronTrigger job : [SELECT Id FROM CronTrigger WHERE CronJobDetail.Name IN :jobsToRemove]) {
    System.abortJob(job.Id);
}

for (String jobName : jobs.keySet()) {
    System.schedule(jobName, cronByJob.get(jobName), jobs.get(jobName));
}

for (CronTrigger job : [SELECT CronJobDetail.Name, NextFireTime FROM CronTrigger WHERE CronJobDetail.Name IN :jobs.keySet()]) {
    System.debug(job.CronJobDetail.Name + ' next run: ' + job.NextFireTime.format());
}
