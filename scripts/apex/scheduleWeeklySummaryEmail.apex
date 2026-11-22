// Schedules the Weekly Summary emails. Run once after deploying WeeklySummaryEmailAlert:
//   sf apex run -o sianroses -f scripts/apex/scheduleWeeklySummaryEmail.apex
// Times are in the time zone of the user who runs this script.
// Re-running is safe: existing jobs with these names are removed first.

List<String> jobNames = new List<String>{
    'Weekly Summary Email - This Week (Mon-Sat 11pm)',
    'Weekly Summary Email - Last Week (Sun 11pm)'
};
for (CronTrigger job : [SELECT Id FROM CronTrigger WHERE CronJobDetail.Name IN :jobNames]) {
    System.abortJob(job.Id);
}

// This week, week to date: Monday-Saturday at 23:00
System.schedule(jobNames[0], '0 0 23 ? * MON-SAT', new WeeklySummaryEmailAlert(false));

// Last week, final: Sunday at 23:00, reporting the week ending that day
System.schedule(jobNames[1], '0 0 23 ? * SUN', new WeeklySummaryEmailAlert(true));

for (CronTrigger job : [SELECT CronJobDetail.Name, NextFireTime FROM CronTrigger WHERE CronJobDetail.Name IN :jobNames]) {
    System.debug(job.CronJobDetail.Name + ' next run: ' + job.NextFireTime.format());
}
