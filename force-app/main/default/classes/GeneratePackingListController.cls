public class GeneratePackingListController 
{
    public String accId{get;set;}
    public String consignmentNo {get;set;}
    public List<Stock_In__c> exportOrders {get;set;}
    public String userFarm{get;set;}
    public String userFarmCode{get;set;}
    public Set<Id> orderIds = New Set<Id>();
    public List<Order_Product__c> orderOlis {get;set;}
    String newPKListId = '';
    public Map<String, Decimal> listConsumables {get;set;} 
    public list<wrapConsumables> consumableRecord{get;set;}
    public List<SelectOption> consignmentNumbers{get;set;}
    
    public GeneratePackingListController(ApexPages.StandardController controller) 
    {
        userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c; 
        userFarmCode = [Select Farm_Code__c From User Where Id = :UserInfo.getUserId()].Farm_Code__c; 
    }
    
    public void searchAccountOrders()
    {
        system.debug('AAAAAAA' + accId + 'farm' + userFarm + 'Consignment No' + consignmentNo);
        consumableRecord = new list<wrapConsumables>();
        exportOrders=[SELECT Id,Customer__r.Name,Box_Details__c,Inventory__c,Order__c,Farm__c,Type__c,isStocked_In__c
                        FROM Stock_In__c WHERE Customer__r.Name Like :accId+'%'
                        AND Consignment_No__c =: consignmentNo
                        AND Farm__c =:userFarm  
                        AND Type__c = 'Export Box' 
                        AND isStocked_In__c = true];
        
        system.debug('OOOOOOOOOO' + exportOrders);
        if(!exportOrders.isEmpty())
        {
            For(Stock_In__c exptOrd: exportOrders)
            {
                system.debug('exportOrds' + exptOrd.Order__c);
                orderIds.add(exptOrd.Order__c);
            }
            
            if(!orderIds.isEmpty())
            {
                orderOlis = [SELECT Id,Name,Boxes__c,Productid__c,Bunches__c,Bunching__c,Farm__c,Headsize__c,Pack_rates__c,Quantity__c,Order__c,
                             Order__r.Special_Instruction__c,Order__r.Delivery_Date__c,UnitPrice__c,Total_Price__c,
                             Flower_Food__r.Name,Flower_Food__c,Flower_Food__r.Flower_Code__c, Flower_Food_Quantity__c, 
                             Sleeve_Type__c,Sleeve_Type__r.Name,Sleeve_Type__r.Flower_Code__c, Sleeve_Quantity__c,Box_Type__c
                             FROM Order_Product__c WHERE Order__c IN : orderIds AND Farm__c =:userFarm AND Farm_Quantity__c > 0];
 
            }
            system.debug('================================================================>'+orderOlis);
            if(!orderOlis.isEmpty())
            {
                Decimal foodQty;
                for(AggregateResult flwfd:[SELECT Order__c ord,Flower_Food__r.Name name,Flower_Food__c,Flower_Food__r.Flower_Code__c code, SUM(Flower_Food_Quantity__c) qty,farm__c frm
                                           FROM Order_Product__c WHERE Order__c IN : orderIds AND Farm__c =:userFarm AND Flower_Food__c!=null AND Farm_Quantity__c > 0
                                           GROUP BY Flower_Food__r.Name,Flower_Food__c,Flower_Food__r.Flower_Code__c,farm__c,Order__c  ])
                {
                    consumableRecord.add(new wrapConsumables((String)flwfd.get('name'),(String)flwfd.get('code'),(decimal)flwfd.get('qty'),0,(String)flwfd.get('frm'),(string)flwfd.get('ord')));
                }
                for(AggregateResult slvs:[SELECT Order__c ord,Sleeve_Type__c sleeves,Sleeve_Type__r.Name name,Sleeve_Type__r.Flower_Code__c code, SUM(Sleeve_Quantity__c) qty,farm__c frm
                                           FROM Order_Product__c WHERE Order__c IN : orderIds AND Farm__c =:userFarm AND Sleeve_Type__c!=null AND Farm_Quantity__c > 0
                                          GROUP BY Sleeve_Type__c,Sleeve_Type__r.Name,Sleeve_Type__r.Flower_Code__c,farm__c,Order__c  ])
                {
                    consumableRecord.add(new wrapConsumables((String)slvs.get('name'),(String)slvs.get('code'),(decimal)slvs.get('qty'),0,(String)slvs.get('frm'),(string)slvs.get('ord')));
                }
                For(Order_Product__c prod: orderOlis)
                {
                    if(prod.Flower_Food__c != null)
                    {
                        
                        //listConsumables.put(prod.Flower_Food__c, + prod.Flower_Food_Quantity__c);
                    }
                    if(prod.Sleeve_Type__c != null)
                    {
                        //consumableRecord.add(new wrapConsumables(prod.Sleeve_Type__r.Name,prod.Sleeve_Type__r.Flower_Code__c,prod.Sleeve_Quantity__c,0,prod.Farm__c));
                        //listConsumables.put(prod.Sleeve_Type__c, + prod.Sleeve_Quantity__c);
                    }
                    
                }
                system.debug('List of Consumables:' + listConsumables );
            }
        }
        
        if(exportOrders.isEmpty())
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Warning, 'No Order is Packed.'));
        }
        
    }
    public class wrapConsumables
    {
        public string name{get; set;}
        public String consumableCode{get;set;}
        public decimal quantity{get;set;}
        public decimal price{get;set;}
        public string farm{get;set;}
        public string orderProductId{get; set;}
        public string orderId{get; set;}
        public wrapConsumables(string consumable, string code, decimal qty, decimal prc, string frm, String ordrId)
        {
            this.name = consumable;
            this.consumableCode = code;
            this.quantity = qty;
            this.price = prc;
            this.farm = frm;
            this.orderId = ordrId;
            //this.orderProductId = ordProdId;
        }
    }
    public void savePackingList()
    {
        List<Order__c> orders = New List<Order__c>();
        List<Order_Product__c> olis = New List<Order_Product__c>();
        Map<Id, List<Order_Product__c>> ordOlis = New Map<Id, List<Order_Product__c>>();
        Map<Id, Id>ordPackList = New Map<Id, Id>();
        List<Packing_List__c> packLists = New List<Packing_List__c>();
        Set<Id> pListIds = new Set<Id>();
        List<Packing_List_Items__c>packOlis = New List<Packing_List_Items__c>();
        
        if(!exportOrders.isEmpty())
        {
            For(Stock_In__c expOrd: exportOrders)
            {
                orderIds.add(expOrd.Order__c);
            }
            system.debug('Order Ids from Search' + orderIds);
        }
        
        if(!orderIds.isEmpty())
        {
           System.debug('Search Not Empty');
           orders = [SELECT Id,Account__r.Name,Account__c,Account__r.Group_Type__c,Consignment_Number__c,Shipping_Date__c,CurrencyIsoCode,PO_Number__c,Freight_Agent__c,
                                   (SELECT Id,Bunching__c,Name,Boxes__c,Farm_Quantity__c,UnitPrice__c,Farm__c,Order__c,Farm_Code__c,Flower_Variety__r.Flower_Code__c,Number_Of_Boxes__c,Number_Of_Boxes__r.Boxes__c 
                                    FROM Order_Products__r WHERE Farm__c =: userFarm AND Farm_Quantity__c > 0) 
                                    FROM Order__c WHERE id IN:orderIds ];
            
           system.debug('Orders' + orders);
           
            For(Order__c ord: orders)
            {
                for(Order_Product__c ordProds: ord.Order_Products__r)
                {
                    if(ordOlis.get(ord.Id) == null)
                    {
                        ordOlis.put(ord.Id, new List<Order_Product__c>());
                    }
                    
                    ordOlis.get(ord.Id).add(ordProds);
                }
                system.debug('Order Products' + ordOlis);
                system.debug('Consignment number' + ord.Consignment_Number__c);
                
                Packing_List__c packList = New Packing_List__c();
                packList.Consignment_No__c = string.valueOf(ord.Consignment_Number__c);
                packList.CurrencyIsoCode = ord.CurrencyIsoCode;
                packList.Order__c = ord.Id;
                packList.PO_Number__c = ord.PO_Number__c;
                packList.Customer_Name__c = ord.Account__c;
                packList.Shipping_Date__c = ord.Shipping_Date__c;
                packList.Farm__c = userFarm;
                packList.Freight_Agent__c = ord.Freight_Agent__c;
                if(ord.Account__r.Group_Type__c == 'Auction')
                {
                    packList.Invoice_Type__c = 'A/R Reserve';
                }
                else
                {
                    packList.Invoice_Type__c = 'A/R Invoice';
                }
                packLists.add(packList);
                system.debug('Packing List: ' + packList);
                
            }
            try
            {
                Database.SaveResult[] newPackList = Database.insert(packLists, false);
                system.debug('Packing List Created: ' + packLists);
                for(Database.SaveResult sr: newPackList)
                {
                    system.debug('Packing List Created222222222222222:' + sr);
                    if(sr.isSuccess())
                    {               
                        
                        pListIds.add(sr.getId());
                        
                    }
                 }
                system.debug('TTTTTTTTTT' + pListIds);
                 if(!pListIds.isEmpty())
                 {
                     For(Packing_List__c pl: [SELECT Id,Order__c FROM Packing_List__c WHERE ID IN: pListIds ])
                     {
                         ordPackList.put(pl.Order__c, pl.Id);
                     }
                     system.debug('TTTTTTTTTT1111111' + ordPackList);
                 }
                Integer count =0;
                if(!ordPackList.isEmpty()) 
                {
                    For(Id orderId: ordPackList.keySet())
                    {
                        For(Order_Product__c oli: ordOlis.get(orderId) )
                        {
                            if(oli.Number_Of_Boxes__c!=null)
                            {
                                if(count ==1)
                                {
                                    Packing_List_Items__c plItem = New Packing_List_Items__c();
                                    plItem.Flower_Name__c = oli.Name;
                                    plItem.Bunching__c = oli.Bunching__c;
                                    plItem.No_of_Boxes__c =   oli.Number_Of_Boxes__r.Boxes__c;
                                    plItem.Quantity__c = oli.Farm_Quantity__c;
                                    plItem.List_Price__c =  oli.UnitPrice__c;
                                    plItem.Farm__c = oli.Farm__c;
                                    plItem.Order_Product__c = oli.Id;
                                    plItem.Number_Of_Boxes__c = oli.Number_Of_Boxes__c;
                                    plItem.Packing_List__c = ordPackList.get(oli.Order__c);
                                    plItem.Flower_Code__c = oli.Flower_Variety__r.Flower_Code__c;
                                    packOlis.add(plItem);
                                }
                                count++;
                                
                            }
                            else
                            {
                                Packing_List_Items__c plItem = New Packing_List_Items__c();
                                plItem.Flower_Name__c = oli.Name;
                                plItem.Bunching__c = oli.Bunching__c;
                                plItem.No_of_Boxes__c =  oli.Boxes__c;
                                plItem.Quantity__c = oli.Farm_Quantity__c;
                                plItem.List_Price__c = oli.UnitPrice__c;
                                plItem.Farm__c = oli.Farm__c;
                                plItem.Order_Product__c = oli.Id;
                            	plItem.Number_Of_Boxes__c = oli.Number_Of_Boxes__c;
                                plItem.Packing_List__c = ordPackList.get(oli.Order__c);
                                plItem.Flower_Code__c = oli.Flower_Variety__r.Flower_Code__c;
                                packOlis.add(plItem);
                            }
                          
                            
                        }
                         for(wrapConsumables cons:consumableRecord)
                         {
                             Packing_List_Items__c plItem = New Packing_List_Items__c();
                             plItem.Quantity__c = cons.quantity;
                             plItem.Farm__c = cons.farm;
                             plItem.Flower_Name__c = cons.name;
                             plItem.List_Price__c = cons.price;
                             plItem.Packing_List__c = ordPackList.get(cons.orderId);
                             plItem.Flower_Code__c = cons.consumableCode;
                             plItem.isConsumable__c = true;
                             //system.debug('Order Id=========================================>'+ordPackList.get(cons.orderId)+'======>'+cons.orderId);
                             packOlis.add(plItem);
                         }
                    }
                    system.debug('Packing List Items:' + packOlis);
                   
                }
                
                system.debug('Packing List=========================>'+packOlis);
                if(packOlis.size() > 0 || !packOlis.isEmpty()) 
                {
                    insert packOlis;
                    system.debug('Packing List=========================>'+packOlis);
                    ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,'Packing List Saved Successfully!'));
                }
                
                
            }
            catch(DMLException ex)
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, 'Error Saving Packing List:  '+ ex.getMessage()));
            }
        }
    }
    List<SelectOption> options = new List<SelectOption>();
    public PageReference fetchConsignmentNumber()
    {
        consignmentNumbers = new List<SelectOption>();
        //and Account.Name like :accId+'%'
        system.debug('Account===========================================>'+accId);
        for(Opportunity opp:[SELECT Id,Name,Consignment_Number__c,CreatedDate,Delivery_Date__c 
                             FROM Opportunity WHERE StageName ='Ready for order' and Type_of_Order__c!=null and Account.Name like :accId+'%'  and 
                             Total_Product_Count__c!=null order by createdDate desc limit 5])
        {
            system.debug('Oppp=======================================>'+opp);
            String dt = DateTime.newInstance(opp.Delivery_Date__c.year(),opp.Delivery_Date__c.month(),opp.Delivery_Date__c.day()).format('dd-MM-YYYY');
            consignmentNumbers.add(new SelectOption(opp.Consignment_Number__c,opp.Consignment_Number__c+'__'+dt));
        }
        
        return null;
    }
}