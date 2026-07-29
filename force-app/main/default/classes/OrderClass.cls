public class OrderClass {
    @AuraEnabled
    public static list<Order__c> getAllOrders(String status,String farm)
    {
        
        set<Id> orderIds = new set<Id>();
        if(String.isNotBlank(farm))
        {
            for(AggregateResult ordProd:[SELECT count(Id),Order__c FROM Order_Product__c WHERE
                                          Farm__c =:farm and Quantity__c > 0 and Delivery_Date__c >= LAST_N_DAYS:15 AND  
                                          Delivery_Date__c <= NEXT_WEEK GROUP BY Order__c])
            {
                orderIds.add((Id)ordProd.get('Order__c'));
            }
        }
        string queryString = 'SELECT Id, Delivery_Date__c, Status__c, Progression_Status__c, Processing_Status__c,Account_Name__c, '+
            'Freight_Agent__c, Freight_AgentN__c, Name,Packing_Status__c FROM  Order__c WHERE Delivery_Date__c >= LAST_N_DAYS:15 AND  Delivery_Date__c <= NEXT_WEEK ';
        if(String.isNotBlank(status))
        {
            if(status.contains('Dispatched'))
            {
                queryString +=' AND  Progression_Status__c = \''+status+'\'';
            }
            else if(status.contains('Packed'))
            {
                queryString +=' AND  Packing_Status__c = \''+status+'\'';
            }
            else
            {
                queryString +=' AND  Processing_Status__c = \''+status+'\'';
            }
        }
        if(orderIds.size()>0)
        {
            queryString +=' AND  Id IN: orderIds';
        }
        //list<Order__c> OrderList=[select id,Delivery_Date__c,Status__c,Progression_Status__c,Account_Name__c,Freight_Agent__c,Freight_AgentN__c,name from Order__c limit 100];
        return Database.query(queryString);
    }

  
}