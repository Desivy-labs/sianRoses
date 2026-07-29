global class BatchStockOutForecastStockIn implements Database.Batchable<sObject>
{
    
    global Database.QueryLocator start(Database.BatchableContext BC)
    {
        Date dt = system.today();
        String query = 'SELECT Id, Inventory__c,Name,Farm__c,Flower_Variety__c, Greenhouse__c,Order__c,Quantity__c,Product__c FROM Stock_In__c where Forecast_Date__c<:dt';
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext BC, List<Stock_In__c> scope)
    {
        list<Stock_Out__c> stckouts =  new list<Stock_Out__c>();
         for(Stock_In__c stck : scope)
         {
             Stock_Out__c stckout = new Stock_Out__c();
			 stckout.Farm__c = stck.Farm__c;
			 stckout.Flower_Variety__c = stck.Flower_Variety__c;
			 stckout.Greenhouse__c = stck.Greenhouse__c;
			 stckout.Inventory__c = stck.Inventory__c;
			 stckout.Product__c = stck.Product__c;
			 stckout.Quantity__c = stck.Quantity__c;
			 stckout.Stock_In__c = stck.Id;
             stckouts.add(stckout);
         }
        insert stckouts;
    }
    global void finish(Database.BatchableContext BC)  
    {
        //system.scheduleBatch(New batchCreateScheduledOpportunity(),'Batch Schedule creating opportunity - ' + DateTime.now().getTime(),2); 
    }
}