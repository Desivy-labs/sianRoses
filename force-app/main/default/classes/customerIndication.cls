public class customerIndication {

    public Transient list<wrapCustomerOrders> customerOrderRecords{get;set;}

    Transient Map<String, list<Order_Product__c>> mapToAccount{get;set;}
    Transient Map<String, list<Order_Product__c>> mapToAccount1{get;set;}
    //Solid, Mixed and Rainbow
    public Transient Map<String,Map<String,list<Order_Product__c>>> allCustomerOrders{get;set;}
    public Transient map<String, map<String, map<String,list<Order_Product__c>>>> allmixedCustomerOrders{get;set;}
    public Transient map<String,map<string, map<Decimal, map<Decimal,list<Order_Product__c>>>>> allRainbowmapCustomerOrders{get;set;}
    //Solid and Mixed
    public Transient Map<String,Map<String,list<Order_Product__c>>> mapCustomerSolidMixOrders{get;set;}
    public Transient map<String, map<String, map<String,list<Order_Product__c>>>> mixedSolidOrders{get;set;}
    //Solid and Rainbow
    public Transient Map<String,Map<String,list<Order_Product__c>>> mapCustomerSolidRainOrders{get;set;}
    public Transient map<String,map<string, map<Decimal, map<Decimal,list<Order_Product__c>>>>> rainbowSolidOrders{get;set;}

    public  Map<String,Map<String,list<Order_Product__c>>> mapCustomerOrders{get;set;}
    public Transient Map<String,Map<String,list<Order_Product__c>>> mapCustomerOrderProducts{get;set;}
    public Transient map<String, map<String, map<String,list<Order_Product__c>>>> mixedOrders{get;set;}
    public Transient map<String,map<string, map<Decimal, map<Decimal,list<Order_Product__c>>>>> rainbowOrders{get;set;}
    Public Date delDate{get;set;}
    public String farmUserFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
    public string renderAsdoc{get;set;}
    public string renderAsExcel{get;set;}
    public  Transient map<Id,decimal> mapSolidTotal{get;set;}
    public Transient list<wrapTotalvalues> wrapOrderProds{get;set;}
    public Transient map<Id,wrapTotalvalues> mapTotalValues {get;set;}
    public Transient map<String,wrapTotalvalues> mapTotalValueMixed {get;set;}
    public Transient map<String,wrapTotalvalues> mapTotalValueRainbow {get;set;}
    public Transient set<String> rainbowReferenceKey{get;set;}
    public Transient Map<String,Map<String,Map<decimal,Map<decimal,Map<decimal,Map<decimal,Map<decimal,list<Order_Product__c>>>>>>>> mapSolidOrderProducts{get;set;}
    public Transient wrapMapOrderProducts wrapedOrder{get;set;}
    public customerIndication()
    {
        Date currentDate=date.today();
        mixedOrders = new map<String, map<String, map<String,list<Order_Product__c>>>>();
        rainbowOrders = new map<String,map<string, map<Decimal, map<Decimal,list<Order_Product__c>>>>>();
        if(farmUserFarm!=null)
        {
            fetchOrderProductRecords(currentDate,farmUserFarm);
        }
        else
        {
            fetchOrderProductRecords(currentDate,'');
        }

    }
    public void selectedOrderProducts()
    {
        mixedOrders = new map<String, map<String, map<String,list<Order_Product__c>>>>();
        rainbowOrders = new map<String,map<string, map<Decimal, map<Decimal,list<Order_Product__c>>>>>();
        fetchOrderProductRecords(delDate,'');
    }
    public void farmSelectedOrderProducts()
    {
        mixedOrders = new map<String, map<String, map<String,list<Order_Product__c>>>>();
        rainbowOrders = new map<String,map<string, map<Decimal, map<Decimal,list<Order_Product__c>>>>>();
        fetchOrderProductRecords(delDate,farmUserFarm);
    }
    public Map<String, list<Order_Product__c>> getMapToAccount()
    {
        return mapToAccount;
    }
    public  Map<String,Map<String,list<Order_Product__c>>> getmapCustomerOrders()
    {
        return mapCustomerOrders;
    }
    public pageReference customerIndicatorPDF()
    {
        PageReference ci = new PageReference('/apex/CustomerIndicatorPDF');
        ci.setRedirect(false);
        return ci;
    }
    public pageReference farmcustomerIndicatorPDF()
    {
        PageReference ci = new PageReference('/apex/FarmCustomerIndicatorPDF');
        ci.setRedirect(false);
        return ci;
    }

    public pageReference customerIndicatorCSV()
    {
        Boolean status=true;
        PageReference ci = new PageReference('/apex/CustomerIndicatorCSV?status='+status);
        ci.setRedirect(false);
        return ci;
    }
    public pageReference farmcustomerIndicatorCSV()
    {

        PageReference ci = new PageReference('/apex/FarmCustomerIndicationCSV');

        ci.setRedirect(false);
        return ci;
    }
    public Map<String,Map<String,list<Order_Product__c>>> fetchOrderProductRecords(Date deliveryDate, String Farm)
    {

        customerOrderRecords = new list<wrapCustomerOrders>();
        //Solid, Mixed and Rainbow
        allCustomerOrders = new Map<String,Map<String,list<Order_Product__c>>>();
        allmixedCustomerOrders = new map<String, map<String, map<String,list<Order_Product__c>>>>();
        allRainbowmapCustomerOrders = new map<String,map<string, map<Decimal, map<Decimal,list<Order_Product__c>>>>>();

        //Solid and Mixed
        mapCustomerSolidMixOrders = new Map<String,Map<String,list<Order_Product__c>>>();
        mixedSolidOrders =  new map<String, map<String, map<String,list<Order_Product__c>>>>();

        //Solid and Rainbow
        mapCustomerSolidRainOrders = new Map<String,Map<String,list<Order_Product__c>>>();
        rainbowSolidOrders =  new map<String,map<string, map<Decimal, map<Decimal,list<Order_Product__c>>>>>();



        Transient Map<String,Map<String,list<Order_Product__c>>> mapCustomerOrderRecords = new Map<String,Map<String,list<Order_Product__c>>>();
        Transient map<String, map<String, map<String,list<Order_Product__c>>>> mixedOrderRecords= new map<String, map<String, map<String,list<Order_Product__c>>>>();
        Transient map<String,map<string, map<Decimal, map<Decimal,list<Order_Product__c>>>>> rainbowOrderRecords = new map<String,map<string, map<Decimal, map<Decimal,list<Order_Product__c>>>>>();



        mapToAccount= new Map<String, list<Order_Product__c>>();
        mapCustomerOrders = new Map<String,Map<String,list<Order_Product__c>>>();
        set<string> name= new set<String>();
        mapSolidTotal = new map<Id,decimal>();
        wrapOrderProds = new list<wrapTotalvalues>();


        mapTotalValues = new map<Id,wrapTotalvalues>();
        mapTotalValueMixed = new map<String,wrapTotalvalues>();
        mapTotalValueRainbow =  new map<String,wrapTotalvalues>();
        mapCustomerOrderProducts = new Map<String,Map<String,list<Order_Product__c>>>();
        rainbowReferenceKey = new set<String>();
        mapSolidOrderProducts = new Map<String,Map<String,Map<decimal,Map<decimal,Map<decimal,Map<decimal,Map<decimal,list<Order_Product__c>>>>>>>>();

        list<Order_Product__c> orderproductRecords = new list<Order_Product__c>();
        /*-------- Change log: 2023.11.16 ---------------------------------------------------------------
		 *-------- Removed Box_Type__c, Flower_Food__c, Sleeve_Type__c, Opportunity__c from queryString below ----------
		 *-----------------------------------------------------------------------------------------------*/
        String queryString = 'SELECT Id,name,bunches__c,Length__c,Total_Stems__c,boxes__c,Pack_rates__c,order__r.Loader__c,order__r.Leader__c,bunching__c,Flower_Food__r.Name,UnitPrice__c,Total_Price__c,'+
                'Sleeve_Type__r.Name,Sleeve_Type__r.Variety_Name__c,Buckets_Allocated__c,order__r.delivery_date__c,order__r.Drop_Point__c,Flower_Food_Quantity__c,Sleeve_Quantity__c,'+
                'order__r.Account__r.Name,Farm__c,Quantity__c , Farm_Quantity__c,Tags_Quantity__c, Box_Type__r.Name,Allocated_Quantity__c,Allocation_Remaining_Qty__c,'+
                'Opportunity__r.Name,Number_Of_Boxes__c,Number_Of_Boxes__r.Mixed_Rainbow_Qty__c,Number_Of_Boxes__r.Boxes__c,Order__r.Name,Order__r.Id,'+
                'isMixedRainbow__c,Bunch_Number__c,isRainbow__c,isMixed__c,Order__c,Description__c '+
                'FROM Order_Product__c WHERE order__r.delivery_date__c =: deliveryDate '+
                '  AND Farm_Quantity__c  != NULL AND Opportunity__r.StageName!=\'Cancelled\' AND Opportunity__r.Type_of_Order__c!=\'Auction\'';
        if(Farm !='')
        {
            queryString +=' AND Farm__c = \''+Farm+'\'';
        }
        system.debug('Query String================================>'+queryString);
        //system.debug('Query String================================>'+Database.query(queryString));
        set<Id> orderprodIds = new set<Id>();


        map<Id,list<Order_Product__c>> mapOrderProducts = new 	map<Id,list<Order_Product__c>>();
        map<String,list<Order_Product__c>> mapOrderProductRecords = new 	map<string,list<Order_Product__c>>();
        for(Order_Product__c orderProduct:Database.query(queryString))
        {
            system.debug('Query String Results===========' + orderProduct);
            orderproductRecords.add(orderProduct);
            orderprodIds.add(orderProduct.Id);
            if(mapOrderProducts.get(orderProduct.order__c)==null)
            {
                mapOrderProducts.put(orderProduct.order__c, new list<Order_Product__c>());
            }
            mapOrderProducts.get(orderProduct.order__c).add(orderProduct);
            /*if(orderProduct.isMixedRainbow__c)
            {
                if(orderProduct.isMixed__c)
                {
                    if(mixedOrders.get(orderProduct.order__r.Account__r.Name)==null)
                    {
                        mixedOrders.put(orderProduct.order__r.Account__r.Name,new map<String, map<String,list<Order_Product__c>>>());
                    }
                    if(mixedOrders.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c)==null)
                    {
                        mixedOrders.get(orderProduct.order__r.Account__r.Name).put(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c, new map<String,list<Order_Product__c>>());
                    }
                    if(mixedOrders.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c).get(orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Number_Of_Boxes__r.Boxes__c)==null)
                    {
                        mixedOrders.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c).put(orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Number_Of_Boxes__r.Boxes__c, new list<Order_Product__c>());
                    }
                    mixedOrders.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c).get(orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Number_Of_Boxes__r.Boxes__c).add(orderProduct);
                    system.debug('================================>mixedOrders'+mixedOrders);
                }
                if(orderProduct.isRainbow__c)
                {
                    if(rainbowOrders.get(orderProduct.order__r.Account__r.Name) == null)
                    {
                        rainbowOrders.put(orderProduct.order__r.Account__r.Name, new map<string, map<Decimal, map<Decimal,list<Order_Product__c>>>>());
                    }
                    if(rainbowOrders.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Bunch_Number__c)==null)
                    {
                        rainbowOrders.get(orderProduct.order__r.Account__r.Name).put(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Bunch_Number__c, new map<Decimal, map<Decimal,list<Order_Product__c>>>());
                    }
                    if(rainbowOrders.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Bunch_Number__c).get(orderProduct.Number_Of_Boxes__r.Boxes__c)==null)
                    {
                        rainbowOrders.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Bunch_Number__c).put(orderProduct.Number_Of_Boxes__r.Boxes__c, new map<Decimal,list<Order_Product__c>>());
                    }
                    if(rainbowOrders.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Bunch_Number__c).get(orderProduct.Number_Of_Boxes__r.Boxes__c).get(orderProduct.Bunch_Number__c)==null)
                    {
                        rainbowOrders.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Bunch_Number__c).get(orderProduct.Number_Of_Boxes__r.Boxes__c).put(orderProduct.Bunch_Number__c, new list<Order_Product__c>());
                    }
                    rainbowOrders.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Bunch_Number__c).get(orderProduct.Number_Of_Boxes__r.Boxes__c).get(orderProduct.Bunch_Number__c).add(orderProduct);
                }
            }
            else
            {
                if(mapCustomerOrders.get(orderProduct.order__r.Account__r.Name) == null)
                {
                    mapCustomerOrders.put(orderProduct.order__r.Account__r.Name,new Map<String,list<Order_Product__c>>());
                }
                if(mapCustomerOrders.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Order__r.Name+'*'+orderProduct.Order__c)==null)
                {
                    mapCustomerOrders.get(orderProduct.order__r.Account__r.Name).put(orderProduct.Order__r.Name+'*'+orderProduct.Order__c, new list<Order_Product__c>());
                }
                mapCustomerOrders.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Order__r.Name+'*'+orderProduct.Order__c).add(orderProduct);
                system.debug('MapCustomerOrders======' + mapCustomerOrders);
            }*/

            if(orderProduct.isMixedRainbow__c)
            {
                if(orderProduct.isMixed__c)
                {
                    if(mixedOrderRecords.get(orderProduct.order__r.Account__r.Name)==null)
                    {
                        mixedOrderRecords.put(orderProduct.order__r.Account__r.Name,new map<String, map<String,list<Order_Product__c>>>());
                    }
                    if(mixedOrderRecords.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c)==null)
                    {
                        mixedOrderRecords.get(orderProduct.order__r.Account__r.Name).put(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c, new map<String,list<Order_Product__c>>());
                    }
                    if(mixedOrderRecords.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c).get(orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Number_Of_Boxes__r.Boxes__c)==null)
                    {
                        mixedOrderRecords.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c).put(orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Number_Of_Boxes__r.Boxes__c, new list<Order_Product__c>());
                    }
                    mixedOrderRecords.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c).get(orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Number_Of_Boxes__r.Boxes__c).add(orderProduct);
                    //customerOrderRecords.add(new wrapCustomerOrders(orderProduct.order__r.Account__r.Name,null,mixedOrders,null));
                    system.debug('================================>mixedOrders'+mixedOrderRecords);
                }
                if(orderProduct.isRainbow__c)
                {
                    if(rainbowOrderRecords.get(orderProduct.order__r.Account__r.Name) == null)
                    {
                        rainbowOrderRecords.put(orderProduct.order__r.Account__r.Name, new map<string, map<Decimal, map<Decimal,list<Order_Product__c>>>>());
                    }
                    if(rainbowOrderRecords.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Bunch_Number__c)==null)
                    {
                        rainbowOrderRecords.get(orderProduct.order__r.Account__r.Name).put(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Bunch_Number__c, new map<Decimal, map<Decimal,list<Order_Product__c>>>());
                    }
                    if(rainbowOrderRecords.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Bunch_Number__c).get(orderProduct.Number_Of_Boxes__r.Boxes__c)==null)
                    {
                        rainbowOrderRecords.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Bunch_Number__c).put(orderProduct.Number_Of_Boxes__r.Boxes__c, new map<Decimal,list<Order_Product__c>>());
                    }
                    if(rainbowOrderRecords.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Bunch_Number__c).get(orderProduct.Number_Of_Boxes__r.Boxes__c).get(orderProduct.Bunch_Number__c)==null)
                    {
                        rainbowOrderRecords.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Bunch_Number__c).get(orderProduct.Number_Of_Boxes__r.Boxes__c).put(orderProduct.Bunch_Number__c, new list<Order_Product__c>());
                    }
                    rainbowOrderRecords.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Opportunity__r.Name+'*'+orderProduct.Order__c+'_'+orderProduct.Number_Of_Boxes__c+'_'+orderProduct.Bunch_Number__c).get(orderProduct.Number_Of_Boxes__r.Boxes__c).get(orderProduct.Bunch_Number__c).add(orderProduct);
                    //customerOrderRecords.add(new wrapCustomerOrders(orderProduct.order__r.Account__r.Name,null,null,rainbowOrderRecords));
                }
            }
            else
            {
                if(mapCustomerOrderRecords.get(orderProduct.order__r.Account__r.Name) == null)
                {
                    mapCustomerOrderRecords.put(orderProduct.order__r.Account__r.Name,new Map<String,list<Order_Product__c>>());
                }
                if(mapCustomerOrderRecords.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Order__r.Name+'*'+orderProduct.Order__c)==null)
                {
                    mapCustomerOrderRecords.get(orderProduct.order__r.Account__r.Name).put(orderProduct.Order__r.Name+'*'+orderProduct.Order__c, new list<Order_Product__c>());
                }
                mapCustomerOrderRecords.get(orderProduct.order__r.Account__r.Name).get(orderProduct.Order__r.Name+'*'+orderProduct.Order__c).add(orderProduct);
                system.debug('MapCustomerOrders======' + mapCustomerOrderRecords);
                //customerOrderRecords.add(new wrapCustomerOrders(orderProduct.order__r.Account__r.Name,mapCustomerOrderRecords,null,null));
            }

            system.debug('customerOrderRecords==================>'+customerOrderRecords);
        }
        for(Order_Product__c ordprod:orderproductRecords)
        {
            if(mixedOrderRecords.containsKey(ordprod.order__r.Account__r.Name) && rainbowOrderRecords.containsKey(ordprod.order__r.Account__r.Name) && mapCustomerOrderRecords.containsKey(ordprod.order__r.Account__r.Name))
            {
                allRainbowmapCustomerOrders.put(ordprod.order__r.Account__r.Name,rainbowOrderRecords.get(ordprod.order__r.Account__r.Name));
                allmixedCustomerOrders.put(ordprod.order__r.Account__r.Name,mixedOrderRecords.get(ordprod.order__r.Account__r.Name));
                allCustomerOrders.put(ordprod.order__r.Account__r.Name,mapCustomerOrderRecords.get(ordprod.order__r.Account__r.Name));
            }
            else if(mapCustomerOrderRecords.containsKey(ordprod.order__r.Account__r.Name) && rainbowOrderRecords.containsKey(ordprod.order__r.Account__r.Name) && !mixedOrderRecords.containsKey(ordprod.order__r.Account__r.Name) )
            {
                mapCustomerSolidRainOrders.put(ordprod.order__r.Account__r.Name,mapCustomerOrderRecords.get(ordprod.order__r.Account__r.Name));
                rainbowSolidOrders.put(ordprod.order__r.Account__r.Name,rainbowOrderRecords.get(ordprod.order__r.Account__r.Name));
            }
            else if(mapCustomerOrderRecords.containsKey(ordprod.order__r.Account__r.Name) && mixedOrderRecords.containsKey(ordprod.order__r.Account__r.Name) && !rainbowOrderRecords.containsKey(ordprod.order__r.Account__r.Name)  )
            {
                mixedSolidOrders.put(ordprod.order__r.Account__r.Name,mixedOrderRecords.get(ordprod.order__r.Account__r.Name));
                mapCustomerSolidMixOrders.put(ordprod.order__r.Account__r.Name,mapCustomerOrderRecords.get(ordprod.order__r.Account__r.Name));
            }
            else
            {
                if(mixedOrderRecords.containsKey(ordprod.order__r.Account__r.Name))
                {
                    mixedOrders.put(ordprod.order__r.Account__r.Name,mixedOrderRecords.get(ordprod.order__r.Account__r.Name));
                }
                if(rainbowOrderRecords.containsKey(ordprod.order__r.Account__r.Name))
                {
                    rainbowOrders.put(ordprod.order__r.Account__r.Name,rainbowOrderRecords.get(ordprod.order__r.Account__r.Name));
                }
                if(mapCustomerOrderRecords.containsKey(ordprod.order__r.Account__r.Name))
                {
                    mapCustomerOrders.put(ordprod.order__r.Account__r.Name,mapCustomerOrderRecords.get(ordprod.order__r.Account__r.Name));
                }
            }
        }
        for(AggregateResult ar:[SELECT order__c,isRainbow__c,isMixed__c,isMixedRainbow__c,Number_Of_Boxes__c,MAX(Bunch_Number__c) bunchMax,SUM(Quantity__c) Qty,SUM(Allocated_Quantity__c) AllocatedQty,SUM(Farm_Quantity__c)farmQty,
                SUM(Flower_Food_Quantity__c) ffQty, SUM(Sleeve_Quantity__c) slvQty,SUM(Tags_Quantity__c) tagQty,SUM(Allocation_Remaining_Qty__c) shortfallQty, SUM(Total_Price__c) TotalPrice,SUM(UnitPrice__c) TotalUnitPrice,SUM(Boxes__c) boxes
        FROM Order_Product__c
        WHERE Id IN :orderprodIds and Opportunity__r.Type_of_Order__c!='Auction'
        GROUP BY Order__c,Number_Of_Boxes__c,isMixedRainbow__c,isRainbow__c,isMixed__c ])
        {
            Decimal ReuestedQty = (Decimal)ar.get('Qty') ==null ? 0 :(Decimal)ar.get('Qty');
            Decimal confirmedQty = (Decimal)ar.get('farmQty') ==null ? 0 :(Decimal)ar.get('farmQty');
            Decimal slvsQty = (Decimal)ar.get('slvQty') ==null ? 0 :(Decimal)ar.get('slvQty');
            Decimal ffQty = (Decimal)ar.get('ffQty') ==null ? 0 :(Decimal)ar.get('ffQty');
            Decimal tagQty = (Decimal)ar.get('tagQty') ==null ? 0 :(Decimal)ar.get('tagQty');
            Decimal allocatedQty = (Decimal)ar.get('AllocatedQty') ==null ? 0 :(Decimal)ar.get('AllocatedQty');
            Decimal shortfallQty = (Decimal)ar.get('shortfallQty') ==null ? 0 :(Decimal)ar.get('shortfallQty');
            Decimal totalPrice = (Decimal)ar.get('TotalPrice') ==null ? 0 :(Decimal)ar.get('TotalPrice');
            Decimal totalUnitPrice = (Decimal)ar.get('TotalUnitPrice') ==null ? 0 :(Decimal)ar.get('TotalUnitPrice');
            Decimal totalBoxes = (Decimal)ar.get('boxes') == null ? 0 : (Decimal)ar.get('boxes');

            if(!(Boolean)ar.get('isMixedRainbow__c'))
            {
                mapTotalValues.put((Id)ar.get('order__c'), new wrapTotalvalues(ReuestedQty,confirmedQty,slvsQty,ffQty,tagQty,allocatedQty,shortfallQty,totalPrice,totalUnitPrice,totalBoxes));
            }
            else
            {

                if((Boolean)ar.get('isMixed__c'))
                {
                    mapTotalValueMixed.put((Id)ar.get('order__c')+'_'+(Id)ar.get('Number_Of_Boxes__c'), new wrapTotalvalues(ReuestedQty,confirmedQty,slvsQty,ffQty,tagQty,allocatedQty,shortfallQty,totalPrice,totalUnitPrice,0));
                }
                if((Boolean)ar.get('isRainbow__c'))
                {
                    mapTotalValueRainbow.put((Id)ar.get('order__c')+'_'+(Id)ar.get('Number_Of_Boxes__c')+'_'+(Decimal)ar.get('bunchMax'), new wrapTotalvalues(ReuestedQty,confirmedQty,slvsQty,ffQty,tagQty,allocatedQty,shortfallQty,totalPrice,totalUnitPrice,0));
                }
            }

        }

        for(String rainReference: mapTotalValueRainbow.keySet())
        {
            rainbowReferenceKey.add(rainReference);
        }
        return mapCustomerOrders;
    }
    public class wrapAccountName
    {
        public String accountName{get;set;}
        public String oppName{get;set;}
        public wrapAccountName(String accName, String oppNam)
        {
            this.accountName = accName;
            this.oppName = oppNam;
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
        public decimal TotalPrice{get;set;}
        public decimal TotalUnitPrice{get;set;}
        public decimal Totalboxes{get;set;}
        public wrapTotalvalues(decimal requested, decimal confirmed,decimal sleeve, decimal flowerfood, decimal tag,decimal allocated,decimal shrtqty, Decimal totlPrice, Decimal TtlUnitPrice,Decimal boxes )
        {

            this.totalRequested = requested;
            this.totalConfirmed = confirmed;
            this.totalSleeve = sleeve;
            this.totalFlowerfood = flowerfood;
            this.totalTag = tag;
            this.totalAllocated = allocated;
            this.shortfallQty = shrtqty;
            this.TotalPrice = totlPrice;
            this.TotalUnitPrice =  TtlUnitPrice;
            this.Totalboxes = boxes;
        }

    }
    public class wrapMapOrderProducts
    {
        public Map<String,Map<String,list<Order_Product__c>>> mapCustomerOrders{get;set;}
        public map<Id,wrapTotalvalues> mapTotalValues{get;set;}
        public wrapMapOrderProducts(Map<String,Map<String,list<Order_Product__c>>> orderProds,map<Id,wrapTotalvalues> totals)
        {
            this.mapCustomerOrders = orderProds;
            this.mapTotalValues = totals;
        }
    }
    public class wrapCustomerOrders
    {
        public String cutomerName{get;set;}
        public Map<String,Map<String,list<Order_Product__c>>> mapCustomerOrders{get;set;}
        public map<String, map<String, map<String,list<Order_Product__c>>>> mixedOrders{get;set;}
        public map<String,map<string, map<Decimal, map<Decimal,list<Order_Product__c>>>>> rainbowOrders{get;set;}
        public wrapCustomerOrders(String cust,Map<String,Map<String,list<Order_Product__c>>> solid,map<String, map<String, map<String,list<Order_Product__c>>>> mixed,map<String,map<string, map<Decimal, map<Decimal,list<Order_Product__c>>>>> rainbow)
        {
            this.cutomerName = cust;
            this.mapCustomerOrders = solid;
            this.mixedOrders = mixed;
            this.rainbowOrders = rainbow;
        }

    }

}