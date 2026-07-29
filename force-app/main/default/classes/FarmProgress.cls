public class FarmProgress {
    
    public List<AggregateResult> harvestSummary{get;set;}
    public List<AggregateResult> buncherProductivity{get;set;}
    public List<AggregateResult> coldRoomStockInSummary{get;set;}
    public List<AggregateResult> pendingharvestSummary{get;set;}
    public String userFarm {get;set;}
    
    
    public void initializeData()
    {
        userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        
        harvestsummary();
        pendingharvestsummary();
        buncherProductivity();
        stockinSummary();
        
    }
    
    public void harvestsummary()
    {
        
        harvestSummary = [SELECT   SUM(Quantity__c) qty, Greenhouse__r.name greenhouse, Variety__r.Name variety
                          FROM Harvest__c 
                          WHERE createddate = TODAY
                          GROUP BY Greenhouse__r.name,  Variety__r.Name
                          order by Greenhouse__r.name, Variety__r.Name ];
        
        
    }
    
    
    public void pendingharvestsummary()
    {
        
        
        
        pendingharvestSummary = [SELECT   SUM(Quantity__c) qty,  Greenhouse__r.name greenhouse, Variety__r.Name variety
                          FROM Harvest__c 
                          WHERE createddate = TODAY
                          AND  Stock_In__c = null
                          GROUP BY Greenhouse__r.name,  Variety__r.Name
                          order by Greenhouse__r.name, Variety__r.Name ];
        
        
    }
    
    
    public void stockinSummary()
    {
        
        
        
        coldRoomStockInSummary = [SELECT    SUM(Quantity__c) qty, Greenhouse__r.name greenhouse, Flower_Variety__r.name variety
                                  FROM Stock_In__c 
                                  WHERE Farm__c = :userFarm
                                  AND (  Inventory__r.Warehouse__r.Name  = 'Warm Room' OR  Inventory__r.Warehouse__r.Name  = 'Receiving Cold Store' OR  Inventory__r.Warehouse__r.Name   = 'Pre-Order Grading')
                                  AND createddate = TODAY
                                  GROUP BY  Greenhouse__r.name, Flower_Variety__r.name
                                  order by Greenhouse__r.name, Flower_Variety__r.name ];
        
        
    }
    
    
    
    public void buncherProductivity()
    {
        
        buncherProductivity = [SELECT    COUNT(Id) bunchcount, Buncher_Name__c buncher
                               FROM Buncher_Productivity__c 
                               WHERE Farm__c = :userFarm
                               AND createddate = TODAY
                               GROUP BY  Buncher_Name__c
                               order by Buncher_Name__c ];
        
        
    }
    
    
    
    
}