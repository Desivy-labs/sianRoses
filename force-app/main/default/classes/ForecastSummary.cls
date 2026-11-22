/**
 * @last modified on  : 04-03-2023
 * @last modified by  : iantendu
**/
public class ForecastSummary {
    
    public List<WrapForecastSummary> fetchForecastRecords{get;set;}
    public WrapForecastDetails fetchDetailsForecastRecord{get;set;}
    public ForecastSummary()
    {
       String selectedWeek = apexpages.currentpage().getparameters().get('selectWeek');
        String selectedFarm = apexpages.currentpage().getparameters().get('selectedFarm'); 
        String typeOfForecast = apexpages.currentpage().getparameters().get('typeOfForecast');
        String extraDaysBeforeMonday = apexpages.currentpage().getparameters().get('extraDaysBeforeMonday'); 
        fetchForecastRecords = new list<WrapForecastSummary>();
        fetchDetailsForecastRecord = new WrapForecastDetails();
        if(String.isNotBlank(selectedWeek))
        {
            fetchForecastRecords = getForecastSummary(Integer.valueOf(selectedWeek),selectedFarm,'');
            fetchDetailsForecastRecord = getForecastDetailsSummary(Integer.valueOf(selectedWeek),selectedFarm,'',extraDaysBeforeMonday);
        }
        
    }
    
    private static String resolveFarm(String selectedFarm){
        String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        if(String.isNotBlank(selectedFarm)){
            farm = selectedFarm;
        }
        return farm;
    }
     
    @AuraEnabled
    public static list<WrapForecastSummary> getForecastSummary(Integer deliveryWeek, String selectedFarm, String variety){
        String farm = resolveFarm(selectedFarm);
        
        list<AggregateResult> forecasttAggregate = new list<AggregateResult>();
        map<String,AggregateResult> mapOrderProdResults = new map<String,AggregateResult>();
        
        list<WrapForecastSummary> summaryResult = new list<WrapForecastSummary>();
        
        //Date.valueOf(deliveryDate).addDays(-2) 
        Integer year = system.today().year();
        String queryString = 'SELECT Product__c,Product__r.Name Name,Flower_Variety__c, Farm__c, SUM(HQ_Reserved_Quantity__c) HQ_Reserved_Quantity__c,SUM(Reserved_Quantity__c) Reserved_Quantity__c,'+
            ' SUM(Available_Qauntity__c) Available_Qauntity__c,SUM(HQ_Available_Quantity__c) HQ_Available_Quantity__c,SUM(Forecast_Available_Quantity__c) ForecastAvails FROM stock_In__c '+
            ' WHERE  Inventory__r.Type__c = \'Forecasting\' AND Forecast_Volume__r.Week__c =:deliveryWeek AND Current_Year__c =: year ';
        if(selectedFarm!='Group'){
            queryString += ' AND Farm__c=:farm';
        }
        if(String.isNotBlank(variety)){
            queryString += ' AND Variety__c LIKE \'%'+variety+'%\'';
        }
        queryString += ' GROUP BY Product__c,Flower_Variety__c, Farm__c,Product__r.Name ORDER BY Product__r.Name ';
        for(AggregateResult Agskn:Database.query(queryString))
        {
            forecasttAggregate.add(Agskn);
        }
        String queryOrdProd = 'SELECT Product__c,Product__r.Name,Flower_Variety__c, Farm__c ,SUM(Farm_Quantity__c) Farm_Quantity FROM Order_Product__c '+
            ' WHERE  Quantity__c > 0 AND Opportunity__r.StageName != \'Cancelled\' AND (Status__c = \'Confirmed\' or Status__c = \'Partial\') '+
            ' AND Delivery_Week__c =:deliveryWeek AND Current_Year__c =: year ';
        if(selectedFarm!='Group'){
            queryOrdProd += ' AND Farm__c=:farm ';
        }
        if(String.isNotBlank(variety)){
            queryOrdProd += ' AND Variety_Name__c LIKE \'%'+variety+'%\'';
        }
        queryOrdProd += ' GROUP BY Product__c,Flower_Variety__c, Farm__c,Product__r.Name ORDER BY Product__r.Name ';
        for(AggregateResult orderProdAggrgt: Database.query(queryOrdProd))
        {
            
            mapOrderProdResults.put((String)orderProdAggrgt.get('Product__c')+(String)orderProdAggrgt.get('Farm__c'),orderProdAggrgt);        
        }
        
        for(AggregateResult aggrgt:forecasttAggregate)
        {
            if(mapOrderProdResults.containsKey((String)aggrgt.get('Product__c')+(String)aggrgt.get('Farm__c')))
            {
                summaryResult.add(new WrapForecastSummary((String)aggrgt.get('Name'),(Decimal)mapOrderProdResults.get((String)aggrgt.get('Product__c')+(String)aggrgt.get('Farm__c')).get('Farm_Quantity'),(Decimal)aggrgt.get('ForecastAvails')));
            }
        }
        return summaryResult;
         
    }
    // Backwards-compatible overload
    @AuraEnabled
    public static list<WrapForecastSummary> getForecastSummary(Integer deliveryWeek, String selectedFarm){
        return getForecastSummary(deliveryWeek, selectedFarm, '');
    }
    @AuraEnabled
    public static WrapForecastDetails getForecastDetailsSummary(Integer deliveryWeek, String selectedFarm, String variety, String extraDaysBeforeMonday)
    {
        String farm = resolveFarm(selectedFarm);
        
        list<AggregateResult> forecasttAggregate = new list<AggregateResult>();
        list<WrapForecastData> forecastSummation = new list<WrapForecastData>();
        map<String,AggregateResult> mapOrderProdResults = new map<String,AggregateResult>();
        
        list<WrapForecastSummaryDetails> summaryResult = new list<WrapForecastSummaryDetails>();
        WrapForecastDetails forecastSummary = new WrapForecastDetails();
        WrapWeekDates dateheader = new WrapWeekDates();
        list<WrapWeekDates> dateheaders = new list<WrapWeekDates>();
        list<WrapDisplayDetails> results = new list<WrapDisplayDetails>();
        //Date.valueOf(deliveryDate).addDays(-2) 
        map<String,AggregateResult> mapOrderForecastQuantity = new map<String,AggregateResult>();
        map<String, list<Decimal>> mapStockInOrderForecastQuantities = new map<String, list<Decimal>>();
        map<String, Decimal> mapStockInOrderForecastQuantity = new map<String, Decimal>();
        map<String, list<WrapForecastData>> mapStockInRecords = new map<String, list<WrapForecastData>>();
        map<String, WrapForecastData> mapStockInRecord = new map<String, WrapForecastData>();
        map<String, list<WrapForecastData>> mapOrderProdRecords = new map<String, list<WrapForecastData>>();
        map<String, WrapForecastData> mapOrderProdRecord = new map<String, WrapForecastData>();
        Integer year = system.today().year();
        Integer deliveryWeek2 = deliveryWeek -1;
        String queryStock = 'SELECT Id,Product__c, Product__r.Classification__c, Product__r.Color__c, Product__r.Name, Flower_Variety__c,  HQ_Reserved_Quantity__c, Reserved_Quantity__c, Forecast_Date__c, Farm__c, ';        
        queryStock += ' HQ_Available_Quantity__c, Available_Qauntity__c, Forecast_Available_Quantity__c, Quantity__c FROM stock_In__c '+
            ' WHERE  Inventory__r.Type__c = \'Forecasting\'   AND Current_Year__c =: year ';
        if(String.isNotBlank(extraDaysBeforeMonday)){
            Date daysbeforeMonday = Date.valueOf(extraDaysBeforeMonday);
            Date endDate = daysbeforeMonday.addDays(8);
            queryStock +=' AND Forecast_Date__c >=: daysbeforeMonday AND Forecast_Date__c <=:endDate ';
            
            if(selectedFarm != 'Group'){
                queryStock +=' AND Farm__c=:farm';
            }
            if(String.isNotBlank(variety)){
                queryStock += ' AND Variety__c LIKE \'%'+variety+'%\'';
            }
            queryStock += ' ORDER BY Product__r.Name ';
            for(stock_In__c stockIn :Database.query(queryStock)){
                if(selectedFarm != 'Group'){
                    if(stockIn.Forecast_Date__c != null && stockIn.Product__c != null &&  stockIn.Farm__c != null){
                        String keyValue = stockIn.Forecast_Date__c+''+stockIn.Product__c+stockIn.Farm__c;
                        if(!mapStockInOrderForecastQuantities.containsKey(keyValue)){
                            mapStockInOrderForecastQuantities.put(keyValue, new List<Decimal>());
                        }
                        mapStockInOrderForecastQuantities.get(keyValue).add(stockIn.Quantity__c);
                    }
                } else {
                    if(stockIn.Forecast_Date__c != null && stockIn.Product__c != null ){
                        String keyValue = stockIn.Forecast_Date__c+''+stockIn.Product__c;
                        if(!mapStockInOrderForecastQuantities.containsKey(keyValue)){
                            mapStockInOrderForecastQuantities.put(keyValue, new List<Decimal>());
                        }
                        mapStockInOrderForecastQuantities.get(keyValue).add(stockIn.Quantity__c);
                    }
                } 
            }
            
            for(String keyValue:mapStockInOrderForecastQuantities.keySet()){
                Decimal totalQty = 0;
                for(Decimal qty:mapStockInOrderForecastQuantities.get(keyValue)){
                    totalQty +=qty;
                    mapStockInOrderForecastQuantity.put(keyValue, totalQty);
                }
            }
        }
        String queryString = 'SELECT Id,Product__c,Product__r.Classification__c,Product__r.Color__c, Product__r.Name, Flower_Variety__c, Forecast_Date__c,Farm__c ,';
        //queryString += '  SUM(HQ_Reserved_Quantity__c) HQ_Reserved_Quantity__c,SUM(Reserved_Quantity__c) Reserved_Quantity__c, SUM(Available_Qauntity__c) Available_Qauntity__c,SUM(HQ_Available_Quantity__c) HQ_Available_Quantity__c,SUM(Forecast_Available_Quantity__c) Forecast,SUM(Quantity__c) ForecastAvails FROM stock_In__c '+
        queryString += ' Available_Qauntity__c,HQ_Available_Quantity__c ,Forecast_Available_Quantity__c,Quantity__c FROM stock_In__c '+
            ' WHERE  Inventory__r.Type__c = \'Forecasting\'  AND Forecast_Volume__r.Week__c =:deliveryWeek AND Current_Year__c =: year ';
        if(selectedFarm != 'Group'){
            queryString +=' AND Farm__c=:farm';
        }
        if(String.isNotBlank(variety)){
            queryString += ' AND Variety__c LIKE \'%'+variety+'%\'';
        }
        queryString +=' ORDER BY Product__r.Name '; 
        for(stock_In__c Agskn:Database.query(queryString)){
            if(selectedFarm != 'Group'){
                if(Agskn.Forecast_Date__c != null && Agskn.Product__c != null &&  Agskn.Farm__c != null){
                    String keyValue = Agskn.Forecast_Date__c+''+Agskn.Product__c+Agskn.Farm__c;
                    if(!mapStockInRecords.containsKey(keyValue)){
                        mapStockInRecords.put(keyValue, new List<WrapForecastData>());
                    }
                    mapStockInRecords.get(keyValue).add(new WrapForecastData(Agskn.Product__c, 
                                                                             Agskn.Product__r.Classification__c,
                                                                             Agskn.Product__r.Name,
                                                                             Agskn.Farm__c,
                                                                             Agskn.Product__r.Color__c,
                                                                             Agskn.Quantity__c,
                                                                             0,
                                                                            Agskn.Forecast_Date__c));
                } 
            } else {
                if(Agskn.Forecast_Date__c != null && Agskn.Product__c != null){
                    String keyValue = Agskn.Forecast_Date__c+''+Agskn.Product__c+'';
                    if(!mapStockInRecords.containsKey(keyValue)){
                        mapStockInRecords.put(keyValue, new List<WrapForecastData>());
                    }
                    mapStockInRecords.get(keyValue).add(new WrapForecastData(Agskn.Product__c, 
                                                                             Agskn.Product__r.Classification__c,
                                                                             Agskn.Product__r.Name,
                                                                             Agskn.Farm__c,
                                                                             Agskn.Product__r.Color__c,
                                                                             Agskn.Quantity__c, 
                                                                             0,
                                                                             Agskn.Forecast_Date__c));
                }     
            }
        }
       
        for(String keyValue:mapStockInRecords.keySet()){
            Decimal totalQty = 0;
            for(WrapForecastData stckin:mapStockInRecords.get(keyValue)){
                totalQty +=stckin.forecastAvails;
                mapStockInRecord.put(keyValue, new WrapForecastData(stckin.productId,
                                                                   stckin.classification,
                                                                   stckin.productName,
                                                                   stckin.farm,
                                                                   stckin.color,
                                                                   totalQty,
                                                                   stckin.farmQuantity,
                                                                   stckin.forecastDate));
                forecastSummation.add(new WrapForecastData(stckin.productId,
                                                                   stckin.classification,
                                                                   stckin.productName,
                                                                   stckin.farm,
                                                                   stckin.color,
                                                                   totalQty,
                                                                    stckin.farmQuantity,
                                                                    stckin.forecastDate));
            }
        }
        
        /*for(AggregateResult Agskn:Database.query(queryString))
        {
            mapOrderForecastQuantity.put((Date)Agskn.get('Forecast_Date__c')+(String)Agskn.get('Product__c')+(String)Agskn.get('Farm__c'),Agskn);
            forecasttAggregate.add(Agskn);
        }*/
        String queryOrdProd = ' SELECT Id, Product__c, Product__r.Classification__c, Product__r.Color__c, Product__r.Name, Flower_Variety__c ,Farm_Quantity__c,Forecast_Delivery_Date__c,Farm__c ';
        queryOrdProd += ' FROM Order_Product__c ';
        queryOrdProd += ' WHERE Quantity__c > 0 AND Opportunity__r.StageName != \'Cancelled\' AND (Status__c = \'Confirmed\' or Status__c = \'Partial\') AND Forecast_Delivery_Week__c =:deliveryWeek  AND Current_Year__c =:year';
        if(selectedFarm != 'Group'){
            queryOrdProd +=' AND Farm__c=:farm';
        }
        queryOrdProd +=' ORDER BY Product__r.Name ';
        for(Order_Product__c orderProdAggrgt:Database.query(queryOrdProd))
        {
            //mapOrderProdResults.put((Date)orderProdAggrgt.get('Forecast_Delivery_Date__c')+(String)orderProdAggrgt.get('Product__c')+(String)orderProdAggrgt.get('Farm__c'),orderProdAggrgt); 
            if(selectedFarm != 'Group'){
                if(orderProdAggrgt.Forecast_Delivery_Date__c != null && orderProdAggrgt.Product__c != null &&  orderProdAggrgt.Farm__c != null){
                    String keyValue = orderProdAggrgt.Forecast_Delivery_Date__c+''+orderProdAggrgt.Product__c+orderProdAggrgt.Farm__c;
                    if(!mapOrderProdRecords.containsKey(keyValue)){
                        mapOrderProdRecords.put(keyValue, new List<WrapForecastData>());
                    }
                    mapOrderProdRecords.get(keyValue).add(new WrapForecastData(orderProdAggrgt.Product__c, 
                                                                               orderProdAggrgt.Product__r.Classification__c,
                                                                               orderProdAggrgt.Product__r.Name,
                                                                               orderProdAggrgt.Farm__c,
                                                                               orderProdAggrgt.Product__r.Color__c,
                                                                               orderProdAggrgt.Farm_Quantity__c,
                                                                               orderProdAggrgt.Farm_Quantity__c,
                                                                               orderProdAggrgt.Forecast_Delivery_Date__c));
                } 
            } else {
                if(orderProdAggrgt.Forecast_Delivery_Date__c != null && orderProdAggrgt.Product__c != null){
                    String keyValue = orderProdAggrgt.Forecast_Delivery_Date__c+''+orderProdAggrgt.Product__c+'';
                    if(!mapOrderProdRecords.containsKey(keyValue)){
                        mapOrderProdRecords.put(keyValue, new List<WrapForecastData>());
                    }
                    mapOrderProdRecords.get(keyValue).add(new WrapForecastData(orderProdAggrgt.Product__c, 
                                                                               orderProdAggrgt.Product__r.Classification__c,
                                                                               orderProdAggrgt.Product__r.Name,'',
                                                                               orderProdAggrgt.Product__r.Color__c,
                                                                               orderProdAggrgt.Farm_Quantity__c,
                                                                               orderProdAggrgt.Farm_Quantity__c,
                                                                               orderProdAggrgt.Forecast_Delivery_Date__c));
                }     
            }
                   
        }
        for(String keyValue:mapOrderProdRecords.keySet()){
            Decimal totalQty = 0;
            Decimal frmQty = 0;
            if(mapOrderProdRecords.containsKey(keyValue)){
            	for(WrapForecastData ordProd:mapOrderProdRecords.get(keyValue)){
                totalQty += ordProd.forecastAvails != null ? ordProd.forecastAvails:0;
                frmQty += ordProd.farmQuantity != null ? ordProd.farmQuantity:0;
                mapOrderProdRecord.put(keyValue, new WrapForecastData(ordProd.productId,
                                                                   ordProd.classification,
                                                                   ordProd.productName,
                                                                   ordProd.farm,
                                                                   ordProd.color,
                                                                   totalQty,
                                                                   frmQty,
                                                                   ordProd.forecastDate));
            }
            }
        }
        
        
        
        map<String,Decimal> mapMondayQty = new map<String,Decimal>();
        map<String,Decimal> mapTuesdayQty = new map<String,Decimal>();
        map<String,Decimal> mapWednedayQty = new map<String,Decimal>();
        map<String,Decimal> mapThursdayQty = new map<String,Decimal>();
        map<String,Decimal> mapFridayQty = new map<String,Decimal>();
        map<String,Decimal> mapSaturdayQty = new map<String,Decimal>();
        map<String,Decimal> mapSundayQty = new map<String,Decimal>();
        map<String,Decimal> mapFarmConfirmedQty = new map<String,Decimal>();
        map<String,Decimal> mapFarmConfirmedEmptyQty = new map<String,Decimal>();
        map<String,Decimal> mapForecastQty = new map<String,Decimal>();
        map<String,String> mapVariety = new map<String,String>();
        map<String,String> mapFarm = new map<String,String>();
        map<String,String> mapColor = new map<String,String>();
        map<String,Decimal> mapVarietyLength = new map<String,Decimal>();
        map<String,String> mapClassfication = new map<String,String>();
        Decimal mondaySTDTotalQty = 0,mondaySPRTotalQty = 0, tuesdaySTDTotalQty = 0, tuesdaySPRTotalQty = 0,  wednesdaySTDTotalQty = 0, wednesdaySPRTotalQty = 0, 
            thursdaySTDTotalQty = 0, thursdaySPRTotalQty = 0, fridaySTDTotalQty=0, fridaySPRTotalQty=0, saturdaySTDTotalQty = 0, saturdaySPRTotalQty = 0, sundaySTDTotalQty = 0, sundaySPRTotalQty = 0;
        
        Decimal mondayGrandTotalQty = 0, tuesdayGrandTotalQty = 0,  wednesdayGrandTotalQty = 0, 
            thursdayGrandTotalQty = 0, fridayGrandTotalQty=0,  saturdayGrandTotalQty = 0,  sundayGrandTotalQty = 0;
        map<String, Decimal> mapMondayTotalQty = new map<String, Decimal>();
        map<String, Decimal> mapTuesdayTotalQty = new map<String, Decimal>();
        map<String, Decimal> mapWednesdayTotalQty = new map<String, Decimal>();
        map<String, Decimal> mapThursdayTotalQty = new map<String, Decimal>();
        map<String, Decimal> mapFridayTotalQty = new map<String, Decimal>();
        map<String, Decimal> mapSaturdayTotalQty = new map<String, Decimal>();
        map<String, Decimal> mapSundayTotalQty = new map<String, Decimal>();
        for(WrapForecastData aggrgt:forecastSummation)
        {
            
            Date d = (Date)aggrgt.forecastDate;
            Datetime dt = (DateTime)d;
            String dayOfWeek = dt.format('EEEE');
            if(mapOrderProdRecord.containsKey((Date)aggrgt.forecastDate+(String)aggrgt.productId+(String)aggrgt.farm))
            {
                //system.debug('============================>'+aggrgt);
                Date d2 = (Date)mapOrderProdRecord.get((Date)aggrgt.forecastDate+(String)aggrgt.productId+(String)aggrgt.farm).forecastDate;
                Datetime dt2 = (DateTime)d2;
                String dayOfWeek2 = dt2.format('EEEE');
                map<String,Decimal> dayQty = new map<String,Decimal>();
                Decimal farmQty = (Decimal)mapOrderProdRecord.get((Date)aggrgt.forecastDate+(String)aggrgt.productId+(String)aggrgt.farm).forecastAvails;
                Date OrderForecastDate = (Date)mapOrderProdRecord.get((Date)aggrgt.forecastDate+(String)aggrgt.productId+(String)aggrgt.farm).forecastDate;
                Decimal ForecastQty = (Decimal)aggrgt.ForecastAvails;
                Decimal subtractedForecastQty = ForecastQty;
                //mapStockInOrderForecastQuantity
                ////mapOrderForecastQuantity .get('ForecastAvails')
                /*if(mapStockInOrderForecastQuantity.containsKey(OrderForecastDate.addDays(-2)+(String)aggrgt.productId+(String)aggrgt.farm)){*/
                    if(mapStockInOrderForecastQuantity.containsKey(String.valueOf(OrderForecastDate.addDays(-2)) + String.valueOf(aggrgt.productId) + String.valueOf(aggrgt.farm))){
                    subtractedForecastQty = (Decimal)mapStockInOrderForecastQuantity.get(OrderForecastDate.addDays(-2)+(String)aggrgt.productId+(String)aggrgt.farm);
                }
                 
                Decimal mondayQty = 0;
                Decimal tuesdayQty = 0;
                Decimal wednesdayQty = 0;
                Decimal thursdayQty = 0;
                Decimal fridayQty = 0;
                Decimal saturdayQty =0;
                Decimal sundayQty = 0;
                String dateValue = '';
                
                
                if(dayOfWeek.contains('Monday') && dayOfWeek2.contains('Monday') && d.day() == d2.day())
                {
                    dateheader.mondayDate = (Date)aggrgt.forecastDate;
                    dateheaders.add(dateheader);
                    if((Date)mapOrderProdRecord.get((Date)aggrgt.forecastDate+(String)aggrgt.productId+(String)aggrgt.farm).forecastDate == (Date)aggrgt.forecastDate)
                    {
                        //
                        mondayQty = subtractedForecastQty - farmQty;
                        mapMondayQty.put((String)aggrgt.productId+(String)aggrgt.farm,mondayQty);
                        system.debug('============================>mondayQty '+mondayQty);
                        dayQty.put(String.valueOf((Date)aggrgt.forecastDate), mondayQty);
                        dateValue = String.valueOf((Date)aggrgt.forecastDate);
                        mondayGrandTotalQty = mondayGrandTotalQty + mondayQty;
                        if((String)aggrgt.classification !=null)
                        {
                            if(String.valueOf((String)aggrgt.classification).contains('STD'))
                            {
                                mondaySTDTotalQty =mondaySTDTotalQty + mondayQty;
                                mapMondayTotalQty.put((String)aggrgt.classification,mondaySTDTotalQty);
                            }
                            else
                            {
                                mondaySPRTotalQty =mondaySPRTotalQty + mondayQty;
                                mapMondayTotalQty.put((String)aggrgt.classification,mondaySPRTotalQty);
                            }
                        }
                    }
                }
                else if(dayOfWeek.contains('Tuesday') && dayOfWeek2.contains('Tuesday')  && d.day() == d2.day())
                {
                    
                    dateheader.tuesdayDate = (Date)aggrgt.forecastDate;
                    dateheaders.add(dateheader);
                    if((Date)mapOrderProdRecord.get((Date)aggrgt.forecastDate+(String)aggrgt.productId+(String)aggrgt.farm).forecastDate == (Date)aggrgt.forecastDate)
                    {
                        tuesdayQty = subtractedForecastQty - farmQty;
                        tuesdayGrandTotalQty = tuesdayGrandTotalQty + tuesdayQty;
                        mapTuesdayQty.put((String)aggrgt.productId+(String)aggrgt.farm,tuesdayQty);
                        dayQty.put(String.valueOf((Date)aggrgt.forecastDate), tuesdayQty);
                        dateValue = String.valueOf((Date)aggrgt.forecastDate);
                        if((String)aggrgt.classification!=null)
                        {
                            if(String.valueOf((String)aggrgt.classification).contains('STD'))
                            {
                                tuesdaySTDTotalQty =tuesdaySTDTotalQty + tuesdayQty;
                                mapTuesdayTotalQty.put((String)aggrgt.classification,tuesdaySTDTotalQty);
                            }
                            else
                            {
                                tuesdaySPRTotalQty =tuesdaySPRTotalQty + tuesdayQty;
                                mapTuesdayTotalQty.put((String)aggrgt.classification,tuesdaySPRTotalQty);
                            }
                        }
                    }
                }
                else if(dayOfWeek.contains('Wednesday') && dayOfWeek2.contains('Wednesday')  && d.day() == d2.day())
                {  
                    dateheader.wednesdayDate = (Date)aggrgt.forecastDate;
                    dateheaders.add(dateheader);
                    
                    if((Date)mapOrderProdRecord.get((Date)aggrgt.forecastDate+(String)aggrgt.productId+(String)aggrgt.farm).forecastDate == (Date)aggrgt.forecastDate)
                    {
                        wednesdayQty = subtractedForecastQty - farmQty;
                        
                        
                        system.debug('============================>'+wednesdayQty);
                        mapWednedayQty.put((String)aggrgt.productId+(String)aggrgt.farm,wednesdayQty);
                        wednesdayGrandTotalQty = wednesdayGrandTotalQty + wednesdayQty;
                        dayQty.put(String.valueOf((Date)aggrgt.forecastDate), wednesdayQty);
                        dateValue = String.valueOf((Date)aggrgt.forecastDate);
                        if((String)aggrgt.classification!=null)
                        {
                            if(String.valueOf((String)aggrgt.classification).contains('STD'))
                            {
                                wednesdaySTDTotalQty =wednesdaySTDTotalQty + wednesdayQty;
                                mapWednesdayTotalQty.put((String)aggrgt.classification,wednesdaySTDTotalQty);
                            }
                            else
                            {
                                wednesdaySPRTotalQty =wednesdaySPRTotalQty + wednesdayQty;
                                mapWednesdayTotalQty.put((String)aggrgt.classification,wednesdaySPRTotalQty);
                            }
                        }
                    }
                    
                }
                else if(dayOfWeek.contains('Thursday') && dayOfWeek2.contains('Thursday')  && d.day() == d2.day())
                {
                    dateheader.thursdayDate = (Date)aggrgt.forecastDate;
                    dateheaders.add(dateheader);
                    if((Date)mapOrderProdRecord.get((Date)aggrgt.forecastDate+(String)aggrgt.productId+(String)aggrgt.farm).forecastDate == (Date)aggrgt.forecastDate)
                    {
                        thursdayQty = subtractedForecastQty - farmQty;
                        mapThursdayQty.put((String)aggrgt.productId+(String)aggrgt.farm,thursdayQty);
                        thursdayGrandTotalQty = thursdayGrandTotalQty + thursdayQty;
                        dayQty.put(String.valueOf((Date)aggrgt.forecastDate), thursdayQty);
                        dateValue = String.valueOf((Date)aggrgt.forecastDate);
                        if((String)aggrgt.classification!=null)
                        {
                            if(String.valueOf((String)aggrgt.classification).contains('STD'))
                            {
                                thursdaySTDTotalQty =thursdaySTDTotalQty + thursdayQty;
                                mapThursdayTotalQty.put((String)aggrgt.classification,thursdaySTDTotalQty);
                            }
                            else
                            {
                                thursdaySPRTotalQty =thursdaySPRTotalQty + thursdayQty;
                                mapThursdayTotalQty.put((String)aggrgt.classification,thursdaySPRTotalQty);
                            }
                        }
                    }  
                }
                else if(dayOfWeek.contains('Friday') && dayOfWeek2.contains('Friday')  && d.day() == d2.day())
                {
                    dateheader.fridayDate = (Date)aggrgt.forecastDate;
                    dateheaders.add(dateheader);
                    if((Date)mapOrderProdRecord.get((Date)aggrgt.forecastDate+(String)aggrgt.productId+(String)aggrgt.farm).forecastDate == (Date)aggrgt.forecastDate)
                    {
                        fridayQty = subtractedForecastQty - farmQty;
                        mapFridayQty.put((String)aggrgt.productId+(String)aggrgt.farm,fridayQty);
                        dayQty.put(String.valueOf((Date)aggrgt.forecastDate), fridayQty);
                        dateValue = String.valueOf((Date)aggrgt.forecastDate);
                        fridayGrandTotalQty = fridayGrandTotalQty + fridayQty;
                        if((String)aggrgt.classification!=null)
                        {
                            if(String.valueOf((String)aggrgt.classification).contains('STD'))
                            {
                                fridaySTDTotalQty = fridaySTDTotalQty + fridayQty;
                                mapFridayTotalQty.put((String)aggrgt.classification,fridaySTDTotalQty);
                            }
                            else
                            {
                                fridaySPRTotalQty = fridaySPRTotalQty + fridayQty;
                                mapFridayTotalQty.put((String)aggrgt.classification,fridaySPRTotalQty);
                            }
                        }
                    } 
                }
                else if(dayOfWeek.contains('Saturday') && dayOfWeek2.contains('Saturday')  && d.day() == d2.day())
                {
                    
                    dateheader.saturdayDate = (Date)aggrgt.forecastDate;
                    dateheaders.add(dateheader);
                    if((Date)mapOrderProdRecord.get((Date)aggrgt.forecastDate+(String)aggrgt.productId+(String)aggrgt.farm).forecastDate == (Date)aggrgt.forecastDate)
                    {
                        saturdayQty = subtractedForecastQty - farmQty;
                        mapSaturdayQty.put((String)aggrgt.productId+(String)aggrgt.farm,saturdayQty);
                        dayQty.put(String.valueOf((Date)aggrgt.forecastDate), saturdayQty);
                        dateValue = String.valueOf((Date)aggrgt.forecastDate);
                        saturdayGrandTotalQty = saturdayGrandTotalQty + saturdayQty;
                        if((String)aggrgt.classification!=null)
                        {
                            if(String.valueOf((String)aggrgt.classification).contains('STD'))
                            {
                                saturdaySTDTotalQty = saturdaySTDTotalQty + saturdayQty;
                                mapSaturdayTotalQty.put((String)aggrgt.classification,saturdaySTDTotalQty);
                            }
                            else
                            {
                                saturdaySPRTotalQty = saturdaySPRTotalQty + saturdayQty;
                                mapSaturdayTotalQty.put((String)aggrgt.classification,saturdaySPRTotalQty);
                            }
                        }
                    }
                    
                }
                else if(dayOfWeek.contains('Sunday') && dayOfWeek2.contains('Sunday')  && d.day() == d2.day())
                {
                    
                    dateheader.sundayDate = (Date)aggrgt.forecastDate;
                    dateheaders.add(dateheader);
                    if((Date)mapOrderProdRecord.get((Date)aggrgt.forecastDate+(String)aggrgt.productId+(String)aggrgt.farm).forecastDate == (Date)aggrgt.forecastDate)
                    {
                        sundayQty = subtractedForecastQty - farmQty;
                        mapSundayQty.put((String)aggrgt.productId+(String)aggrgt.farm,sundayQty);
                        dayQty.put(String.valueOf((Date)aggrgt.forecastDate), sundayQty);
                        dateValue = String.valueOf((Date)aggrgt.forecastDate);
                        sundayGrandTotalQty = sundayGrandTotalQty + sundayQty;
                        if((String)aggrgt.classification!=null)
                        {
                            if(String.valueOf((String)aggrgt.classification).contains('STD'))
                            {
                                sundaySTDTotalQty = sundaySTDTotalQty + sundayQty;
                                mapSundayTotalQty.put((String)aggrgt.classification,sundaySTDTotalQty);
                            }
                            else
                            {
                                sundaySPRTotalQty = sundaySPRTotalQty + sundayQty;
                                mapSundayTotalQty.put((String)aggrgt.classification,sundaySPRTotalQty);
                            }
                        }
                    }
                   
                }
                mapColor.put((String)aggrgt.productId+(String)aggrgt.farm, (String)aggrgt.color);
                mapFarm.put((String)aggrgt.productId+(String)aggrgt.farm, (String)aggrgt.farm);
                mapVariety.put((String)aggrgt.productId+(String)aggrgt.farm,(String)aggrgt.productName);
                mapClassfication.put((String)aggrgt.productId+(String)aggrgt.farm,(String)aggrgt.classification);
                mapFarmConfirmedQty.put((String)aggrgt.productId+(String)aggrgt.farm,(Decimal)mapOrderProdRecord.get((Date)aggrgt.forecastDate+(String)aggrgt.productId+(String)aggrgt.farm).farmQuantity);
                mapForecastQty.put((String)aggrgt.productId+(String)aggrgt.farm,(Decimal)aggrgt.ForecastAvails);
                /*summaryResult.add(new WrapForecastSummaryDetails(
                (String)aggrgt.get('Name'),
                (Decimal)mapOrderProdResults.get((Date)aggrgt.get('Forecast_Date__c')+(String)aggrgt.get('Product__c')+(String)aggrgt.get('Farm__c')).get('Farm_Quantity'),
                (Decimal)aggrgt.get('ForecastAvails'),
                mondayQty,
                tuesdayQty,
                wednesdayQty,
                thursdayQty,
                fridayQty,
                saturdayQty,
                sundayQty,
                dayQty
                ));*/
             }
            else
            {
                Decimal mondayQty = 0;
                Decimal tuesdayQty = 0;
                Decimal wednesdayQty = 0;
                Decimal thursdayQty = 0;
                Decimal fridayQty = 0;
                Decimal saturdayQty =0;
                Decimal sundayQty = 0;
                Decimal twoDaysPriorQty = 0;
                
                if(mapStockInOrderForecastQuantity.containsKey(d.addDays(-2)+(String)aggrgt.productId+(String)aggrgt.farm)){
                    twoDaysPriorQty = (Decimal)mapStockInOrderForecastQuantity.get(d.addDays(-2)+(String)aggrgt.productId+(String)aggrgt.farm);
                }
                
                if(dayOfWeek.contains('Monday') )
                {
                    
                    dateheader.mondayDate = (Date)aggrgt.forecastDate;
                    dateheaders.add(dateheader);
                    Decimal currentForecast = (Decimal)aggrgt.forecastAvails !=null ? (Decimal)aggrgt.forecastAvails : 0;
                    mondayQty = twoDaysPriorQty > 0 ? twoDaysPriorQty : currentForecast;
                        
                    mondayGrandTotalQty = mondayGrandTotalQty + mondayQty;
                    mapMondayQty.put((String)aggrgt.productId+(String)aggrgt.farm,mondayQty);
                    
                    if((String)aggrgt.classification !=null)
                    {
                        if(String.valueOf((String)aggrgt.classification).contains('STD'))
                        {
                            mondaySTDTotalQty =mondaySTDTotalQty + mondayQty;
                            mapMondayTotalQty.put((String)aggrgt.classification,mondaySTDTotalQty);
                        }
                        else
                        {
                            mondaySPRTotalQty =mondaySPRTotalQty + mondayQty;
                            mapMondayTotalQty.put((String)aggrgt.classification,mondaySPRTotalQty);
                        }
                    }
                }
                else if(dayOfWeek.contains('Tuesday'))
                {
                    dateheader.tuesdayDate = (Date)aggrgt.forecastDate;
                    dateheaders.add(dateheader);
                    Decimal currentForecast = (Decimal)aggrgt.forecastAvails !=null ? (Decimal)aggrgt.forecastAvails : 0;
                    tuesdayQty =  twoDaysPriorQty > 0 ? twoDaysPriorQty : currentForecast;
                    mapTuesdayQty.put((String)aggrgt.productId+(String)aggrgt.farm,tuesdayQty);
                    tuesdayGrandTotalQty = tuesdayGrandTotalQty + tuesdayQty;
                    if((String)aggrgt.classification !=null)
                    {
                        if(String.valueOf((String)aggrgt.classification).contains('STD'))
                        {
                            tuesdaySTDTotalQty =tuesdaySTDTotalQty + tuesdayQty;
                            mapTuesdayTotalQty.put((String)aggrgt.classification,tuesdaySTDTotalQty);
                        }
                        else
                        {
                            tuesdaySPRTotalQty =tuesdaySPRTotalQty + tuesdayQty;
                            mapTuesdayTotalQty.put((String)aggrgt.classification,tuesdaySPRTotalQty);
                        }
                    }
                }
                else if(dayOfWeek.contains('Wednesday'))
                {  
                    dateheader.wednesdayDate = (Date)aggrgt.forecastDate;
                    dateheaders.add(dateheader);
                    Decimal currentForecast = (Decimal)aggrgt.forecastAvails !=null ? (Decimal)aggrgt.forecastAvails : 0;
                    wednesdayQty =  twoDaysPriorQty > 0 ? twoDaysPriorQty : currentForecast;
                    mapWednedayQty.put((String)aggrgt.productId+(String)aggrgt.farm,wednesdayQty);
                    wednesdayGrandTotalQty = wednesdayGrandTotalQty + wednesdayQty;
                    if((String)aggrgt.classification !=null)
                    {
                        if(String.valueOf((String)aggrgt.classification).contains('STD'))
                        {
                            wednesdaySTDTotalQty =wednesdaySTDTotalQty + wednesdayQty;
                            mapWednesdayTotalQty.put((String)aggrgt.classification,wednesdaySTDTotalQty);
                        }
                        else
                        {
                            wednesdaySPRTotalQty =wednesdaySPRTotalQty + wednesdayQty;
                            mapWednesdayTotalQty.put((String)aggrgt.classification,wednesdaySPRTotalQty);
                        }
                    }
                }
                else if(dayOfWeek.contains('Thursday'))
                {
                    dateheader.thursdayDate = (Date)aggrgt.forecastDate;
                    dateheaders.add(dateheader);
                    Decimal currentForecast = (Decimal)aggrgt.forecastAvails !=null ? (Decimal)aggrgt.forecastAvails : 0;
                    thursdayQty =  twoDaysPriorQty > 0 ? twoDaysPriorQty : currentForecast;
                    mapThursdayQty.put((String)aggrgt.productId+(String)aggrgt.farm,thursdayQty);
                    thursdayGrandTotalQty = thursdayGrandTotalQty + thursdayQty;
                    if((String)aggrgt.classification !=null)
                    {
                        if(String.valueOf((String)aggrgt.classification).contains('STD'))
                        {
                            thursdaySTDTotalQty =thursdaySTDTotalQty + thursdayQty;
                            mapThursdayTotalQty.put((String)aggrgt.classification,thursdaySTDTotalQty);
                        }
                        else
                        {
                            thursdaySPRTotalQty =thursdaySPRTotalQty + thursdayQty;
                            mapThursdayTotalQty.put((String)aggrgt.classification,thursdaySPRTotalQty);
                        }
                    }
                 
                }
                else if(dayOfWeek.contains('Friday'))
                {
                    dateheader.fridayDate = (Date)aggrgt.forecastDate;
                    dateheaders.add(dateheader);
                    Decimal currentForecast = (Decimal)aggrgt.forecastAvails !=null ? (Decimal)aggrgt.forecastAvails : 0;
                    fridayQty =  twoDaysPriorQty > 0 ? twoDaysPriorQty : currentForecast;
                    mapFridayQty.put((String)aggrgt.productId+(String)aggrgt.farm,fridayQty);
                    fridayGrandTotalQty = fridayGrandTotalQty + fridayQty;
                    if((String)aggrgt.classification !=null)
                    {
                        if(String.valueOf((String)aggrgt.classification).contains('STD'))
                        {
                            fridaySTDTotalQty = fridaySTDTotalQty + fridayQty;
                            mapFridayTotalQty.put((String)aggrgt.classification,fridaySTDTotalQty);
                        }
                        else
                        {
                            fridaySPRTotalQty = fridaySPRTotalQty + fridayQty;
                            mapFridayTotalQty.put((String)aggrgt.classification,fridaySPRTotalQty);
                        }
                    }
                }
                else if(dayOfWeek.contains('Saturday'))
                {
                    dateheader.saturdayDate = (Date)aggrgt.forecastDate;
                    dateheaders.add(dateheader);
                    Decimal currentForecast = (Decimal)aggrgt.forecastAvails !=null ? (Decimal)aggrgt.forecastAvails : 0;
                    saturdayQty =  twoDaysPriorQty > 0 ? twoDaysPriorQty : currentForecast;
                    mapSaturdayQty.put((String)aggrgt.productId+(String)aggrgt.farm,saturdayQty);
                    saturdayGrandTotalQty = saturdayGrandTotalQty + saturdayQty;
                    if((String)aggrgt.classification !=null)
                    {
                        if(String.valueOf((String)aggrgt.classification).contains('STD'))
                        {
                            saturdaySTDTotalQty = saturdaySTDTotalQty + saturdayQty;
                            mapSaturdayTotalQty.put((String)aggrgt.classification,saturdaySTDTotalQty);
                        }
                        else
                        {
                            saturdaySPRTotalQty = saturdaySPRTotalQty + saturdayQty;
                            mapSaturdayTotalQty.put((String)aggrgt.classification,saturdaySPRTotalQty);
                        }
                    }
                }
                else if(dayOfWeek.contains('Sunday'))
                {
                    
                    dateheader.sundayDate = (Date)aggrgt.forecastDate;
                    dateheaders.add(dateheader);
                    Decimal currentForecast = (Decimal)aggrgt.forecastAvails !=null ? (Decimal)aggrgt.forecastAvails : 0;
                    sundayQty =  twoDaysPriorQty > 0 ? twoDaysPriorQty : currentForecast;
                    mapSundayQty.put((String)aggrgt.productId+(String)aggrgt.farm,sundayQty);
                    sundayGrandTotalQty = sundayGrandTotalQty + sundayQty;
                    if((String)aggrgt.classification !=null)
                    {
                        if(String.valueOf((String)aggrgt.classification).contains('STD'))
                        {
                            sundaySTDTotalQty = sundaySTDTotalQty + sundayQty;
                            mapSundayTotalQty.put((String)aggrgt.classification,sundaySTDTotalQty);
                        }
                        else
                        {
                            sundaySPRTotalQty = sundaySPRTotalQty + sundayQty;
                            mapSundayTotalQty.put((String)aggrgt.classification,sundaySPRTotalQty);
                        }
                    }
                }
                /*productId{get;set;}
        @AuraEnabled public String classification{get;set;}
        @AuraEnabled public String productName{get;set;}
        @AuraEnabled public String farm{get;set;}
        @AuraEnabled public Decimal forecastAvails{get;set;}
        forecastDate*/
                mapFarm.put((String)aggrgt.productId+(String)aggrgt.farm, (String)aggrgt.farm);
                mapColor.put((String)aggrgt.productId+(String)aggrgt.farm, (String)aggrgt.color);
                mapVariety.put((String)aggrgt.productId+(String)aggrgt.farm,(String)aggrgt.productName);
                mapClassfication.put((String)aggrgt.productId+(String)aggrgt.farm,(String)aggrgt.classification);
                mapForecastQty.put((String)aggrgt.productId+(String)aggrgt.farm,(Decimal)aggrgt.forecastAvails);
                mapFarmConfirmedEmptyQty.put((String)aggrgt.productId+(String)aggrgt.farm,0);
            }
        }
         system.debug('dateheaders============================================>'+mondayGrandTotalQty);
        map<String, list<WrapForecastSummaryDetails>> mapForecastClassification = new map<String, list<WrapForecastSummaryDetails>>();
        set<String> setClassification =  new set<String>();
        list<String> listClassification =  new list<String>();
        map<String,WrapForecastTotal> mapForecastTotals = new map<String,WrapForecastTotal>();
        for(String unique:mapForecastQty.keySet())
        {
            setClassification.add(mapClassfication.get(unique));
            WrapForecastTotal forecastTotal = new WrapForecastTotal();
            forecastTotal.mondayTotal = mapMondayTotalQty.get(mapClassfication.get(unique));
            forecastTotal.tuesdayTotal = mapTuesdayTotalQty.get(mapClassfication.get(unique));
            forecastTotal.wednesdayTotal = mapWednesdayTotalQty.get(mapClassfication.get(unique));
            forecastTotal.thurdayTotal = mapThursdayTotalQty.get(mapClassfication.get(unique));
            forecastTotal.fridayTotal = mapFridayTotalQty.get(mapClassfication.get(unique));
            forecastTotal.saturdayTotal = mapSaturdayTotalQty.get(mapClassfication.get(unique));
            forecastTotal.sundayTotal = mapSundayTotalQty.get(mapClassfication.get(unique));
            mapForecastTotals.put(mapClassfication.get(unique),forecastTotal);
            Decimal frmQty = mapFarmConfirmedQty.get(unique) > 0 ? mapFarmConfirmedQty.get(unique) :mapFarmConfirmedEmptyQty.get(unique);
            
            if(mapForecastClassification.get(mapClassfication.get(unique)) == null)
            {
                mapForecastClassification.put(mapClassfication.get(unique), new list<WrapForecastSummaryDetails>());
            }
            mapForecastClassification.get(mapClassfication.get(unique)).add(new WrapForecastSummaryDetails(
                mapFarm.get(unique),
                mapVariety.get(unique),
                mapColor.get(unique),
                mapClassfication.get(unique),
                frmQty,
                mapForecastQty.get(unique),
                mapMondayQty.get(unique),
                mapTuesdayQty.get(unique),
                mapWednedayQty.get(unique),
                mapThursdayQty.get(unique),
                mapFridayQty.get(unique),
                mapSaturdayQty.get(unique),
                mapSundayQty.get(unique)
                
            ));
            
            summaryResult.add(new WrapForecastSummaryDetails(
                mapFarm.get(unique),
                mapVariety.get(unique),
                mapColor.get(unique),
                mapClassfication.get(unique),
                frmQty,
                mapForecastQty.get(unique),
                mapMondayQty.get(unique),
                mapTuesdayQty.get(unique),
                mapWednedayQty.get(unique),
                mapThursdayQty.get(unique),
                mapFridayQty.get(unique),
                mapSaturdayQty.get(unique),
                mapSundayQty.get(unique)
            ));
        }
        WrapForecastGrandTotal grendTotal =  new WrapForecastGrandTotal();
        grendTotal.grandMondayTotal = mondayGrandTotalQty;
        grendTotal.tuesdayGramdTotal = tuesdayGrandTotalQty;
        grendTotal.wednesdayGrandTotal = wednesdayGrandTotalQty;
        grendTotal.thurdayGrandTotal = thursdayGrandTotalQty;
        grendTotal.fridayGrandTotal = fridayGrandTotalQty;
        grendTotal.saturdayGrandTotal = saturdayGrandTotalQty;
        grendTotal.sundayGrandTotal = sundayGrandTotalQty;
        system.debug('===================================>'+mapMondayTotalQty);
        dateheaders.sort();
        listClassification.addALL(setClassification);
        forecastSummary.forecastSummary = summaryResult;
        forecastSummary.weekDates = dateheader;
        forecastSummary.mapForecastClass = mapForecastClassification;
        forecastSummary.classifications = listClassification;
        forecastSummary.week = deliveryWeek;
        forecastSummary.forecastTotals = mapForecastTotals;
        forecastSummary.forecastGrandTotals = grendTotal;
        map<String,list<WrapDisplayDetails>> mapForecatClassification = new map<String,list<WrapDisplayDetails>>();
        list<WrapForecatClassification> forestClassics = new list<WrapForecatClassification>();
        map<String,map<String,list<WrapRemainingStocks>>> mapRemainingStocks = new map<String,map<String,list<WrapRemainingStocks>>>();
        for(WrapForecastSummaryDetails sumry:summaryResult)
        {
            WrapRemainingStocks remstocks = new WrapRemainingStocks();
            String regexString = '[a-zA-Z]{1,}|\\-';
            String  regexNumber = '[0-9]{1,}|\\-';
            String flowerLength = sumry.FlowerName.replaceAll(regexString, '').trim();
            String flowerName = sumry.FlowerName.replaceAll(regexNumber, '').trim();
            remstocks.flowerName = flowerName;
            remstocks.flowerLength = flowerLength;
            remstocks.flowerColor = sumry.color;
            remstocks.farm = sumry.farm;
            remstocks.stock = sumry.TotalForecast !=null ? sumry.TotalForecast: 0;
            remstocks.classification = sumry.classification;
            if(mapRemainingStocks.get(flowerName)==null)
            {
                mapRemainingStocks.put(flowerName, new map<String,list<WrapRemainingStocks>>());
            }
            if(mapRemainingStocks.get(flowerName).get(sumry.classification)==null)
            {
                mapRemainingStocks.get(flowerName).put(sumry.classification, new list<WrapRemainingStocks>());
            }
            mapRemainingStocks.get(flowerName).get(sumry.classification).add(remstocks);
        }
        for(String flwrName:mapRemainingStocks.keySet())
        {
            WrapDisplayDetails recrds = new WrapDisplayDetails();
            recrds.flowerName = flwrName;
            
            for(String classific: mapRemainingStocks.get(flwrName).keySet())
            {
                recrds.classfication = classific;
                Decimal total = 0;
                for(WrapRemainingStocks stck: mapRemainingStocks.get(flwrName).get(classific))
                {
                    recrds.flowerColor = stck.flowerColor;
                    recrds.farm = stck.Farm;
                    if(stck.flowerLength.contains('35'))
                    {
                        recrds.length35 = stck.stock !=null ? stck.stock: 0;
                    }
                    else if(stck.flowerLength.contains('40'))
                    {
                        recrds.length40 = stck.stock !=null ? stck.stock: 0;
                    }
                    else if(stck.flowerLength.contains('50'))
                    {
                        recrds.length50 = stck.stock !=null ? stck.stock: 0;
                    }
                    else if(stck.flowerLength.contains('60'))
                    {
                        recrds.length60 = stck.stock !=null ? stck.stock: 0;
                    }
                    else if(stck.flowerLength.contains('70'))
                    {
                        recrds.length70 = stck.stock !=null ? stck.stock: 0;
                    }
                    else if(stck.flowerLength.contains('80'))
                    {
                        recrds.length80 = stck.stock !=null ? stck.stock: 0;
                    }
                    else if(stck.flowerLength.contains('90'))
                    {
                        recrds.length90 = stck.stock !=null ? stck.stock: 0;
                    }
                    else if(stck.flowerLength.contains('100'))
                    {
                        recrds.length100 = stck.stock !=null ? stck.stock: 0;
                    }
                    total = total + stck.stock;
                }
                recrds.Total = total;
                if(mapForecatClassification.get(classific) == null)
                {
                    mapForecatClassification.put(classific, new list<WrapDisplayDetails>());
                }
                mapForecatClassification.get(classific).add(recrds);
                results.add(recrds);
            }
            
        }
        for(String clsic:mapForecatClassification.keySet())
        {
            WrapForecatClassification frcst = new WrapForecatClassification();
            frcst.classification = clsic;
            frcst.forecstDetails = mapForecatClassification.get(clsic);
            forestClassics.add(frcst);
        }
        forecastSummary.forecastSummrybyLength = forestClassics;
        return forecastSummary;
    }
    // Backwards-compatible overload
    @AuraEnabled
    public static WrapForecastDetails getForecastDetailsSummary(Integer deliveryWeek, String selectedFarm){
        return getForecastDetailsSummary(deliveryWeek, selectedFarm, '', '');
    }

    @AuraEnabled 
	public static list<WrapDisplayDetails> getForecastPerFarm(Integer deliveryWeek, String selectedFarm, String variety, String extraDaysBeforeMonday){
        map<String, list<Decimal>> mapStockInOrderForecastQuantities = new map<String, list<Decimal>>();
        map<String, Decimal> mapStockInOrderForecastQuantity = new map<String, Decimal>();
        map<String, list<WrapForecastData>> mapStockInRecords = new map<String, list<WrapForecastData>>();
        map<String, WrapForecastData> mapStockInRecord = new map<String, WrapForecastData>();
        map<String, list<WrapForecastData>> mapOrderProdRecords = new map<String, list<WrapForecastData>>();
        map<String, WrapForecastData> mapOrderProdRecord = new map<String, WrapForecastData>();
        list<WrapDisplayDetails> results = new list<WrapDisplayDetails>();
        map<String,Decimal> mapForecastQty = new map<String,Decimal>();
        list<WrapForecastData> forecastSummation = new list<WrapForecastData>();
        Integer deliveryWeek2 = deliveryWeek -1;
        Integer year = system.today().year();
        String farm = resolveFarm(selectedFarm);
        String queryStock = 'SELECT Id,Product__c, Product__r.Classification__c, Product__r.Color__c, Product__r.Name, Flower_Variety__c,  HQ_Reserved_Quantity__c, Reserved_Quantity__c, Forecast_Date__c, Farm__c, ';        
        queryStock += ' HQ_Available_Quantity__c, Available_Qauntity__c, Forecast_Available_Quantity__c, Quantity__c FROM stock_In__c '+
            ' WHERE  Inventory__r.Type__c = \'Forecasting\'  AND Current_Year__c =: year ';
        if(String.isNotBlank(extraDaysBeforeMonday)){
            Date daysbeforeMonday = Date.valueOf(extraDaysBeforeMonday);
            Date endDate = daysbeforeMonday.addDays(8);
            queryStock +=' AND Forecast_Date__c >=: daysbeforeMonday AND Forecast_Date__c <=:endDate ';
            
            if(selectedFarm != 'Group'){
                queryStock +=' AND Farm__c=:farm';
            }
            if(String.isNotBlank(variety)){
                queryStock += ' AND Variety__c LIKE \'%'+variety+'%\'';
            }
            queryStock += ' ORDER BY Product__r.Name ';
            
            for(stock_In__c stockIn :Database.query(queryStock)){
                if(stockIn.Forecast_Date__c != null && stockIn.Product__c != null &&  stockIn.Farm__c != null){
                    String keyValue = stockIn.Forecast_Date__c+''+stockIn.Product__c+stockIn.Farm__c;
                    if(!mapStockInOrderForecastQuantities.containsKey(keyValue)){
                        mapStockInOrderForecastQuantities.put(keyValue, new List<Decimal>());
                    }
                    mapStockInOrderForecastQuantities.get(keyValue).add(stockIn.Quantity__c);
                }
            }
            
            for(String keyValue:mapStockInOrderForecastQuantities.keySet()){
                Decimal totalQty = 0;
                for(Decimal qty:mapStockInOrderForecastQuantities.get(keyValue)){
                    totalQty +=qty;
                    mapStockInOrderForecastQuantity.put(keyValue, totalQty);
                }
            }
        }
        String queryString = 'SELECT Id,Product__c,Product__r.Classification__c,Product__r.Color__c, Product__r.Name, Flower_Variety__c, Forecast_Date__c,Farm__c ,';
        queryString += ' Available_Qauntity__c,HQ_Available_Quantity__c ,Forecast_Available_Quantity__c,Quantity__c FROM stock_In__c '+
            ' WHERE  Inventory__r.Type__c = \'Forecasting\'  AND Forecast_Volume__r.Week__c =:deliveryWeek AND Current_Year__c =: year ';
        if(selectedFarm != 'Group'){
            queryString +=' AND Farm__c=:farm';
        } 
        if(String.isNotBlank(variety)){
            queryString += ' AND Variety__c LIKE \'%'+variety+'%\'';
        }
        queryString +=' ORDER BY Product__r.Name '; 
        for(stock_In__c Agskn:Database.query(queryString)){
                if(Agskn.Forecast_Date__c != null && Agskn.Product__c != null &&  Agskn.Farm__c != null){
                    String keyValue = Agskn.Forecast_Date__c+''+Agskn.Product__c+Agskn.Farm__c;
                    if(!mapStockInRecords.containsKey(keyValue)){
                        mapStockInRecords.put(keyValue, new List<WrapForecastData>());
                    }
                    mapStockInRecords.get(keyValue).add(new WrapForecastData(Agskn.Product__c, 
                                                                             Agskn.Product__r.Classification__c,
                                                                             Agskn.Product__r.Name,
                                                                             Agskn.Farm__c,
                                                                             Agskn.Product__r.Color__c,
                                                                             Agskn.Quantity__c,
                                                                             0,
                                                                            Agskn.Forecast_Date__c));
                } 
            
        }
       
        for(String keyValue:mapStockInRecords.keySet()){
            Decimal totalQty = 0;
            for(WrapForecastData stckin:mapStockInRecords.get(keyValue)){
                totalQty +=stckin.forecastAvails;
                forecastSummation.add(new WrapForecastData(stckin.productId,
                                                           stckin.classification,
                                                           stckin.productName,
                                                           stckin.farm,
                                                           stckin.color,
                                                           totalQty,
                                                           stckin.farmQuantity,
                                                           stckin.forecastDate));
                
                
            }
            
        }
        String queryOrdProd = ' SELECT Id, Product__c, Product__r.Classification__c, Product__r.Color__c, Product__r.Name, Flower_Variety__c ,Farm_Quantity__c,Forecast_Delivery_Date__c,Farm__c ';
        queryOrdProd += ' FROM Order_Product__c ';
        queryOrdProd += ' WHERE Quantity__c > 0 AND Opportunity__r.StageName != \'Cancelled\' AND (Status__c = \'Confirmed\' or Status__c = \'Partial\') AND Forecast_Delivery_Week__c =:deliveryWeek  AND Current_Year__c =:year';
        if(selectedFarm != 'Group'){
            queryOrdProd +=' AND Farm__c=:farm';
        }
        queryOrdProd +=' ORDER BY Product__r.Name ';
        for(Order_Product__c orderProdAggrgt:Database.query(queryOrdProd))
        {
            //mapOrderProdResults.put((Date)orderProdAggrgt.get('Forecast_Delivery_Date__c')+(String)orderProdAggrgt.get('Product__c')+(String)orderProdAggrgt.get('Farm__c'),orderProdAggrgt); 
            if(orderProdAggrgt.Forecast_Delivery_Date__c != null && orderProdAggrgt.Product__c != null &&  orderProdAggrgt.Farm__c != null){
                String keyValue = orderProdAggrgt.Forecast_Delivery_Date__c+''+orderProdAggrgt.Product__c+orderProdAggrgt.Farm__c;
                if(!mapOrderProdRecords.containsKey(keyValue)){
                    mapOrderProdRecords.put(keyValue, new List<WrapForecastData>());
                }
                mapOrderProdRecords.get(keyValue).add(new WrapForecastData(orderProdAggrgt.Product__c, 
                                                                           orderProdAggrgt.Product__r.Classification__c,
                                                                           orderProdAggrgt.Product__r.Name,
                                                                           orderProdAggrgt.Farm__c,
                                                                           orderProdAggrgt.Product__r.Color__c,
                                                                           orderProdAggrgt.Farm_Quantity__c,
                                                                           orderProdAggrgt.Farm_Quantity__c,
                                                                           orderProdAggrgt.Forecast_Delivery_Date__c));
            } 
            
        }
        for(String keyValue:mapOrderProdRecords.keySet()){
            Decimal totalQty = 0;
            Decimal frmQty = 0;
            for(WrapForecastData ordProd:mapOrderProdRecords.get(keyValue)){
                totalQty += ordProd.forecastAvails ?? 0;
                frmQty += ordProd.farmQuantity ?? 0;
                mapOrderProdRecord.put(keyValue, new WrapForecastData(ordProd.productId,
                                                                   ordProd.classification,
                                                                   ordProd.productName,
                                                                   ordProd.farm,
                                                                   ordProd.color,
                                                                   totalQty,
                                                                   frmQty,
                                                                   ordProd.forecastDate));
            }
        }
        map<String,map<String,list<WrapForecastData>>> mapRemainingStocks = new map<String,map<String,list<WrapForecastData>>>();
        map<WrapRemainingStocks, list<WrapDisplayDetails>> mapStockPerLength = new map<WrapRemainingStocks, list<WrapDisplayDetails>>();
        for(WrapForecastData aggrgt:forecastSummation)
        {
            String regexString = '[a-zA-Z]{1,}|\\-';
            String regexNumber = '[0-9]{1,}|\\-';
            String flowerLength = (String)aggrgt.productName.replaceAll(regexString, '').trim();
            String flowerName = (String)aggrgt.productName.replaceAll(regexNumber, '').trim();
            WrapRemainingStocks remainDetails = new WrapRemainingStocks();
            remainDetails.flowerName = flowerName;
            remainDetails.flowerColor = (String)aggrgt.color;
            remainDetails.farm = (String)aggrgt.farm;
            remainDetails.classification = (String)aggrgt.classification;
            
            WrapDisplayDetails recrds = new WrapDisplayDetails();
            recrds.flowerName = flowerName;
            recrds.classfication = (String)aggrgt.classification;
            recrds.flowerColor = (String)aggrgt.color;
            recrds.farm = (String)aggrgt.farm;
            
           /* if(mapOrderProdRecord.containsKey((Date)aggrgt.forecastDate+(String)aggrgt.productId+(String)aggrgt.farm)){*/
                if(mapOrderProdRecord.containsKey(String.valueOf(aggrgt.forecastDate) + String.valueOf(aggrgt.productId) + String.valueOf(aggrgt.farm))){
                Date OrderForecastDate = (Date)mapOrderProdRecord.get((Date)aggrgt.forecastDate+(String)aggrgt.productId+(String)aggrgt.farm).forecastDate;
                Decimal ForecastQty = (Decimal)aggrgt.ForecastAvails;
                Decimal subtractedForecastQty = ForecastQty;
                if(mapStockInOrderForecastQuantity.containsKey(OrderForecastDate.addDays(-2)+(String)aggrgt.productId+(String)aggrgt.farm)){
                    subtractedForecastQty = (Decimal)mapStockInOrderForecastQuantity.get(OrderForecastDate.addDays(-2)+(String)aggrgt.productId+(String)aggrgt.farm);
                }
                if(flowerLength.contains('35'))
                {
                    recrds.length35 = subtractedForecastQty !=null ? subtractedForecastQty: 0;
                }
                else if(flowerLength.contains('40'))
                {
                    recrds.length40 = subtractedForecastQty !=null ? subtractedForecastQty: 0;
                }
                else if(flowerLength.contains('50'))
                {
                    recrds.length50 = subtractedForecastQty !=null ? subtractedForecastQty: 0;
                }
                else if(flowerLength.contains('60'))
                {
                    recrds.length60 = subtractedForecastQty !=null ? subtractedForecastQty: 0;
                }
                else if(flowerLength.contains('70'))
                {
                    recrds.length70 = subtractedForecastQty !=null ? subtractedForecastQty: 0;
                }
                else if(flowerLength.contains('80'))
                {
                    recrds.length80 = subtractedForecastQty !=null ? subtractedForecastQty : 0;
                }
                else if(flowerLength.contains('90'))
                {
                    recrds.length90 = subtractedForecastQty !=null ? subtractedForecastQty : 0;
                }
                else if(flowerLength.contains('100'))
                {
                    recrds.length100 = subtractedForecastQty !=null ? subtractedForecastQty : 0;
                }
                //recrds.Total = totalQty;
                if(!mapStockPerLength.containsKey(remainDetails)){
                    mapStockPerLength.put(remainDetails, new list<WrapDisplayDetails>());
                }
                mapStockPerLength.get(remainDetails).add(recrds);
            }  
        }
        for(WrapRemainingStocks stcks:mapStockPerLength.keySet()){
            WrapDisplayDetails record = new WrapDisplayDetails();
			record.flowerName = stcks.flowerName;
            record.classfication = stcks.classification;
            record.flowerColor = stcks.flowerColor;
            record.farm = stcks.farm;            
            for(WrapDisplayDetails stck:mapStockPerLength.get(stcks)){
                record.length35 = stck.length35; 
                record.length40 = stck.length40;
                record.length50 = stck.length50;
                record.length60 = stck.length60;
                record.length70 = stck.length70;
                record.length80 = stck.length80;
                record.length90 = stck.length90;
                record.length100 = stck.length100;
            }
            results.add(record);
        }
        return results;
    }
    
    
    @AuraEnabled
    public static ForecastResponse getConfirmedOrders(
        Integer deliveryWeek,
        String selectedFarm,
        String variety,
        String extraDaysBeforeMonday,
        Boolean isLastWeekharvest
    ) {
        return getConfirmedOrders(System.today().year(), deliveryWeek, selectedFarm, variety, extraDaysBeforeMonday, isLastWeekharvest);
    }

    /*
    * year = ISO week-numbering year (see getWeeklySummary).
    * isLastWeekharvest = harvest is taken from the 7 days before the delivery week.
    */
    public static ForecastResponse getConfirmedOrders(
        Integer year,
        Integer deliveryWeek,
        String selectedFarm,
        String variety,
        String extraDaysBeforeMonday,
        Boolean isLastWeekharvest
    ) {

        ForecastResponse response = new ForecastResponse();
        String farm = resolveFarm(selectedFarm);
        String varietyLike;

        /*
        * START + END OF DELIVERY WEEK
        */
        Date weekStartDate = getStartDateFromWeek(
            year,
            deliveryWeek
        );

        for (Integer i = 0; i < 7; i++) {

            response.weekDates.add(
                String.valueOf(
                    weekStartDate.addDays(i)
                )
            );
        }

        Date weekEndDate = weekStartDate.addDays(6);

        /*
        * CLASSIFICATION MAP
        */
        Map<String, ForecastClassificationGroup> classificationMap =
            new Map<String, ForecastClassificationGroup>();

        /*
        * ROW MAP
        * KEY = classification|flower|farm
        */
        Map<String, WeeklyForecastRow> rowMap =
            new Map<String, WeeklyForecastRow>();
        
        String soql =
        'SELECT ' +
        'Id, ' +
        'Product__r.Classification__c, ' +
        'Product__r.Color__c, ' +
        'Variety_Name__c, ' +
        'Farm__c, ' +
        'Forecast_Delivery_Date__c, ' +
        'Farm_Quantity__c ' +
        'FROM Order_Product__c ' +
        'WHERE Quantity__c > 0 ' +
        'AND Opportunity__r.StageName != \'Cancelled\' ' +
        'AND (Status__c = \'Confirmed\' OR Status__c = \'Partial\') ' +
        'AND Forecast_Delivery_Week__c = :deliveryWeek ' +
        'AND Current_Year__c = :year ';

        if (selectedFarm != 'Group') {
            soql += 'AND Farm__c = :farm ';
        }

        if (String.isNotBlank(variety)) {
            varietyLike ='%' + String.escapeSingleQuotes(variety) + '%';
            soql += 'AND Variety_Name__c LIKE :varietyLike ';
        }

        /*soql +=
            'ORDER BY Product__r.Classification__c, Variety_Name__c';*/ 

        List<Order_Product__c> records =
            Database.query(soql);

        /*
        * NON-AGGREGATE QUERY
        * BETTER FOR FORMULA FIELDS
        */
        String harvestSoql =
            'SELECT ' +
            'Id, ' +
            'Variety__r.Product__r.Classification__c, ' +
            'Variety__r.Product__r.Color__c, ' +
            'Variety_Name__c, ' +
            'Farm__c, ' +
            'Farm_Name__c, ' +
            'Date_Created__c, ' +
            'Quantity__c ' +
            'FROM Harvest__c ' +
            'WHERE Quantity__c > 0 ';
        // The date range alone bounds the harvest; a calendar-year filter would drop
        // days of a week that crosses New Year.
        if (isLastWeekharvest == true) {
            Date lastWeekStartDate = weekStartDate.addDays(-7);
            Date lastWeekEndDate = lastWeekStartDate.addDays(6);
            harvestSoql +=
                'AND Date_Created__c >= :lastWeekStartDate ' +
                'AND Date_Created__c <= :lastWeekEndDate ';
        } else {
            harvestSoql +=
                'AND Date_Created__c >= :weekStartDate ' +
                'AND Date_Created__c <= :weekEndDate ';
        }
            

        if (selectedFarm != 'Group') {
            harvestSoql += 'AND Farm_Name__c = :farm ';
        }

        if (String.isNotBlank(variety)) {
            harvestSoql += 'AND Variety_Name__c LIKE :varietyLike ';
        }

        /*harvestSoql +=
            'ORDER BY Variety__r.Product__r.Classification__c, Variety_Name__c';*/

        List<Harvest__c> harvestRecords =
            Database.query(harvestSoql);

        for (Harvest__c harvest : harvestRecords) {


            String classification =
                harvest.Variety__r.Product__r.Classification__c;

            String flowerName =
                harvest.Variety_Name__c;

            String color =
                harvest.Variety__r.Product__r.Color__c;

            String farmValue =
                harvest.Farm_Name__c;

            Date deliveryDate =
                harvest.Date_Created__c;

            Decimal qty =
                harvest.Quantity__c != null
                ? harvest.Quantity__c
                : 0;

            /*
            * ROW KEY
            */
            String rowKey = buildRowKey(
                classification,
                flowerName,
                farmValue
            );

            /*
            * CREATE ROW ONCE
            */
            WeeklyForecastRow row =
                getOrCreateRow(
                    rowMap,
                    rowKey,
                    classification,
                    flowerName,
                    color,
                    farmValue,
                    weekStartDate
                );

            

            /*
            * TOTAL
            */
            row.harvestTotal += qty;
        }

        for (Order_Product__c orderProd : records) {

            if (orderProd.Forecast_Delivery_Date__c == null) {
                continue;
            }

            String classification =
                orderProd.Product__r.Classification__c;

            String flowerName =
                orderProd.Variety_Name__c;

            String color =
                orderProd.Product__r.Color__c;

            String farmValue =
                orderProd.Farm__c;

            Date deliveryDate =
                orderProd.Forecast_Delivery_Date__c;

            Decimal qty =
                orderProd.Farm_Quantity__c != null
                ? orderProd.Farm_Quantity__c
                : 0;

            /*
            * ROW KEY
            */
            String rowKey = buildRowKey(
                classification,
                flowerName,
                farmValue
            );

            /*
            * CREATE ROW ONCE
            */
            
            WeeklyForecastRow row =
            getOrCreateRow(
                rowMap,
                rowKey,
                classification,
                flowerName,
                color,
                farmValue,
                weekStartDate
            );
            

            /*
            * STORE DATE QTY
            * EXAMPLE:
            * 2026-05-25 => 35
            */
            addDateQuantity(
                row,
                deliveryDate,
                qty
            );

            /*
            * DETERMINE DAY
            */
           addDailyQuantity(
                row,
                weekStartDate.daysBetween(deliveryDate),
                qty
            );

            /*
            * TOTAL
            */
            row.totalOrders  += qty;
        }

        /*
        * GROUP BY CLASSIFICATION
        */
        for (WeeklyForecastRow row : rowMap.values()) {

            row.harvestDailyAverage =
            row.harvestTotal > 0
            ? (row.harvestTotal / 7).setScale(0, RoundingMode.HALF_UP)
            : 0;

            String classificationKey =
                String.isNotBlank(row.classification)
                ? row.classification
                : 'Unclassified';

            if (!classificationMap.containsKey(classificationKey)) {

                ForecastClassificationGroup grouping =
                    new ForecastClassificationGroup();

                grouping.classification =
                    classificationKey;

                classificationMap.put(
                    classificationKey,
                    grouping
                );
            }

            classificationMap
                .get(classificationKey)
                .forecastDetails
                .add(row);
        }

        response.classifications = classificationMap.values();

        return response;
    }

    @AuraEnabled
    public static ForecastResponse getAvailableForecastPerLength(
        Integer deliveryWeek,
        String selectedFarm,
        String variety,
        String extraDaysBeforeMonday
    ) {
        return getAvailableForecastPerLength(System.today().year(), deliveryWeek, selectedFarm, variety);
    }

    // year = ISO week-numbering year (see getWeeklySummary)
    public static ForecastResponse getAvailableForecastPerLength(
        Integer year,
        Integer deliveryWeek,
        String selectedFarm,
        String variety
    ) {

        ForecastResponse response = new ForecastResponse();
        String farm = resolveFarm(selectedFarm);
        String varietyLike;
        Integer priorWeek;

        /*
        * START + END OF DELIVERY WEEK
        */
        Date weekStartDate = getStartDateFromWeek(
            year,
            deliveryWeek
        );

        for (Integer i = 0; i < 7; i++) {

            response.weekDates.add(
                String.valueOf(
                    weekStartDate.addDays(i)
                )
            );
        }

        Date weekEndDate = weekStartDate.addDays(6);

        /*
        * CLASSIFICATION MAP
        */
        Map<String, ForecastClassificationGroup> classificationMap =
            new Map<String, ForecastClassificationGroup>();

        /*
        * ROW MAP
        * KEY = classification|flower|farm
        */
        Map<String, WeeklyForecastRow> rowMap =
            new Map<String, WeeklyForecastRow>();
        Map<String, Decimal> orderQtyMap =
            loadConfirmedOrders(
                deliveryWeek,
                year,
                farm,
                variety,
                selectedFarm == 'Group',
                true
            );

        /*
        * Forecast Data
        */

        String queryStock = 'SELECT '+
                            'Product__c, '+
                            'Product__r.Name ProductName, '+
							'Product__r.Classification__c Classification, '+
							'Product__r.Color__c Color, '+
							'Flower_Name__c FlowerName, '+
							'Forecast_Date__c ForecastDate, '+ 
							'Farm__c Farm, '+
							'SUM(Quantity__c) Quantity ';
		queryStock += 'FROM stock_In__c ';
        queryStock += 'WHERE  Inventory__r.Type__c = \'Forecasting\' '+
                      'AND Forecast_Volume__r.Week__c = :deliveryWeek ' + 
                      'AND Current_Year__c =: year ';
		
		if(selectedFarm != 'Group'){
            queryStock +=' AND Farm__c=:farm ';
        }
        if(String.isNotBlank(variety)){
            queryStock += ' AND Product__r.Name LIKE \'%'+String.escapeSingleQuotes(variety)+'%\' ';
        }
		queryStock +=' GROUP BY '+
						'Product__c, '+
                        'Product__r.Name, '+
						'Product__r.Classification__c, '+
						'Product__r.Color__c, '+
						'Flower_Name__c, '+
						'Forecast_Date__c, '+
						'Farm__c ';
		queryStock +=' ORDER BY Flower_Name__c '; 
		
		
		List<AggregateResult> stockRecords =
            Database.query(queryStock);
        
        
        for (AggregateResult stock : stockRecords) {

            Id productId = (Id)stock.get('Product__c');

            String classification = (String)stock.get('Classification');
            
            String flowerName = (String)stock.get('ProductName');
                
            String color = (String)stock.get('Color');

            String farmValue = (String)stock.get('Farm');

            Date forecastDate =
				(Date)stock.get('ForecastDate');
				
			
            Decimal forecastQty =
				(Decimal)stock.get('Quantity') != null
				? (Decimal)stock.get('Quantity')
				: 0;
				
			/*
            * ROW KEY
            */
			String rowKey = buildRowKey(
				classification,
				flowerName,
				farmValue
			);
            String orderKey =
				buildOrderKey(
					classification,
					flowerName,
					farmValue,
					forecastDate
				);
            	
			Decimal confirmedQty =
				orderQtyMap.containsKey(orderKey)
				? orderQtyMap.get(orderKey)
				: 0;
                
			Decimal qty = 
				forecastQty - confirmedQty;

                System.debug(
                    'Forecast=' + forecastQty +
                    ' Orders=' + confirmedQty +
                    ' Available=' + qty
                );
            //system.debug('orderProdKey: ' + (classification + '|' + productId + '|' + farmValue + '|' + forecastDate.addDays(2))+'confirmedQty:'+confirmedQty);	
            //system.debug('orderKey: ' + orderKey+' forecastQty: ' + forecastQty + ' confirmedQty: ' + confirmedQty + ' qty: ' + qty);
			//qty = Math.max(0, qty);

            /*
            * CREATE ROW ONCE
            */

            WeeklyForecastRow row = getOrCreateRow(
                rowMap,
                rowKey,
                classification,
                flowerName,
                color,
                farmValue,
                weekStartDate
            );

            addDateQuantity(
                row,
                forecastDate,
                qty
            );

            /*
            * DETERMINE DAY
            */
            addDailyQuantity(
                row,
                weekStartDate.daysBetween(forecastDate),
                qty
            );


            /*
            * TOTAL
            */
            row.totalForecast += forecastQty;
            row.totalAvailable = row.mondayQty + row.tuesdayQty + row.wednesdayQty + row.thursdayQty + row.fridayQty + row.saturdayQty + row.sundayQty ;
            row.totalOrders += confirmedQty;
        }

        
        /*
        * GROUP BY CLASSIFICATION
        */
        for (WeeklyForecastRow row : rowMap.values()) {

            String classificationKey =
                String.isNotBlank(row.classification)
                ? row.classification
                : 'Unclassified';

            if (!classificationMap.containsKey(classificationKey)) {

                ForecastClassificationGroup grouping =
                    new ForecastClassificationGroup();

                grouping.classification =
                    classificationKey;

                classificationMap.put(
                    classificationKey,
                    grouping
                );
            }

            classificationMap
                .get(classificationKey)
                .forecastDetails
                .add(row);
        }

        
        for (ForecastClassificationGroup grouping : classificationMap.values()) {

            WeeklyForecastRow totalRow =
                buildClassificationTotal(
                    grouping.forecastDetails,
                    grouping.classification
                );

            grouping.forecastDetails.add(totalRow);
        }

        response.classifications = classificationMap.values();

        return response;
    }

    private static WeeklyForecastRow buildClassificationTotal(
        List<WeeklyForecastRow> rows,
        String classification
    ) {
        WeeklyForecastRow total = new WeeklyForecastRow();

        total.classification = classification;
        total.flowerName = 'TOTAL';
        total.dateQty = new Map<String, Decimal>();

        for (WeeklyForecastRow row : rows) {

            total.totalForecast += row.totalForecast;
            total.totalOrders += row.totalOrders;

            total.mondayQty += row.mondayQty;
            total.tuesdayQty += row.tuesdayQty;
            total.wednesdayQty += row.wednesdayQty;
            total.thursdayQty += row.thursdayQty;
            total.fridayQty += row.fridayQty;
            total.saturdayQty += row.saturdayQty;
            total.sundayQty += row.sundayQty;

            if (row.dateQty != null) {

                for (String dateKey : row.dateQty.keySet()) {

                    Decimal existing =
                        total.dateQty.containsKey(dateKey)
                        ? total.dateQty.get(dateKey)
                        : 0;

                    total.dateQty.put(
                        dateKey,
                        existing + row.dateQty.get(dateKey)
                    );
                }
            }
        }

        return total;
    }

    @AuraEnabled
    public static ForecastResponse getAvailableForecast(
        Integer deliveryWeek,
        String selectedFarm,
        String variety,
        String extraDaysBeforeMonday
    ) {

        ForecastResponse response = new ForecastResponse();
        Integer year = System.today().year();
        String farm = resolveFarm(selectedFarm);
        String varietyLike;
        Integer priorWeek;

        /*
        * START + END OF DELIVERY WEEK
        */
        Date weekStartDate = getStartDateFromWeek(
            year,
            deliveryWeek
        );

        for (Integer i = 0; i < 7; i++) {

            response.weekDates.add(
                String.valueOf(
                    weekStartDate.addDays(i)
                )
            );
        }

        Date weekEndDate = weekStartDate.addDays(6);

        /*
        * CLASSIFICATION MAP
        */
        Map<String, ForecastClassificationGroup> classificationMap =
            new Map<String, ForecastClassificationGroup>();

        /*
        * ROW MAP
        * KEY = classification|flower|farm
        */
        Map<String, WeeklyForecastRow> rowMap =
            new Map<String, WeeklyForecastRow>();
        Map<String, Decimal> orderQtyMap =
            loadConfirmedOrders(
                deliveryWeek,
                year,
                farm,
                variety,
                selectedFarm == 'Group',
                false
            );

        /*
        * Forecast Data
        */

        String queryStock = 'SELECT '+
							'Product__r.Classification__c Classification, '+
							'Product__r.Color__c Color, '+
							'Flower_Name__c ProductName, '+
							'Forecast_Date__c ForecastDate, '+ 
							'Farm__c Farm, '+
							'SUM(Quantity__c) Quantity ';
		queryStock += 'FROM stock_In__c ';
        queryStock += 'WHERE  Inventory__r.Type__c = \'Forecasting\' '+
                      'AND Forecast_Volume__r.Week__c = :deliveryWeek '+
                      ' AND Current_Year__c =: year ';
		
		if(selectedFarm != 'Group'){
            queryStock +=' AND Farm__c=:farm ';
        }
        if(String.isNotBlank(variety)){
            queryStock += ' AND Flower_Name__c LIKE \'%'+String.escapeSingleQuotes(variety)+'%\' ';
        }
		queryStock +=' GROUP BY '+
						'Product__r.Classification__c, '+
						'Product__r.Color__c, '+
						'Flower_Name__c, '+
						'Forecast_Date__c, '+
						'Farm__c ';
		queryStock +=' ORDER BY Flower_Name__c '; 
		
		
		List<AggregateResult> stockRecords =
            Database.query(queryStock);
        
        
        for (AggregateResult stock : stockRecords) {


            String classification = (String)stock.get('Classification');
            

            String flowerName = (String)stock.get('ProductName');
                

            String color = (String)stock.get('Color');

            String farmValue = (String)stock.get('Farm');

            Date forecastDate =
				(Date)stock.get('ForecastDate');
				
			
            Decimal forecastQty =
				(Decimal)stock.get('Quantity') != null
				? (Decimal)stock.get('Quantity')
				: 0;
				
			/*
            * ROW KEY
            */
			String rowKey = buildRowKey(
				classification,
				flowerName,
				farmValue
			);
            String orderKey =
				buildOrderKey(
					classification,
					flowerName,
					farmValue,
					forecastDate
				);

			Decimal confirmedQty =
				orderQtyMap.containsKey(orderKey)
				? orderQtyMap.get(orderKey)
				: 0;
                
			Decimal qty = 
				forecastQty - confirmedQty;
			qty = Math.max(0, qty);

            /*
            * CREATE ROW ONCE
            */
            
            WeeklyForecastRow row = getOrCreateRow(
                rowMap,
                rowKey,
                classification,
                flowerName,
                color,
                farmValue,
                weekStartDate
            );

           
            addDateQuantity(
                row,
                forecastDate,
                qty
            );

            /*
            * DETERMINE DAY
            */
            addDailyQuantity(
                row,
                weekStartDate.daysBetween(forecastDate),
                qty
            );

            /*
            * TOTAL
            */
            row.totalForecast += forecastQty;
            row.totalAvailable = row.mondayQty + row.tuesdayQty + row.wednesdayQty + row.thursdayQty + row.fridayQty + row.saturdayQty + row.sundayQty ;
            row.totalOrders += confirmedQty;
        }

        
        /*
        * GROUP BY CLASSIFICATION
        */
        for (WeeklyForecastRow row : rowMap.values()) {

            String classificationKey =
                String.isNotBlank(row.classification)
                ? row.classification
                : 'Unclassified';

            if (!classificationMap.containsKey(classificationKey)) {

                ForecastClassificationGroup grouping =
                    new ForecastClassificationGroup();

                grouping.classification =
                    classificationKey;

                classificationMap.put(
                    classificationKey,
                    grouping
                );
            }

            classificationMap
                .get(classificationKey)
                .forecastDetails
                .add(row);
        }

        response.classifications = classificationMap.values();

        return response;
    }

    /*
    * WEEKLY SUMMARY
    * One row per farm|classification|variety for the week:
    * Total Forecast, Harvest Total, Total Orders and the derived variances / percentages.
    */
    @AuraEnabled
    public static WeeklySummaryResponse getWeeklySummary(
        Integer deliveryWeek,
        String selectedFarm,
        String variety
    ) {
        return getWeeklySummary(System.today().year(), deliveryWeek, selectedFarm, variety);
    }

    /*
    * year = ISO week-numbering year, which differs from the calendar year
    * for days around New Year (e.g. 1 Jan 2027 is in week 53 of 2026)
    */
    public static WeeklySummaryResponse getWeeklySummary(
        Integer year,
        Integer deliveryWeek,
        String selectedFarm,
        String variety
    ) {

        WeeklySummaryResponse response = new WeeklySummaryResponse();
        String farm = resolveFarm(selectedFarm);
        Boolean isGroup = selectedFarm == 'Group';
        String varietyLike = String.isNotBlank(variety)
            ? '%' + String.escapeSingleQuotes(variety) + '%'
            : null;

        Date weekStartDate = getStartDateFromWeek(
            year,
            deliveryWeek
        );
        Date weekEndDate = weekStartDate.addDays(6);

        response.week = deliveryWeek;
        response.weekStartDate = weekStartDate;
        response.weekEndDate = weekEndDate;

        /*
        * ROW MAP
        * KEY = classification|flower|farm
        */
        Map<String, WeeklyForecastRow> rowMap =
            new Map<String, WeeklyForecastRow>();

        /*
        * FORECAST
        */
        String queryStock = 'SELECT '+
                            'Product__r.Classification__c Classification, '+
                            'Product__r.Color__c Color, '+
                            'Flower_Name__c ProductName, '+
                            'Farm__c Farm, '+
                            'SUM(Quantity__c) Quantity '+
                            'FROM stock_In__c '+
                            'WHERE Inventory__r.Type__c = \'Forecasting\' '+
                            'AND Forecast_Volume__r.Week__c = :deliveryWeek '+
                            'AND Current_Year__c = :year ';
        if (!isGroup) {
            queryStock += 'AND Farm__c = :farm ';
        }
        if (varietyLike != null) {
            queryStock += 'AND Flower_Name__c LIKE :varietyLike ';
        }
        queryStock += 'GROUP BY '+
                      'Product__r.Classification__c, '+
                      'Product__r.Color__c, '+
                      'Flower_Name__c, '+
                      'Farm__c ';

        for (AggregateResult stock : Database.query(queryStock)) {

            String classification = (String)stock.get('Classification');
            String flowerName = (String)stock.get('ProductName');
            String color = (String)stock.get('Color');
            String farmValue = (String)stock.get('Farm');
            Decimal qty = (Decimal)stock.get('Quantity') != null
                ? (Decimal)stock.get('Quantity')
                : 0;

            WeeklyForecastRow row = getOrCreateRow(
                rowMap,
                buildRowKey(classification, flowerName, farmValue),
                classification,
                flowerName,
                color,
                farmValue,
                weekStartDate
            );
            row.totalForecast += qty;
        }

        /*
        * HARVEST
        * NON-AGGREGATE QUERY - Variety_Name__c / Farm_Name__c are formula fields
        */
        String harvestSoql =
            'SELECT ' +
            'Id, ' +
            'Variety__r.Product__r.Classification__c, ' +
            'Variety__r.Product__r.Color__c, ' +
            'Variety_Name__c, ' +
            'Farm_Name__c, ' +
            'Quantity__c ' +
            'FROM Harvest__c ' +
            'WHERE Quantity__c > 0 ' +
            'AND Date_Created__c >= :weekStartDate ' +
            'AND Date_Created__c <= :weekEndDate ';
        if (!isGroup) {
            harvestSoql += 'AND Farm_Name__c = :farm ';
        }
        if (varietyLike != null) {
            harvestSoql += 'AND Variety_Name__c LIKE :varietyLike ';
        }

        for (Harvest__c harvest : Database.query(harvestSoql)) {

            Product2 product =
                harvest.Variety__r != null
                ? harvest.Variety__r.Product__r
                : null;
            String classification = product != null ? product.Classification__c : null;
            String color = product != null ? product.Color__c : null;

            WeeklyForecastRow row = getOrCreateRow(
                rowMap,
                buildRowKey(classification, harvest.Variety_Name__c, harvest.Farm_Name__c),
                classification,
                harvest.Variety_Name__c,
                color,
                harvest.Farm_Name__c,
                weekStartDate
            );
            row.harvestTotal += harvest.Quantity__c;
        }

        /*
        * CONFIRMED ORDERS
        */
        String orderSoql =
            'SELECT ' +
            'Id, ' +
            'Product__r.Classification__c, ' +
            'Product__r.Color__c, ' +
            'Variety_Name__c, ' +
            'Farm__c, ' +
            'Farm_Quantity__c ' +
            'FROM Order_Product__c ' +
            'WHERE Quantity__c > 0 ' +
            'AND Opportunity__r.StageName != \'Cancelled\' ' +
            'AND (Status__c = \'Confirmed\' OR Status__c = \'Partial\') ' +
            'AND Forecast_Delivery_Week__c = :deliveryWeek ' +
            'AND Forecast_Delivery_Date__c != null ' +
            'AND Current_Year__c = :year ';
        if (!isGroup) {
            orderSoql += 'AND Farm__c = :farm ';
        }
        if (varietyLike != null) {
            orderSoql += 'AND Variety_Name__c LIKE :varietyLike ';
        }

        for (Order_Product__c orderProd : Database.query(orderSoql)) {

            String classification = orderProd.Product__r != null ? orderProd.Product__r.Classification__c : null;
            String color = orderProd.Product__r != null ? orderProd.Product__r.Color__c : null;

            WeeklyForecastRow row = getOrCreateRow(
                rowMap,
                buildRowKey(classification, orderProd.Variety_Name__c, orderProd.Farm__c),
                classification,
                orderProd.Variety_Name__c,
                color,
                orderProd.Farm__c,
                weekStartDate
            );
            row.totalOrders += orderProd.Farm_Quantity__c != null
                ? orderProd.Farm_Quantity__c
                : 0;
        }

        /*
        * DERIVED COLUMNS + SORT BY FARM, CLASSIFICATION, VARIETY
        */
        Map<String, WeeklyForecastRow> sortedRows =
            new Map<String, WeeklyForecastRow>();

        for (String rowKey : rowMap.keySet()) {

            WeeklyForecastRow row = rowMap.get(rowKey);

            row.forecastLessHarvest = row.totalForecast - row.harvestTotal;
            row.harvestLessOrders = row.harvestTotal - row.totalOrders;
            row.forecastAccuracy =
                row.totalForecast > 0
                ? (row.harvestTotal * 100 / row.totalForecast).setScale(0, RoundingMode.HALF_UP)
                : 0;
            // Share of the harvest sold
            row.salesPercent =
                row.harvestTotal > 0
                ? (row.totalOrders * 100 / row.harvestTotal).setScale(0, RoundingMode.HALF_UP)
                : 0;
            // Share of the harvest not yet sold (labelled "Sales %" on the Weekly Summary spec sheet)
            row.unsoldPercent =
                row.harvestTotal > 0
                ? (row.harvestLessOrders * 100 / row.harvestTotal).setScale(0, RoundingMode.HALF_UP)
                : 0;

            sortedRows.put(
                row.farm + '|' + row.classification + '|' + row.flowerName + '|' + rowKey,
                row
            );
        }

        List<String> sortKeys = new List<String>(sortedRows.keySet());
        sortKeys.sort();
        for (String sortKey : sortKeys) {
            response.rows.add(sortedRows.get(sortKey));
        }

        return response;
    }

    private static String buildOrderKey(
        String classification,
        String productKey,
        String farm,
        Date forecastDate
    ){
        return classification + '|' +
            productKey + '|' +
            farm + '|' +
            String.valueOf(forecastDate);
    }

    private static Map<String, Decimal> loadConfirmedOrders(
        Integer deliveryWeek,
        Integer year,
        String farm,
        String variety,
        Boolean isGroupByFarm,
        Boolean useProductId
    ){

        /*
        * START + END OF DELIVERY WEEK
        */
        Date weekStartDate = getStartDateFromWeek(
            year,
            deliveryWeek
        );

        Date weekEndDate = weekStartDate.addDays(8);
        Map<String, Decimal> orderQtyMap =
            new Map<String, Decimal>();

        String varietyLike;

        String soql =
            'SELECT ' +
            'Product__c,' +
            'Product__r.Name,' +
            'Product__r.Classification__c,' +
            'Variety_Name__c,' +
            'Farm__c,' +
            'Forecast_Delivery_Date__c,' +
            'Farm_Quantity__c, ' +
            'Delivery_Date__c ' +
            'FROM Order_Product__c ' +
            'WHERE Quantity__c > 0 ' +
            'AND Opportunity__r.StageName != \'Cancelled\' ' +
            'AND (Status__c = \'Confirmed\' OR Status__c = \'Partial\') ' +
            'AND Forecast_Delivery_Week__c = :deliveryWeek ' +
            'AND Current_Year__c = :year ';
            
            //'AND Delivery_Date__c >= :weekStartDate ' +
            //'AND Delivery_Date__c <= :weekEndDate ' +

        if (!isGroupByFarm){
            soql += 'AND Farm__c = :farm ';
        }

        if (String.isNotBlank(variety)){
            varietyLike =
                '%' + String.escapeSingleQuotes(variety) + '%';
            if(useProductId){
                soql +=
                'AND Product__r.Name LIKE :varietyLike ';
            } else {
                soql +=
                    'AND Variety_Name__c LIKE :varietyLike ';
            }
        }
        soql += 'ORDER BY Delivery_Date__c ';

        for (Order_Product__c orderProd : Database.query(soql)){

            if(orderProd.Forecast_Delivery_Date__c == null){
                continue;
            }

            String productKey =
                useProductId
                ? String.valueOf(orderProd.Product__r.Name)
                : orderProd.Variety_Name__c;

            Date forecastDate = orderProd.Forecast_Delivery_Date__c;
            if (forecastDate == null) {
                continue;
            }

            String key =
                buildOrderKey(
                    orderProd.Product__r.Classification__c,
                    productKey,
                    orderProd.Farm__c,
                    forecastDate
                );

            Decimal qty =
                orderProd.Farm_Quantity__c == null
                ? 0
                : orderProd.Farm_Quantity__c;

            orderQtyMap.put(
                key,
                (orderQtyMap.containsKey(key)
                    ? orderQtyMap.get(key)
                    : 0) + qty
            );
        }

        return orderQtyMap;
    }

    private static WeeklyForecastRow getOrCreateRow(
        Map<String, WeeklyForecastRow> rowMap,
        String rowKey,
        String classification,
        String flowerName,
        String color,
        String farm,
        Date weekStartDate
    ){

        if(!rowMap.containsKey(rowKey)){

            rowMap.put(
                rowKey,
                createWeeklyForecastRow(
                    classification,
                    flowerName,
                    color,
                    farm,
                    weekStartDate
                )
            );
        }

        return rowMap.get(rowKey);
    }

    private static void addDateQuantity(
        WeeklyForecastRow row,
        Date forecastDate,
        Decimal qty
    ){

        if(row.dateQty == null){
            row.dateQty =
                new Map<String, Decimal>();
        }

        String key =
            String.valueOf(forecastDate);

        row.dateQty.put(
            key,
            (row.dateQty.containsKey(key)
                ? row.dateQty.get(key)
                : 0) + qty
        );
    }

    private static void addDailyQuantity(
        WeeklyForecastRow row,
        Integer dayIndex,
        Decimal qty
    ){

        switch on dayIndex{

            when 0{
                row.mondayQty+=qty;
            }

            when 1{
                row.tuesdayQty+=qty;
            }

            when 2{
                row.wednesdayQty+=qty;
            }

            when 3{
                row.thursdayQty+=qty;
            }

            when 4{
                row.fridayQty+=qty;
            }

            when 5{
                row.saturdayQty+=qty;
            }

            when 6{
                row.sundayQty+=qty;
            }

            when else{
            }
        }
    }
    
    /*
    * WEEK START DATE
    */
    private static Date getStartDateFromWeek(
        Integer year,
        Integer weekNumber
    ) {

        /*
        * ISO WEEK:
        * Week 1 = week containing Jan 4
        */

        Date jan4 =
            Date.newInstance(year, 1, 4);

        Integer dayOfWeek =
            Integer.valueOf(
                DateTime.newInstance(
                    jan4,
                    Time.newInstance(0,0,0,0)
                ).format('u')
            );

        /*
        * MOVE TO MONDAY
        */
        Date firstMonday =
            jan4.addDays(1 - dayOfWeek);

        return firstMonday.addDays(
            (weekNumber - 1) * 7
        );
    }


    private static WeeklyForecastRow createWeeklyForecastRow(
        String classification,
        String flowerName,
        String color,
        String farm,
        Date weekStartDate
    ) {
        WeeklyForecastRow row = new WeeklyForecastRow();

        row.classification = classification != null ? classification : '';
        row.flowerName = flowerName != null ? flowerName : '';
        row.color = color != null ? color : '';
        row.farm = farm != null ? farm : '';

        row.mondayDate = weekStartDate;
        row.tuesdayDate = weekStartDate.addDays(1);
        row.wednesdayDate = weekStartDate.addDays(2);
        row.thursdayDate = weekStartDate.addDays(3);
        row.fridayDate = weekStartDate.addDays(4);
        row.saturdayDate = weekStartDate.addDays(5);
        row.sundayDate = weekStartDate.addDays(6);

        row.dateQty = new Map<String, Decimal>();

        row.totalForecast = 0;
        row.harvestTotal = 0;
        row.harvestDailyAverage = 0;

        return row;
    }

    private static String buildRowKey(
        String classification,
        String flowerName,
        String farm
    ) {
        return String.join(
            new List<String>{
                classification != null ? classification : '',
                flowerName != null ? flowerName : '',
                farm != null ? farm : ''
            },
            '|'
        );
    }


    public class WrapForecastData{
        @AuraEnabled public Id productId{get;set;}
        @AuraEnabled public String classification{get;set;}
        @AuraEnabled public String productName{get;set;}
        @AuraEnabled public String farm{get;set;}
        @AuraEnabled public String color{get;set;}
        @AuraEnabled public Decimal forecastAvails{get;set;}
        @AuraEnabled public Decimal farmQuantity{get;set;}
        @AuraEnabled public Date forecastDate{get;set;}
        public WrapForecastData(Id prodId, String classific, String prodName, String frm, String clr, Decimal avails, Decimal frmQty, Date forecstDate){
            this.productId = prodId;
            this.classification = classific;
            this.productName = prodName;
            this.farm = frm;
            this.color = clr;
            this.forecastAvails = avails;
            this.farmQuantity = frmQty;
            this.forecastDate = forecstDate;
        }
    }
    public class WrapForecastSummary
    {
        @AuraEnabled public string FlowerName{get;set;}
        @AuraEnabled public Decimal confirmedQuantity{get;set;}
        @AuraEnabled public Decimal ForecastedQuantity{get;set;}
        @AuraEnabled public Decimal remainingForecast{get;set;}
        
        public WrapForecastSummary(string FName,Decimal conQty,Decimal fQty)
        {
            this.FlowerName = FName;
            this.confirmedQuantity = conQty;
            this.ForecastedQuantity = fQty;
            this.remainingForecast = (fQty - conQty) > 0 ? fQty - conQty : 0;
            
        }
    }
    public class WrapForecastDetails
    {
        @AuraEnabled public list<WrapForecastSummaryDetails> forecastSummary{get;set;}
        @AuraEnabled public list<WrapForecatClassification> forecastSummrybyLength{get;set;}
        @AuraEnabled public WrapWeekDates  weekDates{get;set;}
        @AuraEnabled public map<String, list<WrapForecastSummaryDetails>> mapForecastClass{get;set;}
        @AuraEnabled public list<String> classifications{get;set;}
        @AuraEnabled public map<String, WrapForecastTotal> forecastTotals{get;set;}
        @AuraEnabled public WrapForecastGrandTotal forecastGrandTotals{get;set;}
        @AuraEnabled public Integer week{get;set;}
        
    }

    public class ForecastResponse {

        @AuraEnabled
        public List<String> weekDates {get;set;}

        @AuraEnabled
        public List<ForecastClassificationGroup> classifications {get;set;}

        public ForecastResponse() {

            weekDates =
                new List<String>();

            classifications =
                new List<ForecastClassificationGroup>();
        }
    }

    public class WeeklyForecastRow {

        @AuraEnabled public String farm {get;set;}
        @AuraEnabled public String flowerName {get;set;}
        @AuraEnabled public String color {get;set;}
        @AuraEnabled public String classification {get;set;}

        /*
        * WEEK DATES
        */
        @AuraEnabled public Date mondayDate {get;set;}
        @AuraEnabled public Date tuesdayDate {get;set;}
        @AuraEnabled public Date wednesdayDate {get;set;}
        @AuraEnabled public Date thursdayDate {get;set;}
        @AuraEnabled public Date fridayDate {get;set;}
        @AuraEnabled public Date saturdayDate {get;set;}
        @AuraEnabled public Date sundayDate {get;set;}

        /*
        * DAILY QTY
        */
        @AuraEnabled public Decimal mondayQty {get;set;}
        @AuraEnabled public Decimal tuesdayQty {get;set;}
        @AuraEnabled public Decimal wednesdayQty {get;set;}
        @AuraEnabled public Decimal thursdayQty {get;set;}
        @AuraEnabled public Decimal fridayQty {get;set;}
        @AuraEnabled public Decimal saturdayQty {get;set;}
        @AuraEnabled public Decimal sundayQty {get;set;}

        /*
        * DATE => QTY
        * 2026-05-25 => 35
        */
        @AuraEnabled
        public Map<String, Decimal> dateQty {get;set;}

        @AuraEnabled public Decimal totalForecast {get;set;}
         // NEW
        @AuraEnabled public Decimal harvestTotal {get;set;}
        @AuraEnabled public Decimal harvestDailyAverage {get;set;}
        @AuraEnabled public Decimal totalOrders {get;set;}
        @AuraEnabled public Decimal totalAvailable{get; set;}

        /*
        * WEEKLY SUMMARY
        */
        @AuraEnabled public Decimal forecastLessHarvest {get;set;}
        @AuraEnabled public Decimal harvestLessOrders {get;set;}
        @AuraEnabled public Decimal forecastAccuracy {get;set;}
        @AuraEnabled public Decimal salesPercent {get;set;}
        @AuraEnabled public Decimal unsoldPercent {get;set;}

        public WeeklyForecastRow() {

            mondayQty = 0;
            tuesdayQty = 0;
            wednesdayQty = 0;
            thursdayQty = 0;
            fridayQty = 0;
            saturdayQty = 0;
            sundayQty = 0;

            totalForecast = 0;

             // NEW
            harvestTotal = 0;
            harvestDailyAverage = 0;
            totalOrders = 0;
            totalAvailable = 0;
            forecastLessHarvest = 0;
            harvestLessOrders = 0;
            forecastAccuracy = 0;
            salesPercent = 0;
            unsoldPercent = 0;
            dateQty =
                new Map<String, Decimal>();
        }
    }

    public class WeeklySummaryResponse {

        @AuraEnabled public Integer week {get;set;}
        @AuraEnabled public Date weekStartDate {get;set;}
        @AuraEnabled public Date weekEndDate {get;set;}
        @AuraEnabled public List<WeeklyForecastRow> rows {get;set;}

        public WeeklySummaryResponse() {
            rows = new List<WeeklyForecastRow>();
        }
    }

    public class ForecastClassificationGroup {

        @AuraEnabled
        public String classification {get;set;}

        @AuraEnabled
        public List<WeeklyForecastRow> forecastDetails {get;set;}

        public ForecastClassificationGroup() {

            forecastDetails =
                new List<WeeklyForecastRow>();
        }
    }


    public class WrapForecastSummaryDetails
    {
        @AuraEnabled public String Farm{get;set;}
        @AuraEnabled public string FlowerName{get;set;}
        @AuraEnabled public string Color{get;set;}
        @AuraEnabled public Decimal FlowerLength{get;set;}
        @AuraEnabled public string classification{get;set;}
        @AuraEnabled public Decimal confirmedQuantity{get;set;}
        @AuraEnabled public Decimal ForecastedQuantity{get;set;}
        @AuraEnabled public Decimal remainingForecast{get;set;}
        @AuraEnabled public Decimal mondayQty{get;set;}
        @AuraEnabled public Decimal tuesdayQty{get;set;}
        @AuraEnabled public Decimal wednesdayQty{get;set;}
        @AuraEnabled public Decimal thursdayQty{get;set;}
        @AuraEnabled public Decimal fridayQty{get;set;}
        @AuraEnabled public Decimal saturdayQty{get;set;}
        @AuraEnabled public Decimal sundayQty{get;set;}
        @AuraEnabled public map<String,Decimal> dateQty{get;set;}
        @AuraEnabled public Decimal TotalForecast{get;set;}
        @AuraEnabled public Decimal TotalOrders{get;set;}
        public WrapForecastSummaryDetails(String frm, string FName,String clr, String classfic,Decimal conQty,Decimal fQty,Decimal monQty,Decimal tueQty,Decimal wednQty,Decimal thurQty, Decimal frdQty, Decimal satQty,Decimal sunQty)
        {
            Decimal mond = monQty!=null ? monQty:0;
            Decimal tue = tueQty!=null ? tueQty:0;
            Decimal wed = wednQty!=null ? wednQty:0;
            Decimal thur = thurQty!=null ? thurQty:0;
            Decimal frid = frdQty!=null ? frdQty:0;
            Decimal sat = satQty!=null ? satQty:0;
            Decimal sun = sunQty!=null ? sunQty:0;
            this.Farm = frm;
            this.FlowerName = FName;
            this.Color = clr;
            this.classification = classfic;
            this.confirmedQuantity = conQty;
            this.ForecastedQuantity = fQty;
            this.remainingForecast = (fQty - conQty) > 0 ? fQty - conQty : 0;
            this.mondayQty = monQty;
            this.tuesdayQty = tueQty;
            this.wednesdayQty = wednQty;
            this.thursdayQty = thurQty;
            this.fridayQty = frdQty;
            this.saturdayQty = satQty;
            this.sundayQty = sunQty;
            this.TotalForecast = mond + tue + wed + thur + frid + sat + sun;
        }
    }
    public class WrapForecastTotal
    {
        @AuraEnabled public Decimal mondayTotal{get;set;}
        @AuraEnabled public Decimal tuesdayTotal{get;set;}
        @AuraEnabled public Decimal wednesdayTotal{get;set;}
        @AuraEnabled public Decimal thurdayTotal{get;set;}
        @AuraEnabled public Decimal fridayTotal{get;set;}
        @AuraEnabled public Decimal saturdayTotal{get;set;}
        @AuraEnabled public Decimal sundayTotal{get;set;}
    }
     public class WrapForecastGrandTotal
    {
        @AuraEnabled public Decimal grandMondayTotal{get;set;}
        @AuraEnabled public Decimal tuesdayGramdTotal{get;set;}
        @AuraEnabled public Decimal wednesdayGrandTotal{get;set;}
        @AuraEnabled public Decimal thurdayGrandTotal{get;set;}
        @AuraEnabled public Decimal fridayGrandTotal{get;set;}
        @AuraEnabled public Decimal saturdayGrandTotal{get;set;}
        @AuraEnabled public Decimal sundayGrandTotal{get;set;}
    }
    public class WrapWeekDates
    {
        @AuraEnabled public Date mondayDate{get;set;}
        @AuraEnabled public Date tuesdayDate{get;set;}
        @AuraEnabled public Date wednesdayDate{get;set;}
        @AuraEnabled public Date thursdayDate{get;set;}
        @AuraEnabled public Date fridayDate{get;set;}
        @AuraEnabled public Date saturdayDate{get;set;}
        @AuraEnabled public Date sundayDate{get;set;}
    }
    public class WrapRemainingStocks
    {
        @AuraEnabled public String flowerName{get;set;}
        @AuraEnabled public String flowerLength{get;set;}
        @AuraEnabled public String flowerColor{get;set;}
        @AuraEnabled public String farm{get;set;}
        @AuraEnabled public String classification{get;set;}
        @AuraEnabled public Decimal stock{get;set;}
        
    }
    public class WrapDisplayDetails
    {
        @AuraEnabled public String flowerName{get;set;}
        @AuraEnabled public String classfication{get;set;}
        @AuraEnabled public String farm{get;set;}
        @AuraEnabled public String flowerColor{get;set;}
        @AuraEnabled public Decimal length35{get;set;}
        @AuraEnabled public Decimal length40{get;set;}
        @AuraEnabled public Decimal length50{get;set;}
        @AuraEnabled public Decimal length60{get;set;}
        @AuraEnabled public Decimal length70{get;set;}
        @AuraEnabled public Decimal length80{get;set;}
        @AuraEnabled public Decimal length90{get;set;}
        @AuraEnabled public Decimal length100{get;set;}
        @AuraEnabled public Decimal Total{get;set;}
    }
    public class WrapForecatClassification
    {
        @AuraEnabled public String classification{get;set;}
        @AuraEnabled public list<WrapDisplayDetails> forecstDetails{get;set;}
    }
}