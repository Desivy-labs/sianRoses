public with sharing class consolidatedAccountOrderProducts  
{

    
    Map<String, list<Order_Product__c>> mapToAccount{get;set;} 
    Map<String, list<Order_Product__c>> mapToAccount1{get;set;} 
    Public Date delDate{get;set;}
    public String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
    public map<String,map<Decimal,list<Order_Product__c>>> mixedOrders{get;set;}
    public map<String,map<Decimal, map<Decimal,list<Order_Product__c>>>> rainbowOrders{get;set;}
    //public list<Order_Product__c> orderProduct {get;set;}

    public consolidatedAccountOrderProducts () 
    {
        mapToAccount= new Map<String, list<Order_Product__c>>();
        set<string> name= new set<String>();
        mixedOrders = new map<String,map<Decimal,list<Order_Product__c>>>();
        mixedOrders = new map<String,map<Decimal,list<Order_Product__c>>>();
        rainbowOrders = new map<String,map<Decimal, map<Decimal,list<Order_Product__c>>>>();
        for (Account a : [SELECT Id, Name FROM Account]) 
        {
            
            name.add(a.Name);
           
            
        }
            
            for(Order_Product__c orderProduct:[SELECT 
                 name,bunches__c,Length__c,Total_Stems__c,boxes__c,Pack_rates__c,order__r.Loader__c,order__r.Leader__c,bunching__c,
                 Sleeve_Type__c,Flower_Food__c,Flower_Food__r.Name,Sleeve_Type__r.Name,Buckets_Allocated__c,order__r.delivery_date__c,order__r.Drop_Point__c,
                 order__r.Account__r.Name,Farm__c,Quantity__c , Farm_Quantity__c, Number_Of_Boxes__c,Number_Of_Boxes__r.Boxes__c,isMixedRainbow__c,
                 Bunch_Number__c,isRainbow__c,isMixed__c,Opportunity__c,Opportunity__r.Name
                 FROM Order_Product__c 
                      WHERE order__r.Account__r.Name in :name 
                                 AND order__r.delivery_date__c = :date.today() 
                                            
                                                  AND Farm_Quantity__c  != NULL
                                                     AND Allocated_Quantity__c != NULL  ])
                // AND order__r.delivery_date__c = :date.today()
                {
                    system.debug('===========================================>'+orderProduct.Opportunity__r.Name);
                    if(orderProduct.isMixedRainbow__c)
                    {
                        if(orderProduct.isMixed__c)
                        {
                            if(mixedOrders.get(orderProduct.Opportunity__r.Name)==null)
                            {
                                mixedOrders.put(orderProduct.Opportunity__r.Name, new map<Decimal,list<Order_Product__c>>());
                            }
                            if(mixedOrders.get(orderProduct.Opportunity__r.Name).get(orderProduct.Number_Of_Boxes__r.Boxes__c)==null)
                            {
                                mixedOrders.get(orderProduct.Opportunity__r.Name).put(orderProduct.Number_Of_Boxes__r.Boxes__c, new list<Order_Product__c>());
                            }
                            mixedOrders.get(orderProduct.Opportunity__r.Name).get(orderProduct.Number_Of_Boxes__r.Boxes__c).add(orderProduct);
                        }
                        
                        
                        if(orderProduct.isRainbow__c)
                        {
                            if(rainbowOrders.get(orderProduct.Opportunity__r.Name)==null)
                            {
                                rainbowOrders.put(orderProduct.Opportunity__r.Name, new map<Decimal, map<Decimal,list<Order_Product__c>>>());
                            }
                            if(rainbowOrders.get(orderProduct.Opportunity__r.Name).get(orderProduct.Number_Of_Boxes__r.Boxes__c)==null)
                            {
                                rainbowOrders.get(orderProduct.Opportunity__r.Name).put(orderProduct.Number_Of_Boxes__r.Boxes__c,new map<Decimal,list<Order_Product__c>>());
                            }
                            if(rainbowOrders.get(orderProduct.Opportunity__r.Name).get(orderProduct.Number_Of_Boxes__r.Boxes__c).get(orderProduct.Bunch_Number__c)==null)
                            {
                                rainbowOrders.get(orderProduct.Opportunity__r.Name).get(orderProduct.Number_Of_Boxes__r.Boxes__c).put(orderProduct.Bunch_Number__c, new list<Order_Product__c>());
                            }
                            rainbowOrders.get(orderProduct.Opportunity__r.Name).get(orderProduct.Number_Of_Boxes__r.Boxes__c).get(orderProduct.Bunch_Number__c).add(orderProduct); 
                        }
                    }
                    else
                    {
                        if(mapToAccount.get(orderProduct.order__r.Account__r.Name)==null)
                        {
                            mapToAccount.put(orderProduct.order__r.Account__r.Name, new list<Order_Product__c>());
                        }
                        mapToAccount.get(orderProduct.order__r.Account__r.Name).add(orderProduct); 
                    }
                    
                   
                }
        
    }
   


    public void selectedOrderProducts()
    {
                mapToAccount= new Map<String, list<Order_Product__c>>();
        set<string> name= new set<String>();
        
        for (Account a : [SELECT Id, Name FROM Account]) 
        {
            
            name.add(a.Name);
           
            
        }
            
            for(Order_Product__c orderProduct:[SELECT 
                 name,bunches__c,Length__c,Total_Stems__c,boxes__c,Pack_rates__c,order__r.Loader__c,order__r.Leader__c,bunching__c,
                 Sleeve_Type__c,Flower_Food__c,Flower_Food__r.Name,Sleeve_Type__r.Name,Buckets_Allocated__c,order__r.delivery_date__c,order__r.Drop_Point__c,
                 order__r.Account__r.Name,Farm__c,Quantity__c,Farm_Quantity__c,Number_Of_Boxes__c,Number_Of_Boxes__r.Boxes__c,isMixedRainbow__c,Bunch_Number__c,isRainbow__c,isMixed__c,Opportunity__c,Opportunity__r.Name
                 FROM Order_Product__c WHERE order__r.Account__r.Name in :name 
                                               AND order__r.delivery_date__c = :delDate 
                                              
                                                  AND Farm_Quantity__c  != NULL
                                                     AND Allocated_Quantity__c != NULL ])
                // AND order__r.delivery_date__c = :date.today()
                {
                    
                    if(orderProduct.isMixedRainbow__c)
                    {
                        if(orderProduct.isMixed__c)
                        {
                            if(mixedOrders.get(orderProduct.Opportunity__r.Name)==null)
                            {
                                mixedOrders.put(orderProduct.Opportunity__r.Name, new map<Decimal,list<Order_Product__c>>());
                            }
                            if(mixedOrders.get(orderProduct.Opportunity__r.Name).get(orderProduct.Number_Of_Boxes__r.Boxes__c)==null)
                            {
                                mixedOrders.get(orderProduct.Opportunity__r.Name).put(orderProduct.Number_Of_Boxes__r.Boxes__c, new list<Order_Product__c>());
                            }
                            mixedOrders.get(orderProduct.Opportunity__r.Name).get(orderProduct.Number_Of_Boxes__r.Boxes__c).add(orderProduct);
                        }
                        
                        
                        if(orderProduct.isRainbow__c)
                        {
                            if(rainbowOrders.get(orderProduct.Opportunity__r.Name)==null)
                            {
                                rainbowOrders.put(orderProduct.Opportunity__r.Name, new map<Decimal, map<Decimal,list<Order_Product__c>>>());
                            }
                            if(rainbowOrders.get(orderProduct.Opportunity__r.Name).get(orderProduct.Number_Of_Boxes__r.Boxes__c)==null)
                            {
                                rainbowOrders.get(orderProduct.Opportunity__r.Name).put(orderProduct.Number_Of_Boxes__r.Boxes__c,new map<Decimal,list<Order_Product__c>>());
                            }
                            if(rainbowOrders.get(orderProduct.Opportunity__r.Name).get(orderProduct.Number_Of_Boxes__r.Boxes__c).get(orderProduct.Bunch_Number__c)==null)
                            {
                                rainbowOrders.get(orderProduct.Opportunity__r.Name).get(orderProduct.Number_Of_Boxes__r.Boxes__c).put(orderProduct.Bunch_Number__c, new list<Order_Product__c>());
                            }
                            rainbowOrders.get(orderProduct.Opportunity__r.Name).get(orderProduct.Number_Of_Boxes__r.Boxes__c).get(orderProduct.Bunch_Number__c).add(orderProduct); 
                        }
                    }
                    else
                    {
                        if(mapToAccount.get(orderProduct.order__r.Account__r.Name)==null)
                        {
                            mapToAccount.put(orderProduct.order__r.Account__r.Name, new list<Order_Product__c>());
                        }
                        mapToAccount.get(orderProduct.order__r.Account__r.Name).add(orderProduct); 
                    }
                }
        
    }
    
    public Map<String, list<Order_Product__c>> getMapToAccount() 
    {
       return mapToAccount;
    }
    
          public PageReference RedirectToFarmView() 
        {
            
            PageReference pr = new PageReference('/apex/packingSheet');
           
           pr.setRedirect(false);
            
            return pr;
     
        }
    
      public PageReference GeneratePackingCSV() 
        {
            
            PageReference pr = new PageReference('/apex/consolidatedpackingSheetCsv');
           
           pr.setRedirect(false);
            
            return pr;
     
        }
          public PageReference GeneratePackingPDF() 
        {
            
            PageReference pr = new PageReference('/apex/consolidatedpackingSheetPDF');
           
           pr.setRedirect(false);
            
            return pr;
     
        }
    
}