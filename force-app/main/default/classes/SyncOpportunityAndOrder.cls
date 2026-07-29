public class SyncOpportunityAndOrder 
{
	public static void synOpportunity(List<Opportunity>opps)
    {
        Set<Id> oppIds = New Set<Id>();
        List<Order__c> orders = New List<Order__c>();
        Map<Id,Order__c> oppOrd = New Map<Id,Order__c>();
        Map<Id, Opportunity> updateOpps = New Map<Id, Opportunity>();
        For(Opportunity opp:opps)
        {
            oppIds.add(opp.Id);
           	updateOpps.put(opp.Id, opp);
        }
        system.debug('Opps id:' + oppIds + 'Update Opps Map: ' + updateOpps);
        
        For(Order__c ordr :[Select Id,Delivery_Date__c,Shipping_Date__c,Opportunity__c FROM  Order__c WHERE Opportunity__c IN: oppIds])
        {
            Opportunity opp = updateOpps.get(ordr.Opportunity__c);
                        
            if(ordr.Shipping_Date__c != opp.Shipping_Date__c )
            {
                system.debug('Shipping Date is different' + ordr.Shipping_Date__c);
                ordr.Shipping_Date__c = opp.Shipping_Date__c;
                //orders.add(ordr);
            }
            
            if(ordr.Delivery_Date__c != opp.Delivery_Date__c)
            {
                system.debug('Delivery Date is different' + ordr.Delivery_Date__c);
                ordr.Delivery_Date__c = opp.Delivery_Date__c;
                //orders.add(ordr);
            }
            orders.add(ordr);
        }
        system.debug('Orders to be update' + orders);
        if(!orders.isEmpty() || orders.size()>0)
        {
            system.debug('In Update if statement');
            update orders;
        }
        			
    }
}