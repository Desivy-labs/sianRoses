public class PrintingLabelsController {
    
    public String qrCodeUrl {get; set;}
    
    @AuraEnabled
    public static User getCurrentUser() {
        User toReturn = [SELECT Id, Name, Farm__c FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        return toReturn;
    }
    @AuraEnabled
    public static map<String,map<String,map<String,map<string,list<Order_Product__c>>>>> fetchOrderProduct(String selectedDate, String selectedFarm, Id selectedAccount)
    {
        Date mydate = Date.valueOf(selectedDate);
        map<String,map<String,map<String,map<string,list<Order_Product__c>>>>> maporderproduct =  new map<String,map<String,map<String,map<string,list<Order_Product__c>>>>>();
        String queryString = 'SELECT Name, Farm__c, Length__c,Flower_Variety__r.Flower_Length__c, Bunching__c, Pack_rates__c, Mix_Box_No__c, Boxes__c, Processing_Status__c, Productid__c,Type_of_Mixed_Order__c,Sub_Account__c,'+
            				 'Order__c, Order__r.Type__c, Order__r.Delivery_Date__c, Order__r.Account__r.Name, Order__r.Account__r.Id, Allocation_Remaining_Qty__c, Allocated_Quantity__c, Buckets_Allocated__c,'+
            				'Farm_Quantity__c, Quantity__c, Order__r.Additional_Delivery_Information__c,isMixed__c,isRainbow__c,Opportunity__c,Opportunity__r.Name,Number_Of_Boxes__c,Number_Of_Boxes__r.Boxes__c,Bunch_Number__c '+
            				' FROM Order_Product__c WHERE Order__r.Delivery_Date__c =:mydate AND Farm__c =: selectedFarm  AND (Status__c = \'Confirmed\' OR Status__c=\'Partial\')';
        if(selectedAccount != null)
        {
            queryString += ' AND Order__r.Account__r.Id =: selectedAccount';
        }
       system.debug('Query==========================>'+queryString);
		for(Order_Product__c orderprod:Database.query(queryString))
        {
            String details = '';
            String mixedorder  = '';
            String typeofOrder = '';
            if(orderprod.isRainbow__c && !orderprod.isMixed__c)
            {
                typeofOrder = 'Rainbow';
                details = orderprod.Opportunity__r.Name+' <br /> Type '+orderprod.Order__r.Type__c+' Boxes '+orderprod.Number_Of_Boxes__r.Boxes__c+' Bunch '+orderprod.Bunch_Number__c;
                mixedorder ='Boxes '+orderprod.Number_Of_Boxes__r.Boxes__c+' Bunch '+orderprod.Bunch_Number__c;
            }
            else if(orderprod.isMixed__c && !orderprod.isRainbow__c)
            {
                typeofOrder = 'Mixed';
                details = orderprod.Opportunity__r.Name+'<br /> Type '+orderprod.Order__r.Type__c+' Boxes '+orderprod.Number_Of_Boxes__r.Boxes__c;
                mixedorder = 'Boxes '+orderprod.Number_Of_Boxes__c+'_'+orderprod.Number_Of_Boxes__r.Boxes__c;
            }
            else
            {
                typeofOrder = 'Solid';
                details =  orderprod.Opportunity__r.Name+'<br /> Type '+orderprod.Order__r.Type__c;
                mixedorder = orderprod.Opportunity__r.Name;
            }
            if(maporderproduct.get(orderprod.Order__r.Account__r.Name)==null)
            {
                maporderproduct.put(orderprod.Order__r.Account__r.Name, new map<String, map<String,map<String,list<Order_Product__c>>>>());
            }
            if(maporderproduct.get(orderprod.Order__r.Account__r.Name).get(mixedorder)==null)
            {
                maporderproduct.get(orderprod.Order__r.Account__r.Name).put(mixedorder, new map<String,map<String,list<Order_Product__c>>>());
            }
            if(maporderproduct.get(orderprod.Order__r.Account__r.Name).get(mixedorder).get(typeofOrder)==null)
            {
                maporderproduct.get(orderprod.Order__r.Account__r.Name).get(mixedorder).put(typeofOrder, new map<String,list<Order_Product__c>>());
            }
            
            if(maporderproduct.get(orderprod.Order__r.Account__r.Name).get(mixedorder).get(typeofOrder).get(details)==null)
            {
                maporderproduct.get(orderprod.Order__r.Account__r.Name).get(mixedorder).get(typeofOrder).put(details, new list<Order_Product__c>());
            }
            maporderproduct.get(orderprod.Order__r.Account__r.Name).get(mixedorder).get(typeofOrder).get(details).add(orderprod);
                    
        }
       return maporderproduct;
    }
    @AuraEnabled
    public static List < sObject > fetchLookUpValues(String searchKeyWord, String ObjectName) {
        system.debug('ObjectName-->' + ObjectName);
        String searchKey = searchKeyWord + '%';
        
        List < sObject > returnList = new List < sObject > ();
        
        // Create a Dynamic SOQL Query For Fetch Record List with LIMIT 5   
        String sQuery =  'select id, Name from ' +ObjectName + ' where Name LIKE: searchKey order by createdDate DESC limit 5';
        List < sObject > lstOfRecords = Database.query(sQuery);
        
        for (sObject obj: lstOfRecords) {
            returnList.add(obj);
        }
        return returnList;
    }
    
    
    @AuraEnabled
    public static   Map<String, Map<String, Map<String, list<Order_Product__c>>>>  getOrdersToPrint(String selectedDate, String selectedFarm, Id selectedAccount)
    {
        Map<String, list<Order_Product__c>>  accountNameToOrderProductList = new map <String, list<Order_Product__c>>(); 
        
        
        Map<String, Map<String, Map<String, list<Order_Product__c>>>>  accountNameToOrderTypeToBoxNoToOrderProductList = new Map<String, Map<String, Map<String, list<Order_Product__c>>>>();
        
        Date mydate = Date.valueOf(selectedDate);
        
        
        String ordersQueryString = '';
        
        ordersQueryString = 'SELECT Name, Farm__c, Length__c,Flower_Variety__r.Flower_Length__c, Bunching__c, Pack_rates__c, Mix_Box_No__c, Boxes__c, Processing_Status__c, Productid__c, Order__c, Order__r.Type__c, Order__r.Delivery_Date__c, Order__r.Account__r.Name, Order__r.Account__r.Id, Allocation_Remaining_Qty__c, Allocated_Quantity__c, Buckets_Allocated__c, Farm_Quantity__c, Quantity__c, Order__r.Additional_Delivery_Information__c ';
        ordersQueryString+= ' FROM Order_Product__c WHERE Order__r.Delivery_Date__c =:mydate';
        ordersQueryString+=' AND Farm__c =: selectedFarm ';
        // ordersQueryString+ = 'AND Processing_Status__c = '/'Awaiting Delivery'/';
        
        if(selectedAccount != null)
        {
            ordersQueryString += ' AND Order__r.Account__r.Id =: selectedAccount';
        }
        /*
        list<Order_Product__c> currentOrders = [SELECT Name, Farm__c, Length__c, Bunching__c, Pack_rates__c, Mix_Box_No__c, Boxes__c, Processing_Status__c, Productid__c, Order__c, Order__r.Type__c, Order__r.Delivery_Date__c, Order__r.Account__r.Name, Order__r.Account__r.Id, Allocation_Remaining_Qty__c, Allocated_Quantity__c, Buckets_Allocated__c, Farm_Quantity__c, Quantity__c 
        FROM Order_Product__c
        WHERE Order__r.Delivery_Date__c =:Date.valueOf(selectedDate)
        AND Farm__c =: selectedFarm 
        AND Order__r.Account__r.Id =: selectedAccount
        //AND Farm_Quantity__c >0
        //AND Processing_Status__c = 'Awaiting Delivery'
        //AND Allocation_Remaining_Qty__c > 0
        ];   */
        
        
        system.debug('SSSSSSSSSSSS     1111111 ordersQueryString   '+ordersQueryString);
        
        
        List<Order_Product__c> currentOrders = Database.query(ordersQueryString);
        
        system.debug('SSSSSSSSSSSS     1111111 '+currentOrders.size());
        for(Order_Product__c op: currentOrders)
        {
            if(op.Mix_Box_No__c == null)
            {
                op.Mix_Box_No__c = String.valueOf(1);
            }
            
            if( op.Order__r.Type__c == null)
            {
                op.Order__r.Type__c ='';
            }
            
            if(op.Order__r.Account__r.Name == '')
            {
                op.Order__r.Account__r.Name = 'No Account Name';
            }
            String accountName = op.Order__r.Account__r.Name;
            system.debug('SSSSSSSSSSSSSSSS 3333 '+op.Order__r.Account__r.Name + ' op.Order__r.Type__c: '+ op.Order__r.Type__c+' Mix_Box_No__c '+op.Mix_Box_No__c + 'Product Name '+op.Name );            
            if(accountNameToOrderProductList.get(accountName) == null)
            {
                accountNameToOrderProductList.put(accountName,  new list<Order_Product__c>());                
            }
            accountNameToOrderProductList.get(accountName).add(op);
            
            //Account Name, Order Type, Box Number, List of Order Products
            if(accountNameToOrderTypeToBoxNoToOrderProductList.get(accountName) == null)
            {
                system.debug('SSSSSSSSSSSSSSSS 4444444 accountName  '+ accountName );    
                accountNameToOrderTypeToBoxNoToOrderProductList.put(accountName,  new Map<String, Map<String, list<Order_Product__c>>>());  
                
            }
            if(accountNameToOrderTypeToBoxNoToOrderProductList.containsKey(accountName))
            {
                system.debug('SSSSSSSSSSSSSSSS 555555 accountName  '+ accountName );  
                
                if(accountNameToOrderTypeToBoxNoToOrderProductList.get(accountName).get(op.Order__r.Type__c) == null)
                {
                    accountNameToOrderTypeToBoxNoToOrderProductList.get(accountName).put(op.Order__r.Type__c, new  Map<String, list<Order_Product__c>>());
                }
                
                
                if( accountNameToOrderTypeToBoxNoToOrderProductList.get(accountName).containsKey(op.Order__r.Type__c))
                {
                    if(accountNameToOrderTypeToBoxNoToOrderProductList.get(accountName).get (op.Order__r.Type__c).get(op.Mix_Box_No__c) == null)
                    {
                        system.debug('SSSSSSSSSSSSSSSS 7777777  op.Order__r.Mix_Box_No__c  '+ op.Mix_Box_No__c );  
                        accountNameToOrderTypeToBoxNoToOrderProductList.get(accountName).get (op.Order__r.Type__c).put(String.valueOf(op.Mix_Box_No__c), new list<Order_Product__c>());
                        system.debug('SSSSSSSSSSSSSSSS 666666666 op.Order__r.Type__c  '+ accountNameToOrderTypeToBoxNoToOrderProductList.get(accountName).get(op.Order__r.Type__c).values() );
                        
                    }
                    accountNameToOrderTypeToBoxNoToOrderProductList.get(accountName).get (op.Order__r.Type__c).get(op.Mix_Box_No__c).add(op);
                    
                    
                    //Map<String, Map<String, Map<String, list<Order_Product__c>>>>
                    system.debug('SSSSSSSSSSSSSSSS 9999999999999999999999999 Map:   '+ accountNameToOrderTypeToBoxNoToOrderProductList );
                }
            }
        }        
        System.debug('SSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS  '+currentOrders);
        System.debug('SSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS 7777  '+accountNameToOrderTypeToBoxNoToOrderProductList);        
        
        return accountNameToOrderTypeToBoxNoToOrderProductList;        
    }
    
    @AuraEnabled
    public static Order_Product__c selectedOrder(Id currentId)
    {
        Order_Product__c currentOrder = [SELECT Name, Pack_rates__c, Farm__c,Flower_Variety__r.Flower_Length__c, Order__c, Order__r.Delivery_Date__c, Productid__c, Allocation_Remaining_Qty__c, Order__r.Account__r.Name, Allocated_Quantity__c, Buckets_Allocated__c, Farm_Quantity__c, Quantity__c,Order__r.Additional_Delivery_Information__c 
                                         FROM Order_Product__c
                                         WHERE Id =: currentId];
        
        return currentOrder;          
    }
    
    @AuraEnabled
    public static String generateQrCodePage(Order_product__c selectedOrderId, List<Order_Product__c> orderProductList,String selectedDate)
    {
        System.debug('OOOOOOOOOOOOOOOOOOOOOO selectedOrderId  '+selectedOrderId);
        System.debug('OOOOOOOOOOOOOOOOOOOOOO orderProductList  '+orderProductList.size());
        List<Order_Product__c> newList = new List<Order_Product__c>();      
        if(!orderProductList.isEmpty())
        {
            newList.addall(orderProductList);
        }
        
        String generateUrl = generatePdfParameters(newList, selectedOrderId,selectedDate);
        system.debug('====================>'+generateUrl);
        
        return generateUrl;
    }
    
    
    
    public static String generatePdfParameters(List<Order_Product__c> orderProductList, Order_Product__c orderproduct,String selectedDate)
    {
        String url = '';
        System.debug('OOOOOOOOOOOOOOOOOOOOOO generatePdfParameters  '+orderProductList);
        System.debug('OOOOOOOOOOOOOOOOOOOOOO orderId  '+orderproduct.Id);
        
        Set<Id> resultIds = new Set<Id>();
        
        if(orderproduct.Id != null)
        {
            resultIds.add(orderproduct.Id);
        }
        
        if(!orderProductList.isEmpty())
        {
            
            Set<Id> productListIds = (new Map<Id,SObject>(orderProductList)).keySet();
            set<Id> order_Id = (new Map<Id,SObject>(orderProductList)).keySet();
            system.debug('order Id =====================================>'+order_Id);
            resultIds.addall(productListIds);
        }
        
       
        String CONSIGNMENTNUMBER_PARAM  ='CN';
        String ORDERPRODUCT_PARAM  ='OP';        
        String BOXNO_PARAM  ='BNO'; 
        String TOTALBOXES_PARAM  ='TB'; 
        
        
        String productSeparator = '5P00S6';
        String defaultValue = 'NoValue';
        
        String CONSIGNMENTNUMBER_VALUE = defaultValue;
        String ORDERPRODUCT_VALUE  =defaultValue;
        String BOXNO_VALUE  = String.valueOf(1); 
        String TOTALBOXES_VALUE = String.valueOf(1);
        
        String productIdString = '';
       
        String deliveryDetails = '';
        String frm =getCurrentUser().Farm__c;
        Date dateFilter = Date.valueOf(selectedDate);
        Decimal totalboxes = 0;
        Decimal totalStems = 0;
        List<Order_Product__c> myList = [SELECT  Id, Name, Boxes__c, Farm__c, Order__r.Additional_Delivery_Information__c, Quantity__c,Number_Of_Boxes__c, Number_Of_Boxes__r.Boxes__c, Order__r.Delivery_Date__c,Flower_Variety__r.Flower_Length__c,  Length__c, Order__r.Type__c, Order__r.Account__r.Name, Order__r.Account__r.Id, Order__r.Consignment_Number__c, Order__r.Account__r.ShippingAddress,  Order__c, Productid__c,  Bunching__c,  Pack_rates__c, Mix_Box_No__c, Order__r.Account__c  
                                         FROM Order_Product__c
                                         WHERE Id IN: resultIds ]; 
        
        if(!myList.isEmpty())
        {       
            set<String> setNumberOfboxes = new set<String>();
            for(integer x=0; x<myList.size(); x++)
            { 
                String productIdValue = (myList[x].Id == null) ? defaultValue: myList[x].Id; 
                TOTALBOXES_VALUE =(myList[x].Boxes__c == null && myList[x].Number_Of_Boxes__r.Boxes__c == null) ?  String.valueOf(1): myList[x].Number_Of_Boxes__r.Boxes__c != null ? String.valueOf(myList[x].Number_Of_Boxes__r.Boxes__c):String.ValueOf(myList[x].Boxes__c);
                BOXNO_VALUE = string.valueOf(x+1);
                CONSIGNMENTNUMBER_VALUE = String.isBlank(myList[x].Order__r.Consignment_Number__c)  ? defaultValue: myList[x].Order__r.Consignment_Number__c; 
                if(x==0 && myList.size() == 1)
                {
                    productIdString = productIdValue;
                    
                }
                else
                {
                    
                    if(myList[x].Number_Of_Boxes__c!=null)
                    {
                        setNumberOfboxes.add(myList[x].Number_Of_Boxes__c);
                    }
                     //productIdString += productSeparator+productIdValue;
                }
            }
            if(setNumberOfboxes.size()>0)
            { 
                List<String> numbxList = new List<String>();
                numbxList.addAll((Set<String>)JSON.deserialize(JSON.serialize(setNumberOfboxes), Set<String>.class));
                String rmString = String.join(numbxList, productSeparator);
                productIdString = rmString;
            }
           
            ORDERPRODUCT_VALUE = productIdString;
            
        }
       
        url +=CONSIGNMENTNUMBER_PARAM+'='+CONSIGNMENTNUMBER_VALUE+ '&'; 
        url +=BOXNO_PARAM+'='+BOXNO_VALUE+ '&';
        url +=TOTALBOXES_PARAM+'='+TOTALBOXES_VALUE+ '&';
        url +=ORDERPRODUCT_PARAM+'='+ORDERPRODUCT_VALUE+ '&';
        
        
        System.debug('PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP   URL '+url);
        
        String myBase64String = EncodingUtil.base64Encode(Blob.valueof(url)); 
        
        System.debug('MMMMMMMMMMMMM   URL '+myBase64String);
        
        //String encoded = EncodingUtil.urlEncode(url, 'UTF-8');        
        
        return myBase64String;
        
    }
    
    @AuraEnabled
    public static  list<Order_Product__c> updateOrderProducts(list<Order_Product__c> orderproducts)
    {
        try
        {
            update orderproducts;
        }
        catch(Exception e)
        {
            throw new AuraHandledException('Error:'+e.getMessage()); 
        }
        return orderproducts;
    }
}