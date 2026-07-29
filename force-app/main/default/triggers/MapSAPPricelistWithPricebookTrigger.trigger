trigger MapSAPPricelistWithPricebookTrigger on SAP_Pricelist__c (before insert, before update) {
    
    list<SAP_Pricelist__c> sapPriceList = new list<SAP_Pricelist__c>();
    if(Trigger.isInsert)
    {
        for(SAP_Pricelist__c sapPl: Trigger.New)
        {
            sapPriceList.add(sapPl);
        }
    }
    if(Trigger.isUpdate)
    {
        for(SAP_Pricelist__c sapPl: Trigger.New)
        {
            //if(sapPl.UnitPrice__c != Trigger.OldMap.get(sapPl.Id).UnitPrice__c)
           // {
                sapPriceList.add(sapPl);
            //}
        }
    }
    if(!sapPriceList.isEmpty()) 
    {
        MapSAPPricelistWithPricebookController.getSAPPricelistRecords(sapPriceList);
    }

}