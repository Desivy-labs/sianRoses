public class CreateOpportunityFrmOrderController {
    
    public static void getOrderRecords(list<Order__c> Orders)
    {
       
        list<Opportunity> opps= new list<Opportunity>();
        list<Order__c> ordrs= new list<Order__c>();
        list<OpportunityLineItem> opplns = new list<OpportunityLineItem>();
        list<OpportunityLineItem> updateopplns = new list<OpportunityLineItem>();
        list<Order_Product__c> orderProdUploads = new list<Order_Product__c>();
        set<Id> orderId = new set<Id>();
        set<Id> oppids = new set<Id>();
        set<Id> productIds = new set<Id>();
        map<Id,Id> mapProds = new map<Id,Id>();
        map<Id,list<PricebookEntry>> mapProdPriceBkEntry = new map<Id,list<PricebookEntry>>();
        map<Id, list<Order__c>> mapOrder = new  map<Id, list<Order__c>>();
        map<Id, list<Opportunity>> mapOpportunity = new  map<Id, list<Opportunity>>();
        map<Id, list<Order_Product__c>> mapOrderProducts = new  map<Id, list<Order_Product__c>>();
        map<Id,list<OpportunityLineItem>> mapOpportunityLn = new  map<Id,list<OpportunityLineItem>>();
        set<String> currencyCode = new set<String>();
        set<id> orderIds = new set<id>();
        set<id> orderProdIds = new set<id>();
        set<String>  accountNumber =  new set<String>();
        for(Order__c ordr:Orders)
        {
            accountNumber.add(ordr.A_R_Account__c);
        }
		map<String,Id> mapPriceBookIds = new map<String,Id>();
        for(Pricebook2 prcbk:[SELECT Id,Name,IsActive,IsStandard FROM Pricebook2 WHERE IsStandard = true OR Name IN:accountNumber])
        {
            mapPriceBookIds.put(prcbk.Name,prcbk.Id);
        }
        system.debug('=============================>'+mapPriceBookIds);  
        for(Order__c ordr:Orders)
        {
            currencyCode.add(ordr.CurrencyIsoCode);
            Opportunity opp = new Opportunity();
            opp.AccountId = ordr.Account__c;
            opp.Delivery_Date__c = ordr.Delivery_Date__c;
            opp.Name = ordr.Name;
            opp.StageName = 'Ready for Order';
            opp.CloseDate = ordr.Delivery_Date__c;
            opp.Type = 'Auction';
            opp.Type_of_Order__c = 'Auction';
            opp.Pricebook2Id = mapPriceBookIds.get(ordr.A_R_Account__c) != null ?  mapPriceBookIds.get(ordr.A_R_Account__c) :  mapPriceBookIds.get('Standard Price Book');
            opp.OrderId__c = ordr.id;
            orderIds.add(ordr.id);
            opps.add(opp);             
        }
        system.debug('=============================>opp'+opps);  
        Schema.SObjectField f = Opportunity.Fields.OrderId__c;
        list<Database.UpsertResult> saveOpp=Database.upsert(opps, f);
        for(Database.UpsertResult ds:saveOpp)
        {
            if(ds.isSuccess())
            {
                oppids.add(ds.getId());
            }
        }
        
       set<Id> pricebookIds = new set<Id>();
       
        for(Opportunity opp: opps)
        {
            if(mapOpportunity.get(opp.OrderId__c)==null)
            {
                mapOpportunity.put(opp.OrderId__c, new list<Opportunity>());
            }
            mapOpportunity.get(opp.OrderId__c).add(opp);
            
            pricebookIds.add(opp.Pricebook2Id);
            
          
        }
        for(Order__c ordr:Orders)
        {
            if(mapOpportunity.containsKey(ordr.Id))
            {
                 orderId.add(ordr.id);
                for(Opportunity opp:mapOpportunity.get(ordr.Id))
                {
                    ordr.Opportunity__c = opp.Id;
                    ordr.OpportunityId__c = opp.Id;
                }
            }
        }
        system.debug('========================================>'+orderId);
        for(Order_Product__c orderProd:[SELECT Id,Name, Productid__c,Quantity__c,UnitPrice__c,Order__c,Order__r.Account__c FROM Order_Product__c WHERE Order__c IN:orderId])
        {
            orderProdIds.add(orderProd.Id);
            productIds.add(orderProd.Productid__c);
        }
        system.debug('========================================>'+orderProdIds);
        system.debug('========================================>'+[SELECT Id,OrderProductId__c,Quantity FROM OpportunityLineItem WHERE OrderProductId__c IN:orderProdIds  ]);
        for(OpportunityLineItem oppln:[SELECT Id,OrderProductId__c,Quantity FROM OpportunityLineItem WHERE OrderProductId__c IN:orderProdIds ])
        {
            if(mapOpportunityLn.get(oppln.OrderProductId__c)==null)
            {
                mapOpportunityLn.put(oppln.OrderProductId__c, new list<OpportunityLineItem>());
            }
            mapOpportunityLn.get(oppln.OrderProductId__c).add(oppln);
        }
        system.debug('========================================>'+pricebookIds+'======>'+productIds+'======>'+currencyCode);
        system.debug('========================================>'+[SELECT Id,IsActive,Name, Pricebook2Id,Product2Id,UnitPrice FROM PricebookEntry WHERE Pricebook2Id IN:pricebookIds AND  Product2Id IN:productIds AND CurrencyIsoCode IN:currencyCode ]);
        for(PricebookEntry pe:[SELECT Id,IsActive,Name, Pricebook2Id,Product2Id,UnitPrice FROM PricebookEntry WHERE Pricebook2Id IN:pricebookIds AND  Product2Id IN:productIds AND CurrencyIsoCode IN:currencyCode ])
        {
            mapProds.put(pe.Product2Id,pe.Id);
            if(mapProdPriceBkEntry.get(pe.Product2Id)==null)
            {
                 mapProdPriceBkEntry.put(pe.Product2Id,new list<PricebookEntry>());
            }
            mapProdPriceBkEntry.get(pe.Product2Id).add(pe);
           
        }
        for(Order_Product__c orderProd: [SELECT Id,Name, Productid__c,Quantity__c,Product__c,UnitPrice__c,Order__c,Order__r.Account__c,Opportunity__c,Opportunity_Product_Id__c FROM Order_Product__c WHERE Order__c in :orderId])
        {
            if(mapOrderProducts.get(orderProd.Id)==null)
            {
                mapOrderProducts.put(orderProd.Id, new list<Order_Product__c>());
            }
            mapOrderProducts.get(orderProd.Id).add(orderProd);
            if(mapOpportunityLn.containsKey(orderProd.Id))
            {
                for(OpportunityLineItem opplnItm:mapOpportunityLn.get(orderProd.Id))
                {
                    opplnItm.Quantity =orderProd.Quantity__c;
                    updateopplns.add(opplnItm);
                }
            }
            else 
            {
                if(mapOpportunity.containsKey(orderProd.Order__c))
                {
                    OpportunityLineItem oppln = new OpportunityLineItem();
                    for(Opportunity opp:mapOpportunity.get(orderProd.Order__c))
                    {
                        oppln.OpportunityId = opp.Id;
                        if(mapProdPriceBkEntry.containsKey(orderProd.Productid__c))
                        {
                            for(PricebookEntry pe:mapProdPriceBkEntry.get(orderProd.Productid__c))
                            {
                                oppln.PricebookEntryId=pe.Id; 
                                oppln.UnitPrice = pe.UnitPrice;
                            }
                        }
                       
                        
                        oppln.Quantity =orderProd.Quantity__c;
                        oppln.OrderProductId__c = orderProd.Id;
                        
                    } 
                    opplns.add(oppln);
                } 
            }
            
            
        }
        //insert opplns;
        set<Id> opplnIds = new set<Id>();
       	if(opplns.size()>0)
        {
            Schema.SObjectField objf = OpportunityLineItem.Fields.OrderProductId__c;
            list<Database.SaveResult> saveOplnp=Database.insert(opplns, objf);
            for(Database.SaveResult uprt:saveOplnp)
            {
                if(uprt.isSuccess())
                {
                    opplnIds.add(uprt.getId());
                }
            }
        }
        if(updateopplns.size()>0)
        {
            Schema.SObjectField objf = OpportunityLineItem.Fields.OrderProductId__c;
            list<Database.SaveResult> updateOplnp=Database.update(updateopplns, objf);
            for(Database.SaveResult uprt:updateOplnp)
            {
                if(uprt.isSuccess())
                {
                    opplnIds.add(uprt.getId());
                }
            }
        }
       
		list<OpportunityLineItem> oppProdUpdates = new list<OpportunityLineItem>();
        for(OpportunityLineItem oppl: [SELECT Id,OpportunityId,OrderProductId__c,UnitPrice,Product2.Name,Product2Id FROM OpportunityLineItem WHERE Id IN : opplnIds ])
        {
			if(mapOrderProducts.containsKey(oppl.OrderProductId__c))
            {
                for(Order_Product__c orderprod: mapOrderProducts.get(oppl.OrderProductId__c))
                {
                    if(oppl.Product2Id == orderprod.Product__c)
                    {
                        orderprod.Opportunity__c = oppl.OpportunityId;
                        orderprod.Opportunity_Product_Id__c = oppl.Id;
                        orderprod.UnitPrice__c = oppl.UnitPrice;
                        system.debug('================================>'+orderprod);
                        orderProdUploads.add(orderprod);
                    }
                    else
                    {
                        oppl.OrderProductId__c = null;
                        oppProdUpdates.add(oppl);
                    }
                }
            }
        }
        update orderProdUploads;
        update oppProdUpdates;
    }

}