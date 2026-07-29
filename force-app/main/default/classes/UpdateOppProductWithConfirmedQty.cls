public class UpdateOppProductWithConfirmedQty {
    
    public static void updateFarmQuantity(list<Order_Product__c> orderproducts)
    {
        set<Id> oppProdId = new set<Id>();
        map<Id, list<Order_Product__c>> mapOrderProduct = new map<Id, list<Order_Product__c>>();
        map<Id, list<OpportunityLineItem>> mapOpportunityProduct = new map<Id, list<OpportunityLineItem>>();
        list<OpportunityLineItem> opplnitems = new list<OpportunityLineItem>();
        for(Order_Product__c ordprod:orderproducts)
        {
            oppProdId.add(ordprod.Opportunity_Product_Id__c);
        }
        for(OpportunityLineItem oppln: [SELECT Id,Confirmed_Quantity__c,name  FROM OpportunityLineItem WHERE Id IN:oppProdId])
        {
            if(mapOpportunityProduct.get(oppln.Id)==null)
            {
                mapOpportunityProduct.put(oppln.Id, new list<OpportunityLineItem>());
            }
            mapOpportunityProduct.get(oppln.Id).add(oppln);
          
        }
        for(AggregateResult ag:[SELECT Opportunity_Product_Id__c,SUM(Farm_Quantity__c) farmQuantity FROM Order_Product__c WHERE Opportunity_Product_Id__c in:oppProdId AND createddate = THIS_WEEK GROUP BY Opportunity_Product_Id__c])
        {
            if(mapOpportunityProduct.containsKey((String)ag.get('Opportunity_Product_Id__c')))
            {
                for(OpportunityLineItem oppln:mapOpportunityProduct.get((String)ag.get('Opportunity_Product_Id__c')))
                {
                    oppln.Confirmed_Quantity__c = (Decimal)ag.get('farmQuantity');
                    opplnitems.add(oppln);
                }
            }
        }
        update opplnitems;
    }

}