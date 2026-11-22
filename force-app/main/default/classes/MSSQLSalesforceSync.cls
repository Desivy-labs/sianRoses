@RestResource(urlMapping='/MSSQLSYNC/*')
global without sharing class MSSQLSalesforceSync {

    @HttpGet
    global static map<string,list<SObject>> doGet() 
    {
        map<string,list<SObject>> mapRecord = new map<string,list<SObject>>();
        RestRequest req = RestContext.request;
        system.debug('GET======================================>'+req);
        return mapRecord;
    }
    @HttpPost
    global static map<string,list<SObject>> doPost() 
    {
        map<string,list<SObject>> results = new map<string,list<SObject>>();
        String receivedData = System.RestContext.request.requestBody.toString(); 
        RestRequest req = RestContext.request;
        list<object> records = (list<object>) JSON.deserializeUntyped(receivedData);
        list<Account> acounts = new list<Account>();
        list<Contact> contacts = new list<Contact>();
        list<Product2> Products = new list<Product2>();
        list<Farm_Variety__c> farmVarietys = new list<Farm_Variety__c>();
        list<SAP_Pricelist__c> sappricelists = new list<SAP_Pricelist__c>();
        list<Stock_Management__c> stockmanagements = new list<Stock_Management__c>();
        list<Greenhouse__c> greenhouses = new list<Greenhouse__c>();
        try 
        {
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
            for(object record:records)
            {
                map<string,Object> mapdataType = (map<string,Object>)record;
                string dataTypes = mapdataType.get('dataTypes').toString();
                if(dataTypes.containsOnly('accounts') && dataTypes =='accounts' )
                {
                    list<Object> objRecords = (list<Object>)mapdataType.get(dataTypes); 
                    for(Object objRecord:objRecords)
                    {
                        map<string,object> objFields = (map<string,object>)objRecord;
                        if((String)objFields.get('Active__c')=='1' && String.isNotBlank(stringFormat((String)objFields.get('Name'))))
                        {
                            Account acc = new Account();
                            acc.Auto_Id__c =String.isNotBlank(stringFormat((String)objFields.get('AUTOID'))) ? Decimal.valueOf((String)objFields.get('AUTOID')) : null;
                            acc.ERP_ID__c = stringFormat((String)objFields.get('ERP_ID__c'));
                            acc.Name =  stringFormat((String)objFields.get('Name'));
                            acc.Currencyisocode =  stringFormat((String)objFields.get('Currencyisocode')).isAlpha() ? stringFormat((String)objFields.get('Currencyisocode')) : null;
                            acc.AccountNumber =  stringFormat((String)objFields.get('Account_Number__c'));
                            acc.AddressID__c =  stringFormat((String)objFields.get('AddressID'));
                            acc.BillingCity =  stringFormat((String)objFields.get('Billingcity'));
                            acc.Billingstate =  stringFormat((String)objFields.get('Billingstate'));
                            if(string.isNotBlank((String)objFields.get('Billingpostalcode')))
                            {
                                if(stringFormat((String)objFields.get('Billingpostalcode')).length()>20)
                                {
                                    acc.Postal_Details__c = stringFormat((String)objFields.get('Billingpostalcode'));
                                }
                                else
                                {
                                    acc.Billingpostalcode =  stringFormat((String)objFields.get('Billingpostalcode'));
                                }
                            }
                            
                            acc.Billingcountry =  stringFormat((String)objFields.get('Billingcountry'));
                            acc.BillingStreet =  stringFormat((String)objFields.get('BillingBlock'));
                            acc.Shippingcity =  stringFormat((String)objFields.get('Shippingcity'));
                            acc.Shippingstate =  stringFormat((String)objFields.get('Shippingstate'));
                        
                            if(string.isNotBlank((String)objFields.get('Shippingpostalcode')))
                            {
                                if(stringFormat((String)objFields.get('Shippingpostalcode')).length()>20)
                                {
                                    acc.Shipping_Postal_Details__c = stringFormat((String)objFields.get('Shippingpostalcode'));
                                }
                                else
                                {
                                    acc.Shippingpostalcode =  stringFormat((String)objFields.get('Shippingpostalcode'));
                                }
                            }
                            acc.Shippingcountry =  stringFormat((String)objFields.get('Shippingcountry'));
                            acc.ShippingStreet =  stringFormat((String)objFields.get('ShippingBlock'));
                            acc.Phone =  stringFormat((String)objFields.get('Phone'));
                            acc.Email__c =  stringFormat((String)objFields.get('Email__c'));
                            acc.Website =  stringFormat((String)objFields.get('Website')); 
                            acc.SAP_OwnerId__c =  stringFormat((String)objFields.get('Ownerid'));
                            acc.Description =  stringFormat((String)objFields.get('Description'));
                            acc.Group_Type__c = stringFormat((String)objFields.get('Group_Type__c'));
                            acc.Active__c =  String.isNotBlank(stringFormat((String)objFields.get('Active__c'))) && stringFormat((String)objFields.get('Active__c')) == '1' ? true:false;
                            acc.Account_Payment_Terms__c = stringFormat((String)objFields.get('Account_Payment_Terms__c'));
                            acc.Payment_Terms__c = stringFormat((String)objFields.get('Payment_Terms__c'));
                            if(string.isNotBlank((String)objFields.get('Credit_Limit__c')))
                            {
                                acc.Credit_Limit__c = Decimal.valueOf(stringFormat((String)objFields.get('Credit_Limit__c')));
                            }
                            
                            acc.Prepaid_Amount__c =  Decimal.valueOf(stringFormat((String)objFields.get('Prepaid_Amount__c')));
                            acc.Outstanding_Balance__c = Decimal.valueOf(stringFormat((String)objFields.get('Outstanding_Balance__c')));
                            acc.A_R_Account__c = stringFormat((String)objFields.get('A_R_Account__c'));
                            acc.Payment_Delivery_Consolidation__c = stringFormat((String)objFields.get('Payment_Delivery_Consolidation__c'));
                            acc.Parent_Id__c = stringFormat((String)objFields.get('Parentid'));
                            acc.Available_Credit_Amount__c = String.isNotBlank(stringFormat((String)objFields.get('Available_Credit_Amount'))) ? Decimal.valueOf(stringFormat((String)objFields.get('Available_Credit_Amount'))): null;
                            acc.Push_to_SAP__c = String.isNotBlank(stringFormat((String)objFields.get('Push_to_SAP__c'))) && stringFormat((String)objFields.get('Push_to_SAP__c')) == '1' ? true:false;
                            acc.Pull_from_SAP__c = String.isNotBlank(stringFormat((String)objFields.get('Pull_from_SAP__c'))) && stringFormat((String)objFields.get('Pull_from_SAP__c')) == '1' ? true:false;
                            if(results.get(dataTypes)==null)
                            {
                                results.put(dataTypes, new list<Account>());
                            }
                            results.get(dataTypes).add(acc);
                            acounts.add(acc);
                        }
                    }
                } 
                else if(dataTypes.containsOnly('contacts') &&  dataTypes =='contacts')
                {
                    list<Object> objRecords = (list<Object>)mapdataType.get(dataTypes);   
                    for(Object objRecord:objRecords)
                    {
                        map<string,object> objFields = (map<string,object>)objRecord;
                        if(String.isNotBlank(stringFormat((String)objFields.get('Account_Number'))) && String.isNotBlank(stringFormat((String)objFields.get('CONTACTID'))))
                        {
                            Contact con = new Contact();
                            con.Auto_Id__c = Decimal.valueOf(stringFormat((String)objFields.get('AUTOID')));
                            con.LastName = stringFormat((String)objFields.get('CONTACTID'));
                            con.Account_Number__c = stringFormat((String)objFields.get('Account_Number'));
                            
                            con.Unique_Identifier__c = stringFormat((String)objFields.get('Account_Number'))+stringFormat((String)objFields.get('CONTACTID')).replaceAll(' ','');
                            con.FirstName =  stringFormat((String)objFields.get('Firstname'));
                            con.Title = stringFormat((String)objFields.get('Title'));
                            con.MobilePhone = stringFormat((String)objFields.get('Mobile'));
                            con.Phone = stringFormat((String)objFields.get('Phone'));
                            con.Fax =stringFormat((String)objFields.get('Fax'));
                            con.Email = string.isNotBlank(stringFormat((String)objFields.get('Email'))) && stringFormat((String)objFields.get('Email')).contains(',') ? validateEmail(stringFormat((String)objFields.get('Email')).split(',')[0]):validateEmail(stringFormat((String)objFields.get('Email'))) ;
                            con.Birthdate = String.isNotBlank(stringFormat((String)objFields.get('BIRTHDATE'))) ? Date.valueOf(stringFormat((String)objFields.get('BIRTHDATE'))) : null;
                            con.Department =  stringFormat((String)objFields.get('Department'));
                            con.MailingStreet = string.isNotBlank(stringFormat((String)objFields.get('MailingPostalCode'))) && stringFormat((String)objFields.get('MailingPostalCode')).length() > 20  ? stringFormat((String)objFields.get('MailingStreet'))+' '+stringFormat((String)objFields.get('MailingPostalCode')) : stringFormat((String)objFields.get('MailingStreet'));
                            con.MailingCity = stringFormat((String)objFields.get('MailingCity'));
                            con.MailingState = stringFormat((String)objFields.get('MailingState'));
                            con.MailingPostalCode = string.isNotBlank(stringFormat((String)objFields.get('MailingPostalCode'))) && stringFormat((String)objFields.get('MailingPostalCode')).length() > 20  ? null : stringFormat((String)objFields.get('MailingPostalCode'));
                            con.MailingCountry = stringFormat((String)objFields.get('MailingCountry'));
                            con.Push_to_SAP__c = string.isNotBlank(stringFormat((String)objFields.get('Push_to_SAP__c'))) && stringFormat((String)objFields.get('Push_to_SAP__c')) == '1' ? true:false;
                            con.Pull_from_SAP__c = String.isNotBlank(stringFormat((String)objFields.get('Pull_from_SAP__c'))) && stringFormat((String)objFields.get('Pull_from_SAP__c')) == '1' ? true:false;
                            if(results.get(dataTypes)==null)
                            {
                                results.put(dataTypes, new list<Contact>());
                            }
                            results.get(dataTypes).add(con);
                            contacts.add(con);
                        }
                    }
                }
                else if(dataTypes.containsOnly('products') &&  dataTypes =='products' )
                {
                    list<Object> objRecords = (list<Object>)mapdataType.get(dataTypes);
                    
                    for(Object objRecord:objRecords)
                    {
                        map<string,object> objFields = (map<string,object>)objRecord;
                        Product2 prod = new Product2();
                        prod.Auto_Id__c = stringFormat((String)objFields.get('AUTOID'));
                        prod.ProductCode = stringFormat((String)objFields.get('productcode'));
                        prod.Flower_Code__c = stringFormat((String)objFields.get('productcode'));
                        prod.Name =stringFormat((String)objFields.get('Name'));
                        prod.Color__c =stringFormat((String)objFields.get('Color__c'));
                        prod.Classification__c =stringFormat((String)objFields.get('Classification__c'));
                        prod.IsActive =String.isNotBlank(stringFormat((String)objFields.get('IsActive'))) && stringFormat((String)objFields.get('IsActive')) == '1' ? true:false;
                        prod.Breeder__c =stringFormat((String)objFields.get('Breeder__c'));
                        prod.Warm_Room__c = stringFormat((String)objFields.get('WarmRoom')) == 'Y' ? 'Yes' : stringFormat((String)objFields.get('WarmRoom')) == 'N' ? 'No': stringFormat((String)objFields.get('WarmRoom'));
                        prod.Default_Bucket_Size__c = stringFormat((String)objFields.get('defbucket'));
                        String productCode = stringFormat((String)objFields.get('productcode')).trim();
                        system.debug('=======================>'+productCode);
                        if(productCode.startsWith('RO'))
                        {
                            prod.RecordTypeId = mapRecordTypes.get('Roses');
                            prod.Type__c = 'ROSES';
                        }
                        else if(productCode.startsWith('SF0'))
                        {
                            prod.RecordTypeId = mapRecordTypes.get('Roses');
                            prod.Type__c = 'SUMMER FLOWERS';
                        }
                        else
                        {
                            prod.RecordTypeId = mapRecordTypes.get('Consumables');
                        }
                        prod.Family =stringFormat((String)objFields.get('product_Category'));
                        
                        prod.Product_Type__c = stringFormat((String)objFields.get('Product_Type__c'));
                        prod.Push_to_SAP__c = string.isNotBlank(stringFormat((String)objFields.get('Push_to_SAP__c'))) && stringFormat((String)objFields.get('Push_to_SAP__c')) == '1' ? true:false;
                        prod.Pull_from_SAP__c = String.isNotBlank(stringFormat((String)objFields.get('Pull_from_SAP__c'))) && stringFormat((String)objFields.get('Pull_from_SAP__c')) == '1' ? true:false; 
                        if(results.get(dataTypes)==null)
                        {
                            results.put(dataTypes, new list<Product2>());
                        }
                        results.get(dataTypes).add(prod);
                        Products.add(prod);
                        
                    }  
                }
                else if(dataTypes.containsOnly('productsChildren') &&  dataTypes =='productsChildren')
                {
                    list<Object> objRecords = (list<Object>)mapdataType.get(dataTypes);  
                    for(Object objRecord:objRecords)
                    {
                        map<string,object> objFields = (map<string,object>)objRecord;
                        Farm_Variety__c fv = new Farm_Variety__c();
                        fv.Auto_Id__c = stringFormat((String)objFields.get('AUTOID'));
                        fv.Flower_Code__c = stringFormat((String)objFields.get('Flower_Code__c'));
                        fv.Name = stringFormat((String)objFields.get('Name'));
                        fv.Color__c = stringFormat((String)objFields.get('Color__c'));
                        fv.Classification__c = stringFormat((String)objFields.get('Classification__c'));
                        fv.Is_Active__c =String.isNotBlank(stringFormat((String)objFields.get('Is_Active__c'))) && stringFormat((String)objFields.get('Is_Active__c')) == '1' ? true:false;
                        fv.Breeder__c = stringFormat((String)objFields.get('Breeder__c'));
                        fv.Family__c = stringFormat((String)objFields.get('Product_Family__c'));
                        fv.Farm__c = stringFormat((String)objFields.get('Farm__c'));
                        fv.Head_Size__c = stringFormat((String)objFields.get('Headsize__c'));
                        // Roses send NULL here; Decimal.valueOf(null) used to abort the whole sync
                        fv.Consumable_Stock__c = String.isNotBlank(stringFormat((String)objFields.get('Consumable_Stock__c'))) ? Decimal.valueOf(stringFormat((String)objFields.get('Consumable_Stock__c'))) : null;
                        // Only mapped when the integration sends the column, so older payloads do not clear them
                        if (objFields.containsKey('CutStage'))
                        {
                            fv.Cut_Stage__c = picklistValue(objFields.get('CutStage'), Farm_Variety__c.Cut_Stage__c);
                        }
                        if (objFields.containsKey('No_of_buds'))
                        {
                            fv.No_of_Buds__c = picklistValue(objFields.get('No_of_buds'), Farm_Variety__c.No_of_Buds__c);
                        }
                        if (objFields.containsKey('VBN_Code'))
                        {
                            fv.VBN_Code__c = trimmedText(objFields.get('VBN_Code'));
                        }
                        if (objFields.containsKey('VBN_Name'))
                        {
                            fv.VBN_Name__c = trimmedText(objFields.get('VBN_Name'));
                        }
                        fv.Length__c = String.isNotBlank(stringFormat((String)objFields.get('Length__c'))) ? Decimal.valueOf(stringFormat((String)objFields.get('Length__c'))) : null ;
                        fv.Push_to_SAP__c = string.isNotBlank(stringFormat((String)objFields.get('Push_to_SAP__c'))) && stringFormat((String)objFields.get('Push_to_SAP__c')) == '1' ? true:false;
                        fv.Pull_from_SAP__c= String.isNotBlank(stringFormat((String)objFields.get('Pull_from_SAP__c'))) && stringFormat((String)objFields.get('Pull_from_SAP__c')) == '1' ? true:false; 
                        fv.Unique_Identifier__c = stringFormat((String)objFields.get('Flower_Code__c'))+''+stringFormat((String)objFields.get('Farm__c'));
                        fv.Warm_Room__c = stringFormat((String)objFields.get('WarmRoom')) == 'Y' ? 'Yes' : stringFormat((String)objFields.get('WarmRoom')) == 'N' ? 'No': stringFormat((String)objFields.get('WarmRoom'));
                        if(results.get(dataTypes)==null)
                        {
                            results.put(dataTypes, new list<Farm_Variety__c>());
                        }
                        results.get(dataTypes).add(fv);
                        farmVarietys.add(fv);
                        
                    }
                }
                else if(dataTypes.containsOnly('priceList') &&  dataTypes =='priceList')
                {
                    list<Object> objRecords = (list<Object>)mapdataType.get(dataTypes);  
                    for(Object objRecord:objRecords)
                    {
                        map<string,object> objFields = (map<string,object>)objRecord;
                        SAP_Pricelist__c sapprlst = new SAP_Pricelist__c();
                        sapprlst.Auto_Id__c = stringFormat((String)objFields.get('AUTOID'));
                        sapprlst.ProductCode__c = stringFormat((String)objFields.get('ProductCode'));
                        sapprlst.CurrencyIsoCode = stringFormat((String)objFields.get('CurrencyISOCode'));
                        sapprlst.isActive__c =String.isNotBlank(stringFormat((String)objFields.get('isActive'))) && stringFormat((String)objFields.get('isActive')) == '1' ? true:false;
                        sapprlst.Push_to_SAP__c = string.isNotBlank(stringFormat((String)objFields.get('Push_to_SAP__c'))) && stringFormat((String)objFields.get('Push_to_SAP__c')) == '1' ? true:false;
                        sapprlst.Pull_from_SAP__c= String.isNotBlank(stringFormat((String)objFields.get('Pull_from_SAP__c'))) && stringFormat((String)objFields.get('Pull_from_SAP__c')) == '1' ? true:false; 
                        sapprlst.Unique_Identifier__c = stringFormat((String)objFields.get('CustomerCode'))+stringFormat((String)objFields.get('ProductCode'));
                        sapprlst.CustomerCode__c = stringFormat((String)objFields.get('CustomerCode'));
                        sapprlst.UnitPrice__c = stringFormat((String)objFields.get('UnitPrice')) != null ? Decimal.valueOf(stringFormat((String)objFields.get('UnitPrice'))) : null;
                        if(results.get(dataTypes)==null)
                        {
                            results.put(dataTypes, new list<SAP_Pricelist__c>());
                        }
                        results.get(dataTypes).add(sapprlst);
                        sappricelists.add(sapprlst);
                        
                    }
                }
                else if(dataTypes.containsOnly('stock') &&  dataTypes =='stock')
                {
                    list<Object> objRecords = (list<Object>)mapdataType.get(dataTypes);  
                    for(Object objRecord:objRecords)
                    {
                        map<string,object> objFields = (map<string,object>)objRecord;
                        Stock_Management__c stockmanag = new Stock_Management__c();
                        stockmanag.Auto_Id__c = stringFormat((String)objFields.get('AUTOID'));
                        stockmanag.Flower_Code__c = stringFormat((String)objFields.get('Flower_Code__c'));
                        stockmanag.Name = stringFormat((String)objFields.get('Name'));
                        stockmanag.Warehouse__c = stringFormat((String)objFields.get('Warehouse__c'));
                        stockmanag.Farm_Code__c = stringFormat((String)objFields.get('Farm_Code__c'));
                        stockmanag.Farm__c = stringFormat((String)objFields.get('Farm__c'));
                        stockmanag.Quantity__c = stringFormat((String)objFields.get('Quantity__c')) !=null ? Decimal.valueOf(stringFormat((String)objFields.get('Quantity__c'))) : null ;
                        stockmanag.Push_to_SAP__c = string.isNotBlank(stringFormat((String)objFields.get('Push_to_SAP__c'))) && stringFormat((String)objFields.get('Push_to_SAP__c')) == '1' ? true:false;
                        stockmanag.Pull_from_SAP__c= String.isNotBlank(stringFormat((String)objFields.get('Pull_from_SAP__c'))) && stringFormat((String)objFields.get('Pull_from_SAP__c')) == '1' ? true:false; 
                        stockmanag.Unique_Identifier__c = stringFormat((String)objFields.get('Flower_Code__c'))+stringFormat((String)objFields.get('Farm_Code__c'))+stringFormat((String)objFields.get('Warehouse__c'));
                        if(results.get(dataTypes)==null)
                        {
                            results.put(dataTypes, new list<Stock_Management__c>());
                        }
                        results.get(dataTypes).add(stockmanag);
                        stockmanagements.add(stockmanag);
                        
                    }
                }
                else if(dataTypes.containsOnly('warehouses') &&  dataTypes =='warehouses')
                {
                    list<Object> objRecords = (list<Object>)mapdataType.get(dataTypes);  
                    for(Object objRecord:objRecords)
                    {
                        map<string,object> objFields = (map<string,object>)objRecord;
                        Greenhouse__c greenhs = new Greenhouse__c();
                        //greenhs.Auto_Id__c = stringFormat((String)objFields.get('AUTOID'));
                        greenhs.SAP_ID__c = stringFormat((String)objFields.get('Warehouse_Code__c'));
                        greenhs.Farm_Code__c = stringFormat((String)objFields.get('Farm_Code__c'));
                        greenhs.Variety_Name__c = stringFormat((String)objFields.get('U_variety'));
                        //greenhs.Farm__c = stringFormat((String)objFields.get('Farm__c'));
                        greenhs.Push_to_SAP__c = string.isNotBlank(stringFormat((String)objFields.get('Push_to_SAP__c'))) && stringFormat((String)objFields.get('Push_to_SAP__c')) == '1' ? true:false;
                        greenhs.Pull_from_SAP__c= String.isNotBlank(stringFormat((String)objFields.get('Pull_from_SAP__c'))) && stringFormat((String)objFields.get('Pull_from_SAP__c')) == '1' ? true:false; 
                        greenhs.Warehouse_Code__c = stringFormat((String)objFields.get('Warehouse_Code__c'));
                        greenhs.Unique_Identifier__c = stringFormat((String)objFields.get('Warehouse_Code__c'))+stringFormat((String)objFields.get('Farm_Code__c'));
                        if(results.get(dataTypes)==null)
                        {
                            results.put(dataTypes, new list<Greenhouse__c>());
                        }
                        results.get(dataTypes).add(greenhs);
                        greenhouses.add(greenhs);
                        
                    }
                }
                
            }
            list<Database.UpsertResult> accUpsert = Database.upsert(acounts, Account.ERP_ID__c, false);
            list<Database.UpsertResult> conUpsert = Database.upsert(contacts,Contact.Unique_Identifier__c,false);
            list<Database.UpsertResult> prodUpsert = Database.upsert(Products,Product2.Flower_Code__c,false);
            list<Database.UpsertResult> frmVarietyUpsert = Database.upsert(farmVarietys,Farm_Variety__c.Unique_Identifier__c, false );
            list<Database.UpsertResult> sappricelistUpsert = Database.upsert(sappricelists,SAP_Pricelist__c.Unique_Identifier__c, false );
            list<Database.UpsertResult> stockmanagementUpsert = Database.upsert(stockmanagements,Stock_Management__c.Unique_Identifier__c, false );
            list<Database.UpsertResult> warehouseUpsert = Database.upsert(greenhouses,Greenhouse__c.Unique_Identifier__c, false );
            //insert acounts;
        }
        catch (Exception ex) 
        {
            System.debug('Exception caught: ' + ex.getMessage());   
        }
        return results;
    }
    /*
    * SAP sends numbers as text such as '2.500000' or '3'. Returns the matching active value
    * of the (restricted) picklist, e.g. '2.5' / '3', or null when there is none, so one
    * unexpected value does not make the whole Farm Variety row fail.
    */
    @TestVisible
    private static String picklistValue(Object rawValue, Schema.SObjectField field)
    {
        String value = rawValue == null ? null : stringFormat(String.valueOf(rawValue));
        if (String.isBlank(value))
        {
            return null;
        }
        value = value.trim();
        try
        {
            value = Decimal.valueOf(value).stripTrailingZeros().toPlainString();
        }
        catch (TypeException ex)
        {
            // not a number: compare as text
        }
        for (Schema.PicklistEntry entry : field.getDescribe().getPicklistValues())
        {
            if (entry.isActive() && entry.getValue().equalsIgnoreCase(value))
            {
                return entry.getValue();
            }
        }
        return null;
    }

    // Text as sent by SAP (leading zeros kept), trimmed; blank or NULL becomes null
    @TestVisible
    private static String trimmedText(Object rawValue)
    {
        String value = rawValue == null ? null : stringFormat(String.valueOf(rawValue));
        return String.isBlank(value) ? null : value.trim();
    }

    global static string stringFormat(String str)
    {
        if(String.isNotBlank(str))
        {
            if(str.contains('NULL'))
            {
                str = null;
            }
        }
        
        return str;
    }
    public static String validateEmail(String email) 
    {
        string emailAdd = '';
        if(String.isNotBlank(email))
        {
            String emailRegex = '^[a-zA-Z0-9._|\\\\%#~`=?&/$^*!}{+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,4}$'; // source: http://www.regular-expressions.info/email.html
            Pattern MyPattern = Pattern.compile(emailRegex);
            Matcher MyMatcher = MyPattern.matcher(email);
            
            if (!MyMatcher.matches()) 
            {
                emailAdd = null;
            }
            else
            {
                emailAdd = email;
            }
            return emailAdd;	
        }
        else
        {
            emailAdd = null;
        }
        return emailAdd;
    }
}