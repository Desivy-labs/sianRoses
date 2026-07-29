@isTest
public class BuncherScanner_UnitTest {
    
    static testmethod void testLoadData() 
    {
         List<sObject> buncherDetails = Test.loadData(Buncher_Detail__c.sObjectType, 'testBuncherDetails');
         List<sObject> BuncherProductivity = Test.loadData(Buncher_Productivity__c.sObjectType, 'testBuncherProductivity');
        list<Buncher_Productivity__c> bplist = new list<Buncher_Productivity__c>();
        for(sObject bpObj:BuncherProductivity)
        {
            Buncher_Productivity__c bp = (Buncher_Productivity__c)bpObj;
            bplist.add(bp);
        }
        
        
        
        ApexPages.StandardController sc = new ApexPages.StandardController(bplist[0]);
        BuncherScanner bs = new BuncherScanner(sc);
        bs.qrCode = 'BUN=51577&BR=10&SR=1';
        bs.buncher = bplist[0];
        bs.saveBuching();
        
        ApexPages.StandardController sc2 = new ApexPages.StandardController(bplist[0]);
        BuncherScanner bs2 = new BuncherScanner(sc2);
        bs2.saveBuching();
        
       /* PageReference pageRef = Page.BuncherScanner;
        //pageRef.getParameters().put('id', String.valueOf(testAccountPlanInsert.Id));
        
        
       
        String qr = 'BUN=51577&BR=10&SR=1';
        pageRef.getParameters().put('/',qr);
        Test.setCurrentPage(pageRef);*/
		        
        
    }
    
    /* static testmethod void testNoQRCode() 
    {
         List<sObject> buncherDetails = Test.loadData(Buncher_Detail__c.sObjectType, 'testBuncherDetails');
         List<sObject> BuncherProductivity = Test.loadData(Buncher_Productivity__c.sObjectType, 'testBuncherProductivity');
        list<Buncher_Productivity__c> bplist = new list<Buncher_Productivity__c>();
        for(sObject bpObj:BuncherProductivity)
        {
            Buncher_Productivity__c bp = (Buncher_Productivity__c)bpObj;
            bplist.add(bp);
        }
        
        
        
        
  
    }*/
    

}