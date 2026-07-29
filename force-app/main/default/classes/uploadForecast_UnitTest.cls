@isTest
public class uploadForecast_UnitTest {
    
    static testmethod void testLoadData() 
    {
        
        Inventory__c inv = createInventory();
        Forecast_Volume__c flowerVolum = createForecastVolume();
        
        Greenhouse__c grnhs = createGreenhouse();
        Flower_Variety__c fv = createFlowerVariety();
        String str = 'Greenhouse,variety,Length,29/10/2018,30/10/2018,31/10/2018,1/11/2018,2/11/2018,3/11/2018,4/11/2018,TOTAL\n'+
            ' GHMF0101,Madame Red,50,500,500,500,500,500,500,500,3500\n'+
    		'GHMF0101,Madame Red,60,500,1000,1000,1000,1000,1000,1000,6500'; 
        ContentVersion contentVersion = new ContentVersion(
            Title = 'importCSV',
            PathOnClient = 'importCSV.csv',
            VersionData = Blob.valueOf(str),
            IsMajorVersion = true
        );
        insert contentVersion;    
        list<String> documentids = new list<String>();
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument limit 1];
        for(ContentDocument cd:documents)
        {
            documentids.add(cd.Id);
        }
        
        //create ContentDocumentLink  record 
        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = flowerVolum.Id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.shareType = 'V';
        insert cdl;
        
        uploadForecastController.populateForecastFromCSV(documentids);
        uploadForecastController.createForecastVolume(flowerVolum);
        uploadForecastController.fetchInventory('Madam Red');
        uploadForecastController.fetchFlowerVariety('Madam Red');
        uploadForecastController.getDateFormat('10/02/2019');
        uploadForecastController.getDateFormat('10-02-2019');
        uploadForecastController.fetchGreenhouse('GHMF0101');
        uploadForecastController.upsertForecast(ForecastRecord(), titleRecords(), flowerVolum, 23);
    }
    static testMethod Forecast_Volume__c createForecastVolume()
    {
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        list<Forecast_Volume__c> fvlist=new list<Forecast_Volume__c>();
        Forecast_Volume__c forecastVolum = new Forecast_Volume__c();
        forecastVolum.Unique_Identifier__c = String.valueOf(system.today()).replaceAll('-','')+'_'+usr.Farm__c;
        forecastVolum.Observation_Date__c = system.today();
        forecastVolum.Farm__c = usr.Farm__c;
        forecastVolum.Week__c = 23;
        insert forecastVolum;
        return forecastVolum;
        
    }
    static testMethod Flower_Variety__c createFlowerVariety()
    {
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
         //Id RecordTypeIdRoses = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Variety').getRecordTypeId();
        Product2 prod = new Product2();
        prod.Family = 'Roses';
        prod.IsActive = true;
        prod.ProductCode = 'ROS0000232';
        prod.Name = 'Madame Red 50';
        //prod.RecordTypeId = RecordTypeIdRoses;
        insert prod;
        
        Flower_Variety__c fv = new Flower_Variety__c();
        fv.Flower_Code__c = 'ROS0000232';
        fv.Length__c = 50;
        fv.Family__c = 'Roses';
        fv.Name = 'Madame Red 50';
        fv.Product__c = prod.id;
        insert fv;
        return fv;
    }
    static testMethod Greenhouse__c createGreenhouse()
    {
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Greenhouse__c gnhs = new Greenhouse__c();
        gnhs.Farm__c = usr.Farm__c;
        gnhs.Name = '0101';
        gnhs.SAP_ID__c = 'GHMF0101';
        gnhs.Warehouse_Code__c = 'GHMF0101';
        gnhs.Variety_Name__c = 'Madam Red';
        insert gnhs;
        return gnhs;
    }
    static testMethod Inventory__c createInventory()
    {
        Flower_Variety__c fv = createFlowerVariety();
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Inventory__c inv = new Inventory__c();
        inv.Farm__c = usr.Farm__c;
        inv.Flower_Variety__c = fv.id;
        inv.Product__c = fv.Product__c;
        inv.Type__c = 'Forecasting';
        insert inv;
        return inv;
    }
    static testMethod string titleRecords()
    {
        String title = '["GREENHOUSE","VARIETY","LENGTH","29/10/2018","30/10/2018","31/10/2018","1/11/2018","2/11/2018","3/11/2018","4/11/2018","TOTAL"]';
        return title;
    }
    static testMethod string ForecastRecord()
    {
        User usr= [Select Id,Farm__c,email From User Where Id = :UserInfo.getUserId()];
        Flower_Variety__c fv =  createFlowerVariety();
        Greenhouse__c grnhs = createGreenhouse();
        
        Inventory__c inv = new Inventory__c();
        inv.Farm__c = usr.Farm__c;
        inv.Flower_Variety__c = fv.id;
        inv.Product__c = fv.Product__c;
        inv.Type__c = 'Forecasting';
        insert inv;
        
        String forcest = '[[{"greenhouse":"GHEQ0101","grnhouse":{"Id":"'+grnhs.Id+'","Name":"0101","SAP_ID__c":"GHEQ0101","Warehouse_Code__c":"GHEQ0101","Farm__c":"'+usr.Farm__c+'"},"length":"35","quantity1":"1000","quantity2":"1000","quantity3":"100","quantity4":"100","quantity5":"100","quantity6":"100","quantity7":"100","total":"10000","variety":"Madame Red","flower":{"Id":"'+fv.Id+'","Name":"Madam Red 35","Flower_Length__c":35,"Variety_Name__c":"Madam Red","Product__c":"'+fv.Product__c+'","recordIndex":0}}]]';
        return forcest;
    }
    

}