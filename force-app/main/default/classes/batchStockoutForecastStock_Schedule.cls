global class batchStockoutForecastStock_Schedule implements Schedulable {
    
    global void execute(SchedulableContext sc)
    {
        BatchStockOutForecastStockIn b = new BatchStockOutForecastStockIn();
        database.executebatch(b);
    }
}