@isTest
public class BatchDeleteBuncherProductivityTest {
    @isTest static void test_deleting_Buncher_Productivity(){
        Buncher_Detail__c bd = new Buncher_Detail__c();
        bd.Buncher_Name__c = 'Test Test';
        bd.Farm__c = 'Maasai';
        bd.Line__c = 'Line 01';
        bd.Payroll_Number__c = 'PN0001';
        insert bd;
        
        Buncher_Productivity__c bp = new Buncher_Productivity__c();
        bp.Buncher_Name__c = bd.Id;
        bp.Buncher_Productivity_Unique_Id__c = bd.Id+'_'+bd.Payroll_Number__c;
        bp.Bunching__c = 10;
        bp.Farm__c = 'Maasai';
        bp.Serial_No__c = 10001;
        insert bp;

        Id apexJobId;
        Test.startTest();
        try{
            BatchDeleteBuncherProductivity obj = new BatchDeleteBuncherProductivity(system.today().addDays(1), 'Buncher_Productivity__c');
            apexJobId = DataBase.executeBatch(obj,1); 
        } catch(Exception e){
            system.assert(e.getMessage()!=null);
        }
        Test.stopTest();
        system.assert(apexJobId!=null);
    }
    @isTest static void test_deleting_Buncher_Productivity_Error(){
        Buncher_Detail__c bd = new Buncher_Detail__c();
        bd.Buncher_Name__c = 'Test Test';
        bd.Farm__c = 'Maasai';
        bd.Line__c = 'Line 01';
        bd.Payroll_Number__c = 'PN0001';
        insert bd;
        
        Buncher_Productivity__c bp = new Buncher_Productivity__c();
        bp.Buncher_Name__c = bd.Id;
        bp.Buncher_Productivity_Unique_Id__c = bd.Id+'_'+bd.Payroll_Number__c;
        bp.Bunching__c = 10;
        bp.Farm__c = 'Maasai';
        bp.Serial_No__c = 10001;
        insert bp;

        Id batchprocessid;
        Test.startTest();
        try{
            BatchDeleteBuncherProductivity obj = new BatchDeleteBuncherProductivity(system.today().addDays(1), 'Buncher_Productivity__c');
            DataBase.executeBatch(obj,1); 
        } catch(Exception e){
            system.assert(e.getMessage()!=null);
        }
        Test.stopTest();
        
        //system.assert(batchprocessid!=null);
    }
    @isTest static void test_delete_Buncher_Productivity_without_Params(){
        Buncher_Detail__c bd = new Buncher_Detail__c();
        bd.Buncher_Name__c = 'Test Test';
        bd.Farm__c = 'Maasai';
        bd.Line__c = 'Line 01';
        bd.Payroll_Number__c = 'PN0001';
        insert bd;
        
        Buncher_Productivity__c bp = new Buncher_Productivity__c();
        bp.Buncher_Name__c = bd.Id;
        bp.Buncher_Productivity_Unique_Id__c = bd.Id+'_'+bd.Payroll_Number__c;
        bp.Bunching__c = 10;
        bp.Farm__c = 'Maasai';
        bp.Serial_No__c = 10001;
        insert bp;
        
        Id apexJobId;
        Test.startTest();
        try{
            BatchDeleteBuncherProductivity obj = new BatchDeleteBuncherProductivity();
            apexJobId = DataBase.executeBatch(obj,1); 
        } catch(Exception e){
            system.assert(e.getMessage()!=null);
        }
        Test.stopTest();
        system.assert(apexJobId!=null);
    }
    @isTest static void test_delete_Buncher_Productivity_with_Date_Range(){
        Buncher_Detail__c bd = new Buncher_Detail__c();
        bd.Buncher_Name__c = 'Test Test';
        bd.Farm__c = 'Maasai';
        bd.Line__c = 'Line 01';
        bd.Payroll_Number__c = 'PN0001';
        insert bd;
        
        Buncher_Productivity__c bp = new Buncher_Productivity__c();
        bp.Buncher_Name__c = bd.Id;
        bp.Buncher_Productivity_Unique_Id__c = bd.Id+'_'+bd.Payroll_Number__c;
        bp.Bunching__c = 10;
        bp.Farm__c = 'Maasai';
        bp.Serial_No__c = 10001;
        insert bp;
        
        Id apexJobId;
        Test.startTest();
        try{
            BatchDeleteBuncherProductivity obj = new BatchDeleteBuncherProductivity(system.today().addDays(-200), system.today().addDays(-100), 'Buncher_Productivity__c');
            apexJobId = DataBase.executeBatch(obj,1); 
        } catch(Exception e){
            system.assert(e.getMessage()!=null);
        }
        Test.stopTest();
        system.assert(apexJobId!=null);
    }
}