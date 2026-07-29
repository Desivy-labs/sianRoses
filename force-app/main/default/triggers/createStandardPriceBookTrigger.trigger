trigger createStandardPriceBookTrigger on Product2 (after insert) {
    
    list<Product2> products = new list<Product2>();
    if(Trigger.isAfter)
    {
        for(Product2 prod:Trigger.New)
        {
            products.add(prod);
        }
    }
    if(products.size()>0)
    {
        MapSAPPricelistWithPricebookController.getProductRecords(products);
    }

}