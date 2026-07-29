public class createFlowerVarietyController {
   
   
    public static void getProductUpdate(set<String> flowerCode,List<Product2> products)
    {
        map<String, set<string>> mapCodeFarm = new map<String, set<string>>();
        for(Farm_variety__c fv:[SELECT Id,Farm__c,Flower_Code__c FROM Farm_variety__c WHERE Flower_Code__c IN:flowerCode])
        {
            if(mapCodeFarm.get(fv.Flower_Code__c)==null)
            {
                mapCodeFarm.put(fv.Flower_Code__c, new set<string>());
            }
            mapCodeFarm.get(fv.Flower_Code__c).add(fv.Farm__c);
        }
        for(Product2 prod:products)
        {
            if(mapCodeFarm.containsKey(prod.ProductCode))
            {
                string farmName='';
                for(String farm: mapCodeFarm.get(prod.ProductCode))
                {
                    if(farm=='MFKL')
                    {
                        farmName +='Maasai;';
                    }
                    else if(farm=='AKL')
                    {
                        farmName +='Agriflora;';
                    }
                    else if(farm=='EFL')
                    {
                        farmName +='Equator;';
                    }
                    else if(farm=='SAL')
                    {
                        farmName +='Sololo;';
                    }
                }
                if(farmName!='')
                {
                    farmName.removeEnd(';');
                    prod.Farms__c = farmName;
                }
            }  
        }
    }
    public static void createFlowerVarietyFromSAP(list<Product2> products)
    {
        list<Flower_Variety__c> flowerVarietylist=new list<Flower_Variety__c>();
        for(Product2 prod2:products)
        {
            Flower_Variety__c fv= new Flower_Variety__c();
            fv.Breeder__c = prod2.Breeder__c;
            //fv.Classification__c = prod2.Classification__c;
            fv.Color__c = prod2.Color__c;
            fv.Farms__c = prod2.Farms__c;
            fv.Flower_Code__c = prod2.ProductCode;
            //fv.Consumable_Stock_At_Hand__c = prod2.Consumable_Stock_At_Hand__c;
            //fv.Head_size__c = prod2.;
            fv.Is_Active__c = prod2.isActive;
            fv.Length__c = prod2.Length__c;
            fv.Name = prod2.Name;
            fv.Family__c = prod2.Family;
            fv.Product__c = prod2.Id;
            fv.General__c = prod2.General__c;
            fv.Warm_Room__c = prod2.Warm_Room__c;
            fv.Default_Bucket_Size__c = prod2.Default_Bucket_Size__c;
            fv.Type__c = prod2.Type__c;
            fv.Unique_Identifier__c = prod2.Id+'_'+prod2.ProductCode;
            flowerVarietylist.add(fv);
        }
        Schema.SObjectField  fvField= Flower_Variety__c.Fields.Unique_Identifier__c;
        list<Database.UpsertResult> results =Database.upsert(flowerVarietylist,fvField,true);
        set<Id> flowervarietyId = new set<Id>();
        for(Database.UpsertResult upsrt:results)
        {
            if(upsrt.isCreated())
            {
                flowervarietyId.add(upsrt.getId()); 
            }
        }
    }
    
}