public with sharing class DisplayOrderProductForSheets
{
    Public Date delDate{get;set;}
    
    public Opportunity opp {get;set;}
   
    public list<Order_Product__c> ordprods {get;set;}
    public list<wrapLoadRecord> aggOrderProduct {get;set;}
    public map<String,map<Decimal,list<Order_Product__c>>> mixedOrders{get;set;}
    public map<String,map<Decimal, map<Decimal,list<Order_Product__c>>>> rainbowOrders{get;set;}
    
    public map<String,map<String,list<Order_Product__c>>> mixedOrderBoxes{get;set;}
    public map<String,map<String,list<Order_Product__c>>> raibowOrderBoxes{get;set;}
    public map<Id,list<Order_Product__c>> orderProduct {get;set;}
    //public decimal totalboxes=0;
    public String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
    
    public map<Id,wrapTotalvalues> mapTotalValues {get;set;}
    public map<String,wrapTotalvalues> mapTotalValueMixed {get;set;}
    public map<String,wrapTotalvalues> mapTotalValueRainbow {get;set;}
    public set<String> rainbowReferenceKey{get;set;}
    
    public DisplayOrderProductForSheets()
    {
                /* AggregateResult[] aggOrderProduct= [SELECT 
        id,SUM(boxes__c),
        order__r.Account__r.Name,Farm__c
        FROM Order_Product__c 
        WHERE Farm__c=:farm
        AND Farm_Quantity__c  != NULL
        GROUP BY order__r.Account__r.Name,id,Farm__c                  
        ORDER BY order__r.Account__r.Name ASC
        
        ]; */   
        
        fetchOrderProductRecords(date.today());
        
    }
    
    public void selectedOrderProducts()
    {
        fetchOrderProductRecords(delDate);
    }
    
    
    
    
    
     public PageReference GenerateLoadingCSV() 
    {
        System.debug('XXXXLLLLLSSS' +orderProduct);
         System.debug('XXXXLLLLLSSS111' +ordprods);
        PageReference pr = new PageReference('/apex/loadingSheetCsv');
       
       pr.setRedirect(false);
        
        return pr;
 
    }
    
         public PageReference GenerateLoadingPDF() 
    {
        System.debug('XXXXLLLLLSSS' +orderProduct);
         System.debug('XXXXLLLLLSSS111' +ordprods);
        PageReference pr = new PageReference('/apex/loadingSheetPDF');
       
       pr.setRedirect(false);
        
        return pr;
 
    }
    
    
    public PageReference GenerateGradingCSV() 
    {
        System.debug('XXXXLLLLLSSS' +orderProduct);
         System.debug('XXXXLLLLLSSS111' +ordprods);
        PageReference pr = new PageReference('/apex/gradingSheetCsv');
       
       pr.setRedirect(false);
        
        return pr;
 
    }
    
    public PageReference GenerateGradingPDF() 
    {
        System.debug('XXXXLLLLLSSS' +orderProduct);
         System.debug('XXXXLLLLLSSS111' +ordprods);
        PageReference pvf = new PageReference('/apex/gradingSheetPDF');
       
       pvf.setRedirect(false);
        
        return pvf;
 
    }

    public void fetchOrderProductRecords(Date deliveryDate)
    {
		system.debug('=================================>Delivery Date'+deliveryDate);
        mapTotalValues = new map<Id,wrapTotalvalues>();
        mapTotalValueMixed = new map<String,wrapTotalvalues>();
        mapTotalValueRainbow =  new map<String,wrapTotalvalues>();
       
        rainbowReferenceKey = new set<String>();
        
        
        raibowOrderBoxes = new map<String,map<String,list<Order_Product__c>>>();
        mixedOrderBoxes = new map<String,map<String,list<Order_Product__c>>>();
        mixedOrders = new map<String,map<Decimal,list<Order_Product__c>>>();
        orderProduct = new map<Id,list<Order_Product__c>>();
        rainbowOrders = new map<String,map<Decimal, map<Decimal,list<Order_Product__c>>>>();
        set<Id> orderprodIds = new set<Id>();
        set<Id> orderids = new set<Id>();
        list<Order_Product__c> orderproductRecords = [SELECT 
                        id,name,bunches__c,Length__c,Total_Stems__c,boxes__c,Pack_rates__c,order__r.Loader__c,order__r.Leader__c,bunching__c,Mix_Box_No__c,
                        Sleeve_Type__c,Buckets_Allocated__c,Flower_Food__c,order__r.delivery_date__c,order__r.Freight_AgentN__c,order__r.Freight_Agent__c,Flower_Food__r.Name, order__r.Type__c,Mixed_Rainbow_Qty__c,
                        Sleeve_Type__r.Name,order__r.Account__r.Name,Farm__c ,Quantity__c, Farm_Quantity__c,Sleeve_Quantity__c,Flower_Food_Quantity__c,Tags__c,Tags_Quantity__c,Bucket_Day_Color__c,
                        Number_Of_Boxes__c,Number_Of_Boxes__r.Boxes__c,isMixedRainbow__c,Bunch_Number__c,isRainbow__c,isMixed__c,Opportunity__c,Opportunity__r.Name,Order__c,Description__c
                        FROM Order_Product__c 
                        WHERE order__r.delivery_date__c = :deliveryDate
                        AND Farm__c=:farm
                        AND Farm_Quantity__c  != NULL
                        ORDER BY order__r.Freight_AgentN__c ASC, order__r.Account__r.Name ASC
                       ]; 
        system.debug('=================================>Order Product'+orderproductRecords);
        for(Order_Product__c orderprod:orderproductRecords)
        {
            orderprodIds.add(orderprod.Id);
            orderids.add(orderprod.Order__c);
            if(orderprod.isMixedRainbow__c)
            {
                if(orderprod.isMixed__c)
                {
                    if(mixedOrderBoxes.get(orderprod.Order__c+'_'+orderprod.Number_Of_Boxes__c)==null)
                    {
                        mixedOrderBoxes.put(orderprod.Order__c+'_'+orderprod.Number_Of_Boxes__c, new map<String,list<Order_Product__c>>());
                    }
                    if(mixedOrderBoxes.get(orderprod.Order__c+'_'+orderprod.Number_Of_Boxes__c).get(orderprod.Number_Of_Boxes__c+'_'+orderprod.Number_Of_Boxes__r.Boxes__c)==null)
                    {
                        mixedOrderBoxes.get(orderprod.Order__c+'_'+orderprod.Number_Of_Boxes__c).put(orderprod.Number_Of_Boxes__c+'_'+orderprod.Number_Of_Boxes__r.Boxes__c,new  list<Order_Product__c>());
                    }
                    mixedOrderBoxes.get(orderprod.Order__c+'_'+orderprod.Number_Of_Boxes__c).get(orderprod.Number_Of_Boxes__c+'_'+orderprod.Number_Of_Boxes__r.Boxes__c).add(orderprod);
                }
                if(orderprod.isRainbow__c)
                {
                    if(raibowOrderBoxes.get(orderprod.Order__c+'_'+orderprod.Number_Of_Boxes__c+'_'+orderprod.Bunch_Number__c)==null)
                    {
                        raibowOrderBoxes.put(orderprod.Order__c+'_'+orderprod.Number_Of_Boxes__c+'_'+orderprod.Bunch_Number__c, new map<String,list<Order_Product__c>>());
                    }
                    if(raibowOrderBoxes.get(orderprod.Order__c+'_'+orderprod.Number_Of_Boxes__c+'_'+orderprod.Bunch_Number__c).get(orderprod.Number_Of_Boxes__c+'_'+orderprod.Number_Of_Boxes__r.Boxes__c)==null)
                    {
                        raibowOrderBoxes.get(orderprod.Order__c+'_'+orderprod.Number_Of_Boxes__c+'_'+orderprod.Bunch_Number__c).put(orderprod.Number_Of_Boxes__c+'_'+orderprod.Number_Of_Boxes__r.Boxes__c,new  list<Order_Product__c>());
                    }
                    raibowOrderBoxes.get(orderprod.Order__c+'_'+orderprod.Number_Of_Boxes__c+'_'+orderprod.Bunch_Number__c).get(orderprod.Number_Of_Boxes__c+'_'+orderprod.Number_Of_Boxes__r.Boxes__c).add(orderprod);
                }
                
            }
            else
            {
                if(orderProduct.get(orderprod.Order__c)==null)
                {
                    orderProduct.put(orderprod.Order__c, new list<Order_Product__C>());
                }
                orderProduct.get(orderprod.Order__c).add(orderprod);
                //orderProduct.add(orderprod);
            }
        }
        for(AggregateResult ar:[SELECT order__c,isRainbow__c,isMixed__c,isMixedRainbow__c,Number_Of_Boxes__c,MAX(Bunch_Number__c) bunchMax,SUM(Quantity__c) Qty,SUM(Allocated_Quantity__c) AllocatedQty,SUM(Farm_Quantity__c)farmQty,
                                SUM(Flower_Food_Quantity__c) ffQty, SUM(Sleeve_Quantity__c) slvQty,SUM(Tags_Quantity__c) tagQty,SUM(Allocation_Remaining_Qty__c) shortfallQty
                                FROM Order_Product__c 
                                WHERE Id IN :orderprodIds 
                                GROUP BY Order__c,Number_Of_Boxes__c,isMixedRainbow__c,isRainbow__c,isMixed__c ])
        {
            Decimal ReuestedQty = (Decimal)ar.get('Qty') ==null ? 0 :(Decimal)ar.get('Qty');
            Decimal confirmedQty = (Decimal)ar.get('farmQty') ==null ? 0 :(Decimal)ar.get('farmQty');
            Decimal slvsQty = (Decimal)ar.get('slvQty') ==null ? 0 :(Decimal)ar.get('slvQty');
            Decimal ffQty = (Decimal)ar.get('ffQty') ==null ? 0 :(Decimal)ar.get('ffQty');
            Decimal tagQty = (Decimal)ar.get('tagQty') ==null ? 0 :(Decimal)ar.get('tagQty');
            Decimal allocatedQty = (Decimal)ar.get('AllocatedQty') ==null ? 0 :(Decimal)ar.get('AllocatedQty');
            Decimal shortfallQty = (Decimal)ar.get('shortfallQty') ==null ? 0 :(Decimal)ar.get('shortfallQty');
            
            if(!(Boolean)ar.get('isMixedRainbow__c'))
            {
                mapTotalValues.put((Id)ar.get('order__c'), new wrapTotalvalues(ReuestedQty,confirmedQty,slvsQty,ffQty,tagQty,allocatedQty,shortfallQty));
            }
            else
            {
                
                if((Boolean)ar.get('isMixed__c'))
                {
                     mapTotalValueMixed.put((Id)ar.get('order__c')+'_'+(Id)ar.get('Number_Of_Boxes__c'), new wrapTotalvalues(ReuestedQty,confirmedQty,slvsQty,ffQty,tagQty,allocatedQty,shortfallQty));
                }
                if((Boolean)ar.get('isRainbow__c'))
                {
                    mapTotalValueRainbow.put((Id)ar.get('order__c')+'_'+(Id)ar.get('Number_Of_Boxes__c')+'_'+(Decimal)ar.get('bunchMax'), new wrapTotalvalues(ReuestedQty,confirmedQty,slvsQty,ffQty,tagQty,allocatedQty,shortfallQty));
                }
            }
            
        }
        for(String rainReference: mapTotalValueRainbow.keySet())
        {
            rainbowReferenceKey.add(rainReference);
        }
        
        aggOrderProduct = New List<wrapLoadRecord>();
        map<string,Decimal> numberofboxes = new map<string,Decimal>();
        for(Aggregateresult nob:[SELECT Order__r.Account__c AccountId, SUM(Boxes__c) boxes FROM Number_Of_Boxes__c WHERE Order__c IN:orderids GROUP BY Order__r.Account__c])
        {
            system.debug('===========================>'+nob);
            numberofboxes.put((String)nob.get('AccountId'),(Decimal)nob.get('boxes'));
        }
        for(Aggregateresult ar:[SELECT SUM(boxes__c) boxes,order__r.Freight_Agent__r.Freight_Agent__c agent,order__r.Account__r.Name AccountName, order__r.Account__c AccountId
                                FROM Order_Product__c  
                                WHERE order__r.delivery_date__c = :deliveryDate AND Farm__c=:farm AND Farm_Quantity__c  != NULL 
                                GROUP BY order__r.Freight_Agent__r.Freight_Agent__c,order__r.Account__r.Name,order__r.Account__c])
        {
            Decimal boxes=0;
            if(numberofboxes.containsKey((String)ar.get('AccountId')))
            {
                system.debug('===========================>'+numberofboxes.get((String)ar.get('AccountId')));
                boxes = numberofboxes.get((String)ar.get('AccountId'));
            }
            else
            {
                boxes = (Decimal)ar.get('boxes');
            }
            aggOrderProduct.add(new wrapLoadRecord((String)ar.get('AccountName'),(String)ar.get('agent'),boxes));
        }
    }
    public class wrapLoadRecord
    {
        public string AccountName{get;set;}
        public string agent{get;set;}
        public decimal boxes{get;set;}
        public wrapLoadRecord(String acc, String agnt,Decimal box)
        {
            this.AccountName = acc;
            this.agent = agnt;
            this.boxes = box;
        }
    }
    public class wrapTotalvalues
    {
        //public string accountName{get;set;}
        public decimal totalRequested{get;set;}
        public decimal totalConfirmed{get;set;}
        public decimal totalSleeve{get;set;}
        public decimal totalFlowerfood{get;set;}
        public decimal totalTag{get;set;}
        public decimal totalAllocated{get;set;}
        public decimal shortfallQty{get;set;}
       
        public wrapTotalvalues(decimal requested, decimal confirmed,decimal sleeve, decimal flowerfood, decimal tag,decimal allocated,decimal shrtqty)
        {
           
            this.totalRequested = requested;
            this.totalConfirmed = confirmed;
            this.totalSleeve = sleeve;
            this.totalFlowerfood = flowerfood;
            this.totalTag = tag;
            this.totalAllocated = allocated;
            this.shortfallQty = shrtqty;
        }
       
    }

}