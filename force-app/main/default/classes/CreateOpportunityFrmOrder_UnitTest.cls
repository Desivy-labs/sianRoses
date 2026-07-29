@isTest
public class CreateOpportunityFrmOrder_UnitTest {
    

    static testmethod void createOrder()
    {
        Test.startTest();
        Id pricebookIds = Test.getStandardPricebookId();
        Id RecordTypeIdProd = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Variety').getRecordTypeId();
        list<Order__c> ordersRecord = new list<Order__c>();
        Account newAccount =  new Account();
        newAccount.Name = 'Maasai Account';
        newAccount.Active__c= true;
        newAccount.ERP_ID__c = 'C10009';
        newAccount.Type = 'Auction';
        newAccount.A_R_Account__c = 'C10009';
        newAccount.CurrencyIsoCode = 'EUR';
        
        insert newAccount;
        
        Pricebook2 pb2= new Pricebook2();
        pb2.CurrencyIsoCode = 'EUR';
        pb2.IsActive =  true;
        pb2.Name = 'C10009';
        
        insert pb2;
            
            

        Product2 Prod = new Product2();
        Prod.Name = 'Babe';
        Prod.ProductCode = 'RO00154';
        Prod.Family = 'ROSE';
        Prod.RecordTypeId = RecordTypeIdProd;
        Prod.IsActive = true;
        Prod.CurrencyIsoCode = 'EUR';
        insert Prod;
        
        
        Product2 Prod2 = new Product2();
        Prod2.Name = 'Babe';
        Prod2.ProductCode = 'RO00155';
        Prod2.Family = 'ROSE';
        Prod.RecordTypeId = RecordTypeIdProd;
        Prod2.IsActive = true;
        Prod2.CurrencyIsoCode = 'EUR';
        insert Prod2;
        
        Flower_Variety__c fv = new Flower_Variety__c();
        fv.name =  'Babe';
        fv.Product__c = Prod.Id;
        fv.Family__c = 'Rose';
        fv.Flower_Code__c = 'RO00154';
        
        insert fv;
        
        
        PriceBookEntry  prcbkenty = new PriceBookEntry();
        prcbkenty.IsActive = true;
        prcbkenty.Pricebook2Id = pricebookIds; 
        prcbkenty.Product2Id = Prod.Id;
        prcbkenty.CurrencyIsoCode = Prod.CurrencyIsoCode;
        prcbkenty.UnitPrice = 1;
        
        insert prcbkenty;


		PriceBookEntry  prcbkenty3 = new PriceBookEntry();
        prcbkenty3.IsActive = true;
        prcbkenty3.Pricebook2Id = pricebookIds; 
        prcbkenty3.Product2Id = Prod2.Id;
        prcbkenty3.CurrencyIsoCode = Prod2.CurrencyIsoCode;
        prcbkenty3.UnitPrice = 1;   
        
        insert prcbkenty3;
        
        PriceBookEntry  prcbkenty2 = new PriceBookEntry();
        prcbkenty2.IsActive = true;
        prcbkenty2.Pricebook2Id = pb2.Id; 
        prcbkenty2.Product2Id = Prod.Id;
        prcbkenty2.CurrencyIsoCode = Prod.CurrencyIsoCode;
        prcbkenty2.UnitPrice = 1;
        
        insert prcbkenty2;
        
        
        Order__c ordr = new Order__c();
        ordr.Account__c = newAccount.Id;
        ordr.Name = 'Maasai Order';
        ordr.Delivery_Date__c = system.today();
        ordr.Auction__c = true;
        ordr.CurrencyIsoCode = 'EUR';
        ordr.Status__c = 'Fully Confirmed';
        ordr.Progression_Status__c = 'Farm Confirmation';
        
        
        Insert ordr;
        
        ordr.Name = 'Maasai Order2';
        update ordr;
        
        Order_Product__c OrdProd3 = new Order_Product__c();
        OrdProd3.Order__c = ordr.Id;
        OrdProd3.Bunching__c = 10;
        OrdProd3.Farm__c = 'Maasai';
        OrdProd3.Name = Prod.Name;
        OrdProd3.Product__c = Prod.Id;
        OrdProd3.Flower_Variety__c = fv.Id;
        OrdProd3.Productid__c =  Prod.Id;
        OrdProd3.Length__c = 35;
        OrdProd3.Quantity__c = 3000;
        OrdProd3.Farm_Quantity__c = 3000;
        
        insert OrdProd3;
        
       
        
        Test.stopTest();

        
    }
    static testmethod  string jsonString()
    {
        String json = '[{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G89TUAS","Color__c":"NULL","Flower_Code__c":"RO350035","Name":"Marina35","Product__c":"01t0E000003csjsQAA","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":300,"Bunching__c":10,"Pack_rates__c":300},"inventory":"a010E000004ADVxQAO","numberofboxes":4},{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G89UUAS","Color__c":"NULL","Flower_Code__c":"RO350040","Name":"Marina40","Product__c":"01t0E000003csjtQAA","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":200,"Bunching__c":10,"Pack_rates__c":200},"inventory":"a010E000004ADW0QAO","numberofboxes":4},{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G89VUAS","Color__c":"NULL","Flower_Code__c":"RO350050","Name":"Marina50","Product__c":"01t0E000003csjuQAA","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":300,"Bunching__c":10,"Pack_rates__c":300},"inventory":"a010E000004ADW3QAO","numberofboxes":4},{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G89WUAS","Color__c":"NULL","Flower_Code__c":"RO350060","Name":"Marina60","Product__c":"01t0E000003csjvQAA","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":400,"Bunching__c":10,"Pack_rates__c":400},"inventory":"a010E000004ADW6QAO","numberofboxes":4}]';
		return json;
    }
    static testmethod string jsonRainbowString()
    {
        string json = '[{"numberofboxes":1,"BunchNumber":10,"bunchVariety":[{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G8E0UAK","Color__c":"NULL","Flower_Code__c":"RO960035","Name":"Madam Red 35","Product__c":"01t0E000003pJJFQA2","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":1,"Bunching__c":1,"Pack_rates__c":1},"inventory":"a010E000004AEiXQAW"},{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G8E1UAK","Color__c":"NULL","Flower_Code__c":"RO960040","Name":"Madam Red 40","Product__c":"01t0E000003pJJGQA2","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":1,"Bunching__c":1,"Pack_rates__c":1},"inventory":"a010E000004AEiaQAG"},{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G8E2UAK","Color__c":"NULL","Flower_Code__c":"RO960050","Name":"Madam Red 50","Product__c":"01t0E000003pJJHQA2","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":1,"Bunching__c":1,"Pack_rates__c":1},"inventory":"a010E000004AEidQAG"},{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G8E3UAK","Color__c":"NULL","Flower_Code__c":"RO960060","Name":"Madam Red 60","Product__c":"01t0E000003pJJIQA2","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":1,"Bunching__c":1,"Pack_rates__c":1},"inventory":"a010E000004AEigQAG"},{"availableQuantity":0,"flowerVrty":{"Id":"a0A0E000002G8E4UAK","Color__c":"NULL","Flower_Code__c":"RO960070","Name":"Madam Red 70","Product__c":"01t0E000003pJJJQA2","Farms__c":"Agriflora;Equator;Maasai","Breeder__c":"NULL","Farm_Quantity__c":1,"Bunching__c":1,"Pack_rates__c":1},"inventory":"a010E000004AEijQAG"}]}]';
    	return json;
    }
}