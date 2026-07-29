public class ExportStoreStockUpdate {
    
    public static void getStockInRecords(list<Stock_In__C> stockins)
    {
        set<String> varietyname = new set<String>();
        map<string, Id> mapFlowerVarietyid = new map<string, Id>();
         map<string, Id> mapProductId = new map<string, Id>();
        map<String,list<object>> mapBoxDetails = new map<String,list<object>>();
       
        for(Stock_In__C stockin:stockins)
        {
           
            Decimal packRate = 0;
            list<String> orderDetails = replaceHtmlTags(stockin.Box_Details__c.substringAfter('BOX DETAILS:')).split('\r\n');
             map<String,String> mapDetails =  new map<String,String>(); 
            for(integer x=0; x<orderDetails.size(); x++)
            {
                //.replaceAll('\\s+','')
                if(orderDetails[x].contains('Pack Rate:'))    
                {
                    packRate +=orderDetails[x].split(':')[1].trim().isNumeric() ? Decimal.valueOf(orderDetails[x].split(':')[1].trim()) : 0;  
                }
            }
            stockin.Export_Quantity__c = packRate;
        }
        
        
    }
    public static void getStockOutRecords(list<Stock_Out__c> stockouts)
    {
        set<String> varietyname = new set<String>();
        map<string, Id> mapFlowerVarietyid = new map<string, Id>();
        map<string, Id> mapProductId = new map<string, Id>();
        
        for(Stock_Out__c stockout:stockouts)
        {
            system.debug('==============================================>'+stockout.Box_Details__c);
            Decimal packRate = 0;
            list<String> orderDetails = replaceHtmlTags(stockout.Box_Details__c.substringAfter('BOX DETAILS:')).split('\r\n');
            for(integer x=0; x<orderDetails.size(); x++)
            {
               
				if(orderDetails[x].contains('Pack Rate:'))    
                {
                     system.debug('==============================================>'+orderDetails[x].split(':')[1].trim());
                    if(orderDetails[x].split(':')[1].trim() != null)
                    {
                        if(orderDetails[x].split(':')[1].trim().isNumeric())
                        {
                        	packRate +=Decimal.valueOf(orderDetails[x].split(':')[1].trim()); 
                        }
                    }
                }
            }
            stockout.Export_Quantity__c = packRate;
        }
        
    }
    public static string replaceHtmlTags(String str)
    {
        return str.replaceAll('</strong>','').replaceAll('<strong>','').replaceAll('<b>','').replaceAll('</b>','').replaceAll('<p>','').replaceAll('</p>','').replaceAll('<br>','\r\n') ;
    }
    public static void updateOrderStatus(list<Stock_In__C> stockins)
    {
        set<Id> packedOrderIds = new set<Id>();
        set<Id> dispatchedOrderIds = new set<Id>();
        for(Stock_In__c stockin:stockins)
        {
            system.debug('==============================>'+String.valueOf(stockin.Total_Stock_Out_Qty__c>1));
            system.debug('==============================>'+stockin.Order__c!=null);
            system.debug('==============================>'+stockin.Overall_Available_Quantity__c!=null);
            
            if(stockin.Overall_Available_Quantity__c >= 1 && stockin.Order__c !=null )
            {
                packedOrderIds.add(stockin.Order__c);
            }
            if(stockin.Overall_Available_Quantity__c == 0 && stockin.Order__c !=null )
            {
                system.debug('==============================>'+stockin.Total_Stock_Out_Qty__c);
                dispatchedOrderIds.add(stockin.Order__c);
            }
        }
        if(!packedOrderIds.isEmpty())
        {
            list<Order__c> orders = new list<Order__c>();
            for(Order__c ord:[SELECT Id,Name,Progression_Status__c FROM Order__c WHERE Id IN:packedOrderIds])
            {
                ord.Progression_Status__c = 'Packed';
                orders.add(ord);
            }
            update orders;
        }
        if(!dispatchedOrderIds.isEmpty())
        {
            list<Order__c> orders = new list<Order__c>();
            for(Order__c ord:[SELECT Id,Name,Progression_Status__c FROM Order__c WHERE Id IN:dispatchedOrderIds])
            {
                ord.Progression_Status__c = 'Dispatched';
                orders.add(ord);
            }
            update orders;
        }
    }

}