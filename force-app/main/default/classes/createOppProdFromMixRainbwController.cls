public class createOppProdFromMixRainbwController {

    public static void getOrderProductRecords(list<Order_Product__c> orderproducts)
    {
       
        set<Id> opportunityId = new set<Id>();
        set<Id> pricebookId = new set<Id>();
        set<Id> productIds = new set<Id>();
        map<Id, list<Opportunity>> mapOpportunities = new map<Id, list<Opportunity>>();
        map<Id,list<PricebookEntry>> mapProdPriceBkEntry = new map<Id,list<PricebookEntry>>();
        list<OpportunityLineItem> opplns = new list<OpportunityLineItem>();
        list<Opportunity> updateOpportunityPricebook = new list<Opportunity>();
        map<Id,Id> mapFlowerVartyProduct = new map<Id,Id>();
        map<Id,Id> mapFlowerVariety = new map<Id,Id>();
        map<Id, list<OpportunityLineItem>> mapOpplnItms = new map<Id, list<OpportunityLineItem>>();
        set<Id> flowerVarietyId = new set<Id>();
        set<Id> mixedRainbowId = new set<Id>();
        set<String> currencycodes = new set<String>();
        list<Id> stdpriceBookIds = new list<Id>();
        for(Order_Product__c orderprod:orderproducts)
        {
            opportunityId.add(orderprod.Opportunity__c);
            productIds.add(orderprod.Product__c);
            flowerVarietyId.add(orderprod.Flower_Food__c);
            flowerVarietyId.add(orderprod.Sleeve_Type__c);
            flowerVarietyId.add(orderprod.Box_Type__c);
            if(orderprod.Opportunity_Product_Id__c!=null)
            {
               mixedRainbowId.add(orderprod.Opportunity_Product_Id__c); 
            }
            
            
        }
        for(Pricebook2 pb:[SELECT Id,Name,IsActive,IsStandard FROM Pricebook2 WHERE IsStandard = true limit 1])
        {
            stdpriceBookIds.add(pb.id);
        }
        for(Flower_Variety__c fv:[SELECT Id, Product__c FROM FLower_Variety__c WHERE Id IN:flowerVarietyId])
        {
            mapFlowerVartyProduct.put(fv.Id, fv.Product__c);
            mapFlowerVariety.put(fv.Product__c,fv.Id);
        }
        system.debug('OPortunity------------------------------->'+opportunityId);
        for(Opportunity opp:[SELECT Id,Pricebook2Id,CurrencyIsoCode  FROM Opportunity WHERE Id IN:opportunityId ])
        {
            currencycodes.add(opp.CurrencyIsoCode);
            if(opp.Pricebook2Id!=null)
            {
                pricebookId.add(opp.Pricebook2Id);
            }
            else
            {
               pricebookId.add(stdpriceBookIds[0]); 
            }
            
            if(mapOpportunities.get(opp.Id)==null)
            {
                mapOpportunities.put(opp.Id, new list<Opportunity>());
            }
            mapOpportunities.get(opp.Id).add(opp);
        }
       
        for(PricebookEntry pe:[SELECT Id,IsActive,Name, Pricebook2Id,Product2Id,UnitPrice,CurrencyIsoCode FROM PricebookEntry WHERE Pricebook2Id IN:pricebookId AND  Product2Id IN:productIds AND CurrencyIsoCode IN: currencycodes])
        {
            if(mapProdPriceBkEntry.get(pe.Product2Id)==null)
            {
                 mapProdPriceBkEntry.put(pe.Product2Id,new list<PricebookEntry>());
            }
            mapProdPriceBkEntry.get(pe.Product2Id).add(pe);
           
        }
        system.debug('HHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHH'+mapProdPriceBkEntry);
        for(Order_Product__c orderprod:orderproducts)
        {
            if(mapOpportunities.containsKey(orderprod.Opportunity__c))
            {
                for(Opportunity opp:mapOpportunities.get(orderprod.Opportunity__c))
                {
                    
                }
            }
            OpportunityLineItem oppln = new OpportunityLineItem();
            oppln.OpportunityId = orderprod.Opportunity__c;
            //oppln.Product2Id = orderProd.Productid__c;
            if(mapProdPriceBkEntry.containsKey(orderprod.Product__c))
            {
                system.debug('GGGGGGGGGGGGGGGGGGGGGGGG'+mapProdPriceBkEntry.get(orderprod.Product__c));
                for(PricebookEntry pe:mapProdPriceBkEntry.get(orderprod.Product__c))
                {
                    oppln.PricebookEntryId=pe.Id; 
                    //oppln.UnitPrice = pe.UnitPrice;
                    oppln.UnitPrice = orderprod.UnitPrice__c !=null ? orderprod.UnitPrice__c:pe.UnitPrice; 
                    system.debug('GGGGGGGGGGGGGGGGGGGGGGGG'+pe.Id);
                }
            }
            
            //oppln.UnitPrice = orderprod.UnitPrice__c;
            oppln.Quantity =orderprod.Quantity__c;
            oppln.OrderProductId__c = orderprod.Id;
            oppln.Bunching__c = orderprod.Bunching__c;
            oppln.Bunch_Number__c = orderprod.Bunch_Number__c;
            oppln.Number_Of_Boxes__c = orderprod.Number_Of_Boxes__c;
            oppln.isRainbow__c = orderprod.isRainbow__c;
            oppln.isMixed__c = orderprod.isMixed__c;
            oppln.isMixedRainbow__c = orderprod.isMixedRainbow__c;
               
            if(mapFlowerVartyProduct.containsKey(orderprod.Flower_Food__c))
            {
                oppln.Flower_Food__c = mapFlowerVartyProduct.get(orderprod.Flower_Food__c);
            }
            oppln.Pack_rates__c = orderprod.Pack_rates__c;
            
            if(mapFlowerVartyProduct.containsKey(orderprod.Sleeve_Type__c))
            {
                oppln.Sleeve_Type__c = mapFlowerVartyProduct.get(orderprod.Sleeve_Type__c);
            }
            if(mapFlowerVartyProduct.containsKey(orderprod.Box_Type__c))
            {
                oppln.Box_Type__c = mapFlowerVartyProduct.get(orderprod.Box_Type__c);
            }
            oppln.Length__c = orderprod.Length__c;
            opplns.add(oppln);
        }
        Schema.SObjectField objf = OpportunityLineItem.Fields.OrderProductId__c;
        list<Database.upsertResult> saveOplnp=Database.upsert(opplns, objf, false);
        system.debug('FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF'+saveOplnp);
		set<Id> opplnId = new set<Id>();
        list<Original_Order__c> originalOrders = new list<Original_Order__c>();
		for(Database.upsertResult sr:saveOplnp)
		{
			if(sr.isSuccess())
            {
                opplnId.add(sr.getId());
            }
		}
        for(OpportunityLineItem opplnItm:[SELECT Id, Boxes__c, Bunches__c,Bunching__c,Headsize__c,Length__c,ListPrice,OpportunityId,Box_Type__c,Box_Type__r.Name,Pack_rates__c,
                                             Flower_Food__c,Flower_Food__r.Name,Sleeve_Type__c,Sleeve_Type__r.Name,Tags__c,Tags__r.Name,Mixed_Rainbow_Qty__c,OrderProductId__c,Bunch_Number__c,isMixedRainbow__c,
                                             Product2Id,ProductCode,Quantity,UnitPrice,UOM__c,PricebookEntryId,PricebookEntry.Product2.Name,PricebookEntry.Product2.Current_Stock__c,Mix_Box_No__c,isRainbow__c,isMixed__c,Number_Of_Boxes__c FROM OpportunityLineItem WHERE Id IN:opplnId])
        {
            Original_Order__c oo = new Original_Order__c();
            oo.Box_Type__c = opplnItm.Box_Type__c;
           // oo.Boxes__c = opplnItm.Boxes__c;
            oo.Bunching__c =opplnItm.Bunching__c ;
            oo.Flower_Food__c =opplnItm.Flower_Food__c;
            oo.Flower_Variety__c =mapFlowerVariety.get(opplnItm.Product2Id);
            oo.Headsize__c =opplnItm.Headsize__c;
            oo.Length__c =opplnItm.Length__c;
            oo.Mix_Box_No__c =opplnItm.Mix_Box_No__c;
            oo.Name =opplnItm.PricebookEntry.Product2.Name;
            oo.Opportunity__c =opplnItm.OpportunityId;
            oo.Opportunity_Product_Id__c =opplnItm.Id;
            oo.OpportunityId__c =opplnItm.OpportunityId;
            oo.Pack_rates__c =opplnItm.Pack_rates__c;
            oo.Product__c =opplnItm.Product2Id;
            oo.Productid__c =opplnItm.Product2Id;
            oo.Quantity__c =opplnItm.Quantity;
            oo.Sleeve_Type__c =opplnItm.Sleeve_Type__c;
            oo.Tags__c =opplnItm.Tags__c;
            oo.UnitPrice__c =opplnItm.UnitPrice;
            oo.UOM__c =opplnItm.UOM__c;
            oo.isRainbow__c = opplnItm.isRainbow__c;
            oo.isMixed__c = opplnItm.isMixed__c;
            oo.isMixedRainbow__c = opplnItm.isMixedRainbow__c;
            oo.Bunch_Number__c = opplnItm.Bunch_Number__c;
            oo.Number_Of_Boxes__c = opplnItm.Number_Of_Boxes__c; 
                 
            originalOrders.add(oo);
            if(mapOpplnItms.get(opplnItm.OrderProductId__c)==null)
            {
                mapOpplnItms.put(opplnItm.OrderProductId__c, new list<OpportunityLineItem>());
            }
            mapOpplnItms.get(opplnItm.OrderProductId__c).add(opplnItm);
        }
        for(Order_Product__c orderprod:orderproducts)
        {
            if(mapOpplnItms.containsKey(orderprod.Id))
            {
                for(OpportunityLineItem opplnitm:mapOpplnItms.get(orderprod.Id))
                {
                    orderprod.Opportunity_Product_Id__c = opplnitm.Id;
                    orderprod.UnitPrice__c = opplnitm.UnitPrice;
                }
            }
        }
      
        Schema.SObjectField origin = Original_Order__c.Fields.Opportunity_Product_Id__c;
        list<Database.upsertResult> saveOrig=Database.upsert(originalOrders, origin, false); 
       
        
    }
}