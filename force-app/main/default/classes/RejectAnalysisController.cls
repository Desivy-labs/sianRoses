public class RejectAnalysisController {
    
    public Reject_Analysis__c rejectAnalysis{get; set;}
    public String greenHouseId{get;set;}
    public String selectedVariety{get;set;}
    public List<SelectOption> ghVarieties{get;set;}
    public string userFarm {get;set;}
    
    public integer isError {get;set;}
    public String errorMsg {get;set;}
    

    
    
   	public RejectAnalysisController(ApexPages.StandardController controller) 
    {
        rejectAnalysis =(Reject_Analysis__c) controller.getRecord();
        
        system.debug('Reject Analysis from the page' + rejectAnalysis);
         userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        isError = 0;
   		errorMsg ='';

    }
    
    
    public void fetchVariety()
    {
        isError = 0;
   		errorMsg ='';
		 try
        {
            
            ghVarieties = New List<SelectOption>();
            List<Farm_Variety__c> varieties = New List<Farm_Variety__c>();
            String greenHouseCode = '';
            if(RejectAnalysis.Greenhouse__c!=null)
            {
                greenHouseCode = [SELECT SAP_ID__c FROM Greenhouse__c WHERE Id =:RejectAnalysis.Greenhouse__c].SAP_ID__c;
            }
            varieties = [SELECT Id,Name,Flower_Variety__r.Name,Flower_Variety__c FROM Farm_Variety__c WHERE Greenhouses__c INCLUDES(:greenHouseCode) AND Flower_Variety__r.General__c = true];
            system.debug('Flower Varieties' + varieties);
            
            if(!varieties.isEmpty())
            {
                ghVarieties.add(new SelectOption('', '--Select Variety--'));
                For(Farm_Variety__c fv: varieties)
                {
                    system.debug('Flower Variety Name' +fv.Name + 'Flower Variety Id' + fv.Flower_Variety__c);
                    ghVarieties.add(new SelectOption(fv.Flower_Variety__c,fv.Flower_Variety__r.Name));
                }
            }
            else
            {
                 ghVarieties.add(new SelectOption('', '-- No Variety at this GH  -- '));
               
            }
            
        }
         catch(Exception e) 
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
            errorMsg = e.getMessage();  
            isError = 1;
            return;
        }
           
    }
    public void saveRejectAnalysis()
    {
       
        isError = 0;
   		errorMsg ='';

        
        try
        {
            
            String userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c; 
            Id wareHouseId = [SELECT Id FROM Warehouse__c WHERE Farm__c = :userFarm AND Type__c = 'Rejects' LIMIT 1].Id;
            system.debug('User Farm' + userFarm + 'Warehouse Id' + wareHouseId);
            List<Inventory__c> invList = [SELECT Id FROM Inventory__c 
                                WHERE Warehouse__c = :wareHouseId
                                AND Farm__c = :userFarm
                                AND Flower_Variety__c =:selectedVariety
                                AND Type__c  = 'Rejects'];
            
            system.debug('Selected Variety' + selectedVariety + 'Warehouse' + wareHouseId + 'User Farm' + userFarm + 'Inventory' + invList);  
            if(invList.isEmpty())
              {
                 ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'No inventory found. Please contact Admin/Maager.'));
                 errorMsg = 'No inventory found. Please contact Admin/Manager.';  
                isError = 1;
    
                return;
            }
            
 
            rejectAnalysis.Warehouse__c = wareHouseId;
            rejectAnalysis.Inventory__c = invList[0].Id;
            rejectAnalysis.Farm__c = userFarm;
            rejectAnalysis.Flower_Variety__c = selectedVariety;
            rejectAnalysis.Type_of_Rejects__c = 'Greenhouse';
                        
            
            insert rejectAnalysis;
            rejectAnalysis = new Reject_Analysis__c();
              
         	ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,'Farm reject captured successfully!'));
         
            errorMsg = 'Farm reject captured successfully!';
            isError = 2;
            
        }
         catch(Exception e) 
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
            errorMsg = e.getMessage();  
            isError = 1;
             
        }
       
    }

}