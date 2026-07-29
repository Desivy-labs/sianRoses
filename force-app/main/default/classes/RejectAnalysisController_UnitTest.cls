@isTest(SeeAllData=true)
public class RejectAnalysisController_UnitTest 
{
	
   
    
    static testMethod void rejectAnalysisTest()
    {
        
         Reject_Analysis__c rejects = createRejects();
        
               
        test.startTest();

        ApexPages.StandardController sc = new ApexPages.StandardController(rejects);
        RejectAnalysisController  testRejects = new  RejectAnalysisController(sc);
        testRejects.greenHouseId = rejects.Greenhouse__c;
        testRejects.selectedVariety = rejects.Flower_Variety__c;
        testRejects.fetchVariety();
        testRejects.saveRejectAnalysis();
        System.assert(testRejects.selectedVariety!=null);
        //system.assertEquals(testRejects.isError, 2);

        test.stopTest();
 
        
    }
    
    static testMethod void rejectsWithoutVariety()
    {
        Reject_Analysis__c rejects = createRejectsWithoutFlowerVariety();
        
        test.startTest();
        ApexPages.StandardController sc = new ApexPages.StandardController(rejects);
        RejectAnalysisController  testRejects = new RejectAnalysisController(sc);
              
        testRejects.rejectAnalysis = rejects;
        testRejects.greenHouseId = '';
        testRejects.selectedVariety = '';
        testRejects.userFarm = null;
        
        testRejects.fetchVariety();
        testRejects.saveRejectAnalysis();
        system.assertEquals(testRejects.isError, 1);
        
        test.stopTest();
    }
    
    static testMethod void rejectsErrorTest()
    {
        
         Reject_Analysis__c rejects = new Reject_Analysis__c();     
		User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        usr.Farm__c = null;
        update usr;
        
        system.runAs(usr)
        {
            system.debug('==============================>'+usr);
            test.startTest();
            ApexPages.StandardController sc = new ApexPages.StandardController(rejects);
            RejectAnalysisController  testRejects = new RejectAnalysisController(sc);
            testRejects.rejectAnalysis = null;
            testRejects.fetchVariety();
            testRejects.saveRejectAnalysis();           
            test.stopTest();
        }
        
    }
    
    static testMethod void qcRejectAnalysisTest()
    {
        QC_Reject_Analysis__c qcrejects = createQCRejects();
        
               
        test.startTest();

        ApexPages.StandardController sc = new ApexPages.StandardController(qcrejects);
        QCRejectAnalysisController  testRejects = new QCRejectAnalysisController(sc);
        testRejects.greenHouseId = qcrejects.Greenhouse__c;
        testRejects.selectedVariety = qcrejects.Flower_Variety__c;
        testRejects.fetchVariety();
        testRejects.saveRejectAnalysis();
        System.assert(testRejects.selectedVariety!=null);
        system.assertEquals(testRejects.isError, 2);

        test.stopTest();
        
    }
    
    static testMethod void qcRejectAnalysisErrorTest()
    {
        QC_Reject_Analysis__c QCrejects = new QC_Reject_Analysis__c(); 
        
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        usr.Farm__c = null;
        update usr;
        
        
        system.runAs(usr)
        {
            test.startTest();
            
            ApexPages.StandardController sc2 = new ApexPages.StandardController(QCrejects);
            QCRejectAnalysisController testQCReject = new QCRejectAnalysisController(sc2);
            testQCReject.qcRejects = null;
            testQCReject.fetchVariety();
            testQCReject.saveRejectAnalysis();
            test.stopTest();
        }
       
        
    }
	
    static testMethod QC_Reject_Analysis__c createQCRejects()
    {
        Inventory__c  inv = createInv();
        Greenhouse__c gh  = createGH() ;
        
        QC_Reject_Analysis__c qca = New QC_Reject_Analysis__c();
        qca.Farm__c = 'Maasai';
        qca.Warehouse__c = inv.Warehouse__c;
        qca.Inventory__c = inv.Id;
        qca.Flower_Variety__c = inv.Flower_Variety__c;
        qca.Aphid__c = 10;
        qca.Opens__c = 20;
        qca.Greenhouse__c = gh.Id;
       
        //insert ra;
        
        return qca ;
        
    }
    
    
	static testMethod Reject_Analysis__c createRejects()
    {
        Inventory__c  inv = createInv();
        Greenhouse__c gh  = createGH() ;
        
        Reject_Analysis__c ra = New Reject_Analysis__c();
        ra.Farm__c = 'Maasai';
        ra.Warehouse__c = inv.Warehouse__c;
        ra.Inventory__c = inv.Id;
        ra.Flower_Variety__c = inv.Flower_Variety__c;
        ra.Market_Rejects__c = 100.00;
        ra.Opens__c = 20.00;
        ra.Greenhouse__c = gh.Id;
       
        //insert ra;
        
        return ra;
        
    }
    
    static testMethod Reject_Analysis__c createRejectsWithoutFlowerVariety()
    {
                
        Reject_Analysis__c ra = New Reject_Analysis__c();
        //Inventory__c  inv = createInv();
        /*ra.Farm__c = 'Maasai';
        ra.Warehouse__c = inv.Warehouse__c;
        ra.Inventory__c = inv.Id;
        ra.Flower_Variety__c = inv.Flower_Variety__c; */
        ra.Market_Rejects__c = 100.00;
        ra.Opens__c = 20.00;
        
        //ra.Greenhouse__c = gh.Id;
       
        //insert ra;
        return ra;
        
    }
    
    
    
    static testMethod Inventory__c createInv()
    {
        Flower_Variety__c flower = createFlower();
        Warehouse__c wh = createWH();
        
        Inventory__c inv = New Inventory__c();
        inv.Type__c = 'Rejects';
        inv.Farm__c = 'Maasai';
        inv.Product__c = flower.Product__c;
        inv.Flower_Variety__c = flower.Id;
        inv.Warehouse__c = wh.Id;
        
        
        insert inv;
        return inv;
    }
	    
    static testMethod Farm_Variety__c createFarmVar()
    {
        Flower_Variety__c flower = createFlower();
        
        Farm_Variety__c farmV = new Farm_Variety__c();
        farmV.Name = 'Magic Avalanche 40';
        farmV.Farm__c = 'Maasai';
        farmV.Flower_Code__c = 'RO1020040';
        farmV.Greenhouses__c = 'GHMF0101';
        farmV.Product__c = flower.Product__c;
        farmV.Flower_Variety__c = flower.Id;
        
        insert farmV;
        
        return farmV;
        
    }
    
    static testMethod Flower_Variety__c createFlower()
    {
        Product2 prod = createProd();
        
        Flower_Variety__c fv = new Flower_Variety__c();
        fv.Name = 'Magic Avalanche 40';
        fv.Flower_Code__c = 'RO1020040';
        fv.Is_Active__c = true;
        fv.Farms__c = 'Maasai';
        fv.Family__c = 'ROSES';
        fv.General__c = false;
        fv.Product__c = prod.Id;
        
        insert fv;
        
        return fv;
        
    }
    
    
    static testMethod Product2 createProd()
    {
        Product2 prod = New Product2();
        prod.Name = 'Magic Avalanche 40';
        prod.Family = 'ROSES';
        prod.IsActive = true;
        prod.ProductCode = 'RO1020040';
        prod.Farms__c = 'Maasai';
        prod.RecordTypeId = Schema.sObjectType.Product2.getRecordTypeInfosByName().get('Variety').getRecordTypeId();
        
        insert prod;
        
        return prod;
    }
    
    static testMethod Warehouse__c createWH()
    {
        Warehouse__c wh = New Warehouse__c();
        wh.Name = 'Maasai Reject';
        wh.Farm__c = 'Maasai';
        wh.Farm_Code__c = 'RJ001MA';
        wh.Type__c = 'Rejects';
        
        insert wh;
        
        return wh;
    }
    
    static testMethod Greenhouse__c createGH() 
    {
        Greenhouse__c gh = New Greenhouse__c();
        gh.Name = '0101';
        gh.SAP_ID__c = 'GHMF0101';
        gh.Farm__c = 'Maasai';
        //gh.Farm_Code__c = 'GHMF0101';
        gh.Warehouse_Code__c = 'GHMF0101';
        gh.Variety_Name__c = 'Magic Avalanche';
        
        insert gh;
        
        return gh;
    }
}