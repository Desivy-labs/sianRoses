public class ColdStoreRejects {
    
    @AuraEnabled
    public static list<Stock_In__c> fetchStockReject(String bucketId, String dateFrom, String dateTo)
    {
        list<Stock_In__c> stockins = new list<Stock_in__c>();
        String userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        String queryString = 'SELECT Allocated_Quantity__c, Bucket_Id__c, Farm__c, Flower_Age__c, Overall_Available_Quantity__c,'+
            'Greenhouse__c,Greenhouse__r.Warehouse_Code__c, Inventory__c, Product__c, Flower_Variety__c,createddate,Flower_Variety__r.Name,Created_Date__c,'+
            'ProductId__c, Quantity__c, Name, Id, Product__r.name, Greenhouse__r.name, Inventory__r.name,Inventory__r.Type__c FROM Stock_In__c'+
            ' WHERE Inventory__r.Warehouse__r.Type__c  =\'Cold Store\' AND Quantity__c  > 0 AND Overall_Available_Quantity__c > 0 ';
        if(string.isNotBlank(bucketId))
        {
            queryString += ' AND  Bucket_ID__c = \''+bucketId+'\'';       
        }
        if(string.isNotBlank(dateFrom))
        {
            queryString += ' AND  Created_Date__c >='+dateFrom;       
        }
        if(string.isNotBlank(dateTo))
        {
            queryString += ' AND  Created_Date__c <= '+dateTo;       
        }
        queryString += ' AND  Farm__c = \''+userFarm+'\''; 
        queryString += ' ORDER BY Flower_Variety__r.Name   Limit  300 ';   
        
        for(Stock_In__c stcks : Database.query(queryString) )
        {
            stockins.add(stcks);
        }
        return stockins;
    }
    @AuraEnabled
    public static list<Stock_in__c> rejectRecords(list<Stock_in__c> stocks)
    {
        try
        {
            system.debug('===============================================>'+stocks);
            String userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
            set<Id> variety = new set<id>();
            set<String> bucketIds = new set<String>();
            list<Stock_Out__c> stockouts = new list<Stock_Out__c>();
            list<Reject_Analysis__c> rejectAnalysisRecords = new list<Reject_Analysis__c>();
            for(Stock_in__c stockin:stocks)
            {
                Stock_Out__c stockOut = new Stock_Out__c();
                stockOut.Farm__c =  stockin.Farm__c;
                stockOut.Greenhouse__c = stockin.Greenhouse__c;
                stockOut.Inventory__c = stockin.Inventory__c;
                stockOut.Product__c = stockin.Product__c;
                stockOut.Quantity__c = stockin.Overall_Available_Quantity__c;
                stockOut.Stock_In__c = stockin.Id;
                stockOut.Bucket_ID__c =stockin.Bucket_ID__c;
                stockOut.Flower_Variety__c =stockin.Flower_Variety__c;
                stockOut.Type__c = 'Rejects';
                stockOut.isStocked_Out__c = true;
                stockouts.add(stockOut);
                variety.add(stockin.Flower_Variety__c);
                bucketIds.add(stockin.Bucket_ID__c);
            }
            
            list<Database.UpsertResult> upsertStockOut = Database.upsert(stockouts);
            Id wareHouseId = [SELECT Id FROM Warehouse__c WHERE Farm__c = :userFarm AND Type__c = 'Rejects' LIMIT 1].Id;
            map<String,Id> mapInventory = new map<String,Id>();
            for(Inventory__c invList : [SELECT Id,  Flower_Variety__r.name,Farm__c,Flower_Variety__c FROM Inventory__c 
                                        WHERE Warehouse__c = :wareHouseId
                                        AND Farm__c = :userFarm
                                        AND Flower_Variety__c =:variety
                                        AND Type__c  = 'Rejects'])
            {
                mapInventory.put(invList.Flower_Variety__c+invList.Farm__c,invList.Id);
            }
            for(Stock_Out__c stockOut:stockouts)
            {
                if(mapInventory.containsKey(stockOut.Flower_Variety__c+stockOut.Farm__c))
                {
                    Reject_Analysis__c rejectAnalysis = new Reject_Analysis__c();
                    rejectAnalysis.Warehouse__c = wareHouseId;
                    rejectAnalysis.Inventory__c = mapInventory.get(stockOut.Flower_Variety__c+stockOut.Farm__c);
                    rejectAnalysis.Farm__c = stockOut.Farm__c;
                    rejectAnalysis.Type_of_Rejects__c  = 'Cold Store';
                    rejectAnalysis.Greenhouse__c = stockOut.Greenhouse__c; 
                    rejectAnalysis.Market_Rejects__c = stockOut.Quantity__c; 
                    rejectAnalysis.Flower_Variety__c = stockOut.Flower_Variety__c;
                    rejectAnalysisRecords.add(rejectAnalysis);
                }
            }
            list<Database.SaveResult> insertRejects = Database.insert(rejectAnalysisRecords);
            List<Harvest__c> harvests = new List<Harvest__c>();
            
            //release bucket if qty is zero
            for (Harvest__c harvest : [SELECT Id, isHarvested__c from Harvest__c where isHarvested__c = true and Bucket_ID__c IN :bucketIds] )
            {
                harvest.isHarvested__c = false;
                harvests.add(harvest);
            }
            list<Database.SaveResult> updateHarvest = Database.update(harvests);
            return stocks;
        }
         catch(Exception e) {
            
            System.debug('Exception caught: ' + e.getMessage());   
            throw new AuraHandledException('Error:'+e.getMessage());   
        }
    }
	
}