global class BatchUpdateFlowerVariety implements Database.Batchable<sObject> { 
    
    String stringQuery = '';
    global BatchUpdateFlowerVariety(String flowerVarietyId)
    {
         stringQuery = 'SELECT id,Product__c FROM Flower_Variety__c WHERE is_Active__c = false and Id=\''+flowerVarietyId+'\'';
       
    }
    global Database.QueryLocator start(Database.BatchableContext BC)
    {
        system.debug('=========================>'+stringQuery);
        return Database.getQueryLocator(stringQuery);
    }
    global void execute(Database.BatchableContext BC, List<Flower_Variety__c> scope)
    {
        set<Id> productIds = new set<Id>();
        set<Id> flowerIds = new set<Id>();
        map<Id,Id> mapFlowerVariety = new map<Id,Id>();
        map<Id,Id> mapFlowerVarietyRejct = new map<Id,Id>();
        list<Flower_Variety__c> delFlowerVarty = new list<Flower_Variety__c>();
        for(Flower_Variety__c fv : scope)
        {
            productIds.add(fv.Product__c);
            mapFlowerVarietyRejct.put(fv.Id,fv.Product__c);
            flowerIds.add(fv.Id);
            delFlowerVarty.add(fv);
        }
       
       
        for(Flower_Variety__c fv:[SELECT id,Product__c FROM Flower_Variety__c WHERE is_Active__c = true and Product__c IN: productIds])
        {
            mapFlowerVariety.put(fv.Product__c,fv.Id);
        }
        
       

        list<Stock_In__c> stocks = new list<Stock_In__c>();
        for(Stock_In__c stck:[SELECT Id, Flower_Variety__c,Product__c FROM Stock_In__c WHERE Flower_Variety__c IN:flowerIds and Flower_Variety__c!=null limit 5000])
        {
            stck.Flower_Variety__c = mapFlowerVariety.get(stck.Product__c);
            stocks.add(stck);
        }
        list<Database.SaveResult> saveRst = Database.update(stocks);
        /*list<Boolean> stockSuccessFul = new list<Boolean>();
        for(Database.SaveResult srRst:saveRst)
        {
            if(srRst.isSuccess())
            {
                stockSuccessFul.add(srRst.isSuccess());
            }
        }*/
        
        list<Stock_out__c> stockouts = new list<Stock_Out__c>();
        for(Stock_out__c stckout:[SELECT Id, Flower_Variety__c,Product__c FROM Stock_Out__c WHERE Flower_Variety__c IN:flowerIds and Flower_Variety__c!=null limit 5000])
        {
        stckout.Flower_Variety__c = mapFlowerVariety.get(stckout.Product__c);
        stockouts.add(stckout);
        }
        update stockouts;
        
        
        /*list<Order_Product__c> orderProds = new list<Order_Product__c>();
        for(Order_Product__c ordprd:[SELECT Id, Flower_Variety__c,Product__c FROM Order_Product__c WHERE Flower_Variety__c IN:flowerIds limit 9000 ])
        {
            ordprd.Flower_Variety__c = mapFlowerVariety.get(ordprd.Product__c);
            orderProds.add(ordprd);
        }
        update orderProds;
        list<Original_Order__c> originOrdrs = new list<Original_Order__c>();
        for(Original_Order__c orign:[SELECT Id, Flower_Variety__c,Product__c FROM Original_Order__c WHERE Flower_Variety__c IN:flowerIds])
        {
            orign.Flower_Variety__c = mapFlowerVariety.get(orign.Product__c);
            originOrdrs.add(orign);
        }
        update originOrdrs;
        
        
        list<Reject_Analysis__c> rejects = new list<Reject_Analysis__c>();
        for(Reject_Analysis__c rejct:[SELECT Id, Flower_Variety__c FROM Reject_Analysis__c WHERE Flower_Variety__c IN:flowerIds])
        {
            rejct.Flower_Variety__c = mapFlowerVariety.get(mapFlowerVarietyRejct.get(rejct.Flower_Variety__c));
            rejects.add(rejct);
        }
        update rejects;*/
        
        //delete delFlowerVarty;*/
    }
    global void finish(Database.BatchableContext BC)  
    {
        //system.scheduleBatch(New batchCreateScheduledOpportunity(),'Batch Schedule creating opportunity - ' + DateTime.now().getTime(),2); 
    }

}