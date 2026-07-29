public class MixedRainbowOrderController {
    
    public static void mixedRainbowRecord(list<Mixed_Rainbow__c> mixedRainbws)
    {
        list<Original_Order__c> originalOrder = new list<Original_Order__c>();
        for(Mixed_Rainbow__c mr:mixedRainbws)
        {
            Original_Order__c oo = new Original_Order__c();
            oo.Headsize__c = mr.Headsize__c;
            oo.Length__c = mr.Length__c;
            oo.Quantity__c = mr.Quantity__c;
            oo.Name = mr.Type__c;
            oo.Opportunity__c = mr.Opportunity__c;
            oo.Opportunity_Product_Id__c = mr.Id;
            oo.Mixed_Rainbow__c = mr.Opportunity__c+'_'+mr.Id; 
            oo.Description__c = mr.Description__c;
            oo.UnitPrice__c = mr.Sales_Price__c;
            originalOrder.add(oo);
        }
        try
        {
            Schema.SObjectField uniqueIdentifier = Original_Order__c.Fields.Mixed_Rainbow__c;
            Database.UpsertResult[] saveResults = Database.upsert(originalOrder, uniqueIdentifier, false);
            system.debug('FFFFFFFFFFFFFFFFFFFFFFFFFFF'+saveResults); 
        }
        catch(DMLException de)
        {
            
            Integer numErrors = de.getNumDml();
        }
       
    }

}