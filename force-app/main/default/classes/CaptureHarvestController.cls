/**
 * @description       : 
 * @author            : 
 * @group             : 
 * @last modified on  : 11-13-2024
 * @last modified by  : 
**/
public class CaptureHarvestController {
    
    public Harvest__c harvest { get; set; }
    public String userFarm  { get; set; }
    public integer isError {get;set;}
    public String errorMsg {get;set;}
    public String greenhouse {get;set;}
    public String flowerVariety {get;set;}
    public String harvestername {get;set;}
	public List<SelectOption> ghVarieties{get;set;}
  	public List<AggregateResult> harvestSummary{get;set;}
     
    public CaptureHarvestController(ApexPages.StandardController controller) 
    {
        userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
        harvest = (Harvest__c) controller.getRecord();
        system.debug('harvest===============================>'+harvest + 'gH===============================>' + greenhouse);
        errorMsg= '';
        isError= 0;
        
        ghVarieties = New List<SelectOption>();
        ghVarieties.add(new SelectOption('', '--No Variety in this GH--'));
        greenhouse= '';
    	flowerVariety = '';
    	harvestername = '';
        harvest.Quantity__c = 80;
    }
     
    public void fetchVariety_HW()  
    {
        errorMsg= '';
        isError= 0;
       
        try
        {
 		    ghVarieties = New List<SelectOption>();
            List<Farm_Variety__c> varieties = New List<Farm_Variety__c>();
            /*New code*/
            String greenHouseCode = '';            
           
            if(harvest.Greenhouse__c!=null)
            {
                System.debug('Harvest Greenhouse===============================>'+harvest.Greenhouse__c);
                greenHouseCode = [SELECT SAP_ID__c FROM Greenhouse__c WHERE Id =: harvest.Greenhouse__c AND Farm__c =:userFarm].SAP_ID__c;
                System.debug('Harvest Greenhouse===============================>'+harvest.Greenhouse__c);                
            }
            System.debug('Greenhouse===============================>'+greenHouseCode);
            
            varieties = [SELECT Id,Name,Flower_Variety__r.Name FROM Farm_Variety__c WHERE Farm_Name__c =:userFarm AND  Greenhouses__c INCLUDES(:greenHouseCode) ];
            system.debug('Varieties========================================>'+varieties);
            if(!varieties.isEmpty())
            {
                system.debug('Varieties NOt Empty ========================================>'+varieties + varieties.size());
                ghVarieties.add(new SelectOption('', '--Select Variety--'));
                For(Farm_Variety__c fv: varieties)
                {
                    if(fv.Flower_Variety__c!=null)
                    {
                        ghVarieties.add(new SelectOption(fv.Id, fv.Flower_Variety__r.Name));
                    }                    
                }            
            }
            else
            {
                ghVarieties.add(new SelectOption('', '--No Variety in this GH--'));                
            }
         }
        catch(Exception e) 
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
            errorMsg = e.getMessage();  
            isError = 1;
            ghVarieties = New List<SelectOption>();
        }        
    }
    
 
  
    public pageReference harvestsummary()
    {
 		greenhouse  = [SELECT Id, name from Greenhouse__c where id = :harvest.Greenhouse__c ].name;
      	harvestername  = [SELECT Id, name from Harvester_Detail__c  where id = :harvest.Harvester_Name__c ].name;
      
        harvestSummary = [SELECT    SUM(Quantity__c) qty, Variety__r.name variety
                                    FROM Harvest__c 
                                    WHERE Greenhouse__c = :harvest.Greenhouse__c
                          			AND Harvester_Name__c = :harvest.Harvester_Name__c
                          			AND createddate = TODAY
                                    GROUP BY     Variety__r.name
                         			order by Variety__r.name ];
        
        return  Page.harvestSummary;
    }
    
    
    
  public PageReference newScan_HW() {
      
      errorMsg = '';  
      isError = 0;
      ghVarieties = New List<SelectOption>();
      ghVarieties.add(new SelectOption('', '--No Variety in this GH--'));
      greenhouse= '';
      flowerVariety = '';
      harvestername = '';
      
      return Page.captureHarvest_HW;
      
    }
    
   
    public PageReference scanQR() {
        errorMsg= '';
        isError= 0;
        fetchVariety_HW();
            
        return Page.ScanHarvest;
        
    }
    
    public PageReference scanQR_HW() {
        system.debug('greenhouse===================>'+harvest.Greenhouse__c);
        system.debug('harvester===================>'+harvest.Harvester_Name__c);
        
        errorMsg= '';
        isError= 0;
        try
        {
            system.debug('Am in the try===>' + harvest);
            greenhouse = [SELECT Name from Greenhouse__c where Id =:harvest.Greenhouse__c ].Name;
            harvestername = [SELECT Name from Harvester_Detail__c  where Id =:harvest.Harvester_Name__c].Name;
            system.debug('greenhouse===================>'+greenhouse);  
            system.debug('harvestername===================>'+harvestername);
      
        }
        catch(Exception e) 
        {
            errorMsg = 'Please ensure you have selected all options.'+e.getMessage();  
            isError = 1;
            return null;
         }
		system.debug('greenhouse===================>'+greenhouse);  
        system.debug('harvestername===================>'+harvestername);
    	fetchVariety_HW();
   
        return Page.ScanHarvest_HW;
        
    }
    
    public PageReference anotherScan_HW()
    {
        errorMsg= '';
        isError= 0;
        system.debug('Vareity is: ' + harvest.Variety__c);
      
        if (harvest.Bucket_ID__c == null || harvest.Bucket_ID__c == '' )
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Please scan bucket!'));
            errorMsg = 'Please scan bucket!';  
            isError = 1;

            return null;   
        }

        //Get if there exist related stock in cold or warm room related to the stock
        List<Stock_In__c>  existingStockInWarmRoom =  [SELECT  Id,Variety__c,Remaining_Allocated_Quantity__c ,Greenhouses_Name__c
        FROM Stock_In__c 
        WHERE Inventory__r.Warehouse__r.Name  = 'Warm Room' AND Bucket_Id__c = :harvest.Bucket_ID__c AND Remaining_Allocated_Quantity__c > 0
       ];

        if (!existingStockInWarmRoom.isEmpty()) {       
            Stock_In__c firstStockIn = existingStockInWarmRoom[0];
            
            String errorMsg = 'Harvest is associated with this Bucket in Warm Room.'
                            + '<br/><hr/><br/>Stock-In Details:<br/>'
                            + 'Variety: ' + firstStockIn.Variety__c
                            + '<br/>Remaining Quantity: ' + firstStockIn.Remaining_Allocated_Quantity__c
                            + '<br/>Greenhouse: ' + firstStockIn.Greenhouses_Name__c;
            
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.WARNING, errorMsg));
            isError = 1;
            
            return null;
        }


        if (harvest.Variety__c == null )
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Please select a Flower Variety'));
            errorMsg = 'Please select a Flower Variety';  
            isError = 1;

            return null;
        }
        if (harvest.Quantity__c == null )
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Please enter flower quantity'));
            errorMsg = 'Please enter flower quantity';  
            isError = 1;

            return null;
        }
        
        for (Stock_In__c stockIn : [SELECT Id  FROM Stock_In__c  
                                    WHERE Bucket_ID__c = :harvest.Bucket_ID__c 
                                    AND Inventory__r.Warehouse__r.Name  = 'Receiving Cold Store'
                                    AND Overall_Available_Quantity__c > 0])
        {
            
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'This bucket has already been Stocked In to the Cold Room.'));
            errorMsg = 'This bucket has already been Stocked In to the Cold Room.';
            isError = 1;
            return null;
            
            
        }
        
        
        
       
        if ([SELECT count() from Harvest__c where isHarvested__c = true and Bucket_ID__c = :harvest.Bucket_ID__c ] > 0)
        {
            if([SELECT count() from Harvest__c where isHarvested__c = true and Bucket_ID__c = :harvest.Bucket_ID__c AND Stock_In__r.Overall_Available_Quantity__c >0 ] >0)
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'This bucket has already been used. Please stock in to the cold room before reusing.'));
                errorMsg = 'This bucket has already been used. Please stock in to the cold room before reusing.';  
                isError = 1;
            }
            
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'This bucket has already been used. Please stock in to the cold room before reusing.'));
            errorMsg = 'This bucket has already been used. Please stock in to the cold room before reusing.';  
            isError = 1;
          
            return null;
  
        }
       
        Savepoint sp = Database.setSavepoint();
        
        try 
        {
            harvest.isHarvested__c  = true;

          Map<String,Harvest__c> harvestMap=new Map<String, Harvest__c>();
            for (Harvest__c harvest:[SELECT Id, Bucket_ID__c, Quantity__c
                FROM Harvest__c
                WHERE CreatedDate >= :DateTime.now().addMinutes(-1)

            ]){
                harvestMap.put(harvest.Bucket_ID__c+'-'+harvest.Quantity__c,harvest);
            }
            if (!harvestMap.containsKey(harvest.Bucket_ID__c+'-'+harvest.Quantity__c)) {
                insert harvest;

                harvest.Quantity__c = null;
                harvest.Bucket_ID__c = null;
                harvest.isHarvested__c = false;

                harvest = harvest.clone(false, true, false, false);
                harvest.Quantity__c = 80;

                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM, 'Harvest captured successfully!'));

                errorMsg = 'Harvest captured successfully!';
                isError = 2;
            }else {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'This bucket has already been used. Please stock in to the cold room before reusing.'));
                errorMsg = 'This bucket has already been used. Please stock in to the cold room before reusing.';
                isError = 1;
            }
            
        } 
        catch(Exception e) 
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
            errorMsg = e.getMessage();  
            Database.rollback(sp);
            isError = 1;
            return null;
        }
        
          
        return Page.ScanHarvest_HW;
        
    }
  
    public void captureHarvestDetails()
    {
        
    }

    public void newScan()
    {
        
    }
    
    
    
    
}