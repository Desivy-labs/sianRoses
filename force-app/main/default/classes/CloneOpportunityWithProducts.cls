public with sharing class CloneOpportunityWithProducts 
{
	
    
    public CloneOpportunityWithProducts(ApexPages.StandardController controller) 
    {
        Id oppId = ApexPages.currentPage().getParameters().get('id');

    }
    
    public PageReference CloneOpportunity()
    {
        Id cloneOppId;
        Id oppId = ApexPages.currentPage().getParameters().get('id');
        List<OpportunityLineItem> cloneOlis = New List<OpportunityLineItem>();
        List<Order_Product__c> cloneOrderProds = New List<Order_Product__c>();
        list<original_order__c> cloneOriginalOrders = new list<original_order__c>();
		//List<opportunity>clonedOpps = New List<Opportunity>();
        
        Opportunity currentOpp = [SELECT Id,Name,AccountId,Primary_Contact__c,Delivery_Date__c,StageName,CloseDate,Pricebook2Id,
                                  Type,Type_of_Order__c,Freight_Agent__c,Shipping_Date__c
                                  FROM Opportunity WHERE Id = : oppId];
        
		Order__c existingOrder = [SELECT Id,Account__c,Additional_Delivery_Information__c,Amount__c,Auction__c,Status__c,Consignment_Number__c,CurrencyIsoCode,Delivery_Date__c,Drop_Point__c,Freight_Agent__c,Frequency__c,Frequency_Option__c,
                               In_Export__c,Leader__c,Loader__c,Opportunity__c,OpportunityId__c,Name,Order_Number__c,Original_Split_Order__c,PO_Number__c,Progression_Status__c,S_Number__c,Schedule__c,Schedule_End_Date__c,Schedule_Start_Date__c,
                               Shipping_Date__c,Special_Instruction__c,Type__c FROM Order__c WHERE Opportunity__c =:oppId];
                               
        List<OpportunityLineItem> currentOppOlis =[SELECT Id, Quantity,UOM__c,Mix_Box_No__c,Mixed_Rainbow_Qty__c,ListPrice,OpportunityId,PriceBookEntry.UnitPrice,PricebookEntry.Name, PricebookEntry.product2.ProductCode,
                                  		Product2Id,UnitPrice,Headsize__c,Box_Type__c,Pack_rates__c,Bunching__c,Cut_Stage__c,Flower_Food__c,Sleeve_Type__c,Tags__c,PricebookEntryId,Number_Of_Boxes__c,Bunch_Number__c,isMixed__c,isRainbow__c
											FROM OpportunityLineItem WHERE OpportunityId = : oppId];
        
        list<Original_Order__c> origninalOrder = [SELECT Id,Box_Type__c,Boxes__c,Bunch_Number__c,Bunches__c,Bunching__c,Classification__c,CurrencyIsoCode,Current_Stock__c,Cut_Stage__c,Farm__c,Farm_Quantity__c,Flower_Food__c,
                                                 Flower_Variety__c,Headsize__c,isMixed__c,isMixedRainbow__c,isRainbow__c,Length__c,Mix_Box_No__c,Mixed_Created__c,Mixed_Rainbow__c,Mixed_Rainbow_Qty__c,Not_Assigned__c,Number_Of_Boxes__c,
                                                 Number_of_Bunch__c,Opportunity__c,Opportunity_Product_Id__c,OpportunityId__c,Name,Pack_rates__c,Product__c,Productid__c,Quantity__c,UnitPrice__c,Sleeve_Type__c,Status__c,Tags__c,UOM__c 
                                                 FROM Original_Order__c WHERE Opportunity__c = : oppId AND Name !='Mixed' AND Name !='Rainbow'];
        
        
        list<Order_Product__c> existingOrderProd = [SELECT Id,Allocated_Quantity__c,Approval_Status__c,Box_Type__c,Boxes__c,Bucket_Day_Color__c,Buckets_Allocated__c,Bunch_Number__c,Bunch_Number_Text__c,Bunching__c,
                                                    Comments__c,Status__c,Current_Stock__c,Cut_Stage__c,delDate__c,Description__c,Email_HQ__c,Farm__c,Farm_Order_Start_Time__c,Farm_Quantity__c,Flower_Food__c,Flower_Food_Quantity__c,
                                                    Flower_Variety__c,Forecast_Inventory__c,Forecast_Stock_in__c,Headsize__c,Inventory__c,isMixed__c,isMixedRainbow__c,isRainbow__c,isSubstitute__c,Length__c,Mix_Box_No__c,Mixed_Rainbow_Qty__c,
                                                    Not_Assigned__c,Number_Of_Boxes__c,Number_of_Bunches__c,Opportunity__c,Opportunity_Product_Id__c,OpportunityId__c,Order__c,Name,Pack_rates__c,Packing_List__c,Processing_Status__c,Product__c,
                                                    Product_UniqueId__c,Productid__c,Reminder_Date__c,Reminder_Set__c,UnitPrice__c,Scanned_Allocated_Quantity__c,Scanned_Bunches__c,Shortfall_Quantity__c,Sleeve_Quantity__c,Sleeve_Type__c,Status_Code__c,
                                                    Quantity__c,Tags__c,Tags_Quantity__c,Total_Stems__c,Unapproved_Buckets__c,Unapproved_Quantity__c,UOM__c,Variety_To_Cutback__c FROM Order_Product__c WHERE Order__c =:existingOrder.Id ];
        
        Opportunity oppCloneCopy = new Opportunity();
        oppCloneCopy  = currentOpp.clone(false, true, false, false);
        oppCloneCopy.Name = 'Copy of ' + oppCloneCopy.Name;
        oppCloneCopy.StageName = 'Prospecting';
        oppCloneCopy.CloseDate = system.today() + 7;
      	oppCloneCopy.Schedule__c = '';
        oppCloneCopy.isClone__c = true;
        oppCloneCopy.Delivery_Date__c = null;
        oppCloneCopy.Shipping_Date__c = null;
		oppCloneCopy.Lastcreateddayschedule__c = '';
        oppCloneCopy.NextScheduledDate__c = null;
        oppCloneCopy.Consignment_Number__c = null;
        
        
        system.debug('Opportunity Pricebook is: ' + currentOpp.Pricebook2Id);
       try
        {
            Database.SaveResult clonedOpp = Database.insert(oppCloneCopy, false);
            system.debug('Cloned Opportunity' + clonedOpp);
            if(clonedOpp.isSuccess())
            {               
                cloneOppId = clonedOpp.getId();
                
                Order__c orderClone = new Order__c();
                orderClone = existingOrder.clone(false, true, false, false);
                orderClone.Name = 'Copy of ' + orderClone.Name;
                orderClone.Schedule__c = '';
                orderClone.Delivery_Date__c = null;
                orderClone.Shipping_Date__c = null;
                orderClone.Lastcreateddayschedule__c = null;
                orderClone.Consignment_Number__c = null;
                orderClone.Schedule_End_Date__c = null;
                orderClone.Schedule_Start_Date__c = null;
                orderClone.OpportunityId__c = cloneOppId;
                orderClone.Opportunity__c = cloneOppId;
                orderClone.Additional_Delivery_Information__c = null;
                orderClone.Progression_Status__c = null;
                orderClone.Status__c = 'HQ Confirmed';
                Database.SaveResult saveClonedOrder = Database.insert(orderClone);
                if(!currentOppOlis.isEmpty())
                {
                    system.debug('The clone pricebook is ' + [Select Id,Pricebook2Id From Opportunity Where Id =: cloneOppId]);
                    For(OpportunityLineItem oli: currentOppOlis)
                    {
                        OpportunityLineItem cloneOli = new OpportunityLineItem();
                        cloneOli = oli.clone(false, true, false, false);
                        cloneOli.OpportunityId = cloneOppId;
                        cloneOlis.add(cloneOli);
                    }
                    map<Id,Id> mapOppProdIdOrderProdId = new map<Id,Id>();
                    if(!cloneOlis.isEmpty())
                    {
                        Database.SaveResult[] cloneOppOlis = Database.insert(cloneOlis, false);
                        for(OpportunityLineItem oliClone:cloneOlis)
                        {
                            mapOppProdIdOrderProdId.put(oliClone.getCloneSourceId(),oliClone.Id);
                        }
                        system.debug('Inserted Opportunity Products' + cloneOppOlis);
                    }
                    
                    
                    if(saveClonedOrder.isSuccess())
                    { 
                        if(!origninalOrder.isEmpty())
                        {
                            for(Original_Order__c orignal:origninalOrder)
                            {
                                Original_Order__c cloneOriginalOrd = new Original_Order__c();
                                cloneOriginalOrd = orignal.clone(false, true, false, false);
                                cloneOriginalOrd.Opportunity__c = cloneOppId;
                                cloneOriginalOrd.OpportunityId__c = cloneOppId;
                                cloneOriginalOrd.Opportunity_Product_Id__c =  mapOppProdIdOrderProdId.get(orignal.Opportunity_Product_Id__c);
                                cloneOriginalOrders.add(cloneOriginalOrd);
                            }
                        }
                        list<Database.SaveResult> saveOrignalOrdr = Database.insert(cloneOriginalOrders);
                        if(!existingOrderProd.isEmpty())
                        {
                            for(Order_Product__c orderProd:existingOrderProd)
                            {
                                Order_Product__c cloneorderProd = new Order_Product__c();
                                cloneorderProd = orderProd.clone(false, true, false, false);
                                cloneorderProd.Variety_To_Cutback__c = null;
                                cloneorderProd.Opportunity__c = cloneOppId;
                                cloneorderProd.OpportunityId__c = cloneOppId;
                                cloneorderProd.Opportunity_Product_Id__c = mapOppProdIdOrderProdId.get(orderProd.Opportunity_Product_Id__c);
                                cloneorderProd.Order__c = saveClonedOrder.getId();
                                cloneorderProd.Packing_List__c = null;
                                cloneorderProd.Scanned_Allocated_Quantity__c = null;
                                cloneorderProd.Reminder_Date__c = null;
                                cloneorderProd.Reminder_Set__c = false;
                                cloneorderProd.Scanned_Bunches__c = null;
                                cloneorderProd.Shortfall_Quantity__c = null;
                                cloneorderProd.Allocated_Quantity__c = null;
                                cloneorderProd.Approval_Status__c = null;
                                cloneorderProd.Unapproved_Buckets__c = null;
                            	cloneorderProd.Unapproved_Quantity__c = null;
                                cloneorderProd.Processing_Status__c = null;
                                cloneorderProd.Farm_Order_Start_Time__c = null;
                                cloneOrderProds.add(cloneorderProd);
                            }
                        } 
                    }
                    list<Database.SaveResult> saveOrderProd = Database.insert(cloneOrderProds);
                }
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.info, 'Your opportunity is being cloned'));  
              }

        }
        catch(DMLException ex)
        {
            system.debug('Error' + ex);
        }
        
        String url = '/'+  cloneOppId;
        pagereference pageref = new pagereference(url); 
        pageref.setredirect(true); 
        return pageref;
    }
}