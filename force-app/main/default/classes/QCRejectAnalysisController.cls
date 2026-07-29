public class QCRejectAnalysisController 
{
	public QC_Reject_Analysis__c qcRejects{get; set;}
    public String greenHouseId{get;set;}
    public String selectedVariety{get;set;}
    public List<SelectOption> ghVarieties{get;set;}
    public string userFarm {get;set;}
    
    public integer isError {get;set;}
    public String errorMsg {get;set;}
    

    
    
   	public QCRejectAnalysisController(ApexPages.StandardController controller) 
    {
        qcRejects =(QC_Reject_Analysis__c) controller.getRecord();
        
        system.debug('QC Reject Analysis from the page' + qcRejects);
        userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        isError = 0;
   		errorMsg ='';

    }
    
    
    public void fetchVariety()
    {
        isError = 0;
   		errorMsg ='';
         userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        system.debug('Userz Farm' + userFarm);
		 try
        {
            
            ghVarieties = New List<SelectOption>();
            List<Farm_Variety__c> varieties = New List<Farm_Variety__c>();
            String greenHouseCode = '';
            if(QCRejects.Greenhouse__c!=null)
            {
                greenHouseCode = [SELECT SAP_ID__c FROM Greenhouse__c WHERE Id =:QCRejects.Greenhouse__c].SAP_ID__c;
            }
            varieties = [SELECT Id,Name,Flower_Variety__r.Name,Flower_Variety__c 
                         	FROM Farm_Variety__c 
                         		WHERE Greenhouses__c INCLUDES(:greenHouseCode) 
                         			AND Flower_Variety__r.General__c = true AND Farm_Name__c =: userFarm];
            system.debug('Flower Varieties' + varieties);
            
            if(!varieties.isEmpty())
            {
                ghVarieties.add(new SelectOption('', '--Select Variety--'));
                For(Farm_Variety__c fv: varieties)
                {
                    if(fv.Flower_Variety__c!=null)
                    {
                        system.debug('Flower Variety Name' +fv.Name + 'Flower Variety Id' + fv.Flower_Variety__c);
                    	ghVarieties.add(new SelectOption(fv.Flower_Variety__c,fv.Flower_Variety__r.Name));
                    }
                    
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
            /*Id wareHouseId = [SELECT Id FROM Warehouse__c WHERE Farm__c = :userFarm AND Type__c = 'Rejects' LIMIT 1].Id;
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
                 errorMsg = 'No inventory found. Please contact Admin/Maager.';  
                isError = 1;
    
                //return;
            }*/
            
 
            //qcRejects.Warehouse__c = wareHouseId;
            //qcRejects.Inventory__c = invList[0].Id;
            qcRejects.Farm__c = userFarm;
            qcRejects.Flower_Variety__c = selectedVariety;
             
            system.debug('Final Rejects' + qcRejects);
            
            insert qcRejects;
        	qcRejects = new QC_Reject_Analysis__c();
             
         	ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,'Farm quality control  captured successfully!'));
         
            errorMsg = 'Farm quality control captured successfully!';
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