/*
    This class is used to create clones of the opportunity and its associated Opportunity products, Original Order and Order with farm splits (order Products)
*/
public with sharing class RepeatOpportunties 
{
    public static void RepeatOpportunties(map<Date, list<Opportunity>> mapOpp) 
    {
        system.debug('VVVVVVVVVVVVVVVVVVVVVVVVVVVVVHHHHHHHHHHHH'+mapOpp);
        Map<Id, List<OpportunityLineItem>> orgOppsWithLI = New Map<Id, List<OpportunityLineItem>>();
        Map<Id, List<OpportunityLineItem>> newOppsWithLI = New Map<Id, List<OpportunityLineItem>>();
        Map<Id, Opportunity> oppsMap = new Map<Id, Opportunity>();
        list<OpportunityLineItem> clonedOpplines = new list<OpportunityLineItem>();
        List<Order__c> clonedOrders = new List<Order__c>();
        list<Opportunity> clonedOpps =  new list<Opportunity>();
        List<Order_Product__c> orderProds = new List<Order_Product__c>(); 
        Set<Id> newOrdIds = new Set<Id>();
        Set<Id> oppIds = new Set<Id>();
        Set<Id> newOppIds = new Set<Id>();
        Set<String> oppIdsStr = new Set<String>();
        Map<Id,Id> oldNewOpps = new Map<Id,Id>();
        Map<Id,List<Order_Product__c>> orgOrdsWithLI = New Map<Id, List<Order_Product__c>>();
        Map<Id, Order__c> orgOppOrd = New Map<Id, Order__c>();
        Map<Id,Id>oldNewOrdrs = New Map<Id, Id>();
        Map<Id, Id> newOrdOpps = new Map<Id, Id>();
        Set<Id>newOppOliIds = new Set<Id>();
        map<Id,Date> mapDeliveryDate =  new  map<Id,Date>();
        Map<Id, Original_Order__c> orgOrds = New Map<Id, Original_Order__c>();
        List<Original_Order__c> clonedOrgOrds = New List<Original_Order__c>();
        
        for(Date closedate: mapOpp.keySet())
        {
            for(Opportunity opp: mapOpp.get(closedate))
            {
                mapDeliveryDate.put(opp.Id,closedate);
                oppIds.add(opp.Id);
                oppIdsStr.add(String.valueOf(opp.Id));
                Opportunity oppCloneCopy = new Opportunity();
                oppCloneCopy  = opp.clone(false, true, false, false);
                oppCloneCopy.Name = oppCloneCopy.Name + ' ' + closedate;
                oppCloneCopy.StageName = 'Ready for order';
                oppCloneCopy.Parent_Opportunity__c = opp.id;
                oppCloneCopy.CloseDate = closedate;
                oppCloneCopy.Pricebook2Id= opp.Pricebook2Id;
                oppCloneCopy.Schedule__c = '';
                oppCloneCopy.Lastcreateddayschedule__c = '';
                oppCloneCopy.NextScheduledDate__c = null;
                oppCloneCopy.Delivery_Date__c = closedate;
                oppCloneCopy.Shipping_Date__c = null;
                oppCloneCopy.Consignment_Number__c = null;
                oppCloneCopy.isClone__c = true;
                clonedOpps.add(oppCloneCopy);
                         
            }
            system.debug('CCCCCCCCCCCC' +clonedOpps );
           
        }
        
        //Populate Opportunity with its line items, Original Order and Order
        

        
        //In the try, attempt to clone the opportunity and associated products, original order and order with products. When an error is encounterd it will escape from the try.
        
        try
        {
            list<Database.SaveResult> saveCloneOpp = Database.insert(clonedOpps);
            map<Id,Id> mapNewOpp = new map<Id,Id>();
            for(Opportunity oppRec:clonedOpps)
            {
                mapNewOpp.put(oppRec.Id, oppRec.getCloneSourceId());
            }
            map<Id,list<Opportunity>> mapExistingOpp = new map<Id,list<Opportunity>>();
            for(Opportunity opp:[SELECT Id, Name, AccountId,Consignment_Number__c,Parent_Opportunity__c,Delivery_Date__c,CloseDate,
                                 
                                 (SELECT Id,Account__c,Additional_Delivery_Information__c,Amount__c,Auction__c,Status__c,Consignment_Number__c,CurrencyIsoCode,Delivery_Date__c,Drop_Point__c,Freight_Agent__c,Frequency__c,Frequency_Option__c,
                                  In_Export__c,Leader__c,Loader__c,Opportunity__c,OpportunityId__c,Name,Order_Number__c,Original_Split_Order__c,PO_Number__c,Progression_Status__c,S_Number__c,Schedule__c,Schedule_End_Date__c,Schedule_Start_Date__c,
                                  Shipping_Date__c,Special_Instruction__c,Type__c  FROM Orders__r),
                                 
                                 (SELECT Id, Quantity,UOM__c,Mix_Box_No__c,Mixed_Rainbow_Qty__c,ListPrice,OpportunityId,PriceBookEntry.UnitPrice,PricebookEntry.Name, PricebookEntry.product2.ProductCode,
                                  Product2Id,UnitPrice,Headsize__c,Box_Type__c,Pack_rates__c,Bunching__c,Cut_Stage__c,Flower_Food__c,Sleeve_Type__c,Tags__c,PricebookEntryId,Number_Of_Boxes__c,Bunch_Number__c,isMixed__c,isRainbow__c FROM OpportunityLineItems),
                                 
                                 (SELECT Id,Box_Type__c,Boxes__c,Bunch_Number__c,Bunches__c,Bunching__c,Classification__c,CurrencyIsoCode,Current_Stock__c,Cut_Stage__c,Farm__c,Farm_Quantity__c,Flower_Food__c,
                                  Flower_Variety__c,Headsize__c,isMixed__c,isMixedRainbow__c,isRainbow__c,Length__c,Mix_Box_No__c,Mixed_Created__c,Mixed_Rainbow__c,Mixed_Rainbow_Qty__c,Not_Assigned__c,Number_Of_Boxes__c,
                                  Number_of_Bunch__c,Opportunity__c,Opportunity_Product_Id__c,OpportunityId__c,Name,Pack_rates__c,Product__c,Productid__c,Quantity__c,UnitPrice__c,Sleeve_Type__c,Status__c,Tags__c,UOM__c FROM Original_Orders__r WHERE Name !='Mixed' AND Name !='Rainbow'),
                                 
                                 (SELECT Id,Allocated_Quantity__c,Approval_Status__c,Box_Type__c,Boxes__c,Bucket_Day_Color__c,Buckets_Allocated__c,Bunch_Number__c,Bunch_Number_Text__c,Bunching__c,
                                  Comments__c,Status__c,Current_Stock__c,Cut_Stage__c,delDate__c,Description__c,Email_HQ__c,Farm__c,Farm_Order_Start_Time__c,Farm_Quantity__c,Flower_Food__c,Flower_Food_Quantity__c,
                                  Flower_Variety__c,Forecast_Inventory__c,Forecast_Stock_in__c,Headsize__c,Inventory__c,isMixed__c,isMixedRainbow__c,isRainbow__c,isSubstitute__c,Length__c,Mix_Box_No__c,Mixed_Rainbow_Qty__c,
                                  Not_Assigned__c,Number_Of_Boxes__c,Number_of_Bunches__c,Opportunity__c,Opportunity_Product_Id__c,OpportunityId__c,Order__c,Name,Pack_rates__c,Packing_List__c,Processing_Status__c,Product__c,
                                  Product_UniqueId__c,Productid__c,Reminder_Date__c,Reminder_Set__c,UnitPrice__c,Scanned_Allocated_Quantity__c,Scanned_Bunches__c,Shortfall_Quantity__c,Sleeve_Quantity__c,Sleeve_Type__c,Status_Code__c,
                                  Quantity__c,Tags__c,Tags_Quantity__c,Total_Stems__c,Unapproved_Buckets__c,Unapproved_Quantity__c,UOM__c,Variety_To_Cutback__c FROM Order_Products__r)
                                 
                                 FROM Opportunity WHERE Id IN: oppIds])
            {
                if(mapExistingOpp.get(opp.Id)==null)
                {
                    mapExistingOpp.put(opp.Id, new list<Opportunity>());
                }
                mapExistingOpp.get(opp.Id).add(opp);
            }
            for(Id newOppId:mapNewOpp.keySet())
            {
                if(mapExistingOpp.containsKey(mapNewOpp.get(newOppId)))
                {
                    for(Opportunity opp:mapExistingOpp.get(mapNewOpp.get(newOppId)))
                    {
                        for(OpportunityLineItem oppProd: opp.OpportunityLineItems)
                        {
                            OpportunityLineItem cloneOppProd = new OpportunityLineItem();
                            cloneOppProd = oppProd.clone(false, true, false, false);
                            cloneOppProd.OpportunityId = newOppId;
                            clonedOpplines.add(cloneOppProd);
                        }
                        for(Order__c ord:opp.Orders__r)
                        {
                            Order__c cloneOrd = new Order__c();
                            cloneOrd = ord.clone(false, true, false, false);
                            cloneOrd.Status__c = 'HQ Confirmed';
                            cloneOrd.OpportunityId__c = newOppId;
                            cloneOrd.Opportunity__c = newOppId;
                            cloneOrd.Original_Split_Order__c = ord.Id;
                            cloneOrd.Schedule__c = '';
                            cloneOrd.Delivery_Date__c = null;
                            cloneOrd.Shipping_Date__c = null;
                            cloneOrd.Name = opp.Name;
                            cloneOrd.Progression_Status__c = null;
                            clonedOrders.add(cloneOrd);
                        }
                    }
                }
            }
            list<Database.SaveResult> saveClonedOppProd = Database.insert(clonedOpplines);
            map<String,Id> mapSavedOppProd = new map<String,Id>();
            for(OpportunityLineItem oppProds: clonedOpplines)
            {
                	mapSavedOppProd.put(oppProds.getCloneSourceId()+'_'+oppProds.OpportunityId,oppProds.Id);
            }
            list<Database.SaveResult> saveCloneOrder = Database.insert(clonedOrders);
            map<String,Id> mapSavedOrder = new map<String,Id>();
            for(Order__c ord:clonedOrders)
            {
                mapSavedOrder.put(ord.getCloneSourceId()+'_'+ord.Opportunity__c,ord.Id);
            }
            for(Id newOppId:mapNewOpp.keySet())
            {
                if(mapExistingOpp.containsKey(mapNewOpp.get(newOppId)))
                {
                    for(Opportunity opp:mapExistingOpp.get(mapNewOpp.get(newOppId)))
                    {
                        for(Original_Order__c orgOrd: opp.Original_Orders__r)
                        {
                            Original_Order__c cloneOriginalOrd = new Original_Order__c();
                            cloneOriginalOrd = orgOrd.clone(false, true, false, false);
                            cloneOriginalOrd.Opportunity__c = newOppId;
                            cloneOriginalOrd.OpportunityId__c = newOppId;
                            cloneOriginalOrd.Opportunity_Product_Id__c =  mapSavedOppProd.get(orgOrd.Opportunity_Product_Id__c+'_'+newOppId);
                            clonedOrgOrds.add(cloneOriginalOrd);
                        }
                        for(Order_Product__c ordProd: opp.Order_Products__r)
                        {
                            Order_Product__c cloneorderProd = new Order_Product__c();
                            cloneorderProd = ordProd.clone(false, true, false, false);
                            cloneorderProd.Variety_To_Cutback__c = null;
                            cloneorderProd.Opportunity__c = newOppId;
                            cloneorderProd.OpportunityId__c = newOppId;
                            cloneorderProd.Opportunity_Product_Id__c = mapSavedOppProd.get(ordProd.Opportunity_Product_Id__c+'_'+newOppId);
                            cloneorderProd.Order__c = mapSavedOrder.get(ordProd.Order__c+'_'+newOppId);
                            cloneorderProd.Packing_List__c = null;
                            cloneorderProd.Scanned_Allocated_Quantity__c = null;
                            cloneorderProd.Reminder_Date__c = null;
                            cloneorderProd.Reminder_Set__c = false;
                            cloneorderProd.Scanned_Bunches__c = null;
                            cloneorderProd.Shortfall_Quantity__c = null;
                            cloneorderProd.Approval_Status__c = null;
                            cloneorderProd.Unapproved_Buckets__c = null;
                            cloneorderProd.Unapproved_Quantity__c = null;
                            cloneorderProd.Allocated_Quantity__c = null;
                            cloneorderProd.Processing_Status__c = null;
                            cloneorderProd.Farm_Order_Start_Time__c = null;
                            orderProds.add(cloneorderProd);
                        }
                    }
                }
            }
            Database.SaveResult[] srList = Database.insert(clonedOrgOrds);
            String error = '';
            for (Database.SaveResult sr : srList) 
            {
                if (sr.isSuccess()) {
                    // Operation was successful, so get the ID of the record that was processed
                    System.debug('Successfully inserted account. Account ID: ' + sr.getId());
                }
                else 
                {
                    // Operation failed, so get all errors                
                    for(Database.Error err : sr.getErrors()) 
                    {
                        error += 'The following error has occurred. '+ err.getStatusCode() + ': ' + err.getMessage() +': '+err.getFields();
                        
                        System.debug('The following error has occurred.');                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('Account fields that affected this error: ' + err.getFields());
                    }
                }
            }
            if(String.isNotBlank(error))
            {
                ErrorLog(error,null,null);
            }
            
            list<Database.SaveResult> saveOrdrProd = Database.insert(orderProds);
        }
        /*catch(Exception ex)
        {
            
            system.debug('CCCCCCCCCCCCEEEEEEEEEEEE' + ex.getMessage());
        }*/
        catch(DmlException e) 
        {
            String error = e.getMessage()+' Line Number'+e.getLineNumber();
            ErrorLog(error,null,null);
            System.debug('The following exception has occurred: ' + e.getMessage());
            
        }




    }
    public static void ErrorLog(String error, String recordId, String userId)
    {
        Error_Logs__c errorLog = new Error_Logs__c();
        errorLog.Description__c = error;
        if(string.isNotBlank(recordId))
        {
        	errorLog.Record_ID__c = recordId;
        }
        if(String.isNotBlank(userId))
        {
            errorLog.User__c = userId;
        }
        insert errorLog;

        
        
    }
}