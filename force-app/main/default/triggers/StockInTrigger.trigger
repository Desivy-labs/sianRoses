trigger StockInTrigger on Stock_In__c (before insert,before update,after insert, after update) 
{
    
    list<Stock_In__c> stockToUpdate = new list<Stock_In__c>();
    list<Stock_In__c> stockToUpdate2 = new list<Stock_In__c>();
    if(Trigger.isBefore)
    {
        for (Stock_In__c si : trigger.new) 
        {
            if(si.Type__c =='Export Box' )
            {
                stockToUpdate.add(si);  
            }     
        }
    }
    if(Trigger.isBefore)
    {
        for (Stock_In__c si : trigger.new) 
        {
            if(si.Type__c =='Export Box' )
            {
                stockToUpdate2.add(si);  
            }     
        }
    }
    if(!stockToUpdate.isEmpty())
    {
        ExportStoreStockUpdate.getStockInRecords(stockToUpdate);
       
    }
    if(!stockToUpdate2.isEmpty())
    {
         ExportStoreStockUpdate.updateOrderStatus(stockToUpdate2);
    }
	    
    

}