public class GreenhouseChangeController {
    
    public static void getGreenhouseRecord(list<Greenhouse__c> ghouses)
    {
        set<String> varietyName = new set<String>();
        set<String> farmName = new set<String>();
        map<String,list<String>> mapGreenhouseName = new map<String,list<String>>();
        map<String,set<String>> mapFarmVariety = new map<String,set<String>>();
        list<Farm_Variety__c> farmVarieties = new list<Farm_Variety__c>();
        Map<String, Greenhouse__c> mapNewUpdateGreenhouses = new Map<String, Greenhouse__c>();
        for(Greenhouse__c gh:ghouses)
        {
            String regexNumber = '[a-zA-Z- ]{1,}|\\-';
            String regexString = '[0-9]{1,}|\\-';
            String greenhs ='';
            if(gh.Id !=null)
            
            if(String.isNotBlank(gh.SAP_ID__c)|| String.isNotBlank(gh.Warehouse_Code__c))
            {
               greenhs = gh.Warehouse_Code__c.replaceAll(regexNumber, '');
            }
            else
            {
                greenhs = gh.SAP_ID__c.replaceAll(regexNumber, '');
            }
            if(string.isNotBlank(gh.SAP_ID__c) && string.isNotBlank(gh.Variety_Name__c))
            {
                if(gh.SAP_ID__c.startsWith('GH') && gh.Variety_Name__c !='')
                {       
                    if(gh.Variety_Name__c!=null)
                    {
                        farmName.add(gh.Farm__c);
                        varietyName.add(gh.Variety_Name__c);
                    }
                    gh.name=greenhs; 
                    mapNewUpdateGreenhouses.put(gh.SAP_ID__c, gh);
                }
                if(gh.SAP_ID__c.startsWith('BK') && gh.Variety_Name__c !='')
                {
                    if(gh.Variety_Name__c!=null)
                    {
                        farmName.add(gh.Farm__c);
                        varietyName.add(gh.Variety_Name__c);
                    }
                    gh.name='B-'+greenhs; 
                    mapNewUpdateGreenhouses.put(gh.SAP_ID__c, gh);
                }
            }
            
            if(mapFarmVariety.get(gh.Farm__c)==null)
            {
                mapFarmVariety.put(gh.Farm__c, new set<String>());
            }
            mapFarmVariety.get(gh.Farm__c).add(gh.Variety_Name__c);
	            
           
        }

        if(varietyName.size()>0)
        {
			String queryGreenhouse = 'SELECT Id, Name,Farm__c,SAP_ID__c,Variety_Name__c,Warehouse_Code__c, Active__c FROM Greenhouse__c WHERE   ';
            queryGreenhouse +='  Variety_Name__c IN :varietyName  ';
			system.debug('========================>'+queryGreenhouse);
            Map<String, Greenhouse__c> mapGreenhouses = new Map<String, Greenhouse__c>();
			for(Greenhouse__c gh:Database.query(queryGreenhouse))
			{
                if(mapNewUpdateGreenhouses.containsKey(gh.SAP_ID__c)){
                    gh.Active__c = mapNewUpdateGreenhouses.get(gh.SAP_ID__c).Active__c;
                }
                
				if(mapGreenhouseName.get(gh.Variety_Name__c)==null)
				{
					mapGreenhouseName.put(gh.Variety_Name__c, new list<String>());
				}
				mapGreenhouseName.get(gh.Variety_Name__c).add(gh.SAP_ID__c);
				mapGreenhouses.put(gh.SAP_ID__c, gh);
                
				if(mapFarmVariety.get(gh.Farm__c)==null)
				{
					mapFarmVariety.put(gh.Farm__c, new set<String>());
				}
				mapFarmVariety.get(gh.Farm__c).add(gh.Variety_Name__c);
			}
            String queryString = 'SELECT Id, Name, Flower_Variety__c,Greenhouses__c FROM Farm_Variety__c WHERE ';
            for(String frm:farmName)
            {               
                string varty='';
                if(mapFarmVariety.containsKey(frm))
                {
                    set<String> varieties =new set<String>();
                    for(String variety:mapFarmVariety.get(frm))
                    {
                        varieties.add(variety);
                        varty +=' Name LIKE \''+String.escapeSingleQuotes(variety)+'%\' OR';
                    }
                    //varty +=' Name LIKE :varieties ';
                    queryString +=' (Farm_Name__c = \''+frm+'\'';
                    if(varty!='')
                    {
                        queryString +=' AND ('+varty.removeEnd('OR')+')';
                    }
                    queryString +=') OR ';
                }
                
            }
            String qryStr = queryString;
            system.debug('===================>'+qryStr);
            system.debug('=================>'+mapGreenhouses);
            for(Farm_Variety__c farmv:Database.query(qryStr.removeEnd(' OR ')))
            {
                String greenhouse = '';
				set<String> greenHouseSet = new set<String>();
                if(farmv.Greenhouses__c!=null)
                {
                    if(farmv.Greenhouses__c.contains(';'))
                    {
                        for(String ghvals:farmv.Greenhouses__c.split(';'))
                        {
                            if(string.isNotBlank(ghvals))
                            {
                                //greenHouseSet.add(ghvals);
                            }
                            
                        }
                    }
                }
				
				
                for(String variety:varietyName)
                {
                    if(farmv.Name.replaceAll('[^A-Za-z ]', '').trim().containsOnly(variety.trim()))
                    {
						if(mapGreenhouseName.containsKey(variety))
						{
							for(String gh:mapGreenhouseName.get(variety))
							{
                                system.debug('=================>'+mapGreenhouses.get(gh));
                                if(string.isNotBlank(gh) && mapGreenhouses.containsKey(gh) && mapGreenhouses.get(gh).Active__c){
                                    greenHouseSet.add(gh); 
                                    system.debug('=================>'+greenHouseSet);
                                } 
							}
						}
                    }
                }
                system.debug('=================>'+greenHouseSet);
                if(!greenHouseSet.isEmpty()){
                    for(String ghs:greenHouseSet)
                    {
                        greenhouse += ghs+';';
                    }
                    farmv.Greenhouses__c = greenhouse.removeEnd(';');
                } else {
                    farmv.Greenhouses__c = null;
                }
                farmVarieties.add(farmv);
            }
            UtilityClass.bypassMapFarmFlowerVarietyTrigger = true;
            update farmVarieties;
            UtilityClass.bypassMapFarmFlowerVarietyTrigger = false;
        }
		
    }

}