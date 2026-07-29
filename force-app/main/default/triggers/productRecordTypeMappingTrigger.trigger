trigger productRecordTypeMappingTrigger on Product2 (before insert,before update) {
    
    list<Product2> products = new list<Product2>();
    
    for(Product2 prods:Trigger.New)
    {
        products.add(prods);
    }
    if(!products.isEmpty())
    {
        productRecordTypeMappingController.getProductRecords(products);
    }

}