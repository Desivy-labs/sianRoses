public class UpdateRejectAnalysisInventory 
{
	public static void appendRejectInv(List<Reject_Analysis__c>rejects)
    {
        Set<Id> varieties = New Set<Id>();
        //List<Inventory__c> flowersInv = New List<Inventory__c>();
        Map<String, List<Inventory__c>> wareHsInvs = New Map<String, List<Inventory__c>>();
        Map<String, Id>wareHs = New Map<String, Id>();
        Set<String> farms = New Set<String>();
        Map<String,String> rejectFarm = New Map<String,String>();
        For(Reject_Analysis__c rejs: rejects)
        {
            varieties.add(rejs.Flower_Variety__c );
            rejectFarm.put(rejs.Farm__c, rejs.Flower_Variety__c);
        }
        
              
        For(Warehouse__c wr: [Select Id,Farm__c,Type__c FROM Warehouse__c WHERE Type__c = 'Rejects'])
        {
            wareHs.put(wr.Farm__c, wr.Id);
        }
        
        if(!varieties.isEmpty())
        {
            For(Inventory__c flowersInv :[SELECT Id,Flower_Variety__c,Warehouse__c,Product__c,Farm__c,Type__c  FROM Inventory__c WHERE Type__c = 'Rejects' AND Flower_Variety__c IN :varieties ])
            {
                /*if(flowersInv == null)
                {
                    For(Reject_Analysis__c rj: rejects)
                    {
                        system.debug('Empty Inventory');
                        Inventory__c inv = new Inventory__c();
                        inv.Type__c = 'Rejects';
                        inv.Warehouse__c = wareHs.get(flowersInv.Farm__c);
                        inv.Farm__c = flowersInv.Farm__c;
                        inv.Product__c = flowersInv.Product__c;
                        inv.Inventory_Identifier__c = flowersInv.Product__c+'_'+flowersInv.Farm__c+'_Rejects'
                            
                            insert inv;
                        
                        if(wareHsInvs.get(flowersInv.Farm__c) == null)
                        {
                            wareHsInvs.put(flowersInv.Farm__c, New List<Inventory__c>());
                        }
                        wareHsInvs.get(flowersInv.Farm__c).add(flowersInv);
                    }
                    
                }
                else
                {
                    if(wareHsInvs.get(flowersInv.Farm__c) == null)
                    {
                       wareHsInvs.put(flowersInv.Farm__c, New List<Inventory__c>());
                    }
                   	   wareHsInvs.get(flowersInv.Farm__c).add(flowersInv);
                }*/
               if(wareHsInvs.get(flowersInv.Farm__c) == null)
                    {
                       wareHsInvs.put(flowersInv.Farm__c, New List<Inventory__c>());
                    }
                   	   wareHsInvs.get(flowersInv.Farm__c).add(flowersInv);
            }
        }
        
        For(Reject_Analysis__c rejes: rejects)
        {
            String frm = rejes.Farm__c;
            if(wareHsInvs.containsKey(frm))
            {
                For(Inventory__c flwrs : wareHsInvs.get(frm))
                {
                   if(rejes.Flower_Variety__c == flwrs.Flower_Variety__c && rejes.Farm__c == flwrs.Farm__c)
                   {
                       rejes.Inventory__c = flwrs.Id;
                      
                   }
                   if(rejes.Warehouse__c == null)
                   {
                        rejes.Warehouse__c = wareHs.get(rejes.Farm__c);
                   }
                }
                
            }
            
        }
        
        
        
    }
}