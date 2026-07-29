public class MapSAPPricelistWithPricebookController {
    
    public static void getSAPPricelistRecords(list<SAP_Pricelist__c> sapPricelists){
        
        map<String, Id> mapPriceBook = new map<String, Id>();
        map<String, Id> mapStandardPriceBook = new map<String, Id>();
        map<String, Id> mapProduct = new map<String, Id>();
        set<String> productCode = new set<String>();
        set<String> customerCode = new set<String>();
        set<String> currencyCode = new set<String>();
        set<Id> pricebookId = new set<Id>();
        list<Pricebook2> pricebooks = new list<Pricebook2>();
        list<PricebookEntry> pricebookEntries = new list<PricebookEntry>();
         list<PricebookEntry> stdpricebookEntries = new list<PricebookEntry>();
        for(SAP_Pricelist__c sappl:sapPricelists)
        {
            productCode.add(sappl.ProductCode__c);
            customerCode.add(sappl.CustomerCode__c);
            if(sappl.CurrencyIsoCode!=null)
            {
                currencyCode.add(sappl.CurrencyIsoCode);
            }
            else
            {
                currencyCode.add('EUR');
            }
            
            
        }
        for(String custCode:customerCode )
        {
            Pricebook2 pricebk = new Pricebook2();
            pricebk.IsActive = true;
            pricebk.Name = custCode;
            pricebk.Unique_Identifier__c = custCode;
            pricebooks.add(pricebk);
        }
        Schema.SObjectField f = Pricebook2.Fields.Unique_Identifier__c;
        list<Database.UpsertResult> savePricebook = Database.upsert(pricebooks,f, false);
        system.debug('Pricebook2=====================================>'+savePricebook);
        for(Database.UpsertResult upsrtPb:savePricebook)
        {
            if(upsrtPb.isSuccess())
            {
                pricebookId.add(upsrtPb.getId());
            }
        }
        //Standard Price Book
        for(Pricebook2 stardPriceBook:[SELECT Id,IsActive,Name FROM Pricebook2 WHERE IsActive = true AND IsStandard = true ])
        {
            mapStandardPriceBook.put(stardPriceBook.Name, stardPriceBook.Id);
        }
        for(Pricebook2 pb:[SELECT Id, name FROM Pricebook2 WHERE Id IN:pricebookId ])
        {
            mapPriceBook.put(pb.Name, pb.Id);
        }
        set<String> priceBookEntryUnique = new set<String>();
        map<String,PricebookEntry> updatePriceBookEntryMap = new  map<String,PricebookEntry>();
        for(Product2 prod:[SELECT Id, Name, ProductCode FROM Product2 WHERE ProductCode IN:productCode])
        {
            for(String currncycd:currencyCode)
            {
                if(currncycd!=null)
                {
                    mapProduct.put(prod.ProductCode,prod.Id);
                    PricebookEntry pricebkEntry = new PricebookEntry();
                    pricebkEntry.IsActive = true;
                   
                    pricebkEntry.UnitPrice = 0;
                    pricebkEntry.CurrencyIsoCode = currncycd;
                    pricebkEntry.Product2Id = prod.Id; 
                    if(mapStandardPriceBook.containskey('Standard Price Book'))
                    {
                        pricebkEntry.Pricebook2Id = mapStandardPriceBook.get('Standard Price Book'); 
                        pricebkEntry.Unique_Identifier__c = prod.ProductCode+'_'+mapStandardPriceBook.get('Standard Price Book')+'_'+currncycd;
                        priceBookEntryUnique.add(prod.ProductCode+'_'+mapStandardPriceBook.get('Standard Price Book')+'_'+currncycd);
                        updatePriceBookEntryMap.put(prod.ProductCode+'_'+mapStandardPriceBook.get('Standard Price Book')+'_'+currncycd,pricebkEntry);
                    }
                    //stdpricebookEntries.add(pricebkEntry);
                }
            }
        }
        list<PricebookEntry> stdpricebookEntriesUpdate = new list<PricebookEntry>();
        set<String> insertPriceBkEntryUnique = new set<String>();
        for(PricebookEntry pcbe:[SELECT Id, Unique_Identifier__c,UnitPrice FROM PricebookEntry WHERE Unique_Identifier__c IN:priceBookEntryUnique])
        {
            if(updatePriceBookEntryMap.containsKey(pcbe.Unique_Identifier__c))
            {
                PricebookEntry pbkEntyRcrd = updatePriceBookEntryMap.get(pcbe.Unique_Identifier__c);
                PricebookEntry updtPbE =  new PricebookEntry();
                updtPbE.UnitPrice = pcbe.UnitPrice;
                updtPbE.Id = pcbe.Id;
                stdpricebookEntriesUpdate.add(updtPbE);
                insertPriceBkEntryUnique.add(pcbe.Unique_Identifier__c);
            }
        }
        for(String uniq:updatePriceBookEntryMap.keySet())
        {
            if(!insertPriceBkEntryUnique.contains(uniq))
            {
                stdpricebookEntries.add(updatePriceBookEntryMap.get(uniq));
            }
        }
        system.debug('Pricebookentry records=====================================>'+stdpricebookEntries);
        
        Boolean isUpserRecord = false;
        if(stdpricebookEntries.size()>0)
        {
            Schema.SObjectField stdpbentryField = PricebookEntry.Fields.Unique_Identifier__c;
            list<Database.UpsertResult> saveStdPricebookEntry = Database.upsert(stdpricebookEntries,stdpbentryField,false);
            system.debug('Pricebookentry=====================================>'+saveStdPricebookEntry);
            
            for(Database.UpsertResult uprst:saveStdPricebookEntry)
            {
                if(uprst.isSuccess())
                {
                    isUpserRecord = uprst.isSuccess();
                }
            }
        }
        if(stdpricebookEntriesUpdate.size()>0)
        {
            list<Database.SaveResult> saveStdPricebookEntry = Database.update(stdpricebookEntries);
            system.debug('Pricebookentry=====================================>'+saveStdPricebookEntry);
            
            for(Database.SaveResult uprst:saveStdPricebookEntry)
            {
                if(uprst.isSuccess())
                {
                    isUpserRecord = uprst.isSuccess();
                }
            }
        }
        set<String> sapPricelistUnique = new set<String>();
        map<String,PricebookEntry> sapPriceBookEntryMap = new  map<String,PricebookEntry>();
        for(SAP_Pricelist__c sappl:sapPricelists)
        {
           
            if(mapProduct.containskey(sappl.ProductCode__c))
            {
                PricebookEntry pricebkEntry = new PricebookEntry();
                pricebkEntry.IsActive = true;
                if(mapPriceBook.containskey(sappl.CustomerCode__c))
                {
                    pricebkEntry.Pricebook2Id = mapPriceBook.get(sappl.CustomerCode__c); 
                }
                pricebkEntry.UnitPrice = sappl.UnitPrice__c;
                pricebkEntry.CurrencyIsoCode = sappl.CurrencyIsoCode;
                pricebkEntry.Product2Id = mapProduct.get(sappl.ProductCode__c); 
                pricebkEntry.Unique_Identifier__c = sappl.ProductCode__c+'_'+sappl.CustomerCode__c+'_'+sappl.CurrencyIsoCode;
                //pricebookEntries.add(pricebkEntry);
                sapPricelistUnique.add(sappl.ProductCode__c+'_'+sappl.CustomerCode__c+'_'+sappl.CurrencyIsoCode);
                sapPriceBookEntryMap.put(sappl.ProductCode__c+'_'+sappl.CustomerCode__c+'_'+sappl.CurrencyIsoCode,pricebkEntry);
                
            }  
        }
        list<PricebookEntry> sappricebookEntriesUpdate = new list<PricebookEntry>();
        set<String> sapInsertPriceBkEntryUnique = new set<String>();
        for(PricebookEntry pcbe2:[SELECT Id, Unique_Identifier__c,UnitPrice FROM PricebookEntry WHERE Unique_Identifier__c IN:sapPricelistUnique])
        {
            if(sapPriceBookEntryMap.containsKey(pcbe2.Unique_Identifier__c))
            {
                PricebookEntry pbkEntyRcrd = sapPriceBookEntryMap.get(pcbe2.Unique_Identifier__c);
                PricebookEntry updtPbE =  new PricebookEntry();
                updtPbE.UnitPrice = pbkEntyRcrd.UnitPrice;
                updtPbE.Id = pcbe2.Id;
                sappricebookEntriesUpdate.add(updtPbE);
                sapInsertPriceBkEntryUnique.add(pcbe2.Unique_Identifier__c);
            }
        }
        for(String uniqe:sapPriceBookEntryMap.keySet())
        {
            if(!sapInsertPriceBkEntryUnique.contains(uniqe))
            {
                pricebookEntries.add(sapPriceBookEntryMap.get(uniqe));
            }
        }
        
        if(pricebookEntries.size()>0)
        {
            Schema.SObjectField pbentryField = PricebookEntry.Fields.Unique_Identifier__c;
            list<Database.UpsertResult> savePricebookEntry = Database.upsert(pricebookEntries,pbentryField, false);
        } 
        if(sappricebookEntriesUpdate.size()>0)
        {
            list<Database.SaveResult> saveStdPricebookEntry = Database.update(sappricebookEntriesUpdate);
        }
            
        
        
    }
    
    
    public static void getProductRecords(list<Product2> prods)
    {
        //Pricebook2 stardPriceBook=[SELECT Id,IsActive,Name FROM Pricebook2 WHERE IsActive = true AND IsStandard = true limit 1];
        list<Id> listPriceBookIds = new list<Id>();
        map<String,Id> mapStandardPricebk = new map<String,Id>();
        set<Id> pricebookids = new set<Id>();
        for(Pricebook2 prbk:[SELECT Id,IsActive,Name FROM Pricebook2 WHERE IsActive = true AND IsStandard = true limit 1])
        {
            listPriceBookIds.add(prbk.Id);
            mapStandardPricebk.put('StandardPriceBook',prbk.Id);
            pricebookids.add(prbk.id);
        }
        set<id> productId = new set<Id>();
        map<Id,Id> mapPriceBookEntry = new map<Id,Id>();
        list<PricebookEntry> pricebookEntries = new list<PricebookEntry>();
        for(Product2 prod:prods)
        {
            productId.add(prod.Id);
        }
        for(PricebookEntry pe:[SELECT Id,Product2Id,Pricebook2Id FROM PricebookEntry WHERE Product2Id IN:productId AND Pricebook2Id IN:pricebookids AND CurrencyIsoCode IN:getProductCurrency()])
        {
            mapPriceBookEntry.put(pe.Product2Id, pe.Id);
        }
        for(Product2 prod:prods)
        {
        	if(!mapPriceBookEntry.containsKey(prod.Id))
            {
                for(String currncycd:getProductCurrency())
                {
                    if(listPriceBookIds.size()>0)
                    {
                        PricebookEntry pricebkEntry = new PricebookEntry();
                        pricebkEntry.IsActive = true;
                        pricebkEntry.Pricebook2Id = mapStandardPricebk.get('StandardPriceBook'); 
                        pricebkEntry.Unique_Identifier__c = prod.ProductCode+'_'+ mapStandardPricebk.get('StandardPriceBook')+'_'+currncycd;
                        pricebkEntry.UnitPrice = 0;
                        pricebkEntry.CurrencyIsoCode = currncycd;
                        pricebkEntry.Product2Id = prod.Id; 
                        pricebookEntries.add(pricebkEntry);
                    }
                }
                
            }
        
        }
        Schema.SObjectField pbentryField = PricebookEntry.Fields.Unique_Identifier__c;
        list<Database.UpsertResult> savePricebookEntry = Database.upsert(pricebookEntries,pbentryField, false);
        
    }
    public static List<String> getProductCurrency()
    {
                List<String> currencyPicklist =new List <String>();
            
                Schema.DescribeFieldResult fieldResult =  Product2.CurrencyIsoCode.getDescribe();
                List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
                currencyPicklist = new List <String>();
            
                for(Schema.PicklistEntry f : ple)
                {
                       currencyPicklist.add(f.getValue());
                }
        
                
            system.debug('FFFFFFFFFFFFFFFFFFFFF'+currencyPicklist);
            return currencyPicklist; 
        
    }

}