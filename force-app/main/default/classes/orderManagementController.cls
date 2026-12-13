public without sharing class orderManagementController {
    
    /**
* @description: Method To return NameSpace,
* @param: None
* @return: None.
**/
    public static String getNamespacePrefix() {
        Integer indexOfToken = -1;
        String namespace = '';
        for (Schema.SObjectType type : Schema.getGlobalDescribe().values()) {
            String sobjName = String.valueOf(type);
            if (null != sobjName) {
                indexOfToken = sobjName.indexOf('YourOrgCustomObject');
            }//if
            if (indexOfToken != -1) {
                namespace = sobjName.substring(0, indexOfToken);
                break;
            }//if
        }//for
        return namespace;
    }//getNamespacePrefix
    
    /**
* @description method to get the Organization Details
* @param None
* @return Organization
*/
    public static Organization getOrganizationDetails()
    {
        
        Organization   orgDetails = [SELECT
                                     id, 
                                     name, 
                                     InstanceName, 
                                     IsSandbox, 
                                     OrganizationType
                                     FROM
                                     Organization
                                     limit 1];
        return orgDetails;
        
    }
    @AuraEnabled
    public static Opportunity getOpportunity(Id OppId)
    {
        Opportunity opp = [SELECT Id, Name, AccountId,Account.ERP_ID__c,Amount,Consignment_Number__c,Delivery_Date__c,Schedule__c,Frequency__c,PO_Number__c,  S_Number__c,StageName,	Additional_Delivery_Information__c,
                           Frequency_Option__c,Lastcreateddayschedule__c,Schedule_End_Date__c,Schedule_Start_Date__c ,Freight_Agent__c, Type_of_Order__c,Shipping_Date__c
                           FROM Opportunity where Id =:OppId]; 
        return opp;
    }
    @AuraEnabled
    public static list<OpportunityLineItem> getOpportunityProduct(Id OpportunityId)
    {
        list<OpportunityLineItem> oppProd = [SELECT Id, Boxes__c, Bunches__c,Bunching__c,Headsize__c,Length__c,ListPrice,OpportunityId,Box_Type__c,Box_Type__r.Name,Pack_rates__c,Description,
                                             Flower_Food__c,Flower_Food__r.Name,Sleeve_Type__c,Sleeve_Type__r.Name,Tags__c,Tags__r.Name,Mixed_Rainbow_Qty__c,
                                             Product2Id,ProductCode,Quantity,UnitPrice,UOM__c,PricebookEntryId,PricebookEntry.Product2.Name,PricebookEntry.Product2.Current_Stock__c,Mix_Box_No__c,
                                             Number_Of_Boxes__c,Number_Of_Boxes__r.Boxes__c,Bunch_Number__c,isRainbow__c,isMixed__c,isMixedRainbow__c
                                             FROM OpportunityLineItem where OpportunityId =:OpportunityId]; 
        
        return oppProd;
    }
    @AuraEnabled
    public static Opportunity updateOpportunity(Opportunity opp)
    {
        system.debug('NNNNNNNNNNNNNNNNNNNNNNNNNNNNNN'+opp);
        Opportunity oppDetails = opp;
        try
        {
            update oppDetails;
        }
        catch(DMLException ex)
        {
            
            return null;
        }
        
        return oppDetails;
    }
    @AuraEnabled
    public static list<Original_Order__c> createOriginalOrder(list<Original_Order__c> originalDetails, String orderType)
    {
        map<string, list<Original_Order__c>> orignalOrderMap=new map<string, list<Original_Order__c>>();
        map<string, list<Original_Order__c>> orignalOrdMap=new map<string, list<Original_Order__c>>();
        map<string, Id> mapWareHouse = new  map<string, Id>();
        map<Id, Id> mapFlowerVariety = new  map<Id, Id>();
        list<Inventory__c> inventris = new list<Inventory__c>();
        set<String> frms=new set<String>();
        set<Id> flowerId =new set<Id>();
        for(Original_Order__c oo:originalDetails)
        {
            if(oo.Flower_Food__c!=null)
            {
                flowerId.add(oo.Flower_Food__c);
            }
            if(oo.Sleeve_Type__c!=null)
            {
                flowerId.add(oo.Sleeve_Type__c);
            }
            if(oo.Box_Type__c!=null)
            {
                flowerId.add(oo.Box_Type__c);
            }
            flowerId.add(oo.Product__c);
            
        }
        for(Flower_Variety__c fv:[SELECT Id, Product__c FROM Flower_Variety__c where Product__c in:flowerId  ])
        {
            mapFlowerVariety.put(fv.Product__c, fv.id);
        }
        for(String frm:getOrderProdFarm())
        {
            frms.add(frm);
            if(orignalOrderMap.get(frm)==null)
            {
                orignalOrderMap.put(frm, new list<Original_Order__c>());
            }
            orignalOrderMap.get(frm).addALL(originalDetails);
        }
        for(Warehouse__c wh:[SELECT Id,Farm__c, Type__c, Warehouse_Code__c, Name FROM Warehouse__c WHERE Type__c = 'Cold Store' AND Farm__c in :frms  ])
        {
            mapWareHouse.put(wh.Farm__c,wh.Id);
        }
        for(String frm:getOrderProdFarm())
        {
            for(Original_Order__c origOrd: orignalOrderMap.get(frm) )
            {
                /*Inventory__c invnt = new Inventory__c();
                invnt.Farm__c = frm;
                invnt.Flower_Variety__c = mapFlowerVariety.get(origOrd.Productid__c);
                invnt.Product__c=origOrd.Productid__c;
                invnt.Warehouse__c = mapWareHouse.get(frm);
                invnt.Type__c = 'Cold Store';
                invnt.Inventory_Identifier__c = origOrd.Productid__c+'_'+frm+'_Cold Store';
                inventris.add(invnt);*/
            }
        }
        list<Original_Order__c> orgOrdr=new list<Original_Order__c>();
        //
        //orgOrdr.addAll(originalDetails);
        try
        {
          
            
            for(Original_Order__c oro:originalDetails)
            {
                if(mapFlowerVariety.containsKey(oro.Flower_Food__c))
                {
                    oro.Flower_Food__c = mapFlowerVariety.get(oro.Flower_Food__c);
                }
                if(mapFlowerVariety.containsKey(oro.Sleeve_Type__c))
                {
                    oro.Sleeve_Type__c = mapFlowerVariety.get(oro.Sleeve_Type__c);
                }
                if(mapFlowerVariety.containsKey(oro.Box_Type__c))
                {
                    oro.Box_Type__c = mapFlowerVariety.get(oro.Box_Type__c);
                }
                if(mapFlowerVariety.containsKey(oro.Productid__c))
                {
                    oro.Flower_Variety__c = mapFlowerVariety.get(oro.Productid__c);
                }
                orgOrdr.add(oro);
            }
            system.debug('GGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG'+orgOrdr);
            
            Schema.SObjectField f = Original_Order__c.Fields.Opportunity_Product_Id__c;
            Database.UpsertResult [] cr = Database.upsert(orgOrdr , f, false);
            system.debug('GGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG'+cr);
            
        }
        catch(DMLException ex)
        {
            
            return null;
        }
        
        return orgOrdr;
    }
    @AuraEnabled
    public static Order__c updateOrder(Order__c orderDetails)
    {
        Order__c ordr = orderDetails;
        list<Order__c> orderDtls= new list<Order__c>();
        orderDtls.add(ordr);
        try
        {
            
            update ordr;
        }
        catch(DMLException ex)
        {
            
            return null;
        }
        
        return ordr;
    }
    @AuraEnabled
    public static Order__c createOrder(Order__c orderDetails)
    {
        list<Order__c> orderDtls= new list<Order__c>();
        orderDtls.add(orderDetails);
        try
        {
            Schema.SObjectField f = Order__c.Fields.OpportunityId__c;
            Database.UpsertResult [] cr = Database.upsert(orderDtls , f, false);
            
        }
        catch(DMLException ex)
        {
            
            return null;
        }
        
        return orderDetails;
    }
    @AuraEnabled
    public static list<Order_Product__c> updateOrderProducts(list<Order_Product__c> orderProds, String orderId)
    {
        try
        {
            set<Order_Product__c> allOrderProds = new set<Order_Product__c>();
            set<Order_Product__c> updateOrderProds = new set<Order_Product__c>();
            /* list<Attachment> JsonString = [select Id,Body,ContentType,ParentID from Attachment where ParentID =:orderId and ContentType = 'application/json' limit 1];
            if(JsonString.size()>0)
            {
            map<String,set<Order_Product__c>> mapOrderProduct =new map<String,set<Order_Product__c>>();
            set<Order_Product__c> orderProducts = (set<Order_Product__c>)JSON.deserialize(JsonString[0].Body.toString(), set<Order_Product__c>.class); 
            for(Order_Product__c ordprd:orderProducts)
            {
            if(mapOrderProduct.get(ordprd.Product_UniqueId__c)==null)
            {
            mapOrderProduct.put(ordprd.Product_UniqueId__c, new set<Order_Product__c>());
            }
            mapOrderProduct.get(ordprd.Product_UniqueId__c).add(ordprd);
            }
            for(Order_Product__c op2:orderProds)
            {
            if(mapOrderProduct.containsKey(op2.Product_UniqueId__c))
            {
            for(Order_Product__c op:mapOrderProduct.get(op2.Product_UniqueId__c))
            {
            op.Quantity__c = op2.Quantity__c;
            op.Boxes__c = op2.Boxes__c;
            op.Id = op2.Id;
            }
            }
            
            }
            
            for(String opId:mapOrderProduct.keySet())
            {
            for(Order_Product__c op:mapOrderProduct.get(opId))
            {
            updateOrderProds.add(op);
            }
            }


            Attachment attach = new Attachment(); //Make an attachment
            attach.Name =orderId+'.json';  
            attach.Body = Blob.valueOf(JSON.serializePretty(updateOrderProds));
            attach.ContentType= 'application/json'; 
            attach.ParentID = orderId;
            attach.Id=JsonString[0].Id;
            update attach;
            
            }
            else
            {
            Attachment attach = new Attachment(); //Make an attachment
            attach.Name =orderId+'.json';  
            attach.Body = Blob.valueOf(JSON.serializePretty(orderProds));
            attach.ContentType= 'application/json'; 
            attach.ParentID = orderId;
            insert attach;
            }*/
            
            
            
            list<Order_Product__c> OrderProducts = new list<Order_Product__c>();
            for(Order_Product__c ordProd:orderProds)
            {
                //ordProd.Farm_Quantity__c = ordProd.Quantity__c;
                ordProd.Boxes__c = null;
                if(ordProd.Quantity__c ==0)
                {
                    ordProd.Not_Assigned__c = true;
                }
                else
                {
                    ordProd.Not_Assigned__c = false;
                }
                if( ordProd.Farm_Quantity__c!=null &&  ordProd.Farm_Quantity__c!=ordProd.Quantity__c)
                {
                    ordProd.Farm_Quantity__c=null;
                    ordprod.Status__c = null;
                }
                
                OrderProducts.add(ordProd);
            }
            update OrderProducts;
            
        }
        catch(DMLException ex)
        {
            
            return null;
        }
        
        return orderProds;
    }
    
    @AuraEnabled
    public static list<Order_Product__c> createOrderProducts(list<Order_Product__c> orderProds, String orderId,String DeliveryDate)
    {
        system.debug('OrderProduct=============================================>'+orderProds);
        list<Order_Product__c> ordrpds = new list<Order_Product__c>();
        set<Id> prodId= new set<Id>();
        set<Id> forecstInv = new set<Id>();
        map<string,Id> mapInventory = new map<string,Id>();
        map<string,Id> mapInventory2 = new map<string,Id>();
        map<Id,list<stock_In__c>> mapStockin= new map<Id,list<stock_In__c>>();
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        list<stock_In__c> stckin = new list<stock_In__c>();
        try
        {
            list<Order_Product__c> ordrpdsUpsert = new list<Order_Product__c>();
            set<String> farmRoles=new set<String>();
            set<String> farmNames=new set<String>();
            map<String,Id> mapOrderFarm = new map<String,Id>();
            map<String,list<Order_Product__c>> maporderProd =  new map<String,list<Order_Product__c>>();
            for(Order_Product__c ordProd:orderProds)
            {
                
                forecstInv.add(ordProd.Forecast_Inventory__c);
                if(ordProd.Quantity__c>0)
                {
                    if(maporderProd.get(ordProd.Farm__c)==null)
                    {
                        maporderProd.put(ordProd.Farm__c, new list<Order_Product__c>());
                    }
                    maporderProd.get(ordProd.Farm__c).add(ordProd);
                    farmNames.add(ordProd.Farm__c);
                    mapOrderFarm.put(ordProd.Farm__c, ordProd.Order__c);
                    farmRoles.add(ordProd.Farm__c+' Marketing');
                }
                if(ordProd.Product__c!=null)
                {
                    prodId.add(ordProd.Product__c);
                }
                
            }
            map<Id,Id> mapFlowerVariety = new map<Id,Id>();
            for(Flower_Variety__c fv:[SELECT Id, Product__c FROM Flower_Variety__c where Product__c in:prodId and Is_Active__c = true])
            {
                mapFlowerVariety.put(fv.Product__c, fv.id);
            }
            
            for(stock_In__c skn:[SELECT Id,Product__c, Farm__c, HQ_Reserved_Quantity__c,Reserved_Quantity__c,Available_Qauntity__c,Inventory__c FROM stock_In__c 
                                 WHERE Inventory__c in:forecstInv AND Inventory__r.Type__c = 'Forecasting'  AND Forecast_Date__c =: Date.valueOf(DeliveryDate) ])
            {
                if(mapStockin.get(skn.Inventory__c)==null)
                {
                    mapStockin.put(skn.Inventory__c, new list<stock_In__c>());
                }
                mapStockin.get(skn.Inventory__c).add(skn);
            }
            for(Inventory__c inventories:[SELECT Id, Farm__c, Flower_Variety__c,Product__c,Reserved_Quantity__c,Available_Quantity__c FROM Inventory__c WHERE Product__c in :prodId AND Type__c = 'Cold Store' AND Farm__c =: farm])
            {
                /*if(mapInventory.get(inventories.Farm__c+'_'+inventories.Flower_Variety__c)==null)
                {
                mapInventory.put(inventories.Farm__c+'_'+inventories.Flower_Variety__c, new list<Inventory__c>());
                }*/
                system.debug('=============================>inventories'+inventories);
                mapInventory.put(inventories.Farm__c+inventories.Flower_Variety__c,inventories.Id);
                mapInventory2.put(inventories.Farm__c+inventories.Product__c,inventories.Id);
            }
            for(Order_Product__c ordProd:orderProds)
            {
                if(mapStockin.containskey(ordProd.Forecast_Inventory__c))
                {
                    for(stock_In__c stk:mapStockin.get(ordProd.Forecast_Inventory__c))
                    {
                        ordProd.Forecast_Stock_in__c = stk.Id;
                    }
                }
                
                if(mapInventory.containsKey(ordProd.Farm__c+ordProd.Flower_Variety__c))
                {
                    system.debug('=============================>inventories'+mapInventory.get(ordProd.Farm__c+ordProd.Flower_Variety__c));
                    ordProd.Inventory__c =mapInventory.get(ordProd.Farm__c+ordProd.Flower_Variety__c);
                    if(ordProd.Quantity__c ==0)
                    {
                        ordProd.Not_Assigned__c = true;
                    }
                    else
                    {
                        ordProd.Not_Assigned__c = false;
                    }
                    
                    //ordProd.Boxes__c = null;
                    //prodId.add(ordProd.Productid__c);
                    
                }
                else
                {
                    if(mapInventory2.containsKey(ordProd.Farm__c+ordProd.Product__c))
                    {
                        ordProd.Inventory__c =mapInventory2.get(ordProd.Farm__c+ordProd.Product__c);
                        if(ordProd.Quantity__c ==0)
                        {
                            ordProd.Not_Assigned__c = true;
                        }
                        else
                        {
                            ordProd.Not_Assigned__c = false;
                        }
                    }
                }
                if(ordProd.Farm_Quantity__c!=null &&  ordProd.Farm_Quantity__c < ordProd.Quantity__c)
                {
                    //ordProd.Farm_Quantity__c=null;
                    //ordprod.Status__c = null;
                }
                if(mapFlowerVariety.containsKey(ordProd.Product__c))
                {
                    ordProd.Flower_Variety__c = mapFlowerVariety.get(ordProd.Product__c);
                }
                ordrpdsUpsert.add(ordProd); 
                
            } 
            
            map<string,String> mapFarmMarketing = new map<string,String>();
            set<Id> roleId=new set<Id>();
            for(UserRole usrrl: [SELECT Id,Name  FROM UserRole WHERE Name in :farmRoles])
            {
                roleId.add(usrrl.Id);
            }
            system.debug('EEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEE'+roleId);
            
            for(User usr:[Select Id, Farm__c,UserRoleId,Email From User Where UserRoleId in : roleId ])
            {
                mapFarmMarketing.put(usr.Farm__c, usr.email);
            }
            system.debug('EEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEE'+mapFarmMarketing);
            list<String> emailAddress = new list<String>();
            list<String> emailCcAddress = new list<String>();
            set<String> setemailAddress = new set<String>();
            set<String> setemailCcAddress = new set<String>();
            List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
            for(Order__c ord :[SELECT Id,OwnerId,Owner.Name,Name,Owner.email,Special_Instruction__c FROM Order__c WHERE Id =: orderId])
            {
                for(String frm:farmNames)
                {
                    if(mapOrderFarm.containsKey(frm))
                    {
                        // if(ord.Owner.Email!=null)
                        // {
                        //     setemailAddress.add(ord.Owner.Email);
                        // }
                        setemailAddress.add('kkerich@sianflowers.co.ke1');

                        // setemailAddress.add('mmuchai@blueconsulting.co.ke');
                        string msg='Dear Farm Manager, <br />'+
                            'The following Order: '+ord.Name+' has been assigned to your farm.';
                        String prodRecords = '<table border="1"><thead><tr><th>Farm</th><th>Variety</th><th>Stem Quantity</th><th>Specification</th></tr></thead><tbody>';
                        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                        for(Order_Product__c ordProd:maporderProd.get(frm))
                        {
                            system.debug('EEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEE'+mapFarmMarketing);
                            if(mapFarmMarketing.containsKey(ordProd.Farm__c))
                            {
                                // setemailCcAddress.add(mapFarmMarketing.get(ordProd.Farm__c));
                            }
                            
                            prodRecords += '<tr><td>'+ordProd.Farm__c+'</td><td>'+ordProd.Name+'</td><td>'+ordProd.Quantity__c+'</td><td>'+ordProd.Description__c+'</td></tr>';
                        }
                        msg +=prodRecords;
                        msg +='</tbody></table>'+
                            'Click on the below link to confirm the order.<br />'+
                            'Link: <a href="https://sianroses.lightning.force.com/lightning/n/Farm_Orders?Id='+ord.Id+'">Order Management</a>';
                        emailAddress.addAll(setemailAddress);
                        emailCcAddress.addAll(setemailCcAddress);
                        mail.setSubject('Assigned Order Notification for '+ord.Name);
                        mail.setHtmlBody(msg);
                        mail.setToAddresses(emailAddress);
                        mail.setCcAddresses(emailCcAddress);
                        allmsg.add(mail);
                        // EMAIL_DISABLED
                        if(false) {
                        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
                        }
                    }
                    
                }
                
            }
            
            //Messaging.sendEmail(allmsg,true); 
            
            //Schema.SObjectField f = Order_Product__c.Fields.Product_UniqueId__c;
            Database.UpsertResult [] cr = Database.upsert(ordrpdsUpsert);
            set<String> issuccessResultIds = new set<String>();
            /*for(Database.UpsertResult upRest:cr)
{
issuccessResultIds.add(upRest.getId());
}
if(issuccessResultIds.isEmpty())
{
Database.UpsertResult [] reupsert = Database.upsert(ordrpdsUpsert);
system.debug('FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF'+reupsert);
}
system.debug('FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF'+cr);*/
        }
        catch(DMLException ex)
        {
            
            return null;
        }
        
        return orderProds;
    }
    /* @AuraEnabled
    public static list<General_Order_Product__c> createGeneralOrderProducts(list<General_Order_Product__c> orderProds, String orderId)
    {
    
    try
    {
    list<General_Order_Product__c> ordrpdsUpsert = new list<General_Order_Product__c>();
    for(General_Order_Product__c ordProd:orderProds)
    {
    //ordProd.Farm_Quantity__c = ordProd.Quantity__c ;
    ordrpdsUpsert.add(ordProd); 
    }
    
    Schema.SObjectField f = General_Order_Product__c.Fields.Product_UniqueId__c;
    Database.UpsertResult [] cr = Database.upsert(ordrpdsUpsert , f, false);
    
    }
    catch(DMLException ex)
    {
    
    return null;
    }
    
    return orderProds;
    }*/
    @AuraEnabled
    public static list<Original_Order__c> getOriginalOrderProduct(String oppId)
    {
        list<Original_Order__c> originalorder=[SELECT Id, Name,Boxes__c,Bunches__c, Bunching__c,Length__c,Headsize__c,Box_Type__c,Box_Type__r.Name,Mixed_Rainbow_Qty__c,Farm_Quantity__c,Status__c,isMixedRainbow__c,Description__c,
                                               Opportunity__c,OpportunityId__c,Opportunity_Product_Id__c,ProductId__c,Flower_Food__c,Flower_Food__r.Name,Tags__c,Tags__r.Name,Sleeve_Type__c,Sleeve_Type__r.Name,Mix_Box_No__c,
                                               Pack_rates__c,Quantity__c,UOM__c,UnitPrice__c,Current_Stock__c,Product__c,Flower_Variety__c,Number_Of_Boxes__c,Number_Of_Boxes__r.Boxes__c,Bunch_Number__c,isRainbow__c,isMixed__c
                                               FROM Original_Order__c WHERE Opportunity__c=:oppId  ];
        return originalorder;
    }
    @AuraEnabled
    public static list<wrapOrderProd>  getOrderProduct(String orderId, String productName, String OpportunityId, String DeliveryDate)
    {
        //map<string, list<Order_Product__c>>
        set<Id> prodId= new set<Id>();
        set<String> flowerNames = new set<String>();
        list<wrapOrderProd> orderProdWrapper = new list<wrapOrderProd>();
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        map<string,decimal> mapForcastQty=new map<string,decimal>();
        map<string,decimal> mapStockQty=new map<string,decimal>();
        map<string,decimal> mapWarmStockQty=new map<string,decimal>();
        map<string,decimal> mapMaxLengthStockQty=new map<string,decimal>();
        map<string,decimal> mapMaxLengthForcatQty=new map<string,decimal>();
        map<string,decimal> mapMaxLengthForecstStockQty=new map<string,decimal>();
        map<string,list<Inventory__c>> mapInventory = new map<string,list<Inventory__c>>();
        map<string,list<Inventory__c>> mapForecastInventory = new map<string,list<Inventory__c>>();
        map<string, list<Order_Product__c>> orderProdMap=new map<string, list<Order_Product__c>>();
        map<string, list<Order_Product__c>> orderProdOutputMap=new map<string, list<Order_Product__c>>();
        map<string, map<string,list<Order_Product__c>>> orderProdOutputAllMap=new map<string, map<string,list<Order_Product__c>>>();
        /*list<Order_Product__c> orderProducts=[SELECT Id,Name,Boxes__c,Bunches__c, Bunching__c,Farm__c,Length__c,Headsize__c,
        Pack_rates__c,Quantity__c,UOM__c,UnitPrice__c,Total_Stems__c,Order__c
        FROM Order_Product__c WHERE Order__c =:orderId AND Name  like : productName+'%']; */
        String queryString= 'SELECT Id,Name,Boxes__c,Bunches__c,    Bunching__c,Farm__c,Length__c,Headsize__c,Opportunity_Product_Id__c,ProductId__c,Box_Type__c,Mixed_Rainbow_Qty__c,Farm_Quantity__c,Status__c,Description__c,'+
            'Pack_rates__c,Quantity__c,UOM__c,UnitPrice__c,Total_Stems__c,Order__c,Opportunity__c,Current_Stock__c,Inventory__c,Forecast_Inventory__c,Not_Assigned__c,'+
            'Forecast_Inventory__r.Available_Quantity__c,Mix_Box_No__c,Product__c,Product__r.Default_Bucket_Size__c,Flower_Variety__c,Flower_Variety__r.Variety_Name__c,'+
            'Variety_Name__c,Flower_Length__c,Number_Of_Boxes__c,Number_Of_Boxes__r.Boxes__c,Bunch_Number__c,isRainbow__c,isMixed__c,isMixedRainbow__c '+
            'FROM Order_Product__c WHERE ';
        if(orderId !=null && orderId !='')
        {
            queryString +=' Order__c = \''+orderId+'\'';
        }
        /*if(OpportunityId !=null && OpportunityId !='')
        {
        queryString +=' Opportunity__c = \''+OpportunityId+'\'';
        }*/
        if(productName !=null && productName !='')
        {
            //queryString +=' AND Name LIKE \''+productName+'%\'';
        }
        
        //system.debug('BBBBBBBBBBBBBBBBBBBBBBBBBBBBBB'+Database.query(queryString));
        
        for(Order_Product__c ordProd:Database.query(queryString))
        {
            prodId.add(ordProd.Productid__c);
            if(ordProd.Product__r.Default_Bucket_Size__c!=null)
            {
                flowerNames.add(ordProd.Variety_Name__c+'%');
            }
            
            if(orderProdMap.get(ordProd.Farm__c)==null)
            {
                orderProdMap.put(ordProd.Farm__c, new list<Order_Product__c>());
            }
            orderProdMap.get(ordProd.Farm__c).add(ordProd);
        }
        system.debug('=============================>'+flowerNames);
       	for(AggregateResult stckIn:[SELECT Product__c,Product__r.Name Name, Farm__c,Flower_Variety__c,SUM(Overall_Available_Quantity__c) qty FROM Stock_in__c 
                                    WHERE Product__r.Name LIKE:flowerNames AND Flower_Length__c = 80 AND Inventory__r.Type__c = 'Cold Store'  AND (createddate = Last_N_Days:7 OR Extended_Shelf_Life__c = true)
                                   GROUP BY Product__c, Farm__c,Flower_Variety__c,Product__r.Name ])
        {
            String prodName = (String)stckIn.get('Name');
            String regex = '[0-9]{1,}|\\-';
            String variety = prodName.replaceAll(regex, '').trim();
            mapMaxLengthStockQty.put((String)stckIn.get('Farm__c')+'_'+variety,(Decimal)stckIn.get('qty'));
        }
        system.debug('=============================>'+mapMaxLengthStockQty);
        for(Inventory__c inventories:[SELECT Id, Farm__c, Flower_Variety__c,Product__c,Reserved_Quantity__c,Available_Quantity__c,Type__c FROM Inventory__c WHERE Product__c in :prodId AND Type__c = 'Cold Store' ])
        {
            if(mapInventory.get(inventories.Farm__c+'_'+inventories.Product__c)==null)
            {
                mapInventory.put(inventories.Farm__c+'_'+inventories.Product__c, new list<Inventory__c>());
            }
            mapInventory.get(inventories.Farm__c+'_'+inventories.Product__c).add(inventories);
        }
        set<id> invId = new set<id>();
        for(Inventory__c inventories:[SELECT Id, Farm__c, Flower_Variety__c,Product__c,Reserved_Quantity__c,Available_Quantity__c,Type__c FROM Inventory__c WHERE Product__c in :prodId AND Type__c = 'Forecasting'])
        {
            invId.add(inventories.Id);
            if(mapForecastInventory.get(inventories.Farm__c+'_'+inventories.Product__c)==null)
            {
                mapForecastInventory.put(inventories.Farm__c+'_'+inventories.Product__c, new list<Inventory__c>());
            }
            mapForecastInventory.get(inventories.Farm__c+'_'+inventories.Product__c).add(inventories);
        }
        //
        for(AggregateResult stckIn:[SELECT Product__c, Farm__c,Flower_Variety__c,SUM(Overall_Available_Quantity__c) qty FROM Stock_In__c 
                                    WHERE  Inventory__r.Type__c = 'Warm Room' AND Product__c in :prodId  AND Overall_Available_Quantity__c > 0 
                                    AND CreatedDate  = LAST_N_DAYS:7 
                                    GROUP BY Flower_Variety__c,Product__c, Farm__c
                                   ])
        {
            mapWarmStockQty.put((String)stckIn.get('Farm__c')+'_'+(Id)stckIn.get('Product__c'),(Decimal)stckIn.get('qty'));
        }
        // Cold store stock from the last 7 days, plus longer-lived varieties (Gypsophila: 10 days) still within their shelf life
        for(AggregateResult stckIn:[SELECT Product__c, Farm__c,Flower_Variety__c,SUM(Overall_Available_Quantity__c) qty FROM Stock_In__c
                                   			 WHERE Inventory__r.Type__c = 'Cold Store' AND Product__c in :prodId  AND Overall_Available_Quantity__c > 0 AND (CreatedDate  = LAST_N_DAYS:7 OR Extended_Shelf_Life__c = true)
                                    		 GROUP BY Flower_Variety__c,Product__c, Farm__c
                                   ])
        {
             mapStockQty.put((String)stckIn.get('Farm__c')+'_'+(Id)stckIn.get('Product__c'),(Decimal)stckIn.get('qty'));
        }
        for(stock_In__c skn:[SELECT Product__c, Farm__c, HQ_Reserved_Quantity__c,Variety__c,Reserved_Quantity__c,Available_Qauntity__c,HQ_Available_Quantity__c FROM stock_In__c 
                             WHERE Product__r.Name LIke:flowerNames AND Flower_Length__c = 80 AND Inventory__r.Type__c = 'Forecasting'  AND Forecast_Date__c =: Date.valueOf(DeliveryDate) ])
        {
            mapMaxLengthForcatQty.put(skn.Farm__c+'_'+skn.Variety__c,skn.HQ_Available_Quantity__c);
        }
        system.debug('=======================>'+mapMaxLengthForcatQty);
        for(stock_In__c skn:[SELECT Product__c, Farm__c, HQ_Reserved_Quantity__c,Reserved_Quantity__c,Available_Qauntity__c,HQ_Available_Quantity__c FROM stock_In__c 
                             WHERE Inventory__c in:invId AND Inventory__r.Type__c = 'Forecasting'  AND Forecast_Date__c =: Date.valueOf(DeliveryDate) ])
        {
            mapForcastQty.put(skn.Farm__c+'_'+skn.Product__c,skn.HQ_Available_Quantity__c);
        }
        /*for(AggregateResult  ar: [SELECT Product__c, Farm__c, sum(Remaining_Allocated_Quantity__c) stock FROM stock_In__c WHERE Inventory__c in:invId AND Inventory__r.Type__c = 'Forecasting' AND Farm__C =: farm AND  Forecast_Volume__r.Week__c =: weekOfMonth( Date.valueOf(DeliveryDate) )  GROUP BY Farm__c, Product__c  ])
        {
        // mapForcastQty.put((String)ar.get('Farm__c')+'_'+(String)ar.get('Product__c'),(Decimal)ar.get('stock'));
        }*/
        for(String frm:getOrderProdFarm())
        {
            if(orderProdMap.containsKey(frm))
            {
                for(Order_Product__c orderProd:orderProdMap.get(frm))
                {
                    if(mapInventory.containsKey(frm+'_'+orderProd.Productid__c))
                    { 
                        for(Inventory__c inv:mapInventory.get(frm+'_'+orderProd.Productid__c))
                        {
                            //mapStockQty.put(frm+'_'+orderProd.Productid__c,inv.Available_Quantity__c);
                            //orderProd.Current_Stock__c = inv.Available_Quantity__c;
                            orderProd.Inventory__c =inv.Id;
                        }
                    }
                    if(mapForecastInventory.containsKey(frm+'_'+orderProd.Productid__c))
                    {
                        for(Inventory__c inv:mapForecastInventory.get(frm+'_'+orderProd.Productid__c))
                        {
                            //orderProd.Forecast_Inventory__r.Available_Quantity__c= inv.Available_Quantity__c;
                            orderProd.Forecast_Inventory__c =inv.Id;
                        }
                    }
                    
                    if(orderProdOutputMap.get(frm)==null)
                    {
                        orderProdOutputMap.put(frm, new list<Order_Product__c>());
                    }
                    Decimal totalStock = 0;
                    Decimal totalForecastStck = 0;
                    /*if(orderProd.Product__r.Default_Bucket_Size__c!=null)
                    {
                        if(orderProd.Flower_Length__c < 80)
                        {
                            totalStock = mapStockQty.get(frm+'_'+orderProd.Productid__c);  
                            system.debug('=======================>'+frm+'_'+orderProd.Variety_Name__c);
                            totalStock = totalStock + (mapMaxLengthStockQty.get(frm+'_'+orderProd.Variety_Name__c)!=null ? mapMaxLengthStockQty.get(frm+'_'+orderProd.Variety_Name__c) : 0) ;
                            totalForecastStck = mapForcastQty.get(frm+'_'+orderProd.Productid__c) !=null ? mapForcastQty.get(frm+'_'+orderProd.Productid__c):0;
                            system.debug('=======================>'+totalForecastStck +' ' +frm+'_'+orderProd.Variety_Name__c);
                            system.debug('=======================>'+mapMaxLengthForcatQty);
                            totalForecastStck = totalForecastStck + (mapMaxLengthForcatQty.get(frm+'_'+orderProd.Variety_Name__c) !=null ? mapMaxLengthForcatQty.get(frm+'_'+orderProd.Variety_Name__c) : 0);
                        }
                        else
                        {
                            totalStock = mapStockQty.get(frm+'_'+orderProd.Productid__c) !=null ? mapStockQty.get(frm+'_'+orderProd.Productid__c) : 0;   
                            totalForecastStck = mapForcastQty.get(frm+'_'+orderProd.Productid__c) !=null ? mapForcastQty.get(frm+'_'+orderProd.Productid__c) : 0;
                        }           
                    }
                    else
                    {*/
                    totalStock = mapStockQty.get(frm+'_'+orderProd.Productid__c) !=null ? mapStockQty.get(frm+'_'+orderProd.Productid__c) : 0;
                    if(mapWarmStockQty.containsKey(frm+'_'+orderProd.Productid__c))
                    {
                        totalStock = totalStock + mapWarmStockQty.get(frm+'_'+orderProd.Productid__c);
                    }
                    
                    totalForecastStck = mapForcastQty.get(frm+'_'+orderProd.Productid__c) !=null ? mapForcastQty.get(frm+'_'+orderProd.Productid__c): 0;
                    //}
                    orderProdOutputMap.get(frm).add(orderProd);
                    system.debug('=======================>'+totalForecastStck);
                    orderProdWrapper.add(new wrapOrderProd(orderProd, orderProd.Name,frm,totalStock,totalForecastStck));
                    if(orderProdOutputAllMap.get(frm)==null)
                    {
                        orderProdOutputAllMap.put(frm, new  map<string,list<Order_Product__c>>());
                        if(orderProdOutputAllMap.get(frm).get(orderProd.Name)==null)
                        {
                            orderProdOutputAllMap.get(frm).put(orderProd.Name, new list<Order_Product__c>());
                        }
                        orderProdOutputAllMap.get(frm).get(orderProd.Name).add(orderProd);
                    }
                    
                }
                
            }
        }   
        system.debug('AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'+orderProdWrapper);
        return orderProdWrapper;
        //return orderProducts;
        
    }
    public class wrapOrderProd
    {
        @AuraEnabled public Order_Product__c OrderProd {get;set;}
        @AuraEnabled public string productName {get;set;}
        @AuraEnabled public string farm {get;set;}
        @AuraEnabled public String prodNameFarm {get;set;}
        @AuraEnabled public decimal availableForecastStock {get;set;}
        @AuraEnabled public decimal availableStock {get;set;}
        public wrapOrderProd(Order_Product__c OrdrPrd, String prodname, string frm, decimal stock, decimal forecastStock)
        {
            this.OrderProd = OrdrPrd;
            this.productName = prodname;
            this.farm=frm;
            this.prodNameFarm = OrdrPrd.Opportunity_Product_Id__c+'_'+prodname+'_'+frm;
            this.availableForecastStock = forecastStock;
            this.availableStock = stock;
        }
    }
    
    @AuraEnabled
    public static list<wrapOriginalOrder> getOriginalOrderProdPerFarm(String prodName, String OpportunityId, string typeOfOrder,String DeliveryDate)
    {
        system.debug('VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV'+prodName);
        
        //Name  like : prodName+'%' AND 
        list<wrapOriginalOrder>  originalOrderWrapper = new list<wrapOriginalOrder>();
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        set<Id> prodId= new set<Id>();
        map<string,list<Inventory__c>> mapInventory = new map<string,list<Inventory__c>>();
        map<string, list<Original_Order__c>> orignalOrderMap=new map<string, list<Original_Order__c>>();
        map<string, list<Original_Order__c>> orignalOrderOutputMap=new map<string, list<Original_Order__c>>();
        map<string, map<string,list<Original_Order__c>>> orignalOrderOutputAllMap=new map<string, map<string,list<Original_Order__c>>>();
        map<Id,String> productFarm = new map<Id,String>();
        set<Original_Order__c> origOrderset = new set<Original_Order__c>();
        list<Original_Order__c> origOrders = new list<Original_Order__c>();
        list<Original_Order__c> origOrderAll = new list<Original_Order__c>();
        map<String, Id> stockInventory= new map<String, Id>();
        map<String, Id> forecastInventory= new map<String, Id>();
        map<String, decimal> coldroomstock= new map<String, decimal>();
        map<String, decimal> forecaststock= new map<String, decimal>();
        list<Original_Order__c> originalorder=[SELECT Name,Boxes__c,Bunches__c, Bunching__c,Length__c,Headsize__c,Opportunity_Product_Id__c,Productid__c,Farm__c,Mixed_Rainbow_Qty__c,Farm_Quantity__c,Status__c,Description__c,
                                               Pack_rates__c,Quantity__c,UOM__c,UnitPrice__c,Opportunity__c,Box_Type__c,Current_Stock__c,Flower_Food__c,Sleeve_Type__c,Tags__c,Tags__r.Name,Mix_Box_No__c,Product__c,Flower_Variety__c,
                                               Number_Of_Boxes__c,Number_Of_Boxes__r.Boxes__c,Bunch_Number__c,isRainbow__c,isMixed__c,isMixedRainbow__c
                                               FROM Original_Order__c where  Opportunity__c =:OpportunityId AND Mixed_Created__c = false];
        for(Original_Order__c origOrd:originalorder)
        {
            prodId.add(origOrd.Productid__c);
        }
        for(Product2 prod:[SELECT Id,Farms__c FROM Product2 WHERE Id IN:prodId ])
        {
            productFarm.put(prod.Id,prod.Farms__c);
        }
        for(Inventory__c inventorycold:[SELECT Id, Farm__c, Flower_Variety__c,Product__c,Reserved_Quantity__c,Available_Quantity__c,Type__c FROM Inventory__c WHERE Product__c in :prodId AND Type__c='Cold Store' AND Available_Quantity__c >0 ])
        {
            coldroomstock.put(inventorycold.Product__c+'_'+inventorycold.Farm__c,inventorycold.Available_Quantity__c);
            stockInventory.put(inventorycold.Product__c+'_'+inventorycold.Farm__c,inventorycold.Id);
        }
        set<Id> invId = new set<Id>();
        for(Inventory__c inventories:[SELECT Id, Farm__c, Flower_Variety__c,Product__c,Reserved_Quantity__c,Available_Quantity__c,Type__c FROM Inventory__c WHERE Product__c in :prodId AND Type__c='Forecasting' ])
        {
            invId.add(inventories.Id);
            forecastInventory.put(inventories.Product__c+'_'+inventories.Farm__c,inventories.Id);
        }
        system.debug('================================>'+invId);
        system.debug('================================>'+DeliveryDate);
        for(stock_In__c skn:[SELECT Product__c, Farm__c, HQ_Reserved_Quantity__c,Reserved_Quantity__c,Available_Qauntity__c,HQ_Available_Quantity__c FROM stock_In__c 
                             WHERE Inventory__c in:invId AND Inventory__r.Type__c = 'Forecasting'  AND Forecast_Date__c =: Date.valueOf(DeliveryDate) ])
        {
            forecaststock.put(skn.Product__c+'_'+skn.Farm__c,skn.HQ_Available_Quantity__c);
        }
        
        /*for(AggregateResult  ar: [SELECT Product__c, Farm__c, sum(Remaining_Allocated_Quantity__c) stock FROM stock_In__c WHERE Inventory__c in:invId AND Inventory__r.Type__c = 'Forecasting' AND Forecast_Volume__r.Week__c =: weekOfMonth( Date.valueOf(DeliveryDate) )  GROUP BY Farm__c, Product__c  ])
        {
        forecaststock.put((String)ar.get('Product__c')+'_'+(String)ar.get('Farm__c'),(Decimal)ar.get('stock'));
        }*/
        for(String frm:getOrderProdFarm())
        {
            for(Original_Order__c origOrd:originalorder)
            {
                //originalOrderWrapper.add(new wrapOriginalOrder(origOrd,origOrd.Name,frm));
                
                Original_Order__c newOriginalOrder=new Original_Order__c();
                newOriginalOrder.Name = origOrd.Name;
                newOriginalOrder.Boxes__c = origOrd.Boxes__c;
                newOriginalOrder.Bunches__c = origOrd.Bunches__c;
                newOriginalOrder.Bunching__c = origOrd.Bunching__c;
                newOriginalOrder.Length__c = origOrd.Length__c;
                newOriginalOrder.Headsize__c = origOrd.Headsize__c;
                newOriginalOrder.Opportunity_Product_Id__c = origOrd.Opportunity_Product_Id__c;
                newOriginalOrder.Productid__c = origOrd.Productid__c;
                newOriginalOrder.Farm__c = frm;
                newOriginalOrder.Farm_Quantity__c = origOrd.Farm_Quantity__c;
                newOriginalOrder.Status__c = origOrd.Status__c;
                newOriginalOrder.Quantity__c = 0;
                newOriginalOrder.UOM__c= origOrd.UOM__c;
                newOriginalOrder.UnitPrice__c = origOrd.UnitPrice__c;
                newOriginalOrder.Opportunity__c = origOrd.Opportunity__c;
                newOriginalOrder.Box_Type__c= origOrd.Box_Type__c;
                newOriginalOrder.Pack_rates__c= origOrd.Pack_rates__c;
                newOriginalOrder.Current_Stock__c = origOrd.Current_Stock__c;
                newOriginalOrder.Flower_Food__c = origOrd.Flower_Food__c;
                newOriginalOrder.Sleeve_Type__c = origOrd.Sleeve_Type__c;
                newOriginalOrder.Mixed_Rainbow_Qty__c = origOrd.Mixed_Rainbow_Qty__c;
                newOriginalOrder.Mix_Box_No__c = origOrd.Mix_Box_No__c;
                newOriginalOrder.Number_Of_Boxes__c = origOrd.Number_Of_Boxes__c;
                newOriginalOrder.Bunch_Number__c = origOrd.Bunch_Number__c;
                newOriginalOrder.isRainbow__c = origOrd.isRainbow__c;
                newOriginalOrder.isMixed__c = origOrd.isMixed__c;
                newOriginalOrder.isMixedRainbow__c = origOrd.isMixedRainbow__c;
                newOriginalOrder.Product__c = origOrd.Product__c;
                newOriginalOrder.Flower_Variety__c = origOrd.Flower_Variety__c;
                newOriginalOrder.Description__c = origOrd.Description__c;
                //newOriginalOrder.Not_Assigned__c = origOrd.Not_Assigned__c;
                
                origOrderAll.add(newOriginalOrder);
                system.debug('=======================================>'+productFarm);
                if(productFarm.containsKey(origOrd.Productid__c))
                {
                    if(productFarm.get(origOrd.Productid__c).contains(frm))
                    {
                        if(orignalOrderMap.get(frm+'_'+origOrd.Productid__c)==null)
                        {
                            orignalOrderMap.put(frm+'_'+origOrd.Productid__c, new list<Original_Order__c>());
                        }
                        orignalOrderMap.get(frm+'_'+origOrd.Productid__c).add(newOriginalOrder);
                        originalOrderWrapper.add(new wrapOriginalOrder(newOriginalOrder,origOrd.Name,frm,stockInventory.get(origOrd.Productid__c+'_'+frm),forecastInventory.get(origOrd.Productid__c+'_'+frm), coldroomstock.get(origOrd.Productid__c+'_'+frm),forecaststock.get(origOrd.Productid__c+'_'+frm),origOrd.Quantity__c));
                        
                    }                    
                }
                else
                {
                    originalOrderWrapper.add(new wrapOriginalOrder(newOriginalOrder,origOrd.Name,frm,'','', 0, 0,origOrd.Quantity__c));
                }
                
                
            }
        }
        
        
        
        
        if(origOrders.isEmpty())
        {
            origOrders.addAll(origOrderAll);
        }
        system.debug('JJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJ 0000'+origOrders);
        
        
        
        
        /*for(Original_Order__c orgOrd:originalorder)
        {
        if(orignalOrderMap.get(orgOrd.Name)==null)
        {
        orignalOrderMap.put(orgOrd.Name, new list<Original_Order__c>());
        }
        orignalOrderMap.get(orgOrd.Name).add(orgOrd);
        }*/
        system.debug('KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKK'+origOrders);
        return originalOrderWrapper;
    }
    public class wrapOriginalOrder
    {
        @AuraEnabled public Original_Order__c OrderProd {get;set;}
        @AuraEnabled public string productName {get;set;}
        @AuraEnabled public string farm {get;set;}
        @AuraEnabled public String inventoryId {get;set;}
        @AuraEnabled public String forecastinventoryId {get;set;}
        @AuraEnabled public String prodNameFarm {get;set;}
        @AuraEnabled public decimal availableStock {get;set;}
        @AuraEnabled public decimal availableForecastStock {get;set;}
        @AuraEnabled public decimal totalStems {get;set;}
        
        
        public wrapOriginalOrder(Original_Order__c originalOrdr, String prodname, string frm, String inventId, String forecinvent, decimal stck,decimal forecast, Decimal stems)
        {
            this.OrderProd = originalOrdr;
            this.productName = prodname;
            this.farm = frm;
            this.inventoryId = inventId;
            this.prodNameFarm = originalOrdr.Opportunity_Product_Id__c+'_'+prodname+'_'+frm;
            this.forecastinventoryId = forecinvent;
            this.availableStock = stck;
            this.availableForecastStock = forecast;
            this.totalStems = stems;
        }
    }
    @AuraEnabled
    public static Order__c getOrder(String orderId,  String OpportunityId)
    {
        system.debug('VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV '+orderId+' FFFFF '+OpportunityId);
        string queryString ='SELECT Id,Name,    Special_Instruction__c, Account__c,Amount__c,Account__r.Name,Account__r.Account_Number__c,Total_Product_Count__c,'+ 
            'Account__r.AccountNumber,OpportunityId__c,Account__r.Credit_Limit__c, Account__r.Prepaid_Amount__c, Consignment_Number__c,PO_Number__c, S_Number__c,Additional_Delivery_Information__c,'+
            'Delivery_Date__c,Order_Number__c,Status__c,Schedule_Start_Date__c,Schedule_End_Date__c,Frequency__c,Schedule__c,Frequency_Option__c,Shipping_Date__c, '+
            'Drop_Point__c, Leader__c,  Loader__c, Freight_Agent__c,Freight_Agent__r.Freight_Agent__c,Freight_Agent__r.Name,Type__c FROM Order__c Where ';
        
        if(orderId !=null && orderId !='')
        {
            queryString +=' Id = \''+orderId+'\'';
        }
        if(OpportunityId !=null && OpportunityId !='')
        {
            queryString +=' OpportunityId__c = \''+OpportunityId+'\'';
        }
        
        /*Order__c order=[SELECT Id,Name,   Special_Instruction__c, Account__c,Amount__c,Account__r.Name,Account__r.Account_Number__c,Total_Product_Count__c, 
Account__r.AccountNumber,OpportunityId__c,Account__r.Credit_Limit__c, Account__r.Prepaid_Amount__c, Consignment_Number__c,
Delivery_Date__c,Order_Number__c,Status__c FROM Order__c Where Id=:orderId ];*/
        return Database.query(queryString);
    }
    @AuraEnabled
    public static List < Account > fetchAccount(String searchKeyWord) 
    {
        String searchKey = searchKeyWord + '%';
        List < Account > returnList = new List < Account > ();
        List < Account > lstOfAccount = [select id, Name from Account where Name LIKE: searchKey];
        
        for (Account acc: lstOfAccount) {
            returnList.add(acc);
        }
        return returnList;
    }
    @AuraEnabled
    public static List < Freight_Agent__c > fetchFreightAgent(String searchKeyWord, String AccountId) 
    {
        String searchKey = searchKeyWord + '%';
        List < Freight_Agent__c > returnList = new List < Freight_Agent__c > ();
        
        List < Freight_Agent__c > lstOfFreightAgent = [select id, Name,Freight_Agent__c from Freight_Agent__c where Freight_Agent__c LIKE: searchKey  ];
        
        
        for (Freight_Agent__c fa: lstOfFreightAgent) {
            returnList.add(fa);
        }
        return returnList;
    }
    @AuraEnabled
    public static list<Farm_Variety__c> fetchFarmVarietyDetails(String searchKeyWord,String farmName, String family,String priceBookId,String currencyCode)
    {
       
        List < Farm_Variety__c > returnList = new List < Farm_Variety__c > ();
        set<Id> productIds = new set<Id>();
        map<Id,list<Farm_Variety__c>> mapFarmVariety = new  map<Id,list<Farm_Variety__c>>();
        String queryString = 'SELECT Id,Name,Family__c,Farm__c,Farm_Name__c,Flower_Code__c,Type__c,Flower_Variety__c,Greenhouse__c,Greenhouses__c,Is_Active__c,Product__c,Variety_Name__c,Product__r.family,Product__r.Type__c FROM Farm_Variety__c WHERE  ';
        if(String.isNotBlank(searchKeyWord))
        {
            if(family.contains('ROSES'))
            {
                if(searchKeyWord.isAlpha())
                {
                    queryString +=' Name Like \'%'+searchKeyWord+'%\' AND Is_Active__c = true ';
                }
                else
                {
                    String regex = '[0-9]{1,}|\\-';
                    String variety = searchKeyWord.replaceAll(regex, '').trim();
                    queryString +=' Variety_Name__c Like \''+variety+'%\' AND Is_Active__c = true ';
                    String regex2 = '[a-zA-Z]{1,}|\\-';
                    String length = searchKeyWord.replaceAll(regex2, '').trim();
                    if(String.isNotBlank(length))
                    {
                    	queryString +=' AND Flower_Length__c = '+length;
                    }
                }
            }
            else
            {
                queryString +=' Name Like \'%'+searchKeyWord+'%\' AND Is_Active__c = true ';
            }
        }
        if(String.isNotBlank(farmName))
        {
            queryString +=' AND  Farm_Name__c Like \'%'+farmName+'%\'';
        }
        if(String.isNotBlank(family))
        {
            queryString +=' AND  (Product__r.Type__c Like \''+family+'%\' OR Product__r.Type__c Like \'SUMMER FLOWERS%\')';
        }
        queryString +=' LIMIT 20';
        system.debug('=============================>'+queryString);
        system.debug('=============================>'+Database.query(queryString));
        for (Farm_Variety__c fa: Database.query(queryString)) 
        {
            returnList.add(fa);
            productIds.add(fa.Product__c);
            if(mapFarmVariety.get(fa.Product__c)==null)
            {
                mapFarmVariety.put(fa.Product__c, new list<Farm_Variety__c>());
            }
            mapFarmVariety.get(fa.Product__c).add(fa);
        }
        for(PricebookEntry pricebkentry:[SELECT Id,Pricebook2Id,UnitPrice,Product2Id FROM PricebookEntry WHERE Pricebook2Id =: priceBookId AND IsActive = TRUE AND Product2Id IN:productIds AND CurrencyIsoCode =:currencyCode])
        {
            wrapFarmVarietyLookup farmVarty = new wrapFarmVarietyLookup();
            farmVarty.price = pricebkentry.UnitPrice;
            if(mapFarmVariety.containsKey(pricebkentry.Product2Id))
            {
                 farmVarty.farmVariety = mapFarmVariety.get(pricebkentry.Product2Id);
            }
        }
        system.debug('===============================================>'+returnList);
        return returnList;
    }
    public class wrapFarmVarietyLookup
    {
        @AuraEnabled public list<Farm_Variety__c> farmVariety{get;set;}
        @AuraEnabled public  Decimal price{get;set;}
    }
    @AuraEnabled
    public static List<String> getOrderProdFarm()
    {
        List<String> farms =new List <String>();
        
        Schema.DescribeFieldResult fieldResult =  Order_Product__c.Farm__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        farms = new List <String>();
        
        for(Schema.PicklistEntry f : ple)
        {
            farms.add(f.getValue());
        }
        
        
        system.debug('FFFFFFFFFFFFFFFFFFFFF'+farms);
        return farms; 
        
    }
    @AuraEnabled
    public static list<stock_In__c> getCurrentStockInColdRoom(String inventoryId,String productId)
    {
        list<stock_In__c> stockins = new list<stock_In__c>();
        for(Stock_in__c stockin:[SELECT Id,Name, Farm__c,Flower_Age__c,Greenhouse__c,Greenhouse__r.Name,Inventory__c,Product__c,Product__r.Name,
                                 Remaining_Allocated_Quantity__c,Flower_Variety__r.Name,Available_Qauntity__c,Inventory__r.Type__c,Green_Grammage__c,Sellable_Grammage__c
                                 FROM stock_In__c WHERE Product__c =:productId AND Inventory__r.Type__c='Warm Room' AND Remaining_Allocated_Quantity__c>0])
        {
            stockins.add(stockin);
        }
        for(Stock_in__c stockin:[SELECT Id,Name, Farm__c,Flower_Age__c,Greenhouse__c,Greenhouse__r.Name,Inventory__c,Product__c,Product__r.Name,
                                    Remaining_Allocated_Quantity__c,Flower_Variety__r.Name,Available_Qauntity__c,Inventory__r.Type__c
                                    FROM stock_In__c WHERE Inventory__c =:inventoryId AND Inventory__r.Type__c='Cold Store' AND Remaining_Allocated_Quantity__c>0 ])
        {
            stockins.add(stockin);
        }
        
        return stockins;
    }
    @AuraEnabled
    public static list<stock_In__c> getCurrentStockInForecast(String inventoryId, String DeliveryDate)
    {
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        system.debug('RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR'+weekOfMonth( Date.valueOf(DeliveryDate) ));
        list<stock_In__c> stockin =[SELECT Id,Name, Farm__c,Flower_Age__c,Greenhouse__c,Greenhouse__r.Name,Inventory__c,HQ_Available_Quantity__c,
                                    Product__c,Product__r.Name,Remaining_Allocated_Quantity__c,Flower_Variety__r.Name,Forecast_Volume__c,Forecast_Volume__r.Week__c,
                                    Forecast__c,Forecast__r.Week__c,Forecast_Date__c 
                                    FROM stock_In__c WHERE Inventory__c =:inventoryId AND Inventory__r.Type__c = 'Forecasting'  AND Forecast_Date__c =: Date.valueOf(DeliveryDate).addDays(-2)  ];
        
        return stockin;
    } 
    public static Integer weekOfMonth( Date dat){
        Date currentDate = dat;
        Integer weekCount = 0;
        Integer startWeekResidue = 0;
        Integer endWeekResidue = 0;
        //Calculating startWeekResidue
        Date dt = currentDate.toStartOfMonth().addDays(-1);
        Date dtFirstWeekend = dt.toStartOfWeek().addDays(6);
        startWeekResidue = dt.daysBetween(dtFirstWeekend);
        //Calculating endWeekResidue
        Date dtLastWeekend = currentDate.toStartOfWeek().addDays(-1);
        endWeekResidue = dtLastWeekend.daysBetween(currentDate);
        //Counting the weeks
        weekCount = (currentDate.day() - (startWeekResidue + endWeekResidue))/7;
        weekCount += (startWeekResidue > 0 ? 1:0)+(endWeekResidue > 0 ? 1:0);
        System.debug(weekCount);
        return weekCount;
    }
    @AuraEnabled
    public static map<String, list<string>> fetchPickValue(String field_name,String ObjectName)
    {
        list<string> options = new list<string>();
        map<String, list<string>> mapPicklistOption = new map<String, list<string>>();
        SObject object_name=new Lead(); 
        String first_val='';
        
        SObjectType objToken = Schema.getGlobalDescribe().get(ObjectName);
        DescribeSObjectResult objDef = objToken.getDescribe();
        
        Schema.sObjectType sobject_type = object_name.getSObjectType(); //grab the sobject that was passed
        Schema.DescribeSObjectResult sobject_describe = sobject_type.getDescribe(); //describe the sobject
        Map<String, Schema.SObjectField> field_map = objDef.fields.getMap(); //get a map of fields for the passed sobject
        
        List<Schema.PicklistEntry> pick_list_values = field_map.get(field_name).getDescribe().getPickListValues(); //grab the list of picklist values for the passed field on the sobject
        for (Schema.PicklistEntry a : pick_list_values) { //for all values in the picklist list
            
            //options.add(new selectOption(a.getValue(), a.getLabel())); //add the value and label to our final list
            options.add(a.getValue());
            if(mapPicklistOption.get(field_name)==null)
            {
                mapPicklistOption.put(field_name, new list<string>());
            }
            mapPicklistOption.get(field_name).add(a.getValue());
        }
        return mapPicklistOption; //return the List
        
    }
    @AuraEnabled
    public static list<Pricebook2> fetchPricebooks(String accountIdentifier, String opportunityid)
    {
        Opportunity opp = getOpportunity(opportunityid);
        list<Pricebook2> pricebooks = new list<Pricebook2>();
        for(Pricebook2 prcbk:[SELECT Id,Name,Unique_Identifier__c FROM Pricebook2 ])
        {
            if(opp.Account.ERP_ID__c == prcbk.Unique_Identifier__c && prcbk.Unique_Identifier__c!=null)
            {
                pricebooks.add(prcbk);
            }
            if(prcbk.Unique_Identifier__c == null)
            {
                pricebooks.add(prcbk);
            }
        }
        return pricebooks;
    }
    @AuraEnabled
    public static list<WrapOpportunityDetails> fetchOpportunityProdOrderProd(String opportunityId)
    {
        list<WrapOpportunityDetails> oppDedetails = new list<WrapOpportunityDetails>();
        map<Id,list<Order_Product__c>> mapOrderProducts = new map<Id,list<Order_Product__c>>();
        map<Id,Original_Order__c> mapOriginalOrder = new map<Id,Original_Order__c>();
        set<Id> farmVarietyIds = new set<Id>();
        set<String> farms = new set<String>();
        for(Order_Product__c ordProd:[SELECT Id,Name,Order__c,Opportunity__c,Productid__c,Quantity__c,Flower_Variety__c,Product__c,UnitPrice__c,Pack_rates__c,Boxes__c,Farm__c,
                                      Status__c,Bunching__c,Box_Type__c,Box_Type__r.Name,Flower_Food__c,Flower_Food__r.Name,Sleeve_Type__c,Sleeve_Type__r.Name,Description__c,
                                      Opportunity_Product_Id__c,Tags__c,Tags__r.Name,Product_UniqueId__c,Product__r.Type__c FROM Order_Product__c WHERE Opportunity__c =:opportunityId ])
        {
            if(mapOrderProducts.get(ordProd.Opportunity_Product_Id__c)==null)
            {
                mapOrderProducts.put(ordProd.Opportunity_Product_Id__c,  new list<Order_Product__c>());
            }
            mapOrderProducts.get(ordProd.Opportunity_Product_Id__c).add(ordProd);
            farmVarietyIds.add(ordProd.Flower_Variety__c);
            if(ordProd.Box_Type__c!=null)
            {
            	farmVarietyIds.add(ordProd.Box_Type__c);
            }
            if(ordProd.Sleeve_Type__c!=null)
            {
                farmVarietyIds.add(ordProd.Sleeve_Type__c);
            }
            if(ordProd.Flower_Food__c!=null)
            {
                farmVarietyIds.add(ordProd.Flower_Food__c);
            }
            if(ordProd.Tags__c!=null)
            {
                farmVarietyIds.add(ordProd.Tags__c);
            }
            farms.add(ordProd.Farm__c);
        }
        map<Id,list<Farm_Variety__c>> farmVarieties = new map<Id, list<Farm_Variety__c>>();
        system.debug('================================>'+farmVarietyIds);
        system.debug('================================>'+farms);
        
        for(Farm_Variety__c fv:[SELECT Id,Name,Family__c,Farm__c,Farm_Name__c,Flower_Code__c,Flower_Variety__c,Greenhouse__c,
                                Greenhouses__c,Is_Active__c,Product__c,Product__r.Type__c,Variety_Name__c,Product__r.family,Type__c
                                FROM Farm_Variety__c WHERE Flower_Variety__c IN:farmVarietyIds AND Farm_Name__c IN: farms ])
        {
             system.debug('================================>'+fv);
            if(farmVarieties.get(fv.Flower_Variety__c) == null)
            {
                farmVarieties.put(fv.Flower_Variety__c, new list<Farm_Variety__c>());
            }
            farmVarieties.get(fv.Flower_Variety__c).add(fv);   
        }
       
        for(Original_Order__c originalOrdr:[SELECT Id, Name,Box_Type__c,Bunching__c,Description__c,Farm__c,Flower_Food__c,Flower_Variety__c,Opportunity__c,Opportunity_Product_Id__c,OpportunityId__c,
                                            Pack_rates__c,Product__c,Productid__c,Quantity__c,UnitPrice__c,Status__c,Tags__c,UOM__c
                                            FROM Original_Order__c WHERE Opportunity__c =:opportunityId  ])
        {
            mapOriginalOrder.put(originalOrdr.Opportunity_Product_Id__c, originalOrdr); 
        }
        
        for(OpportunityLineItem oppProd:[SELECT Id,PricebookEntryId,UnitPrice,Product2Id,Quantity,Box_Type__c,Bunching__c,Flower_Food__c,OpportunityId,ProductCode,Sleeve_Type__c
                                         FROM OpportunityLineItem WHERE OpportunityId =:opportunityId])
        {
            WrapOpportunityDetails oppProdDetails = new WrapOpportunityDetails();
            oppProdDetails.oppProd = oppProd;
            if(mapOrderProducts.containsKey(oppProd.Id))
            {
                list<WrapCustomerOrder> orderProducts = new list<WrapCustomerOrder>();
                for(Order_Product__c ordprod:mapOrderProducts.get(oppProd.Id))
                {
                    WrapCustomerOrder ordprd = new WrapCustomerOrder();
                    ordprd.FarmName = ordprod.Farm__c;
                    ordprd.Name = ordprod.Name;
                    ordprd.Boxes = ordprod.Boxes__c;
                    ordprd.Bunching = ordprod.Bunching__c;
                    ordprd.TotalStems = ordprod.Quantity__c;
                    ordprd.SalesPrices = ordprod.UnitPrice__c;
                    ordprd.PackRate = ordprod.Pack_rates__c;
                    ordprd.Status = ordprod.Status__c;
                    ordprd.BoxType = ordprod.Box_Type__r.Name;
                    ordprd.FlowerFood = ordprod.Flower_Food__r.Name;
                    ordprd.SleeveType = ordprod.Sleeve_Type__r.Name;
                    ordprd.Tags = ordprod.Tags__r.Name;
                    ordprd.LineDescription = ordprod.Description__c;
                    ordprd.OrderProductId = ordprod.Id;
                    ordprd.OpportunityProductId = ordprod.Opportunity_Product_Id__c;
                    system.debug('================================>'+farmVarieties);
                    if(farmVarieties.containsKey(ordprod.Flower_Variety__c))
                    {
                        system.debug('================================>'+farmVarieties);
                        for(Farm_Variety__c fv:farmVarieties.get(ordprod.Flower_Variety__c))
                        {
                            if(fv.Farm_Name__c.contains(ordprod.Farm__c))
                            {
                                ordprd.Name = fv.Name;
                                ordprd.ProductId = fv.Product__c;
                                ordprd.FarmVarietyId = fv.Id;
                                ordprd.FlowerId = fv.Flower_Variety__c;
                                ordprd.FlowerVarietyRecord = fv;
                            }
                        }
                    }
                    if(ordprod.Box_Type__c!=null)
                    {
                        if(farmVarieties.containsKey(ordprod.Box_Type__c))
                        {
                            for(Farm_Variety__c fv:farmVarieties.get(ordprod.Flower_Variety__c))
                            {
                                if(fv.Farm_Name__c.contains(ordprod.Farm__c))
                                {
                                    ordprd.BoxType = fv.Name;
                                    ordprd.BoxTypeId = fv.Flower_Variety__c;
                                    ordprd.ProductBoxTypeId = fv.Product__c;
                                    ordprd.BoxTypeRecord = fv;
                                }
                            }
                        }
                    }
                    if(ordprod.Sleeve_Type__c!=null)
                    {
                        if(farmVarieties.containsKey(ordprod.Sleeve_Type__c))
                        {
                            for(Farm_Variety__c fv:farmVarieties.get(ordprod.Flower_Variety__c))
                            {
                                if(fv.Farm_Name__c.contains(ordprod.Farm__c))
                                {
                                    ordprd.SleeveType = fv.Name;
                                    ordprd.SleeveTypeId = fv.Flower_Variety__c;
                                    ordprd.ProductSleeveTypeId = fv.Product__c;
                                    ordprd.SleeveRecord = fv;
                                }
                            }
                        }
                    }
                    if(ordprod.Flower_Food__c!=null)
                    {
                        if(farmVarieties.containsKey(ordprod.Flower_Food__c))
                        {
                            for(Farm_Variety__c fv:farmVarieties.get(ordprod.Flower_Variety__c))
                            {
                                if(fv.Farm_Name__c.contains(ordprod.Farm__c))
                                {
                                    ordprd.FlowerFood = fv.Name;
                                    ordprd.FlowerFoodId = fv.Flower_Variety__c;
                                    ordprd.ProductFlowerFoodId = fv.Product__c;
                                    ordprd.FlowerRecord = fv;
                                }
                            }
                        }
                    }
                    if(ordprod.Tags__c!=null)
                    {
                        if(farmVarieties.containsKey(ordprod.Tags__c))
                        {
                            for(Farm_Variety__c fv:farmVarieties.get(ordprod.Flower_Variety__c))
                            {
                                if(fv.Farm_Name__c.contains(ordprod.Farm__c))
                                {
                                    ordprd.Tags = fv.Name;
                                    ordprd.TagId = fv.Flower_Variety__c;
                                    ordprd.ProductTagId = fv.Product__c;
                                    ordprd.TagRecord = fv;
                                }
                            }
                        }
                    }
                    orderProducts.add(ordprd);
                }
                oppProdDetails.orderProds = orderProducts;
            }
            if(mapOriginalOrder.containsKey(oppProd.Id))
            {
                oppProdDetails.originalOrder = mapOriginalOrder.get(oppProd.Id);
            }
            oppDedetails.add(oppProdDetails);
        }
        
        return oppDedetails;
    }
    @AuraEnabled
    public static void createOpportunityProduct(String orderDetails,String oppProdDetails,String orderId, String opportunityId, Opportunity OpportunityRecord)
    {
        Database.SaveResult updateOpp = Database.update(OpportunityRecord);
        
        list<WrapOpportunityDetails> exisitngOppDetails = (list<WrapOpportunityDetails>)JSON.deserialize(oppProdDetails, list<WrapOpportunityDetails>.class);
        system.debug('=================================>'+exisitngOppDetails);
        list<WrapCustomerOrder> customerOrderDetails = (list<WrapCustomerOrder>)JSON.deserialize(orderDetails, list<WrapCustomerOrder>.class);
        list<Order_Product__c> orderprods = new list<Order_Product__c>();
        list<OpportunityLineItem> opportunityLineItems = new list<OpportunityLineItem>();
        list<OpportunityLineItem> updateOpportunityLineItems = new list<OpportunityLineItem>();
        list<Original_Order__c> originalOrders = new list<Original_Order__c>();
        map<Id,list<Decimal>> mapProductPrice = new map<Id,list<Decimal>>();
        map<Id,list<Decimal>> mapExistProductPrice = new map<Id,list<Decimal>>();
        map<Id,list<Decimal>> mapProductBoxes = new map<Id,list<Decimal>>();
        map<String,list<Decimal>> mapStemQty = new map<String,list<Decimal>>();
        map<Id,list<Decimal>> mapExistStemQty = new map<Id,list<Decimal>>();
        map<Id,Decimal> mapTotalPrice = new map<Id,Decimal>();
        map<Id,Decimal> mapExistTotalPrice = new map<Id,Decimal>();
        map<Id,Decimal> mapBoxes = new map<Id,Decimal>();
        map<String,Decimal> mapTotalStems = new map<String,Decimal>();
        map<Id,Decimal> mapExistTotalStems = new map<Id,Decimal>();
        map<Id,Id> mapBoxType = new map<Id,Id>();
        map<Id,Id> mapFlowerFood = new map<Id,Id>();
        map<Id,Id> mapSleeveType = new map<Id,Id>();
        map<Id,Id> mapTags = new map<Id,Id>();
        
        map<Id,Id> mapProdBoxType = new map<Id,Id>();
        map<Id,Id> mapProdFlowerFood = new map<Id,Id>();
        map<Id,Id> mapProdSleeveType = new map<Id,Id>();
        map<Id,Id> mapProdTags = new map<Id,Id>();
        
        map<Id,String> mapProductName = new map<Id,String>();
        map<String,list<Original_Order__c>> mapOriginalOrders = new map<String,list<Original_Order__c>>();
        map<String,Original_Order__c> mapOriginalOrder = new map<String,Original_Order__c>();
        map<Id,list<Original_Order__c>> mapUpdateOriginalOrders = new map<Id,list<Original_Order__c>>();
        map<Id,map<Decimal, list<Order_Product__c>>> mapOrderProducts = new map<Id,map<Decimal, list<Order_Product__c>>>();
        map<Id,list<Order_Product__c>> mapUpdateOrderProducts = new map<Id,list<Order_Product__c>>();
        set<Id> productIds = new set<Id>();
        set<Id> orderProductIds = new set<Id>();
        map<Id,set<Decimal>> mapemptyOrderProductIds = new map<Id,set<Decimal>>();
        set<Id> emptyOrderProductIds = new set<Id>();
        set<String> uniqueOppProdIds = new set<String>();
        if(updateOpp.isSuccess())
        {
            
            for(WrapCustomerOrder custOrdDetl:customerOrderDetails)
            {
                productIds.add(custOrdDetl.ProductId);
                Order_Product__c orderProd = new Order_Product__c();
                orderProd.Order__c = orderId;
                orderProd.Opportunity__c = opportunityId;
                orderProd.Productid__c = custOrdDetl.ProductId;
                orderProd.Quantity__c = custOrdDetl.TotalStems;
                //orderProd.Farm_Quantity__c = 
                orderProd.Flower_Variety__c = custOrdDetl.FlowerId;
                orderProd.Product__c = custOrdDetl.ProductId;
                orderProd.UnitPrice__c = custOrdDetl.SalesPrices;
                orderProd.Pack_rates__c = custOrdDetl.PackRate;
                orderProd.Boxes__c = custOrdDetl.Boxes;
                orderProd.Name = custOrdDetl.Name;
                orderProd.Farm__c = custOrdDetl.FarmName;
                orderProd.Status__c = custOrdDetl.Status;
                orderProd.Bunching__c = custOrdDetl.Bunching;
                orderProd.Box_Type__c = custOrdDetl.BoxTypeId;
                orderProd.Flower_Food__c = custOrdDetl.FlowerFoodId;
                orderProd.Sleeve_Type__c = custOrdDetl.SleeveTypeId;
                orderProd.Product_UniqueId__c = orderId+'_'+custOrdDetl.FlowerId+'_'+custOrdDetl.FarmName+'_'+custOrdDetl.SalesPrices+'_'+custOrdDetl.PackRate+'_'+generateRandomNUmber();
                orderProd.Description__c = custOrdDetl.LineDescription;
                if(String.isNotBlank(custOrdDetl.OrderProductId))
                {
                    orderProd.Id = custOrdDetl.OrderProductId;
                    orderProductIds.add(custOrdDetl.OrderProductId);
                    if(String.isNotBlank(custOrdDetl.OpportunityProductId))
                    {
                        if(mapUpdateOrderProducts.get(custOrdDetl.OpportunityProductId)==null)
                        {
                            mapUpdateOrderProducts.put(custOrdDetl.OpportunityProductId, new list<Order_Product__c>());
                        }
                        mapUpdateOrderProducts.get(custOrdDetl.OpportunityProductId).add(orderProd);
                        
                        if(mapExistStemQty.get(custOrdDetl.OpportunityProductId) == null)
                        {
                            mapExistStemQty.put(custOrdDetl.OpportunityProductId,new list<Decimal>());
                        }
                        mapExistStemQty.get(custOrdDetl.OpportunityProductId).add(custOrdDetl.TotalStems);
                        if(mapExistProductPrice.get(custOrdDetl.OpportunityProductId) == null)
                        {
                            mapExistProductPrice.put(custOrdDetl.OpportunityProductId, new list<Decimal>());
                        }
                        mapExistProductPrice.get(custOrdDetl.OpportunityProductId).add(custOrdDetl.SalesPrices);
                        
                    }
                }
                else
                {
                    emptyOrderProductIds.add(custOrdDetl.ProductId);
                    if(mapemptyOrderProductIds.get(custOrdDetl.ProductId) == null)
                    {
                        mapemptyOrderProductIds.put(custOrdDetl.ProductId, new set<Decimal>());
                    }
                    mapemptyOrderProductIds.get(custOrdDetl.ProductId).add(custOrdDetl.SalesPrices);
                    if(mapOrderProducts.get(custOrdDetl.ProductId)==null)
                    {
                        mapOrderProducts.put(custOrdDetl.ProductId, new map<Decimal, list<Order_Product__c>>());
                    }
                    if(mapOrderProducts.get(custOrdDetl.ProductId).get(Decimal.valueOf(custOrdDetl.SalesPrices.format()))==null)
                    {
                        mapOrderProducts.get(custOrdDetl.ProductId).put(Decimal.valueOf(custOrdDetl.SalesPrices.format()),new list<Order_Product__c>());
                    }
                    mapOrderProducts.get(custOrdDetl.ProductId).get(Decimal.valueOf(custOrdDetl.SalesPrices.format())).add(orderProd);
                }
                
                 
                
                mapProductName.put(custOrdDetl.ProductId,custOrdDetl.Name);
                if(mapProductPrice.get(custOrdDetl.ProductId) == null)
                {
                    mapProductPrice.put(custOrdDetl.ProductId, new list<Decimal>());
                }
                mapProductPrice.get(custOrdDetl.ProductId).add(custOrdDetl.SalesPrices);
                
                if(mapProductBoxes.get(custOrdDetl.ProductId) ==  null)
                {
                    mapProductBoxes.put(custOrdDetl.ProductId, new list<Decimal>());
                }
                mapProductBoxes.get(custOrdDetl.ProductId).add(custOrdDetl.Boxes);
                
                if(mapStemQty.get(custOrdDetl.ProductId+'_'+custOrdDetl.SalesPrices) == null)
                {
                    mapStemQty.put(custOrdDetl.ProductId+'_'+custOrdDetl.SalesPrices,new list<Decimal>());
                }
                mapStemQty.get(custOrdDetl.ProductId+'_'+custOrdDetl.SalesPrices).add(custOrdDetl.TotalStems);
                
                mapBoxType.put(custOrdDetl.ProductId,custOrdDetl.BoxTypeId);
                mapFlowerFood.put(custOrdDetl.ProductId,custOrdDetl.FlowerFoodId);
                mapSleeveType.put(custOrdDetl.ProductId,custOrdDetl.SleeveTypeId);
                mapTags.put(custOrdDetl.ProductId,custOrdDetl.TagId);
                
                mapProdBoxType.put(custOrdDetl.ProductId,custOrdDetl.ProductBoxTypeId);
                mapProdFlowerFood.put(custOrdDetl.ProductId,custOrdDetl.ProductFlowerFoodId);
                mapProdSleeveType.put(custOrdDetl.ProductId,custOrdDetl.ProductSleeveTypeId);
                mapProdTags.put(custOrdDetl.ProductId,custOrdDetl.ProductTagId);
                
                
            }
            
            map<Id,PricebookEntry> mapProdPriceBkEntry = new map<Id,PricebookEntry>();
            system.debug('====================================================>'+mapUpdateOrderProducts);
            system.debug('====================================================>'+mapOrderProducts);
            system.debug('====================================================>'+OpportunityRecord.CurrencyIsoCode);
            for(PricebookEntry pe:[SELECT Id,IsActive,Name, Pricebook2Id,Product2Id,UnitPrice FROM PricebookEntry WHERE Pricebook2Id =:OpportunityRecord.Pricebook2Id AND   Product2Id IN:productIds AND CurrencyIsoCode =:OpportunityRecord.CurrencyIsoCode ])
            {
                mapProdPriceBkEntry.put(pe.Product2Id,pe);  
            }
            system.debug('====================================================>'+mapProdPriceBkEntry);
            for(Id prodId:mapProductPrice.keySet())
            {
                Decimal totalPrice = 0;
                Decimal totalBoxes = 0;
                Decimal totalStems = 0;
                for(Decimal prc:mapProductPrice.get(prodId))
                {
                    totalPrice = prc;
                }
                mapTotalPrice.put(prodId,totalPrice);
                
                if(mapProductBoxes.containsKey(prodId))
                {
                    if(mapProductBoxes.get(prodId)!=null)
                    {
                        for(Decimal bxs:mapProductBoxes.get(prodId))
                        {
                            if(bxs!=null)
                            {
                                totalBoxes = totalBoxes + bxs; 
                            }
                        }
                        mapBoxes.put(prodId,totalBoxes);
                    }
                }
               
            }
            for(String uniq:mapStemQty.keySet())
            {
                Decimal totalStems = 0;
                if(mapStemQty.get(uniq)!=null)
                {
                    for(Decimal qty:mapStemQty.get(uniq))
                    {
                        totalStems = totalStems + qty;  
                    }
                    mapTotalStems.put(uniq,totalStems);
                }
            }
            for(Id oppProdId:mapExistStemQty.keySet())
            {
                Decimal totalStems = 0;
                Decimal totalPrice = 0;
                for(Decimal stm:mapExistStemQty.get(oppProdId))
                {
                    totalStems = totalStems + stm;
                }
                mapExistTotalStems.put(oppProdId,totalStems);
                if(mapExistProductPrice.containsKey(oppProdId))
                {
                    for(Decimal prc:mapExistProductPrice.get(oppProdId))
                    {
                        totalPrice = totalPrice + prc;
                    }
                }
                mapExistTotalPrice.put(oppProdId,totalPrice);
            }
            system.debug('====================================================>'+mapExistTotalStems);
            system.debug('====================================================>'+mapExistTotalPrice);
            if(!emptyOrderProductIds.isEmpty())
            {
                
                for(Id prodId:emptyOrderProductIds)
                {
                    if(mapProdPriceBkEntry.containsKey(prodId))
                    { 
                        if(mapemptyOrderProductIds.containsKey(prodId))
                        {
                            for(Decimal price:mapemptyOrderProductIds.get(prodId))
                            {
                                Original_Order__c origin = new Original_Order__c();
                                OpportunityLineItem oppln = new OpportunityLineItem();
                                oppln.OpportunityId = opportunityId;
                                oppln.PricebookEntryId=mapProdPriceBkEntry.get(prodId).Id; 
                                
                                origin.Opportunity__c = opportunityId;
                                origin.OpportunityId__c = opportunityId;
                                origin.Product__c = prodId;
                                origin.Productid__c = prodId;
                                
                               
                                oppln.UnitPrice = price;
                                origin.UnitPrice__c = price;
                                oppln.Unique_Identifier__c = opportunityId+'_'+prodId+'_'+price;
                                origin.Unique_Identifier__c =  opportunityId+'_'+prodId+'_'+price;
                                if(mapTotalStems.containsKey(prodId+'_'+price))
                                {
                                    oppln.Quantity = mapTotalStems.get(prodId+'_'+price);
                                    origin.Quantity__c =  mapTotalStems.get(prodId+'_'+price);
                                }
                                if(mapBoxType.containsKey(prodId))
                                {
                                    origin.Box_Type__c = mapBoxType.get(prodId);
                                }
                                if(mapFlowerFood.containsKey(prodId))
                                {
                                    origin.Flower_Food__c = mapFlowerFood.get(prodId);
                                }
                                if(mapSleeveType.containsKey(prodId))
                                {
                                    origin.Sleeve_Type__c = mapSleeveType.get(prodId);
                                }
                                if(mapTags.containsKey(prodId))
                                {
                                    origin.Tags__c = mapTags.get(prodId);
                                }
                                
                                if(mapProdBoxType.containsKey(prodId))
                                {
                                    oppln.Box_Type__c = mapProdBoxType.get(prodId);
                                }
                                if(mapProdFlowerFood.containsKey(prodId))
                                {
                                    oppln.Flower_Food__c = mapProdFlowerFood.get(prodId);
                                }
                                if(mapProdSleeveType.containsKey(prodId))
                                {
                                    oppln.Sleeve_Type__c = mapProdSleeveType.get(prodId);
                                }
                                if(mapProdTags.containsKey(prodId))
                                {
                                    oppln.Tags__c = mapProdTags.get(prodId);
                                }
                                
                                if(mapProductName.containsKey(prodId))
                                {
                                    origin.Name = mapProductName.get(prodId);
                                }
                                opportunityLineItems.add(oppln);
                                if(mapOriginalOrders.get(origin.Unique_Identifier__c)==null)
                                {
                                    mapOriginalOrders.put(origin.Unique_Identifier__c, new list<Original_Order__c>());
                                }
                                mapOriginalOrders.get(origin.Unique_Identifier__c).add(origin);
                                mapOriginalOrder.put(origin.Unique_Identifier__c,origin);
                                uniqueOppProdIds.add(oppln.Unique_Identifier__c);
                            }
                        }
                    }
                }
            }
            else
            {
                for(WrapOpportunityDetails oppDtls:exisitngOppDetails)
                {
                    Original_Order__c origin = new Original_Order__c();
                    OpportunityLineItem oppln = new OpportunityLineItem();
                    oppln.OpportunityId = opportunityId;
                    oppln.Id = oppDtls.oppProd.Id;
                    //oppln.PricebookEntryId=mapProdPriceBkEntry.get(oppDtls.oppProd.Product2Id).Id; 
                    //oppln.Unique_Identifier__c = opportunityId+'_'+oppDtls.oppProd.Product2Id;
                    origin.Opportunity__c = opportunityId;
                    origin.OpportunityId__c = opportunityId;
                    origin.Product__c = oppDtls.oppProd.Product2Id;
                    origin.Productid__c = oppDtls.oppProd.Product2Id;
                    origin.Id = oppDtls.originalOrder.Id;
                    //origin.Opportunity_Product_Id__c = oppDtls.oppProd.Id;
                    
                    if(mapExistTotalPrice.containsKey(oppDtls.oppProd.Id))
                    {
                        oppln.UnitPrice = mapExistTotalPrice.get(oppDtls.oppProd.Id);
                        origin.UnitPrice__c = mapExistTotalPrice.get(oppDtls.oppProd.Id);
                    }
                    if(mapExistTotalStems.containsKey(oppDtls.oppProd.Id))
                    {
                        if(mapExistTotalStems.get(oppDtls.oppProd.Id)>0)
                        {
                            oppln.Quantity = mapExistTotalStems.get(oppDtls.oppProd.Id);
                            origin.Quantity__c = mapExistTotalStems.get(oppDtls.oppProd.Id);
                        }
                    }
                    if(mapBoxType.containsKey(oppDtls.oppProd.Product2Id))
                    {
                        origin.Box_Type__c = mapBoxType.get(oppDtls.oppProd.Product2Id);
                    }
                    if(mapFlowerFood.containsKey(oppDtls.oppProd.Product2Id))
                    {
                        origin.Flower_Food__c = mapFlowerFood.get(oppDtls.oppProd.Product2Id);
                    }
                    if(mapSleeveType.containsKey(oppDtls.oppProd.Product2Id))
                    {
                        origin.Sleeve_Type__c = mapSleeveType.get(oppDtls.oppProd.Product2Id);
                    }
                    if(mapTags.containsKey(oppDtls.oppProd.Product2Id))
                    {
                        origin.Tags__c = mapTags.get(oppDtls.oppProd.Product2Id);
                    }
                    
                    if(mapProdBoxType.containsKey(oppDtls.oppProd.Product2Id))
                    {
                        oppln.Box_Type__c = mapProdBoxType.get(oppDtls.oppProd.Product2Id);
                    }
                    if(mapProdFlowerFood.containsKey(oppDtls.oppProd.Product2Id))
                    {
                        oppln.Flower_Food__c = mapProdFlowerFood.get(oppDtls.oppProd.Product2Id);
                    }
                    if(mapProdSleeveType.containsKey(oppDtls.oppProd.Product2Id))
                    {
                        oppln.Sleeve_Type__c = mapProdSleeveType.get(oppDtls.oppProd.Product2Id);
                    }
                    if(mapProdTags.containsKey(oppDtls.oppProd.Product2Id))
                    {
                        oppln.Tags__c = mapProdTags.get(oppDtls.oppProd.Product2Id);
                    }
                    
                    if(mapProductName.containsKey(oppDtls.oppProd.Product2Id))
                    {
                        origin.Name = mapProductName.get(oppDtls.oppProd.Product2Id);
                    }
                    updateOpportunityLineItems.add(oppln);
                    if(mapUpdateOriginalOrders.get(oppDtls.oppProd.Id)==null)
                    {
                        mapUpdateOriginalOrders.put(oppDtls.oppProd.Id, new list<Original_Order__c>());
                    }
                    mapUpdateOriginalOrders.get(oppDtls.oppProd.Id).add(origin);
                    uniqueOppProdIds.add(oppln.Unique_Identifier__c);
                }
            }
            system.debug('==============================================>'+mapOriginalOrders);
            system.debug('==============================================>'+opportunityLineItems);
            set<Id> oppProdIds =  new set<Id>();
            set<Id> updateOppProdIds =  new set<Id>();
            if(opportunityLineItems.size()>0)
            {
                map<String, Id> mapOppLineItemId = new map<String, Id>();
                list<OpportunityLineItem> updateOppLineItem = new list<OpportunityLineItem>();
                list<OpportunityLineItem> newOppLineItem = new list<OpportunityLineItem>();
                for(OpportunityLineItem oppLn:[SELECT id,Product2Id,Unique_Identifier__c FROM OpportunityLineItem WHERE Unique_Identifier__c IN:uniqueOppProdIds])
                {
                    mapOppLineItemId.put(oppLn.Unique_Identifier__c,oppLn.Id);
                }
                for(OpportunityLineItem oppLnItm:opportunityLineItems)
                {
                    if(mapOppLineItemId.containsKey(oppLnItm.Unique_Identifier__c))
                    {
                        oppLnItm.Id = mapOppLineItemId.get(oppLnItm.Unique_Identifier__c);
                        updateOppLineItem.add(oppLnItm);
                    }
                    else
                    {
                        newOppLineItem.add(oppLnItm);
                    }
                }
                if(updateOppLineItem.size()>0)
                {
                    list<Database.SaveResult> oppProdSav = Database.update(updateOppLineItem);
                    for(Database.SaveResult upRst:oppProdSav)
                    {
                        if(upRst.isSuccess())
                        {
                            oppProdIds.add(upRst.getId());
                        }
                    }
                }
                if(newOppLineItem.size()>0)
                {
                    system.debug('==================>'+newOppLineItem);
                    list<Database.UpsertResult> oppProdSav = Database.upsert(newOppLineItem,OpportunityLineItem.Unique_Identifier__c,true);
                    for(Database.UpsertResult upRst:oppProdSav)
                    {
                        if(upRst.isSuccess())
                        {
                            oppProdIds.add(upRst.getId());
                        }
                    }
                }
                
            }
            if(updateOpportunityLineItems.size()>0)
            {
                list<Database.SaveResult>oppProdSav = Database.update(updateOpportunityLineItems);
                for(Database.SaveResult upRst:oppProdSav)
                {
                    if(upRst.isSuccess())
                    {
                        updateOppProdIds.add(upRst.getId());
                    }
                }
            }
            if(!oppProdIds.isEmpty())
            {
                for(OpportunityLineItem oppLn:[SELECT id,Product2Id,Unique_Identifier__c,UnitPrice FROM OpportunityLineItem WHERE Id IN:oppProdIds])
                {
                    if(mapOriginalOrder.containsKey(oppLn.Unique_Identifier__c))
                    {
                        Original_Order__c orign = mapOriginalOrder.get(oppLn.Unique_Identifier__c);
                        
                        orign.Opportunity_Product_Id__c = oppLn.Id; 
                        originalOrders.add(orign);
                        
                    }
                    if(mapOrderProducts.containsKey(oppLn.Product2Id))
                    {
                        system.debug('=========================================>'+oppLn.UnitPrice);
                        if(mapOrderProducts.get(oppLn.Product2Id).containsKey(Decimal.valueOf(oppLn.UnitPrice.format())))
                        {
                            system.debug('=========================================>'+mapOrderProducts.get(oppLn.Product2Id).get(Decimal.valueOf(oppLn.UnitPrice.format())));
                            for(Order_Product__c ordPrd:mapOrderProducts.get(oppLn.Product2Id).get(Decimal.valueOf(oppLn.UnitPrice.format())))
                            {
                                system.debug('==========================================>'+ordPrd);
                                ordPrd.Opportunity_Product_Id__c = oppLn.Id;
                                orderprods.add(ordPrd);
                            }
                        }
                    }
                }
                system.debug('===============================>'+originalOrders);
                list<Database.UpsertResult> upsertOrignOrder = Database.upsert(originalOrders,Original_Order__c.Opportunity_Product_Id__c,false);
                list<Database.UpsertResult> upsertOrderProd = Database.upsert(orderprods,Order_Product__c.Product_UniqueId__c,true);
                system.debug('=================================>'+upsertOrderProd);
            }
            if(!updateOppProdIds.isEmpty())
            {
                for(OpportunityLineItem oppLn:[SELECT id,Product2Id FROM OpportunityLineItem WHERE Id IN:updateOppProdIds])
                {
                    if(mapUpdateOriginalOrders.containsKey(oppLn.Id))
                    {
                        for(Original_Order__c orign:mapUpdateOriginalOrders.get(oppLn.Id))
                        {
                            orign.Opportunity_Product_Id__c = oppLn.Id; 
                            originalOrders.add(orign);
                        }
                    }
                    if(mapUpdateOrderProducts.containsKey(oppLn.Id))
                    {
                        for(Order_Product__c ordPrd:mapUpdateOrderProducts.get(oppLn.Id))
                        {
                            ordPrd.Opportunity_Product_Id__c = oppLn.Id;
                            orderprods.add(ordPrd);
                        }
                    }
                }
                system.debug('==================================================>'+orderprods);
                list<Database.SaveResult> saveOrignOrder = Database.update(originalOrders);
                list<Database.SaveResult> saveOrderProd = Database.update(orderprods);
            }
        }
    }
    @AuraEnabled
    public static list<WrapCustomerOrder> populateLookupDetails(list<WrapCustomerOrder> products)
    {
        //list<WrapCustomerOrder> products = (list<WrapCustomerOrder>)JSON.deserialize(prods, WrapCustomerOrder.class);
        system.debug('===================>'+products);
        
        set<String> farmVarietyName = new set<String>();
        set<String> farms = new set<String>();
        map<String, list<Farm_Variety__c>> mapFarmVariety = new map<String, list<Farm_Variety__c>>();
        map<String,WrapCustomerOrder> mapName = new map<String,WrapCustomerOrder>();
        try
        {
            for(WrapCustomerOrder prod:products)
            {
                if(String.isNotBlank(prod.Name))
                {
                    String varietyName = '%'+prod.Name+'%';
                    farmVarietyName.add(varietyName);
                    mapName.put(prod.Name,prod);
                }
                if(String.isNotBlank(prod.BoxType))
                {
                    String boxType = '%'+prod.BoxType+'%';
                    farmVarietyName.add(boxType);
                    mapName.put(prod.BoxType,prod);
                }
                if(String.isNotBlank(prod.FlowerFood))
                {
                    String flowerFood = '%'+prod.FlowerFood+'%';
                    farmVarietyName.add(flowerFood);
                    mapName.put(prod.FlowerFood,prod);
                }
                if(String.isNotBlank(prod.SleeveType))
                {
                    String sleeveType = '%'+prod.SleeveType+'%';
                    farmVarietyName.add(sleeveType);
                    mapName.put(prod.SleeveType,prod);
                }
                if(String.isNotBlank(prod.Tags))
                {
                    String tags = '%'+prod.Tags+'%';
                    farmVarietyName.add(tags);
                    mapName.put(prod.Tags,prod);
                }
                
                farms.add(prod.FarmName);
            }
            system.debug('================>'+farmVarietyName);
            system.debug('================>'+farms);
            map<Id, list<Farm_Variety__c>> farmVarieties = new map<Id, list<Farm_Variety__c>>();
            for(Farm_Variety__c fv:[SELECT Id,Name,Family__c,Farm__c,Farm_Name__c,Flower_Code__c,Flower_Variety__c,Greenhouse__c,Greenhouses__c,
                                    Is_Active__c,Product__c,Product__r.Type__c,Variety_Name__c,Product__r.family, Type__c
                                    FROM Farm_Variety__c WHERE Name LIKE :farmVarietyName AND Farm_Name__c IN: farms ORDER BY Name Desc])
            {
                if(farmVarieties.get(fv.Flower_Variety__c) == null)
                {
                    farmVarieties.put(fv.Flower_Variety__c, new list<Farm_Variety__c>());
                }
                farmVarieties.get(fv.Flower_Variety__c).add(fv);
                for(String name:mapName.keySet())
                {
                    if(fv.Name.contains(name) && mapName.get(name).FarmName == fv.Farm_Name__c)
                    {
                        if(mapFarmVariety.get(name) == null)
                        {
                            mapFarmVariety.put(name, new list<Farm_Variety__c>());
                        }
                        mapFarmVariety.get(name).add(fv);
                    }
                }            
            }
            
            for(WrapCustomerOrder prod:products)
            {
                if(mapFarmVariety.containsKey(prod.Name))
                {
                    for(Farm_Variety__c fv: mapFarmVariety.get(prod.Name))
                    {
                        if(prod.FarmName == fv.Farm_Name__c)
                        {
                            prod.Name = fv.Name;
                            prod.ProductId = fv.Product__c;
                            prod.FarmVarietyId = fv.Id;
                            prod.FlowerId = fv.Flower_Variety__c;
                            prod.FlowerVarietyRecord =fv;
                            system.debug('================>'+mapFarmVariety.get(prod.Name));
                            system.debug('================>'+prod.Name);
                        }
                    }
                }
                if(mapFarmVariety.containsKey(prod.BoxType))
                {
                    for(Farm_Variety__c fv : mapFarmVariety.get(prod.BoxType))
                    {
                        if(prod.FarmName == fv.Farm_Name__c)
                        {
                            prod.BoxType = fv.Name;
                            prod.BoxTypeId = fv.Flower_Variety__c; 
                            prod.ProductBoxTypeId = fv.Product__c;
                            prod.BoxTypeRecord = fv;
                            system.debug('================>'+prod.BoxTypeRecord);
                        }
                    }
                }
                if(mapFarmVariety.containsKey(prod.SleeveType))
                {
                    for(Farm_Variety__c fv :mapFarmVariety.get(prod.SleeveType))
                    {
                        if(prod.FarmName == fv.Farm_Name__c)
                        {
                            prod.SleeveType = fv.Name;
                            prod.SleeveTypeId = fv.Flower_Variety__c;
                            prod.ProductSleeveTypeId = fv.Product__c;
                            prod.SleeveRecord = fv;
                        }
                    }
                }
                if(mapFarmVariety.containsKey(prod.Tags))
                {
                    for(Farm_Variety__c fv :mapFarmVariety.get(prod.Tags))
                    {  
                        if(prod.FarmName == fv.Farm_Name__c)
                        {
                            prod.Tags = fv.Name;
                            prod.TagId = fv.Flower_Variety__c;
                            prod.ProductTagId = fv.Product__c;
                            prod.TagRecord = fv;
                        }
                    }
                }
                if(mapFarmVariety.containsKey(prod.FlowerFood))
                {
                    for(Farm_Variety__c fv:mapFarmVariety.get(prod.FlowerFood))
                    {
                        if(prod.FarmName == fv.Farm_Name__c)
                        {
                            prod.FlowerFood = fv.Name;
                            prod.FlowerFoodId = fv.Flower_Variety__c;
                            prod.ProductFlowerFoodId = fv.Product__c;
                            prod.FlowerRecord = fv;
                        }
                    }
                }
            }
        }
        catch(Exception ex)
        {
            throw new AuraHandledException('Error:'+ ex.getMessage());    
        }
        return products;
    }
    public class WrapOpportunityDetails
    {
        @AuraEnabled public OpportunityLineItem oppProd{get;set;}
        @AuraEnabled public Original_Order__c originalOrder{get;set;}
        @AuraEnabled public list<WrapCustomerOrder> orderProds{get;set;}
    }
    public class WrapCustomerOrder
    {
        @AuraEnabled public String FarmName{get;set;}
        @AuraEnabled public String Name{get;set;}
        @AuraEnabled public String ProductId{get;set;}
        @AuraEnabled public String FarmVarietyId{get;set;}
        @AuraEnabled public String FlowerId{get;set;}
        @AuraEnabled public Decimal Bunching{get;set;}
        @AuraEnabled public Decimal PackRate{get;set;}
        @AuraEnabled public Decimal Boxes{get;set;}
        @AuraEnabled public Decimal TotalStems{get;set;}
        @AuraEnabled public Decimal SalesPrices{get;set;}
        @AuraEnabled public String Status{get;set;}
        @AuraEnabled public String BoxType{get;set;}
        @AuraEnabled public String BoxTypeId{get;set;}
        @AuraEnabled public String ProductBoxTypeId{get;set;}
        @AuraEnabled public String FlowerFood{get;set;}
        @AuraEnabled public String FlowerFoodId{get;set;}
        @AuraEnabled public String ProductFlowerFoodId{get;set;}        
        @AuraEnabled public String SleeveType{get;set;}
        @AuraEnabled public String SleeveTypeId{get;set;}
        @AuraEnabled public String ProductSleeveTypeId{get;set;}
        @AuraEnabled public String Tags{get;set;}
        @AuraEnabled public String TagId{get;set;}
        @AuraEnabled public String ProductTagId{get;set;}
        @AuraEnabled public String LineDescription{get;set;}
        @AuraEnabled public String OrderProductId{get;set;}
        @AuraEnabled public String OpportunityProductId{get;set;}
        @AuraEnabled public String uniqueIdentifier{get;set;}
        @AuraEnabled public Farm_Variety__c FlowerVarietyRecord{get;set;}
        @AuraEnabled public Farm_Variety__c BoxTypeRecord{get;set;}
        @AuraEnabled public Farm_Variety__c FlowerRecord{get;set;}
        @AuraEnabled public Farm_Variety__c SleeveRecord{get;set;}
        @AuraEnabled public Farm_Variety__c TagRecord{get;set;}
        
    }
    public static string generateRandomNUmber()
    {
        String hashString = '1000' + String.valueOf(Datetime.now().formatGMT('yyyy-MM-dd HH:mm:ss.SSS'));
        Blob hash = Crypto.generateDigest('MD5', Blob.valueOf(hashString));
        String hexDigest = EncodingUtil.convertToHex(hash);
        return hexDigest;
    }
}