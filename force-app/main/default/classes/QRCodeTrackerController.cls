/**
 * @description       : 
 * @author            : 
 * @group             : 
 * @last modified on  : 11-13-2024
 * @last modified by  : 
**/
public class QRCodeTrackerController {    
    public String bucketId { get; set; }
    public integer isError {get;set;}
    public String errorMsg {get;set;}
    public string userFarm {get;set;}
    public string styleAlert {get;set;}

    public QRCodeTrackerController(ApexPages.StandardController controller) 
    {       
        errorMsg = 'Scan buckets QR Code';
        isError = 2;
        styleAlert = '';
        userFarm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;        
    }

    public void trackQRcodeUsage() 
    {
        isError = 0;
        errorMsg  = '';
        set<Id> stockInId = new set<Id>();
        set<String>restocks = new set<String>();
        if (bucketId == null || bucketId == '')
        {
            styleAlert = '#ff0101';  
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Bucket QR not scanned successfully. Try again.'));
            errorMsg = 'Bucket QR not scanned successfully. Try again.';
            isError = 1;            
            return;
        }

        //Get if there exist related stock in cold or warm room related to the stock
        List<Stock_In__c>  existingStockInWarmRoom =  [ SELECT Id,Variety__c,Remaining_Allocated_Quantity__c ,Greenhouses_Name__c
                                                        FROM Stock_In__c 
                                                        WHERE Inventory__r.Warehouse__r.Name  = 'Warm Room' AND Bucket_Id__c = :bucketId AND Remaining_Allocated_Quantity__c > 0
                                                      ];

        
       list<Harvest__c> harvestRecords =[SELECT Id, Name,  Stock_In__c,Stock_in__r.createdDate,Stock_in__r.Quantity__c,Stock_in__r.Flower_Variety__r.Name,Stock_In__r.Type__c,
                                           Stock_In__r.isStocked_In__c, Stock_In__r.Available_Qauntity__c, isHarvested__c, Variety__r.Flower_Variety__r.Product__c, Variety__c, Variety__r.name, createddate,
                                           Greenhouse__r.Farm__c, Quantity__c,Greenhouses_Name__c, Bucket_ID__c, Greenhouse__c, Harvester_Name__c, Variety__r.Flower_Length__c 
                                           FROM Harvest__c 
                                           WHERE Bucket_ID__c = :bucketId ORDER By createdDate desc LIMIT 1 ];
        
        if (harvestRecords.isEmpty())
        {
            styleAlert = '#00f701';
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'No harvest is associated with this Bucket.'));
            errorMsg = 'No harvest is associated with this Bucket.';
            isError = 1;
            return;
        }

        if (!existingStockInWarmRoom.isEmpty())
        { 
            styleAlert = '#ff0101';
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Harvest is associated with this Bucket in WarmRoom.'));
             Stock_In__c firstStockIn = existingStockInWarmRoom[0];
            
            errorMsg = 'Harvest is associated with this Bucket in Warm Room.'
                            + '<br/><hr/><br/>Stock-In Details:<br/>'
                            + 'Variety: ' + firstStockIn.Variety__c
                            + '<br/>Remaining Quantity: ' + firstStockIn.Remaining_Allocated_Quantity__c
                            + '<br/>Greenhouse: ' + firstStockIn.Greenhouses_Name__c;
            isError = 1;
            return;
        }  

        for(Harvest__c harvest:harvestRecords)
        {
            system.debug('Bucket Id ===============================>'+harvest);
            if (harvest.Stock_In__c == NULL && harvest.isHarvested__c)
            {
                system.debug('Harvest ===>'+harvest);
                styleAlert = '#ff0101';
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'This bucket has already been stockedin to the cold room.'));
                errorMsg = 'This bucket has already been harvested. <br />Variety: ' +harvest.Variety__r.name+ ' <br />Quantity: ' + harvest.Quantity__c + ' <br />Greenhouse: ' + harvest.Greenhouses_Name__c +' <br />Date '+harvest.CreatedDate.addHours(3);
                isError = 1;
                return;
            }

			if (harvest.Stock_In__c != NULL && harvest.Stock_In__r.Available_Qauntity__c>0 &&  harvest.Stock_In__r.Type__c!='Rejects')
            {
                system.debug('Harvest ===>'+harvest);
                styleAlert = '#ff0101';
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'This bucket has already been stockedin to the cold room.'));
                errorMsg = 'This bucket has already been stocked into the cold room. <br /> Variety: ' +harvest.Variety__r.name+ ' <br /> Quantity: ' + harvest.Quantity__c + ' <br />Greenhouse: ' + harvest.Greenhouses_Name__c +' <br />Date: '+harvest.CreatedDate.addHours(3);
                isError = 1;
                return;  
            } 
            
            if (harvest.Stock_In__c != NULL && harvest.Stock_In__r.isStocked_In__c && harvest.Stock_In__r.Type__c=='Rejects')
            {
                system.debug('Harvest ===>'+harvest);
                styleAlert = '#ff0101';
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'This bucket has already been stockedin to the cold room.'));
                errorMsg = 'This bucket has already been stocked into reject. <br /> Variety: ' +harvest.Variety__r.name+ ' <br /> Quantity: ' + harvest.Quantity__c + ' <br />Greenhouse: ' + harvest.Greenhouses_Name__c +' <br />Date: '+harvest.CreatedDate.addHours(3);
                isError = 1;
                return;  
            }

            if(harvest.Stock_In__c != null && !harvest.Stock_In__r.isStocked_In__c && !harvest.isHarvested__c)
            {
                system.debug('Harvest ===>'+harvest);
                stockInId.add(harvest.Stock_In__c);
                 //return;
            }

            if(harvest.Stock_In__c != null &&  harvest.Stock_In__r.Available_Qauntity__c==0)
            {
                styleAlert = '#00f701';
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'The bucket ('+bucketId+') is available for use </b>'));
                errorMsg = 'The bucket ('+bucketId+') is available for use </b>';
                isError = 1;
                return;
            }
        }
         
        list<Stock_In__c> restockRecords = [SELECT Id,Name,Bucket_ID__c,Created_Date__c,Flower_Variety__c,Flower_Variety__r.Name,Quantity__c,CreatedDate, Restock__c,Overall_Available_Quantity__c,Greenhouses_Name__c FROM Stock_In__c WHERE Bucket_ID__c =:bucketId AND Restock__c = true ];
        for(Stock_In__c reStock:restockRecords)
        {
            restocks.add(reStock.Bucket_ID__c);
            if(reStock.Overall_Available_Quantity__c > 0 )
            {
                styleAlert = '#00f701';
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'This bucket has already been stocked into the cold room.'));
                errorMsg = 'This bucket has already been restocked into of the cold room. <br /> Variety: ' +reStock.Flower_Variety__r.name + ' <br /> Quantity: ' + reStock.Quantity__c + ' <br /> Greenhouse: ' + reStock.Greenhouses_Name__c +' <br />  Date: '+reStock.CreatedDate.addHours(3);
                isError = 1;
                return;   
            }
            else
            {
                styleAlert = '#00f701';
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'This bucket has already been stocked into the cold room.'));
                errorMsg = 'This bucket has been stocked out of the cold room. <br /> Variety: ' +reStock.Flower_Variety__r.name+ ' <br /> Quantity: ' + reStock.Quantity__c + ' <br /> Greenhouse: ' + reStock.Greenhouses_Name__c +' <br />';
                isError = 1;
                return;  
            }
        }
          
        list<Stock_Out__c> stockOutRecords = [SELECT Id,Name, Stock_In__c,Bucket_ID__c,Created_Date__c,Flower_Variety__c,Flower_Variety__r.Name,Quantity__c,CreatedDate,Greenhouses_Name__c FROM Stock_Out__c WHERE Stock_In__c IN:stockInId AND Bucket_ID__c =:bucketId ];
        for(Stock_Out__c sckout:stockOutRecords)
        {
            if(!restocks.contains(sckOut.Bucket_ID__c))
            {
                styleAlert = '#00f701';
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'This bucket has already been stocked into the cold room.'));
                errorMsg = 'This bucket has already been stocked out of the cold room. <br /> Variety: ' +sckout.Flower_Variety__r.name + ' <br /> Quantity: ' + sckout.Quantity__c  + ' <br /> Greenhouse: ' + sckout.Greenhouses_Name__c +' <br />  Date: '+sckout.CreatedDate.addHours(3) +'. <br /><b> The bucket ('+bucketId+') is available for use </b>';
                isError = 1;
                return; 
            }
        }
    }

}