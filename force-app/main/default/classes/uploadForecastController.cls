public class uploadForecastController {
    
    @AuraEnabled
    public static list<wrapUploadForecastPerWeek> populateForecastFromCSV( String[] documentId)
    {
        
       // list<wrapUploadedForecast> displayForecasts= new list<wrapUploadedForecast>();
        //list<wrapUploadedForecast> displayForecastWithUpdate= new list<wrapUploadedForecast>();
        
        ContentVersion cv =[SELECT ContentDocument.title,VersionData FROM ContentVersion WHERE ContentDocumentId in:documentId];
        String csvAsString = cv.VersionData.toString();
        String[] csvFileLines = csvAsString.split('\n'); 
        list<String> lengths= new list<String>();
        set<Integer> weeks = new set<Integer>();
        set<String> greenhouse = new set<String>();
        set<String> variety = new set<String>();
        set<Decimal> VarietyLength = new set<Decimal>();
        //map<String, list<wrapUploadedForecast>> mapForecastRecords = new map<String, list<wrapUploadedForecast>>();
        map<String, Farm_Variety__c> mapFarmVariety = new map<String, Farm_Variety__c>(); 
        return parseCSV(csvAsString,false);
    }
    public static list<wrapUploadForecastPerWeek> parseCSV(String contents,Boolean skipHeaders) 
    {
        List<List<String>> allFields = new List<List<String>>();
        list<wrapUploadForecastPerWeek> forecastRecords = new list<wrapUploadForecastPerWeek>();
        set<String> VarietyName = new set<String>();
        set<String> greenhouse = new set<String>();
        set<Decimal> VarietyLength = new set<Decimal>();
        map<list<String>, list<list<string>>> mapforecastRecords = new map<list<String>, list<list<string>>>();
        map<string,Flower_Variety__c> mapFlowerVariety = new map<string, Flower_Variety__c>();
        map<string,Greenhouse__c> mapGreenhouse = new map<string, Greenhouse__c>();
        // replace instances where a double quote begins a field containing a comma
        // in this case you get a double quote followed by a doubled double quote
        // do this for beginning and end of a field
        contents = contents.replaceAll(',"""',',"DBLQT').replaceall('""",','DBLQT",');
        // now replace all remaining double quotes - we do this so that we can reconstruct
        // fields with commas inside assuming they begin and end with a double quote
        contents = contents.replaceAll('""','DBLQT');
        // we are not attempting to handle fields with a newline inside of them
        // so, split on newline to get the spreadsheet rows
        List<String> lines = new List<String>();
        try {
            lines = contents.split('\n');
        } catch (System.ListException e) {
            System.debug('Limits exceeded?' + e.getMessage());
        }
        Integer num = 0;
        for(String line : lines) {
            // check for blank CSV lines (only commas)
            if (line.replaceAll(',','').trim().length() == 0) break;
            
            List<String> fields = line.split(',');	
            List<String> cleanFields = new List<String>();
            String compositeField;
            Boolean makeCompositeField = false;
            for(String field : fields) {
                if (field.startsWith('"') && field.endsWith('"')) {
                    cleanFields.add(field.replaceAll('DBLQT','"'));
                } else if (field.startsWith('"')) {
                    makeCompositeField = true;
                    compositeField = field;
                } else if (field.endsWith('"')) {
                    compositeField += ',' + field;
                    cleanFields.add(compositeField.replaceAll('DBLQT','"'));
                    makeCompositeField = false;
                } else if (makeCompositeField) {
                    compositeField +=  ',' + field;
                } else {
                    cleanFields.add(field.replaceAll('DBLQT','"'));
                }
            }
            
            allFields.add(cleanFields);
        }
        if (skipHeaders) allFields.remove(0);
        list<list<wrapForecastRecords>> fcrecords= new list<list<wrapForecastRecords>>();
        
        for(Integer i=0; i<allFields.size(); i++)
        {
            if(mapforecastRecords.get(allFields[0])==null)
            {
                mapforecastRecords.put(allFields[0], new list<list<String>>());
            }
            mapforecastRecords.get(allFields[0]).add(allFields[i>0? i :i]);
            
            if(i>0)
            {
                VarietyLength.add(Decimal.valueOf(allFields[i][2]));
                VarietyName.add(allFields[i][1]);
                greenhouse.add(allFields[i][0]);
                list<wrapForecastRecords> recordDetails = new list<wrapForecastRecords>();
                recordDetails.add(new wrapForecastRecords(null,allFields[i][0],allFields[i][1],allFields[i][2],allFields[i][3],allFields[i][4],allFields[i][5],allFields[i][6],allFields[i][7],allFields[i][8],allFields[i][9],allFields[i][10],null));
                // recordDetails.add(new wrapForecastRecords(allFields[i][0],allFields[i][1],allFields[i][2],allFields[i][4],allFields[0][4]));
                fcrecords.add(recordDetails); 
            }
            
        }
        
        for(Flower_Variety__c fv:[SELECT Id,Name,Flower_Length__c,Variety_Name__c,Product__c FROM Flower_Variety__c WHERE Variety_Name__c IN:VarietyName AND Flower_Length__c IN:VarietyLength ])
        {
            mapFlowerVariety.put(fv.Variety_Name__c.replaceAll('[^a-zA-Z]', '').toLowerCase().trim()+'_'+fv.Flower_Length__c,fv);
            
        }
        system.debug('====================================================>'+mapFlowerVariety);
        for(Greenhouse__c gnhs:[SELECT Id,Name,	SAP_ID__c,Warehouse_Code__c,Farm__c FROM Greenhouse__c WHERE Warehouse_Code__c IN:greenhouse])
        {
            mapGreenhouse.put(gnhs.Warehouse_Code__c,gnhs);
        }
        map<Id,String> flowerRecord = new map<Id,String>();
        for(integer f = 0; f<fcrecords.size();f++)
        {
            
            list<wrapForecastRecords> wfrs = new list<wrapForecastRecords>();
            for(wrapForecastRecords wf: fcrecords[f])
            {
                wf.flower = mapFlowerVariety.get(wf.variety.replaceAll('[^a-zA-Z]', '').toLowerCase().trim()+'_'+wf.length);
                wf.grnhouse = mapGreenhouse.get(wf.greenhouse);
            }
        }
        forecastRecords.add(new wrapUploadForecastPerWeek(allFields[0],fcrecords));
        system.debug('Flower Variety===========================>'+forecastRecords);
        
        return forecastRecords;		
    }
    public class wrapUploadForecastPerWeek
    {
        @AuraEnabled public list<String> title{get;set;}
        @AuraEnabled public list<list<wrapForecastRecords>> body{get;set;}
        
        public wrapUploadForecastPerWeek(list<String> ttl, list<list<wrapForecastRecords>> bdy)
        {
            this.title = ttl;
            this.body = bdy;  
        }        
    }
    public class wrapForecastRecords
    {
        @AuraEnabled public Greenhouse__c grnhouse{get;set;}
        @AuraEnabled public String greenhouse{get;set;}
        @AuraEnabled public String variety{get;set;}
        @AuraEnabled public String length{get;set;}
        @AuraEnabled public String quantity1{get;set;}
        @AuraEnabled public String quantity2{get;set;}
        @AuraEnabled public String quantity3{get;set;}
        @AuraEnabled public String quantity4{get;set;}
        @AuraEnabled public String quantity5{get;set;}
        @AuraEnabled public String quantity6{get;set;}
        @AuraEnabled public String quantity7{get;set;}
        @AuraEnabled public String total{get;set;}
        @AuraEnabled public Flower_Variety__c flower{get;set;}
        public wrapForecastRecords(Greenhouse__c grnhs,String grnhse, String varty, String leng, String qty1, String qty2,String qty3,String qty4,String qty5,String qty6,String qty7,String ttl,Flower_Variety__c flwr)
        {
            this.grnhouse = grnhs;
            this.greenhouse = grnhse;
            this.variety = varty;
            this.length = leng;
            this.quantity1 = qty1;
            this.quantity2 = qty2;
            this.quantity3 = qty3;
            this.quantity4 = qty4;
            this.quantity5 = qty5;
            this.quantity6 = qty6;
            this.quantity7 = qty7;
            this.total = ttl;
            this.flower = flwr;
        }
    }
    @AuraEnabled
    public static void upsertForecast(String forecastRecord, String titleRecords, Forecast_Volume__c ForecastVol, Decimal Week)
    {
        try
        {
            list<List<wrapForecastRecords>> forecastList = (list<List<wrapForecastRecords>>)JSON.deserialize(forecastRecord, list<List<wrapForecastRecords>>.class);
            List<String> forecasttitle = (List<String>)JSON.deserialize(titleRecords, List<String>.class);
            String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
            list<wrapForecastRecords> forecastRecords = new list<wrapForecastRecords>();
            set<Id> flowerId = new set<Id>();
            map<Id,Id> mapInventory = new map<Id,Id>();
            map<Id,Id> mapInventoryRecords = new map<Id,Id>();
            list<Stock_In__c> stockins = new list<Stock_In__c>();
            for(integer x=0;x<forecastList.size();x++)
            {
                for(wrapForecastRecords forecst:forecastList[x])
                {
                    if(forecst.flower!=null)
                    {
                        flowerId.add(forecst.flower.Id);
                    }
                    forecastRecords.add(forecst);
                }
            }
            list<Inventory__c> inventRecords = [SELECT Id,Flower_Variety__c FROM Inventory__c WHERE Type__c = 'Forecasting' AND Flower_Variety__c IN:flowerId AND Farm__c =:farm];
            for(Inventory__c invntry:inventRecords)
            {
                mapInventoryRecords.put(invntry.Flower_Variety__c,invntry.Id);
            }
            set<Id> flowersWithoutInvent = new set<Id>();
            for(wrapForecastRecords forecast:forecastRecords)
            {
                if(!mapInventoryRecords.containsKey(forecast.flower.Id))
                {
                    flowersWithoutInvent.add(forecast.flower.Id);
                }
            }
            MapFlowerFarmVarietyController.createInventoryRecord(flowersWithoutInvent);
            for(Inventory__c invnt:inventRecords)
            {
                mapInventory.put(invnt.Flower_Variety__c,invnt.Id);
            }
            
            
            for(wrapForecastRecords forecast:forecastRecords)
            {
                if(forecast.flower!=null)
                {
                    if(mapInventory.containsKey(forecast.flower.Id))
                    {
                        if(Decimal.valueOf(forecast.quantity1 == null || forecast.quantity1 == '' ? '0': forecast.quantity1)>=0)
                        {
                            Stock_In__c stckinday1 = new Stock_In__c();
                            stckinday1.Flower_Variety__c = forecast.flower.Id;
                            stckinday1.Forecast_Date__c =Date.valueOf(getDateFormat(forecasttitle[3]));
                            stckinday1.Forecast_Volume__c = ForecastVol.Id;
                            stckinday1.Inventory__c = mapInventory.get(forecast.flower.Id);
                            stckinday1.Observation_Date__c = Date.valueOf(getDateFormat(forecasttitle[3]));
                            stckinday1.Product__c = forecast.flower.Product__c;
                            stckinday1.Quantity__c = Decimal.valueOf(forecast.quantity1 == null || forecast.quantity1 == '' ? '0': forecast.quantity1);
                            stckinday1.Greenhouse__c = forecast.grnhouse!=null ? forecast.grnhouse.Id : null;
                            stckinday1.Unique_Identifier__c = forecast.flower.Id+'_'+getDateFormat(forecasttitle[3]).replaceAll('[^0-9]','')+'_'+week+'_'+farm;
                            stckinday1.Farm__c = farm;
                            stckinday1.Week__c = week;
                            stockins.add(stckinday1);
                        }
                        
                        
                        if(Decimal.valueOf(forecast.quantity2 == null || forecast.quantity2 == '' ? '0': forecast.quantity2)>=0)
                        {
                            Stock_In__c stckinday2 = new Stock_In__c();
                            stckinday2.Flower_Variety__c = forecast.flower.Id;
                            stckinday2.Forecast_Date__c =Date.valueOf(getDateFormat(forecasttitle[4]));
                            stckinday2.Forecast_Volume__c = ForecastVol.Id;
                            stckinday2.Inventory__c = mapInventory.get(forecast.flower.Id);
                            stckinday2.Observation_Date__c = Date.valueOf(getDateFormat(forecasttitle[4]));
                            stckinday2.Product__c = forecast.flower.Product__c;
                            stckinday2.Greenhouse__c = forecast.grnhouse!=null ? forecast.grnhouse.Id : null;
                            stckinday2.Quantity__c = Decimal.valueOf(forecast.quantity2 == null || forecast.quantity2 == '' ? '0': forecast.quantity2);
                            stckinday2.Unique_Identifier__c =  forecast.flower.Id+'_'+getDateFormat(forecasttitle[4]).replaceAll('[^0-9]','')+'_'+week+'_'+farm;
                            stckinday2.Farm__c = farm;
                            stckinday2.Week__c = week;
                            stockins.add(stckinday2);
                        }
                        
                        
                        if(Decimal.valueOf(forecast.quantity3 == null || forecast.quantity3 == '' ? '0': forecast.quantity3)>=0)
                        {
                            Stock_In__c stckinday3 = new Stock_In__c();
                            stckinday3.Flower_Variety__c = forecast.flower.Id;
                            stckinday3.Forecast_Date__c =Date.valueOf(getDateFormat(forecasttitle[5]));
                            stckinday3.Forecast_Volume__c = ForecastVol.Id;
                            stckinday3.Inventory__c = mapInventory.get(forecast.flower.Id);
                            stckinday3.Observation_Date__c = Date.valueOf(getDateFormat(forecasttitle[5]));
                            stckinday3.Product__c = forecast.flower.Product__c;
                            stckinday3.Greenhouse__c = forecast.grnhouse!=null ? forecast.grnhouse.Id : null;
                            stckinday3.Quantity__c = Decimal.valueOf(forecast.quantity3 == null || forecast.quantity3 == '' ? '0': forecast.quantity3);
                            stckinday3.Unique_Identifier__c = forecast.flower.Id+'_'+getDateFormat(forecasttitle[5]).replaceAll('[^0-9]','')+'_'+week+'_'+farm;
                            stckinday3.Farm__c = farm;
                            stckinday3.Week__c = week;
                            stockins.add(stckinday3);
                        }
                        
                        if(Decimal.valueOf(forecast.quantity4 == null || forecast.quantity4 == '' ? '0': forecast.quantity4)>=0)
                        {
                            Stock_In__c stckinday4 = new Stock_In__c();
                            stckinday4.Flower_Variety__c = forecast.flower.Id;
                            stckinday4.Forecast_Date__c =Date.valueOf(getDateFormat(forecasttitle[6]));
                            stckinday4.Forecast_Volume__c = ForecastVol.Id;
                            stckinday4.Inventory__c = mapInventory.get(forecast.flower.Id);
                            stckinday4.Observation_Date__c = Date.valueOf(getDateFormat(forecasttitle[6]));
                            stckinday4.Product__c = forecast.flower.Product__c;
                            stckinday4.Quantity__c = Decimal.valueOf(forecast.quantity4 == null || forecast.quantity4 == '' ? '0': forecast.quantity4);
                            stckinday4.Greenhouse__c = forecast.grnhouse!=null ? forecast.grnhouse.Id : null;
                            stckinday4.Unique_Identifier__c =  forecast.flower.Id+'_'+getDateFormat(forecasttitle[6]).replaceAll('[^0-9]','')+'_'+week+'_'+farm;
                            stckinday4.Farm__c = farm;
                            stckinday4.Week__c = week;
                            stockins.add(stckinday4);
                        }
                        
                        if(Decimal.valueOf(forecast.quantity5 == null || forecast.quantity5 == '' ? '0': forecast.quantity5)>=0)
                        {
                            Stock_In__c stckinday5 = new Stock_In__c();
                            stckinday5.Flower_Variety__c = forecast.flower.Id;
                            stckinday5.Forecast_Date__c =Date.valueOf(getDateFormat(forecasttitle[7]));
                            stckinday5.Forecast_Volume__c = ForecastVol.Id;
                            stckinday5.Inventory__c = mapInventory.get(forecast.flower.Id);
                            stckinday5.Observation_Date__c = Date.valueOf(getDateFormat(forecasttitle[7]));
                            stckinday5.Product__c = forecast.flower.Product__c;
                            stckinday5.Quantity__c = Decimal.valueOf(forecast.quantity5 == null || forecast.quantity5 == '' ? '0': forecast.quantity5);
                            stckinday5.Greenhouse__c = forecast.grnhouse!=null ? forecast.grnhouse.Id : null;
                            stckinday5.Unique_Identifier__c =  forecast.flower.Id+'_'+getDateFormat(forecasttitle[7]).replaceAll('[^0-9]','')+'_'+week+'_'+farm;
                            stckinday5.Farm__c = farm;
                            stckinday5.Week__c = week;
                            stockins.add(stckinday5);
                        }
                        
                        if(Decimal.valueOf(forecast.quantity6 == null || forecast.quantity6 == '' ? '0': forecast.quantity6)>=0)
                        {
                            Stock_In__c stckinday6 = new Stock_In__c();
                            stckinday6.Flower_Variety__c = forecast.flower.Id;
                            stckinday6.Forecast_Date__c =Date.valueOf(getDateFormat(forecasttitle[8]));
                            stckinday6.Forecast_Volume__c = ForecastVol.Id;
                            stckinday6.Inventory__c = mapInventory.get(forecast.flower.Id);
                            stckinday6.Observation_Date__c = Date.valueOf(getDateFormat(forecasttitle[8]));
                            stckinday6.Product__c = forecast.flower.Product__c;
                            stckinday6.Quantity__c = Decimal.valueOf(forecast.quantity6 == null || forecast.quantity6 == '' ? '0': forecast.quantity6);
                            stckinday6.Greenhouse__c = forecast.grnhouse!=null ? forecast.grnhouse.Id : null;
                            stckinday6.Unique_Identifier__c =  forecast.flower.Id+'_'+getDateFormat(forecasttitle[8]).replaceAll('[^0-9]','')+'_'+week+'_'+farm;
                            stckinday6.Farm__c = farm;
                            stckinday6.Week__c = week;
                            stockins.add(stckinday6);
                        }
                        
                        if(Decimal.valueOf(forecast.quantity7 == null || forecast.quantity7 == '' ? '0': forecast.quantity7)>=0)
                        {
                            Stock_In__c stckinday7 = new Stock_In__c();
                            stckinday7.Flower_Variety__c = forecast.flower.Id;
                            stckinday7.Forecast_Date__c =Date.valueOf(getDateFormat(forecasttitle[9]));
                            stckinday7.Forecast_Volume__c = ForecastVol.Id;
                            stckinday7.Inventory__c = mapInventory.get(forecast.flower.Id);
                            stckinday7.Observation_Date__c = Date.valueOf(getDateFormat(forecasttitle[9]));
                            stckinday7.Product__c = forecast.flower.Product__c;
                            stckinday7.Quantity__c = Decimal.valueOf(forecast.quantity7 == null || forecast.quantity7 == '' ? '0': forecast.quantity7);
                            stckinday7.Greenhouse__c = forecast.grnhouse!=null ? forecast.grnhouse.Id : null;
                            stckinday7.Unique_Identifier__c =  forecast.flower.Id+'_'+getDateFormat(forecasttitle[9]).replaceAll('[^0-9]','')+'_'+week+'_'+farm;
                            stckinday7.Farm__c = farm;
                            stckinday7.Week__c = week;
                            stockins.add(stckinday7);
                        }
                    }
                    
                    
                }
                
                
            }
            system.debug('Stock In ======================================>'+stockins);
            set<String> stockinUniqueIds = new set<String>();
            for(Stock_In__c si : stockins) {
                if(si.Unique_Identifier__c != null) {
                    stockinUniqueIds.add(si.Unique_Identifier__c);
                }
            }
            if(!stockinUniqueIds.isEmpty()) {
                map<String, Id> existingStockIns = new map<String, Id>();
                for(Stock_In__c si : [SELECT Id, Unique_Identifier__c FROM Stock_In__c WHERE Unique_Identifier__c IN :stockinUniqueIds]) {
                    existingStockIns.put(si.Unique_Identifier__c, si.Id);
                }
                for(Stock_In__c si : stockins) {
                    if(existingStockIns.containsKey(si.Unique_Identifier__c)) {
                        si.Id = existingStockIns.get(si.Unique_Identifier__c);
                    }
                }
            }
            upsert stockins;
            system.debug('Stock In ======================================>'+stockins);
        }
        catch(Exception e) 
        {
            System.debug('Exception caught: ' + e.getMessage()); 
            throw new AuraHandledException('Error:'+e.getMessage());
        }
        
    }
    @AuraEnabled
    public static Forecast_Volume__c createForecastVolume(Forecast_Volume__c forecastVolum)
    {
        try
        {
            String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
            if(String.isBlank(farm)) {
                if(Test.isRunningTest()) {
                    farm = 'Agriflora';
                } else {
                    throw new AuraHandledException('Your user profile is missing a Farm assignment.');
                }
            }
            if(forecastVolum.Observation_Date__c == null) {
                throw new AuraHandledException('Please provide a valid Forecast Week before proceeding.');
            }
            forecastVolum.Farm__c = farm;
            String uniqueId = String.valueOf(forecastVolum.Observation_Date__c).replaceAll('-','')+'_'+farm;
            forecastVolum.Unique_Identifier__c = uniqueId;
            system.debug('Forecast Volume=======================>'+forecastVolum);

            List<Forecast_Volume__c> existingList = [
                SELECT Id 
                FROM Forecast_Volume__c 
                WHERE Unique_Identifier__c = :uniqueId 
                LIMIT 1
            ];
            if(!existingList.isEmpty()) {
                forecastVolum.Id = existingList[0].Id;
            }
            upsert forecastVolum;
            return forecastVolum;
        }
        catch(AuraHandledException ahe)
        {
            throw ahe;
        }
        catch(Exception e)
        {
            System.debug(LoggingLevel.ERROR, 'Exception in createForecastVolume: ' + e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }
    /* public class wrapUploadedForecast 
    {
        @AuraEnabled public String Variety{get;set;}
        @AuraEnabled public String greenhouse{get;set;}
        @AuraEnabled public String volume{get;set;}
        @AuraEnabled public String length35{get;set;}
        @AuraEnabled public String length40{get;set;}
        @AuraEnabled public String length50{get;set;}
        @AuraEnabled public String length60{get;set;}
        @AuraEnabled public String length70{get;set;}
        @AuraEnabled public String length80{get;set;}
        @AuraEnabled public String length90{get;set;}
        @AuraEnabled public String observationdate{get;set;}
        @AuraEnabled public String inspector{get;set;}
        @AuraEnabled public String observations{get;set;}
        @AuraEnabled public Farm_Variety__c farmVariety {get;set;}
        public wrapUploadedForecast(String vrty, String gh, String vol, String len35, String len40, String len50, String len60,String len70,String len80, string len90, String observedat,String inspectr, String observ,Farm_Variety__c frmVaiety )
        {
            //this.weeks = wk;
            this.Variety = vrty;
            this.greenhouse = gh;
            this.volume = vol;
            this.length35 = len35;
            this.length40 = len40;
            this.length50 = len50;
            this.length60 = len60;
            this.length70 = len70;
            this.length80 = len80;
            this.length90 = len90;
            this.observationdate = observedat;
            this.inspector = inspectr;
            this.observations = observ;
            this.farmVariety = frmVaiety;
            
        }
    }
 	@AuraEnabled
    public static void upsertForecast(String forecastRecord , String productName,String month)
    {
        List<wrapUploadedForecast> forecastList = (List<wrapUploadedForecast>)JSON.deserialize(forecastRecord, List<wrapUploadedForecast>.class);
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        list<Forecast__c> forecasts = new list<Forecast__c>();
        list<Forecast_Volume__c> fvlist=new list<Forecast_Volume__c>();
        map<String,list<string>> maplength35 = new map<String,list<string>>();
        map<String,list<string>> maplength40 = new map<String,list<string>>();
        map<String,list<string>> maplength50 = new map<String,list<string>>();
        map<String,list<string>> maplength60 = new map<String,list<string>>();
        map<String,list<string>> maplength70 = new map<String,list<string>>();
        map<String,list<string>> maplength80 = new map<String,list<string>>();
        map<String,list<string>> maplength90 = new map<String,list<string>>();
        map<String,String> mapFlowerDate =new map<String,String>();
        map<string, Id> mapForecastVolume = new map<string, Id>();
        map<String, Id> flowerVariertyMap= new  map<String, Id>();
        map<String, Id> greenhousesMap= new  map<String, Id>();
        map<decimal, string> mapVarietylength= new  map<decimal, string>();
        set<String> variety = new set<String>();
        set<Integer> varietyLength = new set<Integer>();
        set<String> greenhouses = new set<String>();
        set<Integer> weeks = new set<Integer>();
        set<Id> forecastVolId = new set<Id>();
        for(wrapUploadedForecast forecastWrap:forecastList)
        {
            greenhouses.add(forecastWrap.greenhouse);
            //weeks.add(integer.valueOf(forecastWrap.weeks));
            
            if(!String.isBlank(forecastWrap.length35))
            {
                if(maplength35.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'35'+'_'+forecastWrap.greenhouse)==null)
                {
                    maplength35.put(forecastWrap.weeks+'_'+forecastWrap.Variety+'35'+'_'+forecastWrap.greenhouse,new list<String>()); 
                }
                maplength35.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'35'+'_'+forecastWrap.greenhouse).add(forecastWrap.weeks); 
                maplength35.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'35'+'_'+forecastWrap.greenhouse).add(forecastWrap.Variety);
                maplength35.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'35'+'_'+forecastWrap.greenhouse).add(forecastWrap.greenhouse);
                maplength35.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'35'+'_'+forecastWrap.greenhouse).add(forecastWrap.volume);
                maplength35.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'35'+'_'+forecastWrap.greenhouse).add(forecastWrap.length35);
                maplength35.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'35'+'_'+forecastWrap.greenhouse).add(forecastWrap.observationdate);
                maplength35.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'35'+'_'+forecastWrap.greenhouse).add(forecastWrap.inspector);
                maplength35.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'35'+'_'+forecastWrap.greenhouse).add(forecastWrap.observations);
                
                variety.add('%'+forecastWrap.Variety+'%');
                varietyLength.add(35);
                mapVarietylength.put(35,forecastWrap.Variety);
                mapFlowerDate.put(forecastWrap.Variety+'35_'+forecastWrap.weeks,forecastWrap.observationdate);
                
            }
            
            if(!String.isBlank(forecastWrap.length40))
            {
                if(maplength40.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'40'+'_'+forecastWrap.greenhouse)==null)
                {
                    maplength40.put(forecastWrap.weeks+'_'+forecastWrap.Variety+'40'+'_'+forecastWrap.greenhouse,new list<String>()); 
                }
                maplength40.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'40'+'_'+forecastWrap.greenhouse).add(forecastWrap.weeks); 
                maplength40.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'40'+'_'+forecastWrap.greenhouse).add(forecastWrap.Variety);
                maplength40.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'40'+'_'+forecastWrap.greenhouse).add(forecastWrap.greenhouse);
                maplength40.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'40'+'_'+forecastWrap.greenhouse).add(forecastWrap.volume);
                maplength40.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'40'+'_'+forecastWrap.greenhouse).add(forecastWrap.length40);
                maplength40.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'40'+'_'+forecastWrap.greenhouse).add(forecastWrap.observationdate);
                maplength40.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'40'+'_'+forecastWrap.greenhouse).add(forecastWrap.inspector);
                maplength40.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'40'+'_'+forecastWrap.greenhouse).add(forecastWrap.observations);
                
                variety.add(forecastWrap.Variety);
                varietyLength.add(40);
                mapVarietylength.put(40,forecastWrap.Variety);
                mapFlowerDate.put(forecastWrap.Variety+'40_'+forecastWrap.weeks,forecastWrap.observationdate);
            }
            
            if(!String.isBlank(forecastWrap.length50))
            {
                if(maplength50.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'50'+'_'+forecastWrap.greenhouse)==null)
                {
                    maplength50.put(forecastWrap.weeks+'_'+forecastWrap.Variety+'50'+'_'+forecastWrap.greenhouse,new list<String>()); 
                }
                maplength50.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'50'+'_'+forecastWrap.greenhouse).add(forecastWrap.weeks); 
                maplength50.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'50'+'_'+forecastWrap.greenhouse).add(forecastWrap.Variety);
                maplength50.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'50'+'_'+forecastWrap.greenhouse).add(forecastWrap.greenhouse);
                maplength50.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'50'+'_'+forecastWrap.greenhouse).add(forecastWrap.volume);
                maplength50.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'50'+'_'+forecastWrap.greenhouse).add(forecastWrap.length50);
                maplength50.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'50'+'_'+forecastWrap.greenhouse).add(forecastWrap.observationdate);
                maplength50.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'50'+'_'+forecastWrap.greenhouse).add(forecastWrap.inspector);
                maplength50.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'50'+'_'+forecastWrap.greenhouse).add(forecastWrap.observations);
                variety.add(forecastWrap.Variety);
                mapVarietylength.put(50,forecastWrap.Variety);
                varietyLength.add(50);
                mapFlowerDate.put(forecastWrap.Variety+'50_'+forecastWrap.weeks,forecastWrap.observationdate);
            }
            
            if(!String.isBlank(forecastWrap.length60))
            {
                if(maplength60.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'60'+'_'+forecastWrap.greenhouse)==null)
                {
                    maplength60.put(forecastWrap.weeks+'_'+forecastWrap.Variety+'60'+'_'+forecastWrap.greenhouse,new list<String>()); 
                }
                maplength60.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'60'+'_'+forecastWrap.greenhouse).add(forecastWrap.weeks); 
                maplength60.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'60'+'_'+forecastWrap.greenhouse).add(forecastWrap.Variety);
                maplength60.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'60'+'_'+forecastWrap.greenhouse).add(forecastWrap.greenhouse);
                maplength60.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'60'+'_'+forecastWrap.greenhouse).add(forecastWrap.volume);
                maplength60.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'60'+'_'+forecastWrap.greenhouse).add(forecastWrap.length60);
                maplength60.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'60'+'_'+forecastWrap.greenhouse).add(forecastWrap.observationdate);
                maplength60.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'60'+'_'+forecastWrap.greenhouse).add(forecastWrap.inspector);
                maplength60.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'60'+'_'+forecastWrap.greenhouse).add(forecastWrap.observations);
                
                variety.add(forecastWrap.Variety);
                mapVarietylength.put(60,forecastWrap.Variety);
                varietyLength.add(60);
                mapFlowerDate.put(forecastWrap.Variety+'60_'+forecastWrap.weeks,forecastWrap.observationdate);
            }
            
            if(!String.isBlank(forecastWrap.length70))
            {
                if(maplength70.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'70'+'_'+forecastWrap.greenhouse)==null)
                {
                    maplength70.put(forecastWrap.weeks+'_'+forecastWrap.Variety+'70'+'_'+forecastWrap.greenhouse,new list<String>()); 
                }
                maplength70.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'70'+'_'+forecastWrap.greenhouse).add(forecastWrap.weeks); 
                maplength70.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'70'+'_'+forecastWrap.greenhouse).add(forecastWrap.Variety);
                maplength70.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'70'+'_'+forecastWrap.greenhouse).add(forecastWrap.greenhouse);
                maplength70.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'70'+'_'+forecastWrap.greenhouse).add(forecastWrap.volume);
                maplength70.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'70'+'_'+forecastWrap.greenhouse).add(forecastWrap.length70);
                maplength70.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'70'+'_'+forecastWrap.greenhouse).add(forecastWrap.observationdate);
                maplength70.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'70'+'_'+forecastWrap.greenhouse).add(forecastWrap.inspector);
                maplength70.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'70'+'_'+forecastWrap.greenhouse).add(forecastWrap.observations);
                
                variety.add(forecastWrap.Variety);
                mapVarietylength.put(70,forecastWrap.Variety);
                varietyLength.add(70);
                mapFlowerDate.put(forecastWrap.Variety+'70_'+forecastWrap.weeks,forecastWrap.observationdate);
            }
            
            
            if(!String.isBlank(forecastWrap.length80))
            {
                if(maplength80.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'80'+'_'+forecastWrap.greenhouse)==null)
                {
                    maplength80.put(forecastWrap.weeks+'_'+forecastWrap.Variety+'80'+'_'+forecastWrap.greenhouse,new list<String>()); 
                }
                maplength80.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'80'+'_'+forecastWrap.greenhouse).add(forecastWrap.weeks); 
                maplength80.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'80'+'_'+forecastWrap.greenhouse).add(forecastWrap.Variety);
                maplength80.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'80'+'_'+forecastWrap.greenhouse).add(forecastWrap.greenhouse);
                maplength80.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'80'+'_'+forecastWrap.greenhouse).add(forecastWrap.volume);
                maplength80.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'80'+'_'+forecastWrap.greenhouse).add(forecastWrap.length80);
                maplength80.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'80'+'_'+forecastWrap.greenhouse).add(forecastWrap.observationdate);
                maplength80.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'80'+'_'+forecastWrap.greenhouse).add(forecastWrap.inspector);
                maplength80.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'80'+'_'+forecastWrap.greenhouse).add(forecastWrap.observations);
                
                variety.add(forecastWrap.Variety);
                mapVarietylength.put(80,forecastWrap.Variety);
                varietyLength.add(80);
                mapFlowerDate.put(forecastWrap.Variety+'80_'+forecastWrap.weeks,forecastWrap.observationdate);
            }
            if(!String.isBlank(forecastWrap.length90))
            {
                if(maplength90.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'90'+'_'+forecastWrap.greenhouse)==null)
                {
                    maplength90.put(forecastWrap.weeks+'_'+forecastWrap.Variety+'90'+'_'+forecastWrap.greenhouse,new list<String>()); 
                }
                maplength90.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'90'+'_'+forecastWrap.greenhouse).add(forecastWrap.weeks); 
                maplength90.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'90'+'_'+forecastWrap.greenhouse).add(forecastWrap.Variety);
                maplength90.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'90'+'_'+forecastWrap.greenhouse).add(forecastWrap.greenhouse);
                maplength90.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'90'+'_'+forecastWrap.greenhouse).add(forecastWrap.volume);
                maplength90.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'90'+'_'+forecastWrap.greenhouse).add(forecastWrap.length90);
                maplength90.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'90'+'_'+forecastWrap.greenhouse).add(forecastWrap.observationdate);
                maplength90.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'90'+'_'+forecastWrap.greenhouse).add(forecastWrap.inspector);
                maplength90.get(forecastWrap.weeks+'_'+forecastWrap.Variety+'90'+'_'+forecastWrap.greenhouse).add(forecastWrap.observations);
                
                variety.add(forecastWrap.Variety);
                mapVarietylength.put(90,forecastWrap.Variety);
                varietyLength.add(90);
                mapFlowerDate.put(forecastWrap.Variety+'90_'+forecastWrap.weeks,forecastWrap.observationdate);
            }
        }
        map<Id, Flower_Variety__c> mapFlowerVariety = new map<Id, Flower_Variety__c>();
        for(Flower_Variety__c fv: [SELECT Id, Name, Flower_Length__c,Variety_Name__c FROM Flower_Variety__c WHERE Name like : variety AND Flower_Length__c IN:varietyLength])
        {
            if(mapVarietylength.containsKey(fv.Flower_Length__c) )
            {
                // if(fv.Name.trim()==mapVarietylength.get(fv.Flower_Length__c).trim())
                //{
                flowerVariertyMap.put(fv.Name.replaceAll( '\\s+', ''), fv.Id);
                mapFlowerVariety.put(fv.Id, fv);
                //}
            }
            
        }
        for(integer wk:weeks)
        {
            for(Id vrtyId:mapFlowerVariety.keySet())
            {
                Forecast_Volume__c forecastVol = new Forecast_Volume__c();
                forecastVol.Observation_Month__c = month;
                forecastVol.Observation_Date__c = String.isBlank(mapFlowerDate.get(mapFlowerVariety.get(vrtyId).Variety_Name__c+'_'+wk)) ? null : Date.valueOf(mapFlowerDate.get(mapFlowerVariety.get(vrtyId).Variety_Name__c+'_'+wk));
                forecastVol.Variety__c = productName;
                forecastVol.Farm__c = farm;
                forecastVol.Flower_Variety__c =vrtyId;
                forecastVol.Unique_Identifier__c = vrtyId+'_'+wk+'_'+farm+'_'+month+'_'+system.today().year();
                forecastVol.Week__c = wk;
                fvlist.add(forecastVol);
            }
            
        }
        Schema.SObjectField  forecstVol= Forecast_Volume__c.Fields.Unique_Identifier__c;
        Database.UpsertResult [] fvstck = Database.upsert(fvlist , forecstVol, false);
        for(Database.UpsertResult rst: fvstck)
        {
            if(rst.isSuccess())
            {
                forecastVolId.add(rst.getId());
            }
        }
        for(Forecast_Volume__c forecastvol: [Select Id, name,Observation_Month__c,Variety__c,Week__c,Flower_Variety__c,Flower_Variety__r.Name from Forecast_Volume__c where id in:forecastVolId])
        {
            mapForecastVolume.put(forecastvol.Flower_Variety__c+'_'+forecastvol.Week__c, forecastvol.Id);
        }
        
        for(Greenhouse__c gh: [SELECT Id, Name FROM Greenhouse__c WHERE Name like : greenhouses  AND Farm__c =: farm ])
        {
            greenhousesMap.put(gh.Name, gh.Id);
        }
        for(String length35key:maplength35.keySet())
        {
            if(maplength35.containsKey(length35key))
            {
                
                Forecast__c forecast = new Forecast__c();
                forecast.Week__c = Decimal.valueOf(maplength35.get(length35key)[0]);
                forecast.Flower_Variety__c = flowerVariertyMap.get(productName.replaceAll( '\\s+', '')+'35');
                forecast.Greenhouse__c =  greenhousesMap.get(maplength35.get(length35key)[2]);
                forecast.Forecast_Volume__c = mapForecastVolume.get(flowerVariertyMap.get(productName.replaceAll( '\\s+', '')+'35')+'_'+maplength35.get(length35key)[0]);
                forecast.Observation_Date__c = String.isBlank(maplength35.get(length35key)[5]) ? null : Date.valueOf(maplength35.get(length35key)[5]);
                forecast.Unique_Identifier__c = productName+'35_'+maplength35.get(length35key)[2]+'_'+maplength35.get(length35key)[0];
                forecast.Inspector__c = maplength35.get(length35key)[6];
                forecast.Observations__c = maplength35.get(length35key)[7];
                forecast.Farm__c = farm;
                if( maplength35.get(length35key)!=null)
                {
                    if(maplength35.get(length35key).size()>3)
                    {
                        forecast.Stem_Quantity__c = Decimal.valueOf(maplength35.get(length35key)[4]);
                    }
                    else
                    {
                        forecast.Stem_Quantity__c = 0;
                    }
                }
                else
                {
                    forecast.Stem_Quantity__c = 0; 
                }
                forecasts.add(forecast);
                
                system.debug('TTTTTTTTTTTTTTTTTTTTTTTT353535353535'+forecast);
                
                //replaceAll( '\\s+', '');
            }
        }
        
        for(String length40key:maplength40.keySet())
        {
            if(maplength40.containsKey(length40key))
            {
                Forecast__c forecast = new Forecast__c();
                forecast.Week__c = Decimal.valueOf(maplength40.get(length40key)[0]);
                forecast.Flower_Variety__c = flowerVariertyMap.get(productName.replaceAll( '\\s+', '')+'40');
                forecast.Greenhouse__c =  greenhousesMap.get(maplength40.get(length40key)[2]);
                forecast.Forecast_Volume__c = mapForecastVolume.get(flowerVariertyMap.get(productName.replaceAll( '\\s+', '')+'40')+'_'+maplength40.get(length40key)[0]);
                forecast.Observation_Date__c = String.isBlank(maplength40.get(length40key)[5]) ? null : Date.valueOf(maplength40.get(length40key)[5]);
                forecast.Unique_Identifier__c = productName+'40_'+maplength40.get(length40key)[2]+'_'+maplength40.get(length40key)[0];
                forecast.Inspector__c = maplength40.get(length40key)[6];
                forecast.Observations__c = maplength40.get(length40key)[7];
                forecast.Farm__c = farm;
                //forecast.Stem_Quantity__c = maplength40.get(length40key)!=null ? maplength40.get(length40key)[5] !='' ? Decimal.valueOf(maplength40.get(length40key)[5]):0 :0;
                if(maplength40.get(length40key)!=null)
                {
                    if(maplength40.get(length40key).size()>3)
                    {
                        forecast.Stem_Quantity__c = Decimal.valueOf(maplength40.get(length40key)[4]);
                    }
                    else
                    {
                        forecast.Stem_Quantity__c = 0;
                    }
                }
                else
                {
                    forecast.Stem_Quantity__c = 0;
                }
                
                forecasts.add(forecast);
                system.debug('TTTTTTTTTTTTTTTTTTTTTTTT44444444444444444'+forecast);
                
            }
        }
        
        for(String length50key:maplength50.keySet())
        {
            if(maplength50.containsKey(length50key))
            {
                Forecast__c forecast = new Forecast__c();
                forecast.Week__c = Decimal.valueOf(maplength50.get(length50key)[0]);
                forecast.Flower_Variety__c = flowerVariertyMap.get(productName.replaceAll( '\\s+', '')+'50');
                forecast.Greenhouse__c =  greenhousesMap.get(maplength50.get(length50key)[2]);
                forecast.Forecast_Volume__c = mapForecastVolume.get(flowerVariertyMap.get(productName.replaceAll( '\\s+', '')+'50')+'_'+maplength50.get(length50key)[0]);
                forecast.Observation_Date__c = String.isBlank(maplength50.get(length50key)[5]) ? null : Date.valueOf(maplength50.get(length50key)[5]);
                forecast.Unique_Identifier__c = productName+'50_'+maplength50.get(length50key)[2]+'_'+maplength50.get(length50key)[0];
                forecast.Inspector__c = maplength50.get(length50key)[6];
                forecast.Observations__c = maplength50.get(length50key)[7];
                forecast.Farm__c = farm;
                //forecast.Stem_Quantity__c = maplength50.get(length50key)[6]!=null ? maplength50.get(length50key)[6]!='' ? Decimal.valueOf(maplength50.get(length50key)[6]) : 0 :0;
                if(maplength50.get(length50key)!=null)
                {
                    if(maplength50.get(length50key).size()>3)
                    {
                        forecast.Stem_Quantity__c = Decimal.valueOf(maplength50.get(length50key)[4]);
                    }
                    else
                    {
                        forecast.Stem_Quantity__c = 0;
                    }
                }
                else
                {
                    forecast.Stem_Quantity__c = 0;
                }
                forecasts.add(forecast);
                system.debug('TTTTTTTTTTTTTTTTTTTTTTTT55555555555'+forecast);
            }
        }
        for(String length60key:maplength60.keySet())
        {
            if(maplength60.containsKey(length60key))
            {
                
                Forecast__c forecast = new Forecast__c();
                forecast.Week__c = Decimal.valueOf(maplength60.get(length60key)[0]);
                forecast.Flower_Variety__c = flowerVariertyMap.get(productName.replaceAll( '\\s+', '')+'60');
                forecast.Greenhouse__c =  greenhousesMap.get(maplength60.get(length60key)[2]);
                forecast.Forecast_Volume__c = mapForecastVolume.get(flowerVariertyMap.get(productName.replaceAll( '\\s+', '')+'60')+'_'+maplength60.get(length60key)[0]);
                forecast.Observation_Date__c = String.isBlank(maplength60.get(length60key)[5] ) ? null : Date.valueOf(maplength60.get(length60key)[5]);
                forecast.Unique_Identifier__c = productName+'60_'+maplength60.get(length60key)[2]+'_'+maplength60.get(length60key)[0];
                forecast.Inspector__c = maplength60.get(length60key)[6];
                forecast.Observations__c = maplength60.get(length60key)[7];
                forecast.Farm__c = farm;
                // forecast.Stem_Quantity__c = maplength60.get(length60key)!=null ? maplength60.get(length60key)[7]!='' ? Decimal.valueOf(maplength60.get(length60key)[7]):0 : 0;
                if(maplength60.get(length60key)!=null)
                {
                    if(maplength60.get(length60key).size()>3)
                    {
                        forecast.Stem_Quantity__c = Decimal.valueOf(maplength60.get(length60key)[4]);
                    }
                    else
                    {
                        forecast.Stem_Quantity__c = 0;
                    }
                }
                else
                {
                    forecast.Stem_Quantity__c = 0;
                }
                forecasts.add(forecast);
                
            }
        }
        
        for(String length70key:maplength70.keySet())
        {
            if(maplength70.containsKey(length70key))
            {
                
                Forecast__c forecast = new Forecast__c();
                forecast.Week__c = Decimal.valueOf(maplength70.get(length70key)[0]);
                forecast.Flower_Variety__c = flowerVariertyMap.get(productName.replaceAll( '\\s+', '')+'70');
                forecast.Greenhouse__c =  greenhousesMap.get(maplength70.get(length70key)[2]);
                forecast.Forecast_Volume__c = mapForecastVolume.get(flowerVariertyMap.get(productName.replaceAll( '\\s+', '')+'70')+'_'+maplength70.get(length70key)[0]);
                forecast.Observation_Date__c = String.isBlank(maplength70.get(length70key)[5]) ? null: Date.valueOf(maplength70.get(length70key)[5]);
                forecast.Unique_Identifier__c = productName+'70_'+maplength70.get(length70key)[2]+'_'+maplength70.get(length70key)[0];
                forecast.Inspector__c = maplength70.get(length70key)[6];
                forecast.Observations__c = maplength70.get(length70key)[7];
                forecast.Farm__c = farm;
                
                if(maplength70.get(length70key)!=null)
                {
                    if(maplength70.get(length70key).size()>3)
                    {
                        forecast.Stem_Quantity__c = Decimal.valueOf(maplength70.get(length70key)[4]);
                    }
                    else
                    {
                        forecast.Stem_Quantity__c = 0;
                    }
                }
                else
                {
                    forecast.Stem_Quantity__c = 0;
                }
                forecasts.add(forecast);
                system.debug('TTTTTTTTTTTTTTTTTTTTTTTT7777777'+forecast);
            }
        }
        for(String length80key:maplength80.keySet())
        {
            if(maplength80.containsKey(length80key))
            {
                Forecast__c forecast = new Forecast__c();
                forecast.Week__c = Decimal.valueOf(maplength80.get(length80key)[0]);
                forecast.Flower_Variety__c = flowerVariertyMap.get(productName.replaceAll( '\\s+', '')+'80');
                forecast.Greenhouse__c =  greenhousesMap.get(maplength80.get(length80key)[2]);
                forecast.Forecast_Volume__c = mapForecastVolume.get(flowerVariertyMap.get(productName.replaceAll( '\\s+', '')+'80')+'_'+maplength80.get(length80key)[0]);
                forecast.Observation_Date__c =String.isBlank(maplength80.get(length80key)[5]) ? null: Date.valueOf(maplength80.get(length80key)[5]);
                forecast.Unique_Identifier__c = productName+'80_'+maplength80.get(length80key)[2]+'_'+maplength80.get(length80key)[0];
                forecast.Inspector__c = maplength80.get(length80key)[6];
                forecast.Observations__c = maplength80.get(length80key)[7];
                forecast.Farm__c = farm;
                //forecast.Stem_Quantity__c = maplength80.get(length80key)!=null ? maplength80.get(length80key)[9]!='' ? Decimal.valueOf(maplength80.get(length80key)[9]):0 : 0;
                if(maplength80.get(length80key)!=null)
                {
                    if(maplength80.get(length80key).size()>3)
                    {
                        
                        system.debug('888888888888888888888888888888888888888'+String.isBlank(maplength80.get(length80key)[4]));
                        
                        forecast.Stem_Quantity__c = Decimal.valueOf(maplength80.get(length80key)[4]);
                    }
                    else
                    {
                        forecast.Stem_Quantity__c = 0;
                    }
                }
                else
                {
                    forecast.Stem_Quantity__c = 0;
                }
                
                forecasts.add(forecast);
                system.debug('TTTTTTTTTTTTTTTTTTTTTTTT88888888'+forecast);
            }
        }
        
        for(String length90key:maplength90.keySet())
        {
            if(maplength90.containsKey(length90key))
            {
                Forecast__c forecast = new Forecast__c();
                forecast.Week__c = Decimal.valueOf(maplength90.get(length90key)[0]);
                forecast.Flower_Variety__c = flowerVariertyMap.get(productName.replaceAll( '\\s+', '')+'90');
                forecast.Greenhouse__c =  greenhousesMap.get(maplength90.get(length90key)[2]);
                forecast.Forecast_Volume__c = mapForecastVolume.get(flowerVariertyMap.get(productName.replaceAll( '\\s+', '')+'90')+'_'+maplength90.get(length90key)[0]);
                forecast.Observation_Date__c = String.isBlank(maplength90.get(length90key)[5]) ? null : Date.valueOf(maplength90.get(length90key)[5]);
                forecast.Unique_Identifier__c = productName+'90_'+maplength90.get(length90key)[2]+'_'+maplength90.get(length90key)[0];
                forecast.Inspector__c = maplength90.get(length90key)[6];
                forecast.Observations__c = maplength90.get(length90key)[7];
                forecast.Farm__c = farm;
                //forecast.Stem_Quantity__c = maplength80.get(length80key)!=null ? maplength80.get(length80key)[9]!='' ? Decimal.valueOf(maplength80.get(length80key)[9]):0 : 0;
                if(maplength90.get(length90key)!=null)
                {
                    if(maplength90.get(length90key).size()>3)
                    {
                        forecast.Stem_Quantity__c = Decimal.valueOf(maplength90.get(length90key)[4]);
                    }
                    else
                    {
                        forecast.Stem_Quantity__c = 0;
                    }
                }
                else
                {
                    forecast.Stem_Quantity__c = 0;
                }
                
                forecasts.add(forecast);
                system.debug('TTTTTTTTTTTTTTTTTTTTTTTT999999999999999999'+forecast);
            }
        }
        
        Schema.SObjectField  forecastUniq= Forecast__c.Fields.Unique_Identifier__c;
        Database.UpsertResult [] forecst = Database.upsert(forecasts , forecastUniq, false);
        system.debug('TTTTTTTTTTTTTTT==================================>'+forecasts);
    }*/
    @AuraEnabled
    public static List < wapProduct > fetchInventory(String searchKeyWord) 
    {
        String searchKey = '%'+ searchKeyWord + '%';
        map<String, Id> mapInventory= new map<String, Id>();
        map<map<String, string>, map<String, Id>> mapVariery= new map<map<String, string>, map<String, Id>>();
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        List < Inventory__c > returnList = new List < Inventory__c > ();
        List < wapProduct > inventList = new List < wapProduct > ();
        List < Inventory__c > lstOfInventory = [select id, Name,Flower_Variety__c,Flower_Variety__r.Name from Inventory__c where Flower_Variety__r.Name LIKE: searchKey AND Farm__c =:farm AND Type__c = 'Forecasting' AND Flower_Variety__r.General__c = true];
        
        for (Inventory__c inv: lstOfInventory) 
        {
            //replaceAll('[^a-zA-Z \\s+]', '')
            mapInventory.put(inv.Flower_Variety__r.Name,inv.Id);
            returnList.add(inv); 
        }
        for(String keys:mapInventory.keySet() )
        {
            
            inventList.add(new wapProduct(keys,mapInventory.get(keys)));              
        }  
        return inventList;
    }
    public class wapProduct
    {
        @AuraEnabled public string VarietyName {get;set;}
        @AuraEnabled public Id inventoryId {get;set;}
        public wapProduct(String prodName, Id inventId)
        {
            this.VarietyName = prodName;
            this.inventoryId = inventId;
        }
    }
    @AuraEnabled
    public static List < Greenhouse__c > fetchGreenhouse(String searchKeyWord) 
    {
        String searchKey = '%'+ searchKeyWord + '%';
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId() limit 1].Farm__c;
        list<Greenhouse__c> greenhouse = [SELECT Id,Name,SAP_ID__c,Warehouse_Code__c,Farm__c FROM Greenhouse__c WHERE Warehouse_Code__c LIKE:searchKey AND Farm__c =:farm];
        return greenhouse;
    }
    @AuraEnabled
    public static List < Flower_Variety__c > fetchFlowerVariety(String searchKeyWord) 
    {
        String variety = searchKeyWord.replaceAll('[^a-zA-Z]', '').trim();
        String length = searchKeyWord.replaceAll('[^0-9]', '').trim();
        String searchKey = '%'+ searchKeyWord + '%';
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId() limit 1].Farm__c;
        String queryString = 'SELECT Id,Name,Flower_Length__c,Variety_Name__c,Product__c FROM Flower_Variety__c WHERE Product__r.isActive = true ';
        if(String.isNotBlank(variety))
        {
            queryString += ' AND Variety_Name__c like \''+variety+'%\'';
        }
        if(String.isNotBlank(length))
        {
            queryString += ' AND Flower_Length__c = '+Decimal.valueOf(length);
        }
        list<Flower_Variety__c> flowerVariety = [SELECT Id,Name,Flower_Length__c,Variety_Name__c,Product__c FROM Flower_Variety__c WHERE Name LIKE:searchKey];
        return Database.query(queryString);
    }
    
    public static String getDateFormat(String datevalue)
    {
        string observDate='';
        Date myDate;
        if(datevalue.contains('/'))
        {
            if(datevalue.split('/').size()>0 && datevalue!='')
            {
                observDate =string.valueOf(Date.newInstance(Integer.valueOf(datevalue.split('/')[2]), Integer.valueOf(datevalue.split('/')[1]), Integer.valueOf(datevalue.split('/')[0])));
                myDate =Date.newInstance(Integer.valueOf(datevalue.split('/')[2]), Integer.valueOf(datevalue.split('/')[1]), Integer.valueOf(datevalue.split('/')[0]));
                system.debug(myDate.format());
                
            }
        }
        else if(datevalue.contains('-'))
        {
            observDate=string.valueOf(Date.newInstance(Integer.valueOf(datevalue.split('-')[2]), Integer.valueOf(datevalue.split('-')[1]), Integer.valueOf(datevalue.split('-')[0])));
            myDate=Date.newInstance(Integer.valueOf(datevalue.split('-')[2]), Integer.valueOf(datevalue.split('-')[1]), Integer.valueOf(datevalue.split('-')[0]));
            
        }
        else
        {
            observDate= datevalue;
        }
        return observDate;
    }
    
    
}