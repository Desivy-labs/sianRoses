public  class getInventoryToday 
{
    public List<wrapperInventory> getInventoryRecords{get;set;}
    public Date setDate {get;set;}
    
    @AuraEnabled
    public static List<wrapperInventory> getVariety()
    { 
        
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        List<wrapperInventory> wrapInvent = new List<wrapperInventory>();
        String queryString = 'SELECT Farm__c,Inventory__c, Flower_Variety__r.Name flowerName,Flower_Variety__c, sum(Quantity__c)totalQty, sum(Total_Packhouse_Stock_Out__c)pckHQty,'+
            'sum(Total_Rejects_Qty__c)rjsQty, sum(Total_Stock_Out_Qty__c)stkQty, sum(System_Difference__c)diff, Greenhouses__c '+
            'FROM Stock_In__c '+
            'WHERE Farm__c=:farm AND createddate = TODAY'+
            ' AND Inventory__r.Type__c= \'Pack House\' '+
            'Group by Flower_Variety__c, Flower_Variety__r.Name, Inventory__c,Farm__c,Greenhouses__c';
                /*[SELECT Farm__c,Inventory__c, Flower_Variety__r.Name flowerName,Flower_Variety__c, sum(Quantity__c)totalQty, sum(Total_Packhouse_Stock_Out__c)pckHQty, 
        sum(Total_Rejects_Qty__c)rjsQty, sum(Total_Stock_Out_Qty__c)stkQty, sum(System_Difference__c)diff, Greenhouses__c
        FROM Stock_In__c
        WHERE Farm__c=:farm AND createddate = TODAY
        AND Inventory__r.Type__c= 'Pack House'
        Group by Flower_Variety__c, Flower_Variety__r.Name, Inventory__c,Farm__c,Greenhouses__c
        ]*/    
        system.debug('======================>'+queryString);
        For(AggregateResult ar: Database.query(queryString))
        {
            system.debug('Aggregate Results: ' + ar);
            wrapInvent.add(new wrapperInventory(new wrapFlowerVariety((String)ar.get('flowerName'),(String)ar.get('Flower_Variety__c'),(decimal)ar.get('totalQty'),(string)ar.get('Inventory__c'),(decimal)ar.get('pckHQty'), (decimal)ar.get('diff'), (String)ar.get('Farm__c'),(String)ar.get('Greenhouses__c')),0,0,0,''));
        }
        
        return wrapInvent;
    }
    
    
    @AuraEnabled
    public static List<wrapperInventory> getSpecificDateRecords(string setDate, String flowerVarietyId)
    { 
        system.debug('Selected date=====' + setDate + 'çonverted date=====' + date.valueOf(setDate) );
        
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        List<wrapperInventory> wrapInvent = new List<wrapperInventory>();
        String queryString = 'SELECT Farm__c,Inventory__c, Flower_Variety__r.Name flowerName,Flower_Variety__c, sum(Quantity__c)totalQty, sum(Total_Packhouse_Stock_Out__c)pckHQty,'+
            'sum(Total_Rejects_Qty__c)rjsQty, sum(Total_Stock_Out_Qty__c)stkQty, sum(System_Difference__c)diff,Greenhouses__c '+
            ' FROM Stock_In__c'+
            ' WHERE Farm__c=:farm AND Inventory__r.Type__c= \'Pack House\'';
        if(String.isNotBlank(setDate))
        {
            queryString +=  ' AND Created_Date__c = '+ setDate;
        }
        if(String.isNotBlank(flowerVarietyId))
        {
            queryString +=  ' AND Flower_Variety__c =: flowerVarietyId';
        }
        queryString +=' Group by Flower_Variety__c, Flower_Variety__r.Name, Inventory__c,Farm__c,Greenhouses__c';
                /*[SELECT Farm__c,Inventory__c, Flower_Variety__r.Name flowerName,Flower_Variety__c, sum(Quantity__c)totalQty, sum(Total_Packhouse_Stock_Out__c)pckHQty, 
        sum(Total_Rejects_Qty__c)rjsQty, sum(Total_Stock_Out_Qty__c)stkQty, sum(System_Difference__c)diff,Greenhouses__c
        FROM Stock_In__c
        WHERE Farm__c=:farm AND Created_Date__c =: date.valueOf(setDate)
        AND Inventory__r.Type__c= 'Pack House'
        Group by Flower_Variety__c, Flower_Variety__r.Name, Inventory__c,Farm__c,Greenhouses__c
        ]*/
        system.debug('================>'+queryString);
        For(AggregateResult ar: Database.query(queryString))
        {
            system.debug('Aggregate Results=======: ' + ar);
            wrapInvent.add(new wrapperInventory(new wrapFlowerVariety((String)ar.get('flowerName'),(String)ar.get('Flower_Variety__c'),(decimal)ar.get('totalQty'),(string)ar.get('Inventory__c'),(decimal)ar.get('pckHQty'), (decimal)ar.get('diff'), (String)ar.get('Farm__c'),(String)ar.get('Greenhouses__c')),0,0,0,''));
        }
        
        return wrapInvent;
    }
    
    @AuraEnabled
    public static list<Flower_Variety__c> fetchFlowerVariety(String searchKeyWord, String searchDate)
    {
        list<Flower_Variety__c> flowerVarieties = new list<Flower_Variety__c>();
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        String queryString = 'SELECT Farm__c,Inventory__c, Flower_Variety__r.Name,Flower_Variety__c, Greenhouses__c,Flower_Variety__r.Flower_Length__c,Flower_Variety__r.Variety_Name__c,Flower_Variety__r.Product__c'+
            ' FROM Stock_In__c '+
            'WHERE Farm__c=:farm '+
            ' AND Inventory__r.Type__c= \'Pack House\'';
        if(String.isNotBlank(searchKeyWord))
        {
           queryString +=' AND Flower_Variety__r.Name like \''+searchKeyWord+'%\'';
        }
        if(String.isNotBlank(searchDate))
        {
            queryString +=  ' AND Created_Date__c ='+searchDate;
        }
        system.debug('======================>'+queryString);
        map<Flower_Variety__c,list<Stock_In__c>> mapFlowerVariety = new map<Flower_Variety__c,list<Stock_In__c>>();
        for(Stock_In__c stckIn:Database.query(queryString))
        {
            Flower_Variety__c flowerVariety = new Flower_Variety__c();
            flowerVariety.Id = stckIn.Flower_Variety__c;
            flowerVariety.Name = stckIn.Flower_Variety__r.Name;
            flowerVariety.Product__c = stckIn.Flower_Variety__r.Product__c;
            
            if(mapFlowerVariety.get(flowerVariety) == null)
            {
                mapFlowerVariety.put(flowerVariety, new list<Stock_In__c>());
            }
            mapFlowerVariety.get(flowerVariety).add(stckIn);
        }
        for(Flower_Variety__c fv:mapFlowerVariety.keySet())
        {
            flowerVarieties.add(fv);
        }
        return flowerVarieties;
    }
    
    public class wrapperInventory
    {
        @AuraEnabled public wrapFlowerVariety inventory{get;set;}
        @AuraEnabled public integer Allrejects{get;set;}
        @AuraEnabled public integer actualvar{get;set;}
        @AuraEnabled public integer excess{get;set;}
        @AuraEnabled public string comment{get;set;}
        
        public wrapperInventory(wrapFlowerVariety inv, integer A_reject, integer A_actualvar, integer A_excess, 
                                string A_comment)
        {
            this.inventory = inv;
            this.Allrejects = A_reject;
            this.actualvar = A_actualvar;
            this.excess=A_excess;
            
            this.comment=A_comment;
            
            
        }
    }
    public class wrapFlowerVariety
    {
        @AuraEnabled public String FlowerName{get;set;}
        @AuraEnabled public Id FlowerId{get;set;}
        @AuraEnabled public Decimal Quantity{get;set;}
        @AuraEnabled public String Inventory{get;set;}
        @AuraEnabled public Decimal GradedQuantity{get;set;}
        @AuraEnabled public Decimal SystemDifference{get;set;}
        @AuraEnabled public String Farm{get;set;}
        @AuraEnabled public String greenhouse{get;set;}
        
        public wrapFlowerVariety(String name,Id flwrId,Decimal qty, String inv, Decimal gradedQty, Decimal sysDiff, String flwrFarm, string grnhs)
        {
            this.FlowerName = name;
            this.FlowerId = FlwrId;
            this.Quantity = qty;
            this.Inventory = inv;
            this.GradedQuantity = gradedQty;
            this.SystemDifference = sysDiff;
            this.Farm = flwrFarm;
            this.greenhouse = grnhs;
        }
    }
    @AuraEnabled
    public static Reject_Analysis__c  saveReject(Reject_Analysis__c Rejects) 
    {
        
        system.debug('Received Reject=====' + Rejects);
        Reject_Analysis__c updatedReject = Rejects;
        String rejectsFlower = Rejects.Flower_Variety__c;
        String rejectFarm = Rejects.Farm__c;
        String rejectInv = [Select Id FROM Inventory__c WHERE Farm__c =: rejectFarm AND Flower_Variety__c =:rejectsFlower AND Type__c  = 'Rejects' limit 1].id;
        
        updatedReject.Inventory__c = rejectInv;
        insert updatedReject;
        
        system.debug('returned rejects' + updatedReject);
        return updatedReject;
        
    }
    @AuraEnabled
    public static List<wrapperInventory>  saveInventories(String wrpinv) 
    {
        List<wrapperInventory> listToSave = (List<wrapperInventory>)JSON.deserialize(wrpinv, List<wrapperInventory>.class);
        /*set<Id> flowerId = new set<Id>();
set<String> farm = new set<String>();
map<String, Id> mapInventory = new map<String, Id>();
list<Stock_In__c> stockins = new list<Stock_In__c>();
list<Inventory__c> updateInventories = new list<Inventory__c>();
for(wrapperInventory a_wrpInv:listToSave)
{
Inventory__c updateInvent = new Inventory__c();
updateInvent.Actual_Variance__c = a_wrpInv.actualvar;
updateInvent = a_wrpInv.inventory;
updateInventories.add(updateInvent);
if(a_wrpInv.excess>0)
{
Inventory__c inv = a_wrpInv.inventory;  
flowerId.add(inv.Flower_Variety__c);
farm.add(inv.Farm__c); 
}
} 
update updateInventories;
for(Inventory__c inv:[SELECT id,Product__r.Name,Total_Stock_Out__c,Total_Stock_In__c,System_Difference__c,Flower_Variety__c,Flower_Variety__r.Name,
Warehouse__c,Farm__c
FROM Inventory__c WHERE Farm__c in: farm AND Flower_Variety__c in:flowerId  AND Type__c ='Cold Store'])
{
mapInventory.put(inv.Flower_Variety__c+'_'+inv.Farm__c, inv.Id);
}
for(wrapperInventory a_wrpInv:listToSave)
{
if(a_wrpInv.excess>0)
{
Inventory__c inv = a_wrpInv.inventory; 
Stock_In__c stckin = new Stock_In__c();
stckin.Farm__c = inv.Farm__c;
stckin.Flower_Variety__c = inv.Flower_Variety__c;
//stckin.Greenhouse__c;
stckin.Inventory__c = mapInventory.get(inv.Flower_Variety__c+'_'+inv.Farm__c);
stckin.Product__c = inv.Product__c;
stckin.Quantity__c = a_wrpInv.excess ;
stockins.add(stckin);

}
} 
//insert stockins; */
        return listToSave;
    }
    
    
    
    
}