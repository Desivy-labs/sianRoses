public with sharing class consolidatedOrderProductForSheets
{
    Public Date delDate{get;set;}
    
    public Opportunity opp {get;set;}
    public list<Order_Product__c> orderProduct {get;set;}
     public list<Order_Product__c> ordprods {get;set;}
   
  
    //public decimal totalboxes=0;
    public String farm = [Select Farm__c From User Where Id = :UserInfo.getUserId()].Farm__c;
    
    public consolidatedOrderProductForSheets()
    {
        opp = new Opportunity();


       
       orderProduct = [SELECT 
                 id,name,bunches__c,Length__c,Total_Stems__c,boxes__c,Pack_rates__c,order__r.Loader__c,order__r.Leader__c,bunching__c,
                 Flower_Food__c,Sleeve_Type__c,Flower_Food__r.Name,Sleeve_Type__r.Name,Buckets_Allocated__c,order__r.delivery_date__c,order__r.Drop_Point__c,
                 order__r.Account__r.Name,Farm__c ,Quantity__c, Farm_Quantity__c 
                 FROM Order_Product__c 
                       WHERE order__r.delivery_date__c = :date.today() 
                     
                      AND Farm_Quantity__c  != NULL
                      AND Allocated_Quantity__c != NULL]; 
      
        // WHERE order__r.delivery_date__c = :date.today()
   
       
    }
    
    public void selectedOrderProducts()
    {
     
              orderProduct = new list<Order_Product__c>();
        
             ordprods=[SELECT 
                 id,name,bunches__c,Length__c,Total_Stems__c,boxes__c,Pack_rates__c,order__r.Loader__c,order__r.Leader__c,bunching__c,
                 Flower_Food__c,Sleeve_Type__c,Flower_Food__r.Name,Sleeve_Type__r.Name,Buckets_Allocated__c,order__r.delivery_date__c,order__r.Drop_Point__c,
                 order__r.Account__r.Name ,Farm__c,Quantity__c, Farm_Quantity__c 
                 FROM Order_Product__c 
                       WHERE order__r.delivery_date__c = :delDate 
                      
                           AND Farm_Quantity__c  != NULL
                      AND Allocated_Quantity__c != NULL
                      AND (Processing_Status__c != 'Farm Confirmation' OR Processing_Status__c != 'HQ Confirmation') ];  
        
              orderProduct.addAll(ordprods);  
        
    }
     public PageReference GenerateLoadingCSV() 
    {
        System.debug('XXXXLLLLLSSS' +orderProduct);
         System.debug('XXXXLLLLLSSS111' +ordprods);
        PageReference pr = new PageReference('/apex/consolidatedloadingSheetCsv');
       
       pr.setRedirect(false);
        
        return pr;
 
    }
    
         public PageReference GenerateLoadingPDF() 
    {
        System.debug('XXXXLLLLLSSS' +orderProduct);
         System.debug('XXXXLLLLLSSS111' +ordprods);
        PageReference pr = new PageReference('/apex/consolidatedloadingSheetPDF');
       
       pr.setRedirect(false);
        
        return pr;
 
    }
    
    
    public PageReference GenerateGradingCSV() 
    {
        System.debug('XXXXLLLLLSSS' +orderProduct);
         System.debug('XXXXLLLLLSSS111' +ordprods);
        PageReference pr = new PageReference('/apex/consolidatedgradingSheetCsv');
       
       pr.setRedirect(false);
        
        return pr;
 
    }
    
    public PageReference GenerateGradingPDF() 
    {
        System.debug('XXXXLLLLLSSS' +orderProduct);
         System.debug('XXXXLLLLLSSS111' +ordprods);
        PageReference pvf = new PageReference('/apex/consolidatedgradingSheetPDF');
       
       pvf.setRedirect(false);
        
        return pvf;
 
    }


}