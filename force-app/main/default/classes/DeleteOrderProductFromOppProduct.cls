public class DeleteOrderProductFromOppProduct {
    
    public static void getOpplineItems(list<OpportunityLineItem> opplnitms)
    {
        list<String>  farms= getFarmPicklistValues();
        set<id> opplnItmid = new set<Id>();
        set<String> oppLnItemPerFarm = new set<String>();
        for(OpportunityLineItem oppln:opplnitms)
        {
            opplnItmid.add(oppln.Id);
            for(String frm:farms)
            {
                oppLnItemPerFarm.add(oppln.Id+'_'+frm);
            }
        }
        DELETE [SELECT Id FROM Original_Order__c WHERE Opportunity_Product_Id__c IN:opplnItmid AND Opportunity_Product_Id__c !=null];
        
        DELETE [SELECT Id FROM Order_Product__c WHERE  Product_UniqueId__c IN:oppLnItemPerFarm AND Opportunity_Product_Id__c!=null];
        
    }
    public Static List<String> getFarmPicklistValues(){

       List<String> pickListValuesList= new List<String>();
        Schema.DescribeFieldResult fieldResult = Order_Product__c.Farm__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListVal : ple){
            pickListValuesList.add(pickListVal.getLabel());
        }    
        return pickListValuesList;
    }


}