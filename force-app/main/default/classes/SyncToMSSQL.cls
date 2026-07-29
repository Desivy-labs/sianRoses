@RestResource(urlMapping='/SyncMSSQL/*')
global without sharing class SyncToMSSQL {    
    
    @HttpGet
    global static map<string,list<SObject>> doGet() 
    {
        RestRequest req = RestContext.request;
        
        String dataType = req.params.get('dataType');  
        
        map<string, list<sobject>> results = new map<string, list<sobject>>();
        
        if(dataType=='accounts'){ 
            
            //fetch all customers who have not been pushed to sap
            list<Account> customers = new list<Account>();
            
            for(Account customer : [Select A_R_Account__c,AccountNumber,Account_Payment_Terms__c,Active__c,Available_Credit_Amount__c,BillingCity,
                                    BillingCountry,BillingPostalCode,BillingState,Credit_Limit__c,CurrencyIsoCode,Description,Email__c,ERP_ID__c,BillingAddress,
                                    Group_Type__c,Name,Outstanding_Balance__c,OwnerId,SAP_Consolidation_Id__c,Payment_Delivery_Consolidation__c,Payment_Terms__c,
                                    Phone,Prepaid_Amount__c,Pull_from_SAP__c,Push_to_SAP__c,ShippingCity,ShippingCountry,ShippingPostalCode,ShippingState,
                                    Website,AddressID__c
                                    From Account
                                    WHERE Push_to_SAP__c  = true])
            {
                customer.AddressID__c = customer.Name;
                
                customers.add(customer);
            }
            
            results.put('accounts', customers);
            
        } 
        else if(dataType=='contacts')
        {
            
            //fetch customer contacts            
            list<Contact> contactsList = [Select Id,AccountId,Birthdate,Department,Email,Fax,FirstName,LastName,MailingCity,MailingCountry,MailingPostalCode,
                                          MailingState,MailingStreet,MobilePhone,Phone,Push_to_SAP__c,Pull_from_SAP__c,Title
                                          From Contact WHERE Push_to_SAP__c  = true AND AccountId != '' AND AccountId != null
                                         ];     
            
            results.put('contacts', contactsList);  
            
        }
        else if(dataType=='packingLists')
        {
            
            list<Packing_List__c>  packingLists =  [Select Id,Customer_Name__c, Customer_Name__r.Erp_Id__c,CreatedDate,Name,Invoice_No__c,Invoice__c,Farm__c,Farm_Code__c,Auction__c, 
                                                    (Select Id,Flower_Code__c,Flower_Name__c,Quantity__c,List_Price__c  From Packing_List_Items__r)
                                                    from Packing_List__c 
                                                    WHERE Consignment_No__c  != '' AND Consignment_No__c !=null 
                                                    AND Customer_Name__c  != '' AND Customer_Name__c !=null 
                                                    AND Total_Amount__c!=0 ];
            
            results.put('packingLists', packingLists);  
            
        }
        else if(dataType=='creditNotes')
        {
            
            list<Case> creditNotes = [Select id, ERP_ID__c,Packing_List_Invoice__r.Customer_Name__c,Packing_List_Invoice__r.Invoice__r.Due_Date__c,Packing_List_Invoice__r.PO_Number__c,
                                      Packing_List_Invoice__r.Invoice_No__c, CreatedDate,(Select Id, Packing_List_Item__r.Flower_Code__c,
                                                             Packing_List_Item__r.Flower_Name__c,Packing_List_Item__r.Quantity__c,
                                                             Packing_List_Item__r.List_Price__c,Packing_List_Invoice__r.Invoice__c From Associated_Cases_Packing_List_Items__r) From Case ]; 
                       
            results.put('creditNotes', creditNotes);
            
            return results;  
        }  
        
        return results;       
    }
    
    @HttpPost
    global static map<string,list<SObject>> doPost() 
    {
        map<string,list<SObject>> results = new map<string,list<SObject>>();
        
        Database.UpsertResult[] upsertResults;
        String receivedData = System.RestContext.request.requestBody.toString(); 
        RestRequest req = RestContext.request;
        String dataType = req.params.get('dataType');          
        
        system.debug('=======================================>receivedData '+receivedData);
        system.debug('=======================================>Req '+req);
        if(dataType=='accounts'){ 
            
            list<Account> customers = new list<Account>();
            
            map<string,list<Account>> accountsMap = (map<string,list<Account>>) System.JSON.deserialize(receivedData, map<string,list<Account>>.class);           
            
            if(accountsMap.size()>0){
                
                try {                
                    
                    list<string> ownerIds = new list<string>();
                    
                    list<Account> accounts = accountsMap.get('accounts');
                    
                    for(Account account: accounts){                         
                        ownerIds.add(account.OwnerId);                        
                    }   
                    
                    list<User> users = [SELECT Id, SAP_User_Code__c FROM User WHERE SAP_User_Code__c!=null AND SAP_User_Code__c!='' AND isActive=true];
                                        
                    for(Account account: accounts){                        
                        String OwnerId = account.OwnerId;
                        account.OwnerId = UserInfo.getUserId();                               
                        if(!users.isEmpty()){
                            for(User user: users){ 
                                if(user.SAP_User_Code__c == OwnerId){
                                    account.OwnerId = user.Id;                               
                                }
                            }                 
                        }  
                        customers.add(account);    
                    }                   
                    
                    upsertResults = Database.upsert(customers, Account.ERP_ID__c, true);                    
                    
                    list<string> records = new list<string>();
                    for(Database.UpsertResult result: upsertResults){
                        if(result.isSuccess()){
                            records.add(result.getId());
                        }
                    }              
                    
                    //fetch all accounts that have just been upserted
                    customers = [Select Id,A_R_Account__c,AccountNumber,Account_Payment_Terms__c,Active__c,Available_Credit_Amount__c,BillingCity,
                                 BillingCountry,BillingPostalCode,BillingState,Credit_Limit__c,CurrencyIsoCode,Description,Email__c,ERP_ID__c,BillingAddress,
                                 Group_Type__c,Name,Outstanding_Balance__c,OwnerId,SAP_Consolidation_Id__c,Payment_Delivery_Consolidation__c,Payment_Terms__c,
                                 Phone,Prepaid_Amount__c,Pull_from_SAP__c,Push_to_SAP__c,ShippingCity,ShippingCountry,ShippingPostalCode,ShippingState,
                                 Website,AddressID__c
                                 From Account
                                 WHERE Id IN : records];
                    
                } catch (DmlException e) {
                    System.debug('Error Upserting acccounts ========'+e);
                }
                results.put('accounts',customers);    
            }            
        }
        else if(dataType=='contacts')
        {
            
            list<Contact> contacts = new list<Contact>();
            
            map<string,list<Contact>> postedContacts = (map<string,list<Contact>>) System.JSON.deserialize(receivedData, map<string,list<Contact>>.class);           
            try {
                //check on the code upsert doest have external Id
                for(Contact cont:postedContacts.get('contacts'))
                {
                    cont.Unique_Identifier__c = cont.Account_Number__c+cont.LastName.replaceAll(' ','');
                }
                upsertResults = Database.upsert(postedContacts.get('contacts'),Contact.Unique_Identifier__c);
                
                list<string> records = new list<string>();
                for(Database.UpsertResult result: upsertResults){
                    if(result.isSuccess()){
                        records.add(result.getId());
                    }
                }              
                
                //fetch all contacts that have just been upserted
                contacts = [Select Id,AccountId,Account_Number__c,Birthdate,Department,Email,Fax,FirstName,LastName,MailingCity,MailingCountry,MailingPostalCode,
                            MailingState,MailingStreet,MobilePhone,Phone,Push_to_SAP__c,Pull_from_SAP__c,Title 
                            From Contact WHERE Id IN: records AND AccountId != '' AND AccountId != null];
                
            } catch (DmlException e) {
                System.debug(e);
            }
            
            results.put('contacts',contacts);    
            
        }
        else if(dataType=='priceList')
        {
            
            list<SAP_Pricelist__c> priceList = new list<SAP_Pricelist__c>();
            
            map<string,list<SAP_Pricelist__c>> postedpriceList = (map<string,list<SAP_Pricelist__c>>) System.JSON.deserialize(receivedData, map<string,list<SAP_Pricelist__c>>.class);           
            
            try {
                
                 
                Schema.SObjectField erp_id  = SAP_Pricelist__c.Fields.Unique_Identifier__c;
                
                upsertResults = Database.upsert(postedpriceList.get('priceList'), erp_id,false);
                
                list<string> records = new list<string>();
                for(Database.UpsertResult result: upsertResults){
                    if(result.isSuccess()){
                        records.add(result.getId());
                    }
                }              
                
                //fetch all priceList that have just been upserted               
                priceList = [Select Id,CustomerCode__c,ProductCode__c,UnitPrice__c,CurrencyIsoCode,isActive__c,Auto_Id__c
                             From SAP_Pricelist__c WHERE Id IN: records];
                
            } catch (DmlException e) {
                System.debug(e);
            }
            
            results.put('priceList',priceList);   
            
        }
        else if(dataType=='products')
        {
            
            list<Product2> products = new list<Product2>();
            
            map<string,list<Product2>> postedProducts = (map<string,list<Product2>>) System.JSON.deserialize(receivedData, map<string,list<Product2>>.class);
            system.debug('=======================================>Product '+postedProducts);
            try {
                if(!postedProducts.isEmpty())
                {
                    list<Product2> productList = new list<Product2>();
                    for(Product2 prod:postedProducts.get('products'))
                    {
                        prod.Flower_code__c = prod.ProductCode;
                        productList.add(prod);
                    }
                    system.debug('=======================================>FLower Code '+productList);
                    upsertResults = Database.upsert(productList, Product2.Flower_Code__c, false);
                    system.debug('=======================================>Product Upsert '+upsertResults);
                    list<string> records = new list<string>();
                    //Set to capture upsert product Id. Amended Section
                    set<Id> productId = new set<Id>();
                    for(Database.UpsertResult result: upsertResults){
                        if(result.isSuccess()){
                            records.add(result.getId());
                            //Amended section;
                            productId.add(result.getId());
                        }
                    }               
                    
                    //fetch all products that have just been upserted
                    products = [Select Breeder__c,Classification__c,Color__c,Family,Auto_Id__c,IsActive,Name,ProductCode,Pull_from_SAP__c,Push_to_SAP__c 
                                From Product2 WHERE Id IN: records];
                }
                
            } catch (DmlException e) {
                
                System.debug(e);    
                
            }
            system.debug('=======================================>Product Upsert '+upsertResults);
            results.put('products',products);
            
        }
        else if(dataType=='productsChildren')
        {
            
            list<Farm_Variety__c> productsChildren = new list<Farm_Variety__c>();
            
            map<string,list<Farm_Variety__c>> postedProducts = (map<string,list<Farm_Variety__c>>) System.JSON.deserialize(receivedData, map<string,list<Farm_Variety__c>>.class);
            
            try {
                list<Farm_Variety__c> upsertFarmVariety =  new list<Farm_Variety__c>();
                if(!postedProducts.isEmpty())
                {
                    for(Farm_Variety__c frmProd:postedProducts.get('productsChildren'))
                    {
                        if(frmProd.Farm__c.contains('EFL'))
                        {
                            frmProd.Unique_Identifier__c = frmProd.Flower_Code__c+'Equator';
                            
                        }
                        else if(frmProd.Farm__c.contains('AKL'))
                        {
                            frmProd.Unique_Identifier__c = frmProd.Flower_Code__c+'Agriflora';
                        }
                        else if(frmProd.Farm__c.contains('MFKL'))
                        {
                            frmProd.Unique_Identifier__c = frmProd.Flower_Code__c+'Maasai';
                        }
                        upsertFarmVariety.add(frmProd);
                    }
                }
                system.debug('=============================================>upsertFarmVariety '+upsertFarmVariety);
                upsertResults = Database.upsert(upsertFarmVariety, Farm_Variety__c.Unique_Identifier__c, true);
                system.debug('=============================================>upsertResults '+upsertResults);
                list<string> records = new list<string>();
                for(Database.UpsertResult result: upsertResults){
                    if(result.isSuccess()){
                        records.add(result.getId());
                    }
                }
                
                //fetch all productsChildren that have just been upserted
                productsChildren = [Select Breeder__c,Auto_Id__c,Classification__c,Color__c,Consumable_Stock__c,Flower_Code__c,Family__c,Farm__c,Head_size__c,Is_Active__c,Length__c,Name                                                    
                                    From Farm_Variety__c WHERE Id IN: records];
                
            } catch (DmlException e) {
                System.debug(e);
            }
            
            results.put('productsChildren',productsChildren);
            
        }
        else if(dataType=='warehouses')
        {
            
            list<Greenhouse__c> warehouses = new list<Greenhouse__c>();
            
            map<string,list<Greenhouse__c>> postedWarehouses = (map<string,list<Greenhouse__c>>) System.JSON.deserialize(receivedData, map<string,list<Greenhouse__c>>.class);
            try {
                
                upsertResults = Database.upsert(postedWarehouses.get('warehouses'));
                
                list<string> records = new list<string>();
                for(Database.UpsertResult result: upsertResults){
                    if(result.isSuccess()){
                        records.add(result.getId());
                    }
                }
                
                //fetch all warehouses that have just been upserted
                warehouses = [Select SAP_ID__c,Variety_Name__c,Farm__c,Warehouse_Code__c,Push_to_SAP__c,Pull_from_SAP__c,Auto_Id__c From Greenhouse__c WHERE Id IN: records];
                
            } catch (DmlException e) {
                System.debug(e);
            }
            results.put('warehouses',warehouses);                      
            
        } 
        else if(dataType=='packingLists')
        {
            
            list<Packing_List__c> packingLists = new list<Packing_List__c>();
            
            map<string,list<Packing_List__c>> postedpackingLists = (map<string,list<Packing_List__c>>) System.JSON.deserialize(receivedData, map<string,list<Packing_List__c>>.class);
            
            try {
                
                upsertResults = Database.upsert(postedpackingLists.get('packingLists'), Packing_List__c.Id, false);
                
                list<string> records = new list<string>();
                for(Database.UpsertResult result: upsertResults){
                    if(result.isSuccess()){
                        records.add(result.getId());
                    }
                }
                
                //fetch all packingLists that have just been upserted
                packingLists = [Select Id,Customer_Name__c,CreatedDate,Name,Invoice_No__c,Invoice__c,Farm__c, 
                                (Select Id,Flower_Code__c,Flower_Name__c,Quantity__c,List_Price__c  From Packing_List_Items__r)
                                from Packing_List__c 
                                WHERE Id IN: records ];
                
            } catch (DmlException e) {
                System.debug(e);
            }
            
            results.put('packingLists',packingLists);                      
            
        } 
        else if(dataType=='stock') 
        {
            
            list<Stock_Management__c> stock = new list<Stock_Management__c>();
            
            map<string,list<Stock_Management__c>> postedStock = (map<string,list<Stock_Management__c>>) System.JSON.deserialize(receivedData, map<string,list<Stock_Management__c>>.class);
            try {
                
                upsertResults = Database.upsert(postedStock.get('stock'), Stock_Management__c.Unique_Identifier__c, false);
                
                list<string> records = new list<string>();
                for(Database.UpsertResult result: upsertResults){
                    if(result.isSuccess()){
                        records.add(result.getId());
                    }
                }
                
                //fetch all stock that have just been upserted
                stock = [Select Auto_Id__c,Flower_Code__c,Name,Warehouse__c,Quantity__c,Farm_Code__c,Farm__c From Stock_Management__c WHERE Id IN: records];
                
            } catch (DmlException e) {
                System.debug(e);
            }
            results.put('stock',stock);                          
            
        }          
        return results;       
    }   
}