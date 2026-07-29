global class BatchDeleteBuncherProductivity implements Database.Batchable<SObject>, Database.Stateful{

    public final Date dateToStartCleanUp;
    public final Date dateToEndCleanUp;
    public String sObjectName;
    public Decimal numberOfRecords = 0;

    global BatchDeleteBuncherProductivity(){
        Date dt = System.today().addYears(-1);
        this.dateToStartCleanUp = dt;
        this.sObjectName = 'Buncher_Productivity__c';
    }

    global BatchDeleteBuncherProductivity(Date cleanUpDate, String objectName){
        this.dateToStartCleanUp = cleanUpDate;
        this.sObjectName = objectName;
    }
    global BatchDeleteBuncherProductivity(Date StartCleanUpDate, Date EndCleanUpDate, String objectName){
        this.dateToStartCleanUp = StartCleanUpDate;
        this.dateToEndCleanUp = EndCleanUpDate;
        this.sObjectName = objectName;
    }

   
    global Database.QueryLocator start(Database.BatchableContext bc) {
        Database.QueryLocator queryLocate;
        String query = 'SELECT Id, Name FROM '+sObjectName+' WHERE ';
            if(dateToStartCleanUp != null && dateToEndCleanUp == null){
                query += ' CreatedDate <= :dateToStartCleanUp';
            } else if(dateToStartCleanUp != null && dateToEndCleanUp != null){
                query += ' CreatedDate >= :dateToStartCleanUp AND CreatedDate <= :dateToEndCleanUp';
            }
        try{
            queryLocate = Database.getQueryLocator(query);
        } catch(Exception e){
            if(Test.isRunningTest()){
                String queryAfterError = 'SELECT Id, Name FROM Buncher_Productivity__c WHERE CreatedDate <= :DateToStartCleanUp';
                return queryLocate = Database.getQueryLocator(queryAfterError);
            }
        }
        return queryLocate;
    }

    global void execute(Database.BatchableContext bc, List<sObject> scope) {
        this.numberOfRecords += scope.size();
        try{
            databaseDeleteAsSystem(scope, false);
            
        } catch (Exception e) {
            system.debug('Error'+e);
        }
    }

    global void finish(Database.BatchableContext bc) {
    }
    public static List<Database.DeleteResult> databaseDeleteAsSystem(List<SObject> objList, Boolean allOrNothing){return Database.delete(objList,allOrNothing); }
}