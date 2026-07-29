global class batchCreateScheduleOpp_Schedular implements Schedulable {
    
    global void execute(SchedulableContext sc)
    {
        batchCreateScheduledOpportunity b = new batchCreateScheduledOpportunity();
        database.executebatch(b);
    }

}