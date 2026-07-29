public class BuncherScanner 
{
    public Buncher_Productivity__c  buncher {get;set;}
    public String qrCode { get; set; }
    public Final String BUNCHER_PARAM ='BUN';
    public Final String BUNCHRATE_PARAM  ='BR';
    public Final String SERIAL_NO = 'SR';
    public integer isError {get;set;}
    public String errorMsg {get;set;}
    
    
    
    public BuncherScanner(ApexPages.StandardController controller)
    {
        
        isError = 2;
        errorMsg  = 'Scan bunching QR code...';
        
        
    }  
    
    
    
    public void saveBuching()
    {
        
        isError = 0;
        errorMsg  = '';
        
        Savepoint sp = Database.setSavepoint();
        
        try 
        {
            if (qrCode == null || qrCode.length() == 0)
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Error Scanning QR code. Please try again.'));
                isError = 1;
                errorMsg  = 'Error Scanning QR code. Please try again.';
                
            }
            
            System.PageReference pageReference = new System.PageReference('/?' + qrCode);
            Map<String,String> parameters = pageReference.getParameters();
            
            if (parameters == null || parameters.isEmpty())
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Error Scanning QR code. Please try again.'));
                
                isError = 1;
                errorMsg  = 'Error Scanning QR code. Please try again.';
            }
            
            
            if (!parameters.containsKey(BUNCHER_PARAM) && !parameters.containsKey(BUNCHRATE_PARAM))
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'The QR code scanned is not valid. Please try again.'));
                
                isError = 1;
                errorMsg  = 'The QR code scanned is not valid. Please try again.';
            }
            
            String bunchRate = parameters.get(BUNCHRATE_PARAM);
            String buncher = parameters.get(BUNCHER_PARAM);
            String serialNo = parameters.get(SERIAL_NO);
            
            List<Buncher_Detail__c > bunchers  =  [SELECT Id, Payroll_Number__c, Buncher_Name__c   FROM Buncher_Detail__c WHERE Payroll_Number__c  = :buncher  LIMIT 1];
            
            if (bunchers.isEmpty())
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, 'Buncher not identified in the system!'));
                
                isError = 1;
                errorMsg  = 'Buncher not identified in the system!';
                Database.rollback(sp);
                return;
            }
            
            List<Buncher_Productivity__c> buncherProds = New List<Buncher_Productivity__c>();
            Buncher_Productivity__c  buncherProd = new Buncher_Productivity__c ();
            
            buncherProd.Bunching__c = Decimal.valueOf(bunchRate);
            buncherProd.Buncher_Name__c = bunchers[0].Id;
            buncherProd.Serial_No__c = Decimal.valueOf(serialNo);
            buncherProd.Buncher_Productivity_Unique_Id__c = bunchers[0].Payroll_Number__c + bunchRate + serialNo + system.today();
            buncherProds.add(buncherProd);
            
            Schema.SObjectField objf = Buncher_Productivity__c.Fields.Buncher_Productivity_Unique_Id__c;
            list<Database.UpsertResult> saveBunchProds =Database.upsert(buncherProds, objf);
            
            
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,'Buncher '+bunchers[0].Buncher_Name__c +' with Payroll No. '+bunchers[0].Payroll_Number__c+ ' scanned '+bunchRate+' stems successfully!'));
            isError = 2;
            errorMsg  ='Buncher '+bunchers[0].Buncher_Name__c +' with Payroll No. '+bunchers[0].Payroll_Number__c+ ' scanned '+bunchRate+' stems successfully!';
            
        } 
        catch(dmlexception e) 
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, e.getMessage()));
            isError = 1;
            errorMsg  = e.getMessage();
            Database.rollback(sp);
            return;
        }
        
    }
    
}