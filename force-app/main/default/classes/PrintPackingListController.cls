public class PrintPackingListController 
{
    public String accId{get;set;}
    public String pkListNo{get;set;}
    public String consignmentNo{get;set;}
    public List<Packing_List_Items__c> pkOli{get;set;}
    public List<Packing_List_Items__c> pkOliConsumables{get;set;}
    public List<Packing_List__c> pkLists{get;set;}
    public Packing_List__c shippingInfo {get;set;}
    public List<Packing_List_Items__c> allPackedItems{get;set;}
    public list<wrapPackingList> wrappedPackingList{get;set;}
    public list<wrapPackingList> wrappedPackingListCons{get;set;}
    public List<Packing_List__c> conPackList{get;set;}
    public Packing_List__c conShippingInfo {get;set;}
    public Packing_List__c pList{get;set;}
    public Integer sumBoxes {get;set;}
    public Integer sumStems {get;set;}
    public List<Packing_List_Items__c> calcPackedItems{get;set;}
    public Account accAddressInfo{get;set;}
    public Decimal farmPremium{get;set;}
    public Decimal maasaiPremium{get;set;}
    public Decimal EqAgriPremium{get;set;}
   
    public Boolean fairTrade{get;set;}
    public List<SelectOption> consignmentNumbers{get;set;}
    
    public PrintPackingListController(ApexPages.StandardController controller) 
    {
        string userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c; 
        pList = (Packing_List__c) controller.getRecord();
        pList.Farm__c = userFarm;
    }
    
    public PageReference farmPackingList() 
    {
        return Page.FarmSpecificPackingList;
    }
    
    public PageReference consolidatedPackingList() 
    {
        return Page.ConsolidatedPackingList;
    }
     public PageReference consolidatedPackingListPDF() 
    {
        return Page.ConsilidatedPackinglistPDF;
    }
    public PageReference GeneratePackListPDF()
    {
        return Page.FarmSpecificPackingListPDF;
    }
    
    public void searchFarmPackList()
    {
        String farm = pList.Farm__c;
        accAddressInfo = New Account();
        pkOli = new list<Packing_List_Items__c>();
        pkOliConsumables = new list<Packing_List_Items__c>();
        accAddressInfo =[SELECT Id, Name, BillingStreet, BillingCity,BillingState, ShippingState, BillingCountry, BillingAddress, ShippingStreet,ShippingCity,ShippingCountry,ShippingAddress
                         	FROM Account WHERE Name Like :accId+'%' Limit 1];
        system.debug('Addressing Info' + accAddressInfo);
        
        system.debug('AAAAAAA: ' + accId + ' farm: ' + farm + ' Consignment No:' + consignmentNo);
        pkLists = [SELECT Id,Consignment_No__c,Farm__c,Total_Amount__c,Invoice_No__c,Shipping_Date__c,CurrencyIsoCode,Contact_Person__c,Total_Stems__c,
                   	Total_No_of_Boxes__c, Customer_Name__r.Fair_Trade__c, Customer_Name__r.Name,Freight_Agent__r.Freight_Agent__c,Name 
                    FROM Packing_List__c
                    WHERE Farm__c =: farm
                    AND Customer_Name__r.Name Like :accId+'%' 
                    AND Consignment_No__c =: consignmentNo
                    Limit 1];
        
        for(Packing_List_Items__c plis: [SELECT Id,Bunching__c,Amount__c,Farm__c,Flower_Name__c,No_of_Boxes__c,Sales_Price__c,Quantity__c,Stems_per_Box__c,List_Price__c,Packing_List__c,isConsumable__c
                    FROM Packing_List_Items__c 
                    WHERE Farm__c =: farm 
                    AND Packing_List__r.Customer_Name__r.Name  Like :accId+'%' 
                    AND Packing_List__r.Consignment_No__c =: consignmentNo])
        {
            if(plis.isConsumable__c)
            {
                pkOliConsumables.add(plis);
            }
            else
            {
                pkOli.add(plis);
            }
        }
        if(!pkLists.isEmpty())
        {
            shippingInfo = pkLists[0];
            farmPremium = pkLists[0].Total_Amount__c * 0.1; 
            fairTrade =  pkLists[0].Customer_Name__r.Fair_Trade__c;
            pkListNo = 'PK_' + pkLists[0].Name +'_' + system.now();
            system.debug('Fair Trade' + fairTrade);
        }
        if(pkOli.isEmpty())
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Warning, 'No Packing List Found.'));
            
        }
               
    }
	
    public void searchConsolidatedPackList()
    {
        system.debug('AAAAAAA' + accId + 'Consignment No' + consignmentNo);
        Decimal agri = 0;
        Decimal equ = 0;
         accAddressInfo = New Account();
         
        wrappedPackingList = new list<wrapPackingList>();
        wrappedPackingListCons = new list<wrapPackingList>();
        accAddressInfo =[SELECT Id, Name, BillingStreet, BillingCity, BillingCountry,BillingState,CurrencyIsoCode, ShippingState,BillingAddress,ShippingStreet, ShippingCity, ShippingCountry FROM Account WHERE Name Like :accId+'%' Limit 1];
        system.debug('Addressing Info' + accAddressInfo);
        
        conPackList = [SELECT Id,Consignment_No__c,Shipping_Date__c,Invoice_No__c,CurrencyIsoCode,Customer_Name__r.Name,Contact_Person__c,Order__r.Delivery_Date__c,
                       Customer_Name__r.Fair_Trade__c,Freight_Agent__r.Freight_Agent__c,Name   
                    		FROM Packing_List__c  
                    			WHERE Customer_Name__r.Name Like :accId+'%' 
                    				AND Consignment_No__c =: consignmentNo ORDER BY createdDate desc Limit 1];
        if(!conPackList.isEmpty())
        {
            fairTrade =conPackList[0].Customer_Name__r.Fair_Trade__c;
            conShippingInfo = conPackList[0];
            pkListNo = 'PK_' + conPackList[0].Name +'_' + system.now();
            
            
            allPackedItems = [SELECT Id,Bunching__c,Amount__c,Farm__c,Packing_List__r.CurrencyIsoCode,Flower_Name__c,Sales_Price__c,No_of_Boxes__c,Quantity__c,Stems_per_Box__c,List_Price__c,Packing_List__c,isConsumable__c
                              FROM Packing_List_Items__c WHERE Packing_List__r.Consignment_No__c =: consignmentNo 
                              AND Packing_List__r.Customer_Name__r.Name Like :accId+'%' AND Packing_List__c =: conPackList[0].Id ORDER BY Flower_Length__c, Flower_Name__c asc  ];
            for(Packing_List_Items__c pli:allPackedItems)
            {
                String regexNumber = '[a-zA-Z- ]{1,}|\\-';
                String regexString = '[0-9]{1,}|\\-';
                String variety=pli.Flower_Name__c.replaceAll(regexString, '');
                string length=pli.Flower_Name__c.replaceAll(regexNumber, '');
                if(pli.isConsumable__c)
                {
                    wrappedPackingListCons.add(new wrapPackingList(pli,variety,length));
                }
                else
                {
                    wrappedPackingList.add(new wrapPackingList(pli,variety,length));
                }
                
                
                
                //recordName.replaceAll(regex, '');
            }
            
            AggregateResult[] groupedResults = [SELECT SUM(No_of_Boxes__c)noBoxs, SUM(Quantity__c)qty FROM Packing_List_Items__c
                                                WHERE Packing_List__r.Consignment_No__c =: consignmentNo 
                                                AND Packing_List__r.Customer_Name__r.Name Like :accId+'%'
                                                AND No_of_Boxes__c != null
                                                AND Quantity__c != null
                                                AND Packing_List__c =: conPackList[0].Id];
            
            
            sumBoxes = integer.valueOf(groupedResults[0].get('noBoxs'));
            sumStems = integer.valueOf(groupedResults[0].get('qty'));
            
            AggregateResult[] consolidatedResults = [SELECT Farm__c,SUM(No_of_Boxes__c)farmNoBoxs, SUM(Quantity__c)farmQty,SUM(Amount__c)totAmnt, Packing_List__r.Invoice_No__c inv,Packing_List__r.CurrencyIsoCode codes
                                                     FROM Packing_List_Items__c
                                                     WHERE Packing_List__r.Consignment_No__c =: consignmentNo 
                                                     AND Packing_List__r.Customer_Name__r.Name Like :accId+'%'
                                                     AND No_of_Boxes__c != null
                                                     AND Quantity__c != null
                                                     AND Packing_List__c =: conPackList[0].Id
                                                     GROUP BY Farm__c,Packing_List__r.Invoice_No__c,Packing_List__r.CurrencyIsoCode];
            
            
            calcPackedItems = New List<Packing_List_Items__c>();
            
            for (AggregateResult ar : consolidatedResults)  
            {
                System.debug('Farm Boxes' + ar.get('farmNoBoxs') + 'Total AR: ' + ar);
                System.debug('Average amount' + ar.get('farmQty') + 'Total AR: ' + ar);
                Packing_List_Items__c pli = new Packing_List_Items__c();
                pli.Farm__c = (string)ar.get('Farm__c');
                pli.No_of_Boxes__c = (decimal)ar.get('farmNoBoxs');
                pli.Quantity__c = (decimal)ar.get('farmQty');
                pli.Invoice_Amount__c = (decimal)ar.get('totAmnt');
                pli.Invoice_No__c = (string)ar.get('inv');
                pli.Total__c = (decimal)ar.get('totAmnt')*0.1;
                pli.CurrencyIsoCode = (String)ar.get('codes');
                system.debug('================================================>'+pli.CurrencyIsoCode);
                calcPackedItems.add(pli);
                
                if(fairTrade && (string)ar.get('Farm__c') == 'Maasai')
                {
                    maasaiPremium = (decimal)ar.get('totAmnt') * 0.1;
                }
                else if (fairTrade && (string)ar.get('Farm__c') == 'Agriflora')
                {
                    agri = (decimal)ar.get('totAmnt');   
                }
                
                else if (fairTrade && (string)ar.get('Farm__c') == 'Equator')
                {
                    equ = (decimal)ar.get('totAmnt');   
                }
                if(equ != null && agri != null)
                {
                    EqAgriPremium = (equ + agri)*0.1;
                }
                
            }
            system.debug('Packing List=================>'+calcPackedItems);
            if(allPackedItems.isEmpty())
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Warning, 'No Packing List Found.'));
            }
        }
    }
    public class wrapPackingList
    {
        public string variety {get;set;}
        public string length {get;set;}
        public Packing_List_Items__c packitem{get;set;}
        public  wrapPackingList(Packing_List_Items__c packlistItem, string flower, string len)
        {
            this.variety = flower;
            this.length = len;
            this.packitem = packlistItem;
        }
    }
    public PageReference fetchConsignmentNumber()
    {
        consignmentNumbers = new List<SelectOption>();
        //and Account.Name like :accId+'%'
        system.debug('Account===========================================>'+accId);
        consignmentNumbers.add(new SelectOption('',''));
        for(Opportunity opp:[SELECT Id,Name,Consignment_Number__c,CreatedDate,Delivery_Date__c
                             FROM Opportunity WHERE StageName ='Ready for order' and Type_of_Order__c!=null and Account.Name like :accId+'%'  and 
                             Total_Product_Count__c!=null order by createdDate desc limit 5])
        {
            system.debug('Oppp=======================================>'+opp);
            String dt = DateTime.newInstance(opp.Delivery_Date__c.year(),opp.Delivery_Date__c.month(),opp.Delivery_Date__c.day()).format('dd-MM-YYYY');
            consignmentNumbers.add(new SelectOption(opp.Consignment_Number__c,opp.Consignment_Number__c+'__'+dt));
        }
        system.debug('Consignment number============================>'+consignmentNumbers);
        return null;
        //
    }
}