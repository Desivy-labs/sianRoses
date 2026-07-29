public class substituteOrderProductController {
    
    public static boolean isExecuting = false;
    public static void getOrderProducts(list<Order_Product__c> orderProducts )
    {
        if( substituteOrderProductController.isExecuting ){
			// if was executed during the same context 
			// avoid recursion
			return;
		}
 
	    substituteOrderProductController.isExecuting = true; 
        map<Id, Order_Product__c> orderProdMap = new map<Id, Order_Product__c>();
        set<Id> oppProdids=new set<id>();
        set<Id> prodids=new set<id>();
        set<Id> oppId=new set<id>();
        set<Id> priceBookId=new set<id>();
        list<OpportunityLineItem> oppProducts = new list<OpportunityLineItem>();
        list<OpportunityLineItem> newItemList = new list<OpportunityLineItem>();
        map<Id,list<PricebookEntry>> priceBookEntryMap = new map<Id, list<PricebookEntry>>();
        set<String> currencyCode = new set<String>();
        set<Id> orderproductId = new set<Id>();
        for(Order_Product__c orderProd:orderProducts)
        {
            oppProdids.add(orderProd.Opportunity_Product_Id__c);
            prodids.add(orderProd.Productid__c);
            oppId.add(orderProd.Opportunity__c);
            orderproductId.add(orderProd.Id);
            /*if(orderProdMap.get(orderProd.Opportunity_Product_Id__c) == null)
            {
               orderProdMap.put(orderProd.Opportunity_Product_Id__c, new list<Order_Product__c>());  
            }
            orderProdMap.get(orderProd.Opportunity_Product_Id__c).add(orderProd);*/
            orderProdMap.put(orderProd.Opportunity_Product_Id__c, orderProd);  
        }
        system.debug('==================================>'+orderProducts);
        list<Order_Product__c> updateOpportunityProduct = new list<Order_Product__c>();
        map<Id,Id> mapOrderProductRecd = new map<Id,Id>();
        for(Order_Product__c ordrProd: [SELECT Id,Productid__c,Product__c,Farm_Quantity__c,Flower_Food__c,Flower_Food__r.Product__c,Sleeve_Type__c,Sleeve_Type__r.Product__c,Box_Type__c,Box_Type__r.Product__c,Bunching__c,Number_Of_Boxes__c,Opportunity__c FROM Order_Product__c WHERE Id IN:orderproductId])
        {
            mapOrderProductRecd.put(ordrProd.Product__c, ordrProd.Id);
            updateOpportunityProduct.add(ordrProd);
        }
        system.debug('==================================>'+updateOpportunityProduct);
        list<OpportunityLineItem> oppProds = new list<OpportunityLineItem>();
        for(OpportunityLineItem oppProd:[SELECT id,name,OrderProductId__c,Product2Id FROM OpportunityLineItem WHERE OrderProductId__c IN: orderproductId])
        {
            if(mapOrderProductRecd.containsKey(oppProd.Product2Id))
            {
                oppProd.OrderProductId__c = mapOrderProductRecd.get(oppProd.Product2Id);
                oppProds.add(oppProd);
            }
        }
        update oppProds;
        for(Opportunity opp:[SELECT Id,CurrencyIsoCode,Pricebook2Id FROM Opportunity WHERE Id in:oppId ])
        {
            currencyCode.add(opp.CurrencyIsoCode);
           priceBookId.add(opp.Pricebook2Id); 
        }
        for(PricebookEntry pe: [SELECT Id,Product2Id,Pricebook2Id,UnitPrice FROM PricebookEntry WHERE Product2Id in:prodids AND Pricebook2Id IN:priceBookId AND CurrencyIsoCode IN:currencyCode ])
        {
            if(priceBookEntryMap.get(pe.Product2Id)==null)
            {
                priceBookEntryMap.put(pe.Product2Id, new list<PricebookEntry>());
            }
            priceBookEntryMap.get(pe.Product2Id).add(pe);
        }
        map<Id,OpportunityLineItem> mapOpportunityProduct = new map<Id,OpportunityLineItem>();
        list<OpportunityLineItem> oppProductRecords = [SELECT Id,Product2Id,PricebookEntryId,OpportunityId,Box_Type__c,Boxes__c,Bunching__c,Cut_Stage__c,ListPrice,
                                            Discount,Flower_Food__c,Headsize__c,Length__c,Pack_rates__c,Sleeve_Type__c,Mixed_Rainbow_Qty__c,
                                            Quantity,UOM__c
                                       FROM OpportunityLineItem WHERE Id IN:oppProdids ];
        for(OpportunityLineItem oppln:oppProductRecords)
        {
            mapOpportunityProduct.put(oppln.Id,oppln);
            if(orderProdMap.containsKey(oppln.Id))
            {
                system.debug('================>'+orderProdMap);
                
            }
        }
        /*for(Order_Product__c orderProd:orderProducts)
        {
            
            if(mapOpportunityProduct.containsKey(orderProd.Opportunity_Product_Id__c))
            {
                OpportunityLineItem ol = mapOpportunityProduct.get(orderProd.Opportunity_Product_Id__c).clone(false, true);
                if(priceBookEntryMap.containsKey(orderprod.Productid__c))
                {
                    for(PricebookEntry pe :priceBookEntryMap.get(orderprod.Productid__c))
                    {
                        ol.PricebookEntryId = pe.Id;
                        ol.UnitPrice = pe.UnitPrice;
                    }
                    ol.Product2Id = orderprod.Productid__c;
                    
                    
                    //oppln.PricebookEntryId = priceBookEntryMap.get(orderprod.Productid__c);
                    oppProducts.add(ol);
                }
            }
        }*/
        system.debug('=============================================>'+priceBookEntryMap);
        for(Order_Product__c orderProd:updateOpportunityProduct)
        {
            OpportunityLineItem ol = new OpportunityLineItem();
            if(priceBookEntryMap.containsKey(orderProd.Productid__c))
            {
                
                for(PricebookEntry pe :priceBookEntryMap.get(orderProd.Productid__c))
                {
                    ol.PricebookEntryId = pe.Id;
                    ol.UnitPrice = pe.UnitPrice;
                }
                ol.Product2Id = orderProd.Productid__c;
                ol.OrderProductId__c = orderProd.Id;
                ol.Quantity = orderProd.Farm_Quantity__c;
                ol.Flower_Food__c = orderProd.Flower_Food__r.Product__c;
                ol.Sleeve_Type__c = orderProd.Sleeve_Type__r.Product__c;
                ol.Box_Type__c = orderProd.Box_Type__r.Product__c;
                ol.Bunching__c = orderProd.Bunching__c;
                ol.Number_Of_Boxes__c = orderProd.Number_Of_Boxes__c;
                ol.OpportunityId = orderProd.Opportunity__c;
                //oppln.PricebookEntryId = priceBookEntryMap.get(orderprod.Productid__c);
                oppProducts.add(ol);
            }  
        }
        system.debug('==================================>'+oppProducts);
        list<Database.SaveResult> saveRests = Database.insert(oppProducts);
        system.debug('==================================>'+saveRests);
       
        
    }

}