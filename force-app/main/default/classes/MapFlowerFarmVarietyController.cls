public class MapFlowerFarmVarietyController {
    
    public static void getFlowerVariety(list<Flower_Variety__c> flowervarieties)
    {
        set<String> flowercode = new set<String>();
        map<String, list<Farm_Variety__c>> mapFlowerVariety = new map<String, list<Farm_Variety__c>>();
        list<Farm_Variety__c> farmVarieties = new list<Farm_Variety__c>();
        
        for(Flower_Variety__c fv:flowervarieties)
        {
            flowercode.add(fv.Flower_Code__c);
        }
        for(Farm_Variety__c frmvrty:[SELECT id, Flower_Variety__c,Flower_Code__c,Product__c,Warm_Room__c FROM Farm_Variety__c WHERE Flower_Code__c IN:flowercode ])
        {
            if(mapFlowerVariety.get(frmvrty.Flower_Code__c)==null)
            {
                mapFlowerVariety.put(frmvrty.Flower_Code__c, new list<Farm_Variety__c>());
            }
            mapFlowerVariety.get(frmvrty.Flower_Code__c).add(frmvrty);
        }
        
        for(Flower_Variety__c fv:flowervarieties)
        {
            if(mapFlowerVariety.containsKey(fv.Flower_Code__c))
            {
                for(Farm_Variety__c frmVarty:mapFlowerVariety.get(fv.Flower_Code__c))
                {
                    frmVarty.Flower_Variety__c = fv.Id;
                    frmVarty.Product__c = fv.Product__c;
                    frmVarty.Warm_Room__c = fv.Warm_Room__c;
                    frmVarty.Type__c = fv.Type__c;
                    frmVarty.Default_Bucket_Size__c = fv.Default_Bucket_Size__c;
                    farmVarieties.add(frmVarty);
                }
            } 
        }
        boolean farmupdateStatus = false;
        list<Database.SaveResult> updatefrmv = Database.update(farmVarieties);
        for(Database.SaveResult sr:updatefrmv)
        {
            if(sr.isSuccess())
            {
                farmupdateStatus = sr.isSuccess();
            }
        }
        
    }
    @Future 
    public static void getFarmVariery(Set<Id> farmvarietiesIds)
    {
        List<Farm_Variety__c> farmvarieties =  [select Id,Flower_Code__c,Farm__c,Flower_Variety__c,Product__c from Farm_Variety__c where Id in :farmvarietiesIds];
        List<Farm_Variety__c> updateFarmVarieties = new List<Farm_Variety__c>();
        set<String> flowercode = new set<String>();
        map<String, list<Flower_variety__c>> mapFlowerVariety = new map<String, list<Flower_variety__c>>();
        map<String,Flower_variety__c> flowerVariety = new map<String,Flower_variety__c>();
        map<String,string> productCode = new map<String,string>();
        map<String, set<string>> mapCodeFarm = new map<String, set<string>>();
        list<Product2> products = new list<Product2>();
        //Create inventory records
        createInventoryRecord(farmvarietiesIds);
        for(Farm_Variety__c fv:farmvarieties)
        {
            flowercode.add(fv.Flower_Code__c);
            if(mapCodeFarm.get(fv.Flower_Code__c)==null)
            {
                mapCodeFarm.put(fv.Flower_Code__c, new set<string>());
            }
            mapCodeFarm.get(fv.Flower_Code__c).add(fv.Farm__c);
        }
        
        for(Flower_variety__c flowerv:[SELECT Id,Flower_Code__c,Product__c,Type__c,Warm_Room__c FROM Flower_variety__c WHERE Flower_Code__c IN:flowercode])
        {
            flowerVariety.put(flowerv.Flower_Code__c,flowerv);
            productCode.put(flowerv.Flower_Code__c,flowerv.Product__c);
            if(mapFlowerVariety.get(flowerv.Flower_Code__c)==null)
            {
                mapFlowerVariety.put(flowerv.Flower_Code__c, new list<Flower_variety__c>());
            }
            mapFlowerVariety.get(flowerv.Flower_Code__c).add(flowerv);
        }
        for(Farm_Variety__c fv:farmvarieties)
        {
            string farmName='';
            if(fv.Farm__c=='MFKL')
            {
                farmName ='Maasai';
            }
            else if(fv.Farm__c=='AKL')
            {
                farmName +='Agriflora';
            }
            else if(fv.Farm__c=='EFL')
            {
                farmName +='Equator';
            }
            else if(fv.Farm__c=='SAL')
            {
                farmName +='Sololo';
            }
            fv.Farm_Name__c = farmName;
            if(flowerVariety.containskey(fv.Flower_Code__c))
            {
                if(productCode.containskey(fv.Flower_Code__c))
                {
                    fv.Flower_Variety__c = flowerVariety.get(fv.Flower_Code__c).Id;
                    fv.Type__c = flowerVariety.get(fv.Flower_Code__c).Type__c;
                    fv.Warm_Room__c = flowerVariety.get(fv.Flower_Code__c).Warm_Room__c;
                    fv.Product__c = productCode.get(fv.Flower_Code__c);
                    updateFarmVarieties.add(fv);
                }
                 
            }
        }
        list<Database.SaveResult> upsrtFrmVrty = Database.update(updateFarmVarieties);
        set<Id> farmVarietyIds = new set<Id>();
        for(Database.SaveResult sr:upsrtFrmVrty)
        {
            if(sr.isSuccess())
            {
                farmVarietyIds.add(sr.getId());
            }
        }
        if(farmVarietyIds.size()>0)  
        {
            for(Product2 prod:[SELECT Id,Farms__c,ProductCode from Product2 WHERE ProductCode IN: flowercode FOR UPDATE ])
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
                        prod.Farms__c = farmName.removeEnd(';').trim();
                    }
                    
                    products.add(prod);
                }
            }
            system.debug('============================>'+products);
             update products;
        }
       
    }
    public static void createInventoryRecord(set<Id> farmVarietyId)
    {
        list<Inventory__c> coldStoreinvntries=new list<Inventory__c>();
        list<Inventory__c> packhouseinvntries=new list<Inventory__c>();
        list<Inventory__c> forecastinvntries=new list<Inventory__c>();
        list<Inventory__c> rejectinvntries=new list<Inventory__c>();
        list<Inventory__c> warmroominvntries=new list<Inventory__c>();
        list<Inventory__c> preorderinvntries=new list<Inventory__c>();
        map<string, Id> packhouseWareHouse = new  map<string, Id>();
        map<string, Id> forecastWareHouse = new  map<string, Id>();
        map<string, Id> coldStoreWareHouse = new  map<string, Id>();
        map<string, Id> rejectWareHouse = new  map<string, Id>();
        map<string, Id> warmRoomWareHouse = new  map<string, Id>();
        map<string, Id> preOrderWareHouse = new  map<string, Id>();
        for(Warehouse__c cswh:[SELECT Id,Farm__c, Type__c, Warehouse_Code__c, Name FROM Warehouse__c WHERE Type__c = 'Cold Store'  ])
        {
            coldStoreWareHouse.put(cswh.Farm__c,cswh.Id);
        }
        for(Warehouse__c phwh:[SELECT Id,Farm__c, Type__c, Warehouse_Code__c, Name FROM Warehouse__c WHERE Type__c = 'Pack House'   ])
        {
            packhouseWareHouse.put(phwh.Farm__c,phwh.Id);
        }
        for(Warehouse__c forecstwh:[SELECT Id,Farm__c, Type__c, Warehouse_Code__c, Name FROM Warehouse__c WHERE Type__c = 'Forecasting'  ])
        {
            forecastWareHouse.put(forecstwh.Farm__c,forecstwh.Id);
        }
        for(Warehouse__c rjwh:[SELECT Id,Farm__c, Type__c, Warehouse_Code__c, Name FROM Warehouse__c WHERE Type__c = 'Rejects' ])
        {
            rejectWareHouse.put(rjwh.Farm__c,rjwh.Id);
        }
        for(Warehouse__c rjwh:[SELECT Id,Farm__c, Type__c, Warehouse_Code__c, Name FROM Warehouse__c WHERE Type__c = 'Warm Room' ])
        {
            warmRoomWareHouse.put(rjwh.Farm__c,rjwh.Id);
        }
         for(Warehouse__c rjwh:[SELECT Id,Farm__c, Type__c, Warehouse_Code__c, Name FROM Warehouse__c WHERE Type__c = 'Pre-Order Grading' ])
        {
            preOrderWareHouse.put(rjwh.Farm__c,rjwh.Id);
        }
        for(Farm_Variety__c fv: [SELECT Id,Breeder__c,Color__c,Farm_Name__c,Family__c,Flower_Code__c,Is_Active__c,Length__c,
                                 Name,Product__c,Flower_Variety__c,Flower_Variety__r.Name,Flower_Variety__r.Warm_room__c FROM Farm_Variety__c WHERE Id IN:farmVarietyId])
        {
            system.debug('Farm Variety=========================>'+fv);
            if(fv.Flower_Code__c.startsWith('RO') || fv.Flower_Code__c.startsWith('SF'))
            {
				system.debug('Farm Variety=========================>'+fv);
				Inventory__c csinvnt = new Inventory__c();
				csinvnt.Farm__c = fv.Farm_Name__c;
				csinvnt.Flower_Variety__c = fv.Flower_Variety__c;
				csinvnt.Product__c=fv.Product__c;
				csinvnt.Warehouse__c = coldStoreWareHouse.get(fv.Farm_Name__c);
				csinvnt.Type__c = 'Cold Store';
				csinvnt.Inventory_Identifier__c = fv.Product__c+'_'+fv.Farm_Name__c+'_'+fv.Flower_Code__c+'_Cold Store';
				coldStoreinvntries.add(csinvnt);
				
				Inventory__c phinvnt = new Inventory__c();
				phinvnt.Farm__c = fv.Farm_Name__c;
				phinvnt.Flower_Variety__c = fv.Flower_Variety__c;
				phinvnt.Product__c=fv.Product__c;
				phinvnt.Warehouse__c = packhouseWareHouse.get(fv.Farm_Name__c);
				phinvnt.Type__c = 'Pack House';
				phinvnt.Inventory_Identifier__c = fv.Product__c+'_'+fv.Farm_Name__c+'_'+fv.Flower_Code__c+'_Pack House';
				packhouseinvntries.add(phinvnt);
				
				Inventory__c forecstinvnt = new Inventory__c();
				forecstinvnt.Farm__c = fv.Farm_Name__c;
				forecstinvnt.Flower_Variety__c = fv.Flower_Variety__c;
				forecstinvnt.Product__c=fv.Product__c;
				forecstinvnt.Warehouse__c = forecastWareHouse.get(fv.Farm_Name__c);
				forecstinvnt.Type__c = 'Forecasting';
				forecstinvnt.Inventory_Identifier__c = fv.Product__c+'_'+fv.Farm_Name__c+'_'+fv.Flower_Code__c+'_Forecasting';
				forecastinvntries.add(forecstinvnt);
				
				
				Inventory__c rjinvnt = new Inventory__c();
				rjinvnt.Farm__c = fv.Farm_Name__c;
				rjinvnt.Flower_Variety__c = fv.Flower_Variety__c;
				rjinvnt.Product__c=fv.Product__c;
				rjinvnt.Warehouse__c = rejectWareHouse.get(fv.Farm_Name__c);
				rjinvnt.Type__c = 'Rejects';
				rjinvnt.Inventory_Identifier__c = fv.Product__c+'_'+fv.Farm_Name__c+'_'+fv.Flower_Code__c+'_Rejects';
                rejectinvntries.add(rjinvnt);
                if(fv.Flower_Variety__r.Warm_room__c!=null)
                {
                    if(fv.Flower_Code__c.startsWith('SF') || fv.Flower_Variety__r.Warm_room__c.contains('Yes'))
                    {
                        Inventory__c warmrminvnt = new Inventory__c();
                        warmrminvnt.Farm__c = fv.Farm_Name__c;
                        warmrminvnt.Flower_Variety__c = fv.Flower_Variety__c;
                        warmrminvnt.Product__c=fv.Product__c;
                        warmrminvnt.Warehouse__c = warmRoomWareHouse.get(fv.Farm_Name__c);
                        warmrminvnt.Type__c = 'Warm Room';
                        warmrminvnt.Inventory_Identifier__c = fv.Product__c+'_'+fv.Farm_Name__c+'_'+fv.Flower_Code__c+'_WarmRoom';
                        warmroominvntries.add(warmrminvnt);
                    }
                    if(fv.Flower_Code__c.startsWith('SF') && (fv.Flower_Variety__r.Name.contains('Gypsophyla') || fv.Flower_Variety__r.Name.contains('Gypsophila')))
                    {
                        Inventory__c preorderinvnt = new Inventory__c();
                        preorderinvnt.Farm__c = fv.Farm_Name__c;
                        preorderinvnt.Flower_Variety__c = fv.Flower_Variety__c;
                        preorderinvnt.Product__c=fv.Product__c;
                        preorderinvnt.Warehouse__c = preOrderWareHouse.get(fv.Farm_Name__c);
                        preorderinvnt.Type__c = 'Pre-Order Grading';
                        preorderinvnt.Inventory_Identifier__c = fv.Product__c+'_'+fv.Farm_Name__c+'_'+fv.Flower_Code__c+'_Pre-Order Grading';
                        preorderinvntries.add(preorderinvnt);
                    }
                }
                
            }
        }
        Schema.SObjectField  csinv= Inventory__c.Fields.Inventory_Identifier__c;
        Database.UpsertResult [] csinvts = Database.upsert(coldStoreinvntries , csinv, false);
        Boolean Coldstore = false;
        for(Database.UpsertResult upsetCold:csinvts)
        {
            if(upsetCold.isCreated())
            {
                Coldstore = upsetCold.isCreated();
            }
        }
        Boolean packhosestore = false;
        if(Coldstore)
        {
            Schema.SObjectField  phinv= Inventory__c.Fields.Inventory_Identifier__c;
            Database.UpsertResult [] phinvts = Database.upsert(packhouseinvntries, phinv, false);
            for(Database.UpsertResult ph:phinvts)
            {
                if(ph.isCreated())
                {
                    packhosestore = ph.isCreated();
                }
            }
        }
        Boolean forecastStore = false;
        if(packhosestore)
        {
            Schema.SObjectField  forecastinv= Inventory__c.Fields.Inventory_Identifier__c;
            Database.UpsertResult [] foreinvts = Database.upsert(forecastinvntries , forecastinv, false);
            for(Database.UpsertResult fc:foreinvts)
            {
                if(fc.isCreated())
                {
                    forecastStore = fc.isCreated();
                }
            }
            
        }
        if(forecastStore)
        {
            Schema.SObjectField  rjinv= Inventory__c.Fields.Inventory_Identifier__c;
            Database.UpsertResult [] rjinvts = Database.upsert(rejectinvntries, rjinv, false);
        }
        if(preorderinvntries.size()>0)
        {
			Database.UpsertResult [] poinvts = Database.upsert(preorderinvntries, Inventory__c.Inventory_Identifier__c, false);             
        }
        system.debug('===================>'+warmroominvntries);
        if(warmroominvntries.size() >0)
        {
           Database.UpsertResult [] wrinvts = Database.upsert(warmroominvntries, Inventory__c.Inventory_Identifier__c, false); 
        }
        
    }
   
}