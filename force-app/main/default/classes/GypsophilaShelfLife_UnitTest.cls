/*
* Gypsophila stays sellable for 10 days (other varieties: 72-hour ageing, 7-day allocation window).
* Covers the Stock In shelf-life formulas and AllocationController.getUnallocatedOrders.
*/
@isTest
public class GypsophilaShelfLife_UnitTest {

    private static final String FARM = 'Maasai';

    private static Id variety(String name)
    {
        Id varietyRtId = Schema.SObjectType.Product2.getRecordTypeInfosByDeveloperName().get('Variety').getRecordTypeId();
        Product2 product = new Product2(Name = name, ProductCode = name.left(3).toUpperCase() + '001', IsActive = true, RecordTypeId = varietyRtId);
        insert product;
        Flower_Variety__c fv = new Flower_Variety__c(Name = name, Product__c = product.Id);
        insert fv;
        return fv.Id;
    }

    // Cold store stock of 100 stems created daysAgo days ago
    private static Stock_In__c stock(Id flowerVarietyId, Id inventoryId, Integer daysAgo)
    {
        Flower_Variety__c fv = [SELECT Product__c FROM Flower_Variety__c WHERE Id = :flowerVarietyId];
        Stock_In__c si = new Stock_In__c(
            Inventory__c = inventoryId, Farm__c = FARM, Flower_Variety__c = flowerVarietyId,
            Product__c = fv.Product__c, Quantity__c = 100
        );
        insert si;
        Test.setCreatedDate(si.Id, System.now().addDays(-daysAgo).addHours(-1));
        return si;
    }

    private static Id coldStore(Id flowerVarietyId)
    {
        Flower_Variety__c fv = [SELECT Product__c FROM Flower_Variety__c WHERE Id = :flowerVarietyId];
        Inventory__c inv = new Inventory__c(Type__c = 'Cold Store', Farm__c = FARM, Flower_Variety__c = flowerVarietyId, Product__c = fv.Product__c);
        insert inv;
        return inv.Id;
    }

    @IsTest
    static void testShelfLifeFormulas()
    {
        Id gyps = variety('Gypsophila Xlence 60');
        Id rose = variety('Athena 60');
        Id gypsInv = coldStore(gyps);
        Id roseInv = coldStore(rose);

        Stock_In__c gyps9 = stock(gyps, gypsInv, 8);     // day 9
        Stock_In__c gyps11 = stock(gyps, gypsInv, 10);   // day 11
        Stock_In__c rose9 = stock(rose, roseInv, 8);     // day 9
        Stock_In__c rose1 = stock(rose, roseInv, 0);     // day 1

        Map<Id, Stock_In__c> rows = new Map<Id, Stock_In__c>([
            SELECT Id, Shelf_Life_Days__c, Age_Days__c, Ageing_Band__c, Extended_Shelf_Life__c FROM Stock_In__c
        ]);

        System.assertEquals(10, rows.get(gyps9.Id).Shelf_Life_Days__c);
        System.assertEquals(9, rows.get(gyps9.Id).Age_Days__c);
        System.assertEquals('Day 09', rows.get(gyps9.Id).Ageing_Band__c);
        System.assertEquals(true, rows.get(gyps9.Id).Extended_Shelf_Life__c);

        System.assertEquals('Above 10 Days', rows.get(gyps11.Id).Ageing_Band__c);
        System.assertEquals(false, rows.get(gyps11.Id).Extended_Shelf_Life__c);

        System.assertEquals(3, rows.get(rose9.Id).Shelf_Life_Days__c);
        System.assertEquals('Above 3 Days', rows.get(rose9.Id).Ageing_Band__c);
        System.assertEquals(false, rows.get(rose9.Id).Extended_Shelf_Life__c, 'Roses keep the standard window');
        System.assertEquals('Day 01', rows.get(rose1.Id).Ageing_Band__c);
    }

    @IsTest
    static void testVarietyOverride()
    {
        Id rose = variety('Athena 60');
        update new Flower_Variety__c(Id = rose, Shelf_Life_Days__c = 12);
        Stock_In__c rose9 = stock(rose, coldStore(rose), 8);

        Stock_In__c row = [SELECT Shelf_Life_Days__c, Extended_Shelf_Life__c FROM Stock_In__c WHERE Id = :rose9.Id];
        System.assertEquals(12, row.Shelf_Life_Days__c);
        System.assertEquals(true, row.Extended_Shelf_Life__c);
    }

    @IsTest
    static void testAllocationCountsGypsophilaUpTo10Days()
    {
        Id gyps = variety('Gypsophila Xlence 60');
        Id rose = variety('Athena 60');
        stock(gyps, coldStore(gyps), 8);   // day 9: outside 7 days, inside Gypsophila's 10
        stock(rose, coldStore(rose), 8);   // day 9: outside 7 days, rose not extended

        Account acc = new Account(Name = 'Test Account', Active__c = true);
        insert acc;
        Opportunity opp = new Opportunity(Name = 'Test Opp', AccountId = acc.Id, StageName = 'Closed Won', CloseDate = System.today());
        insert opp;
        Order__c ord = new Order__c(Opportunity__c = opp.Id, Delivery_Date__c = System.today());
        insert ord;

        List<Order_Product__c> orderProducts = new List<Order_Product__c>();
        for (Flower_Variety__c fv : [SELECT Id, Name, Product__c FROM Flower_Variety__c])
        {
            orderProducts.add(new Order_Product__c(
                Opportunity__c = opp.Id, Order__c = ord.Id, Product__c = fv.Product__c, Productid__c = fv.Product__c,
                Flower_Variety__c = fv.Id, Farm__c = FARM, Status__c = 'Confirmed',
                Quantity__c = 50, Farm_Quantity__c = 50, Name = fv.Name
            ));
        }
        insert orderProducts;

        Test.startTest();
        Map<String, List<AllocationController.wrapOrderProducts>> result =
            AllocationController.getUnallocatedOrders(String.valueOf(System.today()), FARM, null);
        Test.stopTest();

        Map<Id, Decimal> stockByVariety = new Map<Id, Decimal>();
        for (List<AllocationController.wrapOrderProducts> rows : result.values())
        {
            for (AllocationController.wrapOrderProducts row : rows)
            {
                stockByVariety.put(row.orderproducts.Flower_Variety__c, row.availableStock);
            }
        }
        System.assertEquals(100, stockByVariety.get(gyps), 'Day-9 Gypsophila stock must be available');
        System.assertEquals(0, stockByVariety.get(rose), 'Day-9 rose stock stays outside the 7-day window');
    }
}
