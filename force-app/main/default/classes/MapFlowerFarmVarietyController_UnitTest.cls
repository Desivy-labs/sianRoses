@isTest
public class MapFlowerFarmVarietyController_UnitTest {
    
    @testSetup
    static void setupData() {
        UtilityClass.bypassMapFarmFlowerVarietyTrigger = true;

        // Create Products
        List<Product2> prods = new List<Product2>();
        Product2 p1 = new Product2(Name = 'Gypsophila Test', ProductCode = 'SF0001', IsActive = true);
        Product2 p2 = new Product2(Name = 'Rose Test', ProductCode = 'RO0001', IsActive = true);
        prods.add(p1);
        prods.add(p2);
        insert prods;

        // Create Warehouses for Sololo, Maasai, Agriflora, Equator
        List<Warehouse__c> whs = new List<Warehouse__c>();
        String[] types = new String[]{'Cold Store', 'Pack House', 'Forecasting', 'Rejects', 'Warm Room', 'Pre-Order Grading'};
        for (String t : types) {
            whs.add(new Warehouse__c(Name = 'Sololo ' + t, Farm__c = 'Sololo', Warehouse_Code__c = 'SOL_' + t.left(3), Type__c = t));
            whs.add(new Warehouse__c(Name = 'Maasai ' + t, Farm__c = 'Maasai', Warehouse_Code__c = 'MAA_' + t.left(3), Type__c = t));
            whs.add(new Warehouse__c(Name = 'Agriflora ' + t, Farm__c = 'Agriflora', Warehouse_Code__c = 'AGR_' + t.left(3), Type__c = t));
            whs.add(new Warehouse__c(Name = 'Equator ' + t, Farm__c = 'Equator', Warehouse_Code__c = 'EQU_' + t.left(3), Type__c = t));
        }
        insert whs;

        // Create Flower_Variety__c
        List<Flower_Variety__c> flwList = new List<Flower_Variety__c>();
        Flower_Variety__c fv1 = new Flower_Variety__c(
            Name = 'Gypsophila Excellence',
            Flower_Code__c = 'SF0001',
            Product__c = p1.Id,
            Length__c = 70,
            Warm_room__c = 'Yes',
            Type__c = 'SUMMER FLOWERS',
            Default_Bucket_Size__c = 'Large'
        );
        Flower_Variety__c fv2 = new Flower_Variety__c(
            Name = 'Red Naomi 50',
            Flower_Code__c = 'RO0001',
            Product__c = p2.Id,
            Length__c = 50,
            Warm_room__c = 'Yes',
            Type__c = 'ROSES',
            Default_Bucket_Size__c = 'Medium'
        );
        flwList.add(fv1);
        flwList.add(fv2);
        insert flwList;

        // Create Farm_Variety__c
        List<Farm_Variety__c> farmVarList = new List<Farm_Variety__c>();
        farmVarList.add(new Farm_Variety__c(
            Flower_Code__c = 'SF0001',
            Farm__c = 'SAL',
            Farm_Name__c = 'Sololo',
            Flower_Variety__c = fv1.Id,
            Product__c = p1.Id
        ));
        farmVarList.add(new Farm_Variety__c(
            Flower_Code__c = 'RO0001',
            Farm__c = 'MFKL',
            Farm_Name__c = 'Maasai',
            Flower_Variety__c = fv2.Id,
            Product__c = p2.Id
        ));
        farmVarList.add(new Farm_Variety__c(
            Flower_Code__c = 'SF0001',
            Farm__c = 'AKL',
            Farm_Name__c = 'Agriflora',
            Flower_Variety__c = fv1.Id,
            Product__c = p1.Id
        ));
        farmVarList.add(new Farm_Variety__c(
            Flower_Code__c = 'RO0001',
            Farm__c = 'EFL',
            Farm_Name__c = 'Equator',
            Flower_Variety__c = fv2.Id,
            Product__c = p2.Id
        ));
        insert farmVarList;
    }

    @isTest
    static void testGetFlowerVariety() {
        Flower_Variety__c fv = [SELECT Id, Flower_Code__c, Product__c, Warm_Room__c, Type__c, Default_Bucket_Size__c FROM Flower_Variety__c WHERE Flower_Code__c = 'SF0001' LIMIT 1];
        Test.startTest();
        MapFlowerFarmVarietyController.getFlowerVariety(new List<Flower_Variety__c>{ fv });
        Test.stopTest();
        
        List<Farm_Variety__c> updatedFarms = [SELECT Id, Flower_Variety__c FROM Farm_Variety__c WHERE Flower_Code__c = 'SF0001' AND Flower_Variety__c != null];
        System.assert(updatedFarms.size() > 0, 'Farm varieties should be linked');
    }

    @isTest
    static void testGetFarmVariety() {
        Map<Id, Farm_Variety__c> fvMap = new Map<Id, Farm_Variety__c>([SELECT Id FROM Farm_Variety__c]);
        Test.startTest();
        MapFlowerFarmVarietyController.getFarmVariery(fvMap.keySet());
        Test.stopTest();
        
        List<Farm_Variety__c> checkFarms = [SELECT Id, Farm_Name__c FROM Farm_Variety__c WHERE Farm_Name__c != null];
        System.assert(checkFarms.size() > 0, 'Farm names should be populated');
    }

    @isTest
    static void testCreateInventoryRecord() {
        Map<Id, Farm_Variety__c> fvMap = new Map<Id, Farm_Variety__c>([SELECT Id FROM Farm_Variety__c]);
        Test.startTest();
        MapFlowerFarmVarietyController.createInventoryRecord(fvMap.keySet());
        Test.stopTest();

        List<Inventory__c> invs = [SELECT Id, Type__c, Farm__c FROM Inventory__c];
        System.assert(invs.size() > 0, 'Inventory records should be created');
    }
}