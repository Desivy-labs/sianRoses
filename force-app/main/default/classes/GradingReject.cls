public class GradingReject {
    //
    @AuraEnabled(cacheable=true)
    public static list<WrapGradingRejects> getSObjectDetails(){
        List<Map<String, Object>> response = new List<Map<String, Object>>();
        list<WrapGradingRejects> responses = new List<WrapGradingRejects>();
        list<WrapGradingRejects> lookupFields = new List<WrapGradingRejects>();
        Map<String, Schema.SObjectField> fMap = GradingReject.fieldsMap('Reject_Analysis__c');
        for (String fieldName : fMap.keySet()) {
            if(fieldName.endsWith('__c') && 
               !fieldName.toUpperCase().startsWith('TOTAL') && 
               !fieldsToSkip.contains(fMap.get(fieldName).getDescribe().getName())){
                   system.debug('==================================>'+fMap.get(fieldName).getDescribe().getName());
                if(String.valueOf(fMap.get(fieldName).getDescribe().getType()) == 'PICKLIST'){
                    Schema.DescribeFieldResult fieldResult = fMap.get(fieldName).getDescribe();
                    List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
                    list<Map<String, String>> picklistOptions = new list<Map<String, String>>();
                    for( Schema.PicklistEntry pickListVal : ple){
                        picklistOptions.add(new Map<String, String>{
                             'label' => pickListVal.getLabel(),
                             'value' => pickListVal.getValue()
                        });
                    }
                    WrapGradingRejects reject = new WrapGradingRejects();
                    reject.fieldName = fMap.get(fieldName).getDescribe().getLabel();
                    reject.fieldAPIName = fMap.get(fieldName).getDescribe().getName();
                    reject.fieldType = String.valueOf(fMap.get(fieldName).getDescribe().getType());
                    reject.pickListOptions = picklistOptions;
                    responses.add(reject);
                    
                } else if(String.valueOf(fMap.get(fieldName).getDescribe().getType()) == 'REFERENCE'){
                    WrapGradingRejects reject = new WrapGradingRejects();
                    reject.fieldName = fMap.get(fieldName).getDescribe().getLabel();
                    reject.fieldAPIName = fMap.get(fieldName).getDescribe().getName();
                    reject.fieldType = String.valueOf(fMap.get(fieldName).getDescribe().getType());
                    lookupFields.add(reject);
                } else {
                    WrapGradingRejects reject = new WrapGradingRejects();
                    reject.fieldName = fMap.get(fieldName).getDescribe().getLabel();
                    reject.fieldAPIName = fMap.get(fieldName).getDescribe().getName();
                    reject.fieldType = String.valueOf(fMap.get(fieldName).getDescribe().getType());
                    responses.add(reject);
                }
                
                
                
            }
            
        }
        lookupFields.addAll(responses);
        return lookupFields;    
    }
    
    public static Set<String> fieldsToSkip {
        get {
            if (fieldsToSkip == null) {
                fieldsToSkip = new Set<String>{
                    'Actual_Variance__c',
                    'Warehouse__c',
                    'Inventory__c',
                    'Created_Date__c',
                    'Type_of_Rejects__c',
                    'Farm__c',
                    'Market_Rejects__c',
                    'Rejects_Qty__c',
                    'Packhouse_Reconciliation_Date__c'
                };
            }
            return fieldsToSkip;
        }
        set;
    }
    
    public class WrapGradingRejects{
        @AuraEnabled public String fieldName{get;set;}
        @AuraEnabled public String fieldAPIName{get;set;}
        @AuraEnabled public String fieldType{get;set;}
        @AuraEnabled public list<Map<String, String>> pickListOptions{get;set;}
        @AuraEnabled public String fieldValue{get;set;}
        @AuraEnabled public Id Id{get;set;}
    }
    
    public static Map<String, Schema.SObjectField> fieldsMap(String sObjectName) {
        Map<String, Schema.SObjectField> fieldsMap = Schema.getGlobalDescribe().get(sObjectName).getDescribe().fields.getMap();
        return fieldsMap;
    }
    
    @AuraEnabled
    public static list<WrapLookupFilter> getLookupId(String filter){
        system.debug('========================>'+filter);
        list<WrapLookupFilter> filterDetails = (list<WrapLookupFilter>)JSON.deserialize(filter, list<WrapLookupFilter>.class);
        set<String> varieties = new set<String>();
        set<String> greenhouses = new set<String>();
        map<String, WrapLookupFilter> mapLookupFilter = new map<String, WrapLookupFilter>();
        for(WrapLookupFilter lkfilter:filterDetails){
            varieties.add(lkfilter.variety);
            greenhouses.add(lkfilter.greenhouse);
            mapLookupFilter.put(lkfilter.greenhouse+lkfilter.variety, lkfilter);
        }
        for(Greenhouse__c greenhouse:[SELECT Id, Variety_Name__c, SAP_ID__c FROM Greenhouse__c WHERE SAP_ID__c IN: greenhouses AND  Variety_Name__c IN:varieties AND Active__c = TRUE ]){
            if(mapLookupFilter.containsKey(greenhouse.SAP_ID__c+greenhouse.Variety_Name__c)){
                mapLookupFilter.get(greenhouse.SAP_ID__c+greenhouse.Variety_Name__c).greehouseId = greenhouse.Id;
            }
        }
        
        return filterDetails;
    }
    public class WrapLookupFilter{
        @AuraEnabled public String greenhouse{get;set;}
        @AuraEnabled public String variety{get;set;}
        @AuraEnabled public Id greehouseId{get;set;}
    }
    
    @AuraEnabled
    public static void createGradingRejects(String reject){
        try{
            list<Reject_Analysis__c> rejectRecords = (list<Reject_Analysis__c>)JSON.deserialize(reject, list<Reject_Analysis__c>.class);
            insert rejectRecords;
        } catch(Exception ex)
        {
            throw new AuraHandledException('Error:'+ ex.getMessage());    
        }
    }
}