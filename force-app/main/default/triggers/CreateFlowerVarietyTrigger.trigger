trigger CreateFlowerVarietyTrigger on Product2 (before update,after insert, after update) {
    
    list<Product2> updateProducts = new list<Product2>();
    set<String> flowerCode = new set<String>();
    list<Product2> products = new list<Product2>();
    if(Trigger.isUpdate && Trigger.isBefore)
    {
        for(Product2 product: Trigger.New)
        {
            if(product.IsActive)
            {
                flowerCode.add(product.ProductCode);
                updateProducts.add(product);
            }
        }
    }
 	if(Trigger.isAfter)
    {
        for(Product2 prod:Trigger.New)
        {
            if(prod.IsActive)
            {
                products.add(prod);
            }
        }
    }
    
    if(flowerCode.size()>0)
    {
        createFlowerVarietyController.getProductUpdate(flowerCode,updateProducts); 
    }
    if(products.size()>0)
    {
        createFlowerVarietyController.createFlowerVarietyFromSAP(products);
    }
}