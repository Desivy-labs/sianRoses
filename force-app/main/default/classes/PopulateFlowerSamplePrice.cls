public class PopulateFlowerSamplePrice 
{
	public static void populatePricing(List<Flower_Samples__c>samples)
    {
        Set<Id>pb = New Set<Id>();
        Set<Id> flwIds = New Set<Id>();
        Map<String, Decimal> prodPrices = New Map<String, Decimal>();
        Map<Id, String> flwProdPrice = New Map<Id, String>();
       List<Flower_Samples__c>updatedSamples = New List<Flower_Samples__c>();
		
		For(Flower_Samples__c fSample: samples)
		{
			flwIds.add(fSample.Id);
		}
        system.debug('SSSSSS0000000 ' + flwIds);
        
        For(Flower_Samples__c flw: [SELECT Id, Opportunity__r.Pricebook2Id, Product__c,Standard_Price__c FROM Flower_Samples__c WHERE Id IN : flwIds])
		{
			String prodPB = String.valueOf(flw.Product__c) + String.valueOf(flw.Opportunity__r.Pricebook2Id);
            pb.add(flw.Opportunity__r.Pricebook2Id);
            flwProdPrice.put(flw.Id, prodPB);
		}
        system.debug('SSSSSS111111 ' + flwProdPrice +' SSSSSSSSSSSSS11111AAAAA ' + pb);
        
        if(!pb.isEmpty())
        {
            system.debug('niko kwa if');
            For(PricebookEntry pbE: [SELECT Id, Product2Id, Pricebook2Id, UnitPrice FROM PricebookEntry WHERE Pricebook2Id IN : pb])
        	{
				String pbEKey = String.valueOf(pbE.Product2Id) + String.valueOf(pbE.Pricebook2Id);
                system.debug('pbEKey' + pbEKey);
                prodPrices.put(pbEKey, pbE.UnitPrice);
                
        	}
         
        }
        system.debug('SSSSSSSS222222 ' + prodPrices);
        
        if(!flwProdPrice.isEmpty() && !prodPrices.isEmpty())
        {
            For(Flower_Samples__c fs: samples)
            {
                Flower_Samples__c newFS = New Flower_Samples__c (Id = fs.Id);
                Id fsId = fs.Id;
                String prodPBId = flwProdPrice.get(fsId);
                system.debug('SSSSSSSSS333333 ' + prodPBId);
                
                newFS.Standard_Price__c = prodPrices.get(prodPBId);
                
                system.debug('SSSSSSS444444 ' + newFS.Standard_Price__c + '  SSSSSSS555555 ' + prodPrices.get(prodPBId));
                updatedSamples.add(newFS);
            }
        }
        if(!updatedSamples.isEmpty())
        {
            try
            {
                update updatedSamples;
            }
            
            catch(Exception ex)
            {
                system.debug('Error' + ex);
            }
        }
        
    }
}