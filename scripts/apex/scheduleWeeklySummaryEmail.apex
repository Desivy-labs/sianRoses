// Schedules the Weekly Summary email: last week only, Sunday 11pm.
// Run once after deploying WeeklySummaryEmailAlert:
//   sf apex run -o sianroses -f scripts/apex/scheduleWeeklySummaryEmail.apex
// Times are in the time zone of the user who runs this script.
// Re-running is safe: existing jobs with these names are removed first. This also removes
// the old Mon-Sat "This Week" job, which was dropped on 2026-12-13.

String lastWeekJob = 'Weekly Summary Email - Last Week (Sun 11pm)';
List<String> jobNames = new List<String>{
    lastWeekJob,
    'Weekly Summary Email - This Week (Mon-Sat 11pm)'
};
for (CronTrigger job : [SELECT Id FROM CronTrigger WHERE CronJobDetail.Name IN :jobNames]) {
    System.abortJob(job.Id);
}

// Last week, final: Sunday at 23:00, reporting the week ending that day
System.schedule(lastWeekJob, '0 0 23 ? * SUN', new WeeklySummaryEmailAlert(true));

for (CronTrigger job : [SELECT CronJobDetail.Name, NextFireTime FROM CronTrigger WHERE CronJobDetail.Name IN :jobNames]) {
    System.debug(job.CronJobDetail.Name + ' next run: ' + job.NextFireTime.format());
}
