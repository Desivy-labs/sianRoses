public class OrderAnalytics {
    
    String name;
    Integer progress;
    
    @AuraEnabled
    public static list<Order_Product__c> getOrdersList()
    {
        
        list<Order_Product__c> orderWrapperList = new list<Order_Product__c>();
        
        Date yesterday = date.today().adddays(-1);
        Date tomorrow = date.today().adddays(+1);
        
        for(Order_Product__c product :  [SELECT Id, Name,Order__r.Account__r.Name, Order_Processing_Age__c , Farm_Quantity__c  , Processing_Status__c , Processing_Progress__c ,Order__r.Name
                                      FROM Order_Product__c 
                                      WHERE Processing_Status__c  != 'HQ Confirmation' 
                                      AND  Processing_Status__c  != 'Delivered '
                                      AND (order__r.Delivery_Date__c >= :yesterday OR order__r.Delivery_Date__c <= :tomorrow )
                                      AND Order_Processing_Age__c > 0
                                      AND Farm_Quantity__c  != null
                                      AND Processing_Progress__c  >0 
                                      AND createdDate >=:system.TODAY()])
        {
            orderWrapperList.add(product);
            
        }
        
        return orderWrapperList;
    }   
    
}