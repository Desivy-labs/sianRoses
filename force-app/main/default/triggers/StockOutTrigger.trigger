trigger StockOutTrigger on Stock_Out__c (before insert,before update) {
    
    list<Stock_Out__c> stockouts=new list<Stock_Out__c>();
    for(Stock_Out__c stckout:Trigger.new)
    {
        if(stckout.Type__c == 'Export Box')
        {
        	stockouts.add(stckout);
        }
    }
    if(stockouts.size()>0)
    {
       ExportStoreStockUpdate.getStockOutRecords(stockouts);
    }

}