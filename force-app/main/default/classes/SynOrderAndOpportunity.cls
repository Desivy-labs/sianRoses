public class SynOrderAndOpportunity 
{
	public static void synOrder(List<Order__c>ordrs)
    {
        Set<Id> ordIds = New Set<Id>();
        List<Opportunity> opps = New List<Opportunity>();
        Map<Id, Opportunity> updOpps = New Map<Id, Opportunity>();
        list<Opportunity> updateOpportunities = new list<Opportunity>();
        For(Order__c ord:ordrs)
        {
           ordIds.add(ord.Id); 
        }
        
        For(Order__c ord:[SELECT Id,Opportunity__c,Status__c, Opportunity__r.Name,Shipping_Date__c,Opportunity__r.Shipping_Date__c,
                          Opportunity__r.Order_Status__c,Delivery_Date__c,Opportunity__r.Delivery_Date__c  
                         	FROM Order__c WHERE Id IN: ordIds])
        {
            if(string.isNotBlank(ord.Opportunity__c))
            {
                Opportunity opp = New Opportunity();
                opp.Id = ord.Opportunity__c;
                If(ord.Status__c != ord.Opportunity__r.Order_Status__c)
                {
                    opp.Order_Status__c = ord.Status__c;
                    updOpps.put(ord.Opportunity__c, opp);
                    
                }
                
                If(ord.Delivery_Date__c != ord.Opportunity__r.Delivery_Date__c )
                {
                    //opp.Delivery_Date__c = ord.Delivery_Date__c;
                    updOpps.put(ord.Opportunity__c, opp);
                }
                
                If(ord.Shipping_Date__c != ord.Opportunity__r.Shipping_Date__c )
                {
                    //opp.Shipping_Date__c = ord.Shipping_Date__c;
                    updOpps.put(ord.Opportunity__c, opp);
                }
                updateOpportunities.add(opp);
            }
            
        }
        system.debug('UUUUUUUUUUUUUUUUUUUUUUUUUUUU' + updOpps);
        if(!updOpps.isEmpty())
        {
            update updateOpportunities;
        }
         
                
        
    }
}