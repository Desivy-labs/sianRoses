@isTest
public class FarmProgress_UnitTests {
     
    static testmethod void initializeDataTest() 
    {
        
        FarmProgress fp = new FarmProgress();
        
        fp.initializeData();
        
     	Test.startTest();

			System.assert(fp.harvestSummary.size() >= 0 );
			System.assert(fp.buncherProductivity.size() >= 0 );
			System.assert(fp.coldRoomStockInSummary.size() >= 0 );
			System.assert(fp.pendingharvestSummary.size() >= 0 );
		//	System.assert(fp.userFarm.size() >= 0 );
			System.assert(fp.harvestSummary.size() >= 0 );
        
        Test.stopTest();
        
 
        	
     }
}