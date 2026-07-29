public class productRecordTypeMappingController {
    
    public static void getProductRecords(list<Product2> prods)
    {
        map<Id,List<Product2>> mapProducts = new map<Id,List<Product2>>();
        map<String,Id> mapRecordType = new map<String,Id>();
        map<String,Id> mapRecordTypes = new  map<String,string>();
        for(RecordType recrdTy:[select Id,sobjecttype, name From RecordType where sobjecttype  = 'Product2'])
        {
            if(recrdTy.name.contains('Variety'))
            {
                mapRecordTypes.put('Roses', recrdTy.Id);
            }
            else if(recrdTy.name.contains('Consumables'))
            {
                mapRecordTypes.put('Consumables', recrdTy.Id);
            }
        }
        for(Product2 prod:prods)
        {
            /*if(mapProducts.get(prod.RecordTypeId)==null)
            {
                mapProducts.put(prod.RecordTypeId, new list<Product2>());
            }
            mapProducts.get(prod.RecordTypeId).add(prod);*/
            if( prod.ProductCode.startsWithIgnoreCase('RO'))
            {
                if(!prod.Name.contains('Locals') && prod.Name.isAlphaSpace())
                {
                    prod.General__c = true;
                }
                if(mapRecordType.containsKey('Variety'))
                {
                    prod.RecordTypeId = mapRecordType.get('Variety');
                }
            }
            else if( prod.ProductCode.startsWithIgnoreCase('SF'))
            {
                system.debug('=======================>'+prod.ProductCode);
                if(!prod.Name.contains('Locals') && prod.Name.isAlphaSpace())
                {
                    prod.General__c = true;
                }
                //if(mapRecordType.containsKey('Variety'))
                //{
                    prod.RecordTypeId = mapRecordType.get('Variety');
                //}
            }
            else if(prod.ProductCode.startsWithIgnoreCase('PC'))
            {
                system.debug('=======================>'+prod.ProductCode);
                if(mapRecordType.containsKey('Consumables'))
                {
                    prod.RecordTypeId = mapRecordType.get('Consumables');
                }
            }
        }
        
        
        /*for(RecordType rt:[SELECT Id,sobjecttype,name FROM recordtype WHERE sobjecttype = 'Product2'])
        {
            
            mapRecordType.put(rt.Name, rt.Id);
            if(mapProducts.containsKey(rt.Id))
            {
                for(Product2 prod:mapProducts.get(rt.Id))
                {
                    if(prod.ProductCode.Left(2)=='RO')
                    {
                        if(!prod.Name.contains('Locals') && prod.Name.isAlphaSpace())
                        {
                            prod.General__c = true;
                        }
                        if(mapRecordType.containsKey('Variety'))
                        {
                            prod.RecordTypeId = mapRecordType.get('Variety');
                        }
                    }
                    else if(prod.ProductCode.Left(2)=='PC')
                    {
                        if(mapRecordType.containsKey('Consumables'))
                        {
                            prod.RecordTypeId = mapRecordType.get('Consumables');
                        }
                    }
                   
                }
            }
        }*/
    }

}